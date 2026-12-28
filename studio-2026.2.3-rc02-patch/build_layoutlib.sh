#!/usr/bin/env bash
# Android Studio 2026.2.3 Linux arm64 layoutlib_jni 一键编译脚本
#
# 基于完整 AOSP17 源码树（remote_aosp17）验证成功的编译流程：
#   0. 环境准备 + 引导文件（bootstrap.ninja 等从 templates/ 拷贝，不重新生成）
#   1. repo 下载 openfde17 源码（默认 ~/Studio/layoutlib）
#   2. 用 layoutlib-patch/ 下的文件覆盖源码树
#   3. 强制重编 soong_build -> Soong 局部分析 -> ninja 编译 layoutlib_jni.so
#   4. strip --strip-debug 精简 layoutlib_jni.so 与 libandroid_runtime.so 并校验
#
# Usage:
#   ./build_layoutlib.sh [--src DIR] [--output DIR] [--deploy DIR]
#                        [--jobs N] [--skip-build] [--force-sync]
#                        [--refresh-templates] [--help]

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PATCH_OVERLAY_DIR="${SCRIPT_DIR}/layoutlib-patch"
TEMPLATES_DIR="${PATCH_OVERLAY_DIR}/templates"

REPO_URL="https://gitee.com/openfde/fde-manifests"
REPO_BRANCH="studio-2026.2.3-rc02"
REPO_SYNC_JOBS=4
RUST_VERSION="1.88.0"
CLANG_VERSION="clang-r584948b"

SRC="${HOME}/Studio/layoutlib"
OUTPUT_DIR="${SCRIPT_DIR}/layoutlib-stripped"
DEPLOY_DIR=""
JOBS="$(nproc)"
SKIP_BUILD=0
FORCE_SYNC=0
REFRESH_TEMPLATES=0

die() { echo "ERROR: $*" >&2; exit 1; }
say() { printf '==> %s\n' "$*"; }

usage() {
  cat <<EOF
Usage: $(basename "$0") [options]

Options:
  --src DIR             AOSP17 源码目录（默认: ~/Studio/layoutlib）
  --output DIR          strip 后产物目录（默认: /tmp/layoutlib-stripped）
  --deploy DIR          可选：将精简后的 .so 部署到 Studio 的 layoutlib/data/linux/lib64
  --jobs N              ninja 并行数（默认: nproc）
  --skip-build          只下载源码并替换补丁文件，不编译
  --force-sync          源码已存在时仍执行 repo sync -j${REPO_SYNC_JOBS}
  --refresh-templates   强制用 templates/ 覆盖已存在的 soong 引导文件
  --help, -h            显示此帮助信息
EOF
}

while (($#)); do
  case "$1" in
    --src) SRC="$2"; shift 2 ;;
    --output) OUTPUT_DIR="$2"; shift 2 ;;
    --deploy) DEPLOY_DIR="$2"; shift 2 ;;
    --jobs) JOBS="$2"; shift 2 ;;
    --skip-build) SKIP_BUILD=1; shift ;;
    --force-sync) FORCE_SYNC=1; shift ;;
    --refresh-templates) REFRESH_TEMPLATES=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) die "Unknown option: $1" ;;
  esac
done

[[ "$JOBS" =~ ^[0-9]+$ ]] && (( JOBS > 0 )) || die "--jobs must be a positive integer: $JOBS"
SRC="$(realpath -m "$SRC")"
OUTPUT_DIR="$(realpath -m "$OUTPUT_DIR")"
[[ -z "$DEPLOY_DIR" ]] || DEPLOY_DIR="$(realpath -m "$DEPLOY_DIR")"

# 记录系统工具路径，避免后续 PATH 被 prebuilts/build-tools 污染
SYS_FILE="${SYS_FILE:-$(command -v file || echo /usr/bin/file)}"
SYS_LDD="${SYS_LDD:-$(command -v ldd || echo /usr/bin/ldd)}"
SYS_READELF="${SYS_READELF:-$(command -v readelf || echo /usr/bin/readelf)}"
SYS_NM="${SYS_NM:-$(command -v nm || echo /usr/bin/nm)}"

# ---------------------------------------------------------------------------
# 1. 下载 openfde17 源码
# ---------------------------------------------------------------------------
fetch_source() {
  if [[ -d "$SRC/.repo" && "$FORCE_SYNC" -eq 0 ]]; then
    say "openfde17 源码已存在，跳过下载: $SRC（使用 --force-sync 可重新同步）"
    return
  fi

  command -v repo >/dev/null 2>&1 || die "未找到 repo 命令，请先安装 repo 工具"

  mkdir -p "$SRC"
  if [[ ! -d "$SRC/.repo" ]]; then
    say "初始化 openfde17 源码到 $SRC"
    (
      cd "$SRC"
      repo init -u "$REPO_URL" -b "$REPO_BRANCH" --git-lfs
    )
  fi

  say "同步 openfde17 源码 (repo sync -j${REPO_SYNC_JOBS})"
  (
    cd "$SRC"
    repo sync -j"$REPO_SYNC_JOBS"
  )
}

# ---------------------------------------------------------------------------
# 2. 替换 layoutlib-patch 文件到源码树
# ---------------------------------------------------------------------------
apply_overlay() {
  [[ -d "$PATCH_OVERLAY_DIR" ]] || die "补丁目录不存在: $PATCH_OVERLAY_DIR"
  [[ -d "$SRC/frameworks/base/libs/hwui" ]] || die "不是有效的 Android 源码树: $SRC"

  say "替换补丁文件: $PATCH_OVERLAY_DIR -> $SRC"
  cp -rf "$PATCH_OVERLAY_DIR/." "$SRC/"
  say "补丁文件替换完成"

  # 补丁包 frameworks/base/core/jni/Android.bp 的 host_linux 节引用了
  # platform/linux/GlibcCompat.cpp 与 libandroid_runtime_export.txt。
  # 完整 AOSP17 树自带这两个文件；若被移除，按已验证内容补回 GlibcCompat.cpp。
  local jni_linux="${SRC}/frameworks/base/core/jni/platform/linux"
  if [[ ! -s "${jni_linux}/GlibcCompat.cpp" ]]; then
    mkdir -p "$jni_linux"
    cat > "${jni_linux}/GlibcCompat.cpp" <<'EOF'
#include <arpa/inet.h>
#include <cerrno>
#include <cstddef>
#include <sys/socket.h>

extern "C" const char* __inet_ntop_chk(int af, const void* src, char* dst,
                                        socklen_t size, size_t dst_size) {
    if (size > dst_size) {
        errno = ENOSPC;
        return nullptr;
    }
    return inet_ntop(af, src, dst, size);
}
EOF
    say "补回 frameworks/base/core/jni/platform/linux/GlibcCompat.cpp"
  fi
  [[ -s "${jni_linux}/libandroid_runtime_export.txt" ]] || \
    die "缺少 ${jni_linux}/libandroid_runtime_export.txt；请从完整 AOSP17 源码树补齐"
}

fetch_source
apply_overlay

(( SKIP_BUILD )) && { echo; echo "源码与补丁已就绪（跳过编译）。"; exit 0; }

# ---------------------------------------------------------------------------
# 3. 编译 layoutlib_jni
# ---------------------------------------------------------------------------
OUT="${SRC}/out-android17-partial"
NINJA="${SRC}/prebuilts/build-tools/linux-arm64/bin/ninja"
SOONG_BUILD="${OUT}/host/linux-arm64/bin/soong_build"
BOOTSTRAP_NINJA="${OUT}/soong/bootstrap.ninja"
SOONG_VARS="${OUT}/soong/soong.aosp_arm64.variables"
AVAILABLE_ENV="${OUT}/soong/soong.environment.available"
USED_ENV="${OUT}/soong/soong.environment.used.aosp_arm64.filtered"
BP_LIST="${OUT}/.module_paths/Android.bp.layoutlib.list"
GRAPH_NINJA="${OUT}/soong/build.aosp_arm64.ninja"
LAYOUTLIB_SO="${OUT}/host/linux-arm64/lib64/layoutlib_jni.so"
RUNTIME_SO="${OUT}/host/linux-arm64/lib64/libandroid_runtime.so"

[[ -x "$NINJA" ]] || die "build-tools ninja not found: $NINJA"

# 前提：arm64 clang 预编译工具链必须完整（含 glibc 版 libc++.a 与头文件）
CLANG_DIR="${SRC}/prebuilts/clang/host/linux-arm64/${CLANG_VERSION}"
[[ -s "${CLANG_DIR}/lib/aarch64-unknown-linux-gnu/libc++.a" ]] || \
  die "缺少完整 arm64 clang 预编译工具链: ${CLANG_DIR}
  该目录需含 lib/aarch64-unknown-linux-gnu/libc++.a 和 include/c++；
  若重新 clone 后缺失，可从已验证的完整源码树 rsync 补齐：
    rsync -a <完整AOSP17>/prebuilts/clang/host/linux-arm64/${CLANG_VERSION}/ ${CLANG_DIR}/"

export PATH="$SRC/prebuilts/build-tools/path/linux-arm64:$SRC/prebuilts/rust-toolchain/linux-arm64/1.88.0/bin:$PATH"
export LD_LIBRARY_PATH="$OUT/host/linux-arm64/bin:$OUT/host/linux-arm64/lib64:$SRC/prebuilts/build-tools/linux-arm64/lib64"
export GOROOT="${SRC}/prebuilts/go/linux-arm64"
export TOP="$SRC"

# 与原始 build-layoutlib-local.sh 一致：bootstrap.ninja 等引导文件直接从
# templates/ 拷贝已审计产物，不通过 soong_ui.bash 重新生成。
install_bootstrap_templates() {
  [[ -d "$TEMPLATES_DIR" ]] || die "模板目录不存在: $TEMPLATES_DIR"

  local templates=(
    bootstrap.ninja
    soong.aosp_arm64.variables
    soong.environment.available
    Android.bp.layoutlib.list
  )
  local name
  for name in "${templates[@]}"; do
    [[ -s "$TEMPLATES_DIR/$name" ]] || die "缺少模板文件: $TEMPLATES_DIR/$name"
  done

  say "拷贝预置 soong 引导文件: $TEMPLATES_DIR"
  mkdir -p "$OUT/soong" "$OUT/.module_paths"

  local -a pairs=(
    "bootstrap.ninja|${BOOTSTRAP_NINJA}"
    "soong.aosp_arm64.variables|${SOONG_VARS}"
    "soong.environment.available|${AVAILABLE_ENV}"
    "Android.bp.layoutlib.list|${BP_LIST}"
  )
  local pair src dst
  for pair in "${pairs[@]}"; do
    src="${pair%%|*}"
    dst="${pair#*|}"
    if (( REFRESH_TEMPLATES )) || [[ ! -s "$dst" ]]; then
      cp "$TEMPLATES_DIR/$src" "$dst"
      echo "  $src -> ${dst#"$SRC/"}"
    else
      echo "  keep existing: ${dst#"$SRC/"}"
    fi
  done

  # 与原始 prepare_graph_inputs 一致：
  #   - 将 soong.environment.available 中的 /src 替换为实际源码路径
  #   - 固定 RUST_PREBUILTS_VERSION
  #   - 确保 soong.aosp_arm64.variables 中已审计的局部分析开关
  # 同时清理旧版脚本可能遗留的顶层 RELEASE_BUILD_CLANG_VERSION 字段、
  # 被置空的 DexpreoptGlobalConfig 及注入的 LLVM_PREBUILTS_VERSION。
  python3 - "$SOONG_VARS" "$AVAILABLE_ENV" "$SRC" "$RUST_VERSION" \
           "$TEMPLATES_DIR/soong.aosp_arm64.variables" <<'PY'
import json
import sys

variables_path, env_path, source, rust_version, template_variables_path = sys.argv[1:6]

with open(template_variables_path, encoding="utf-8") as stream:
    template_variables = json.load(stream)
with open(variables_path, encoding="utf-8") as stream:
    variables = json.load(stream)
variables.pop("RELEASE_BUILD_CLANG_VERSION", None)
if variables.get("DexpreoptGlobalConfig") is None:
    variables["DexpreoptGlobalConfig"] = template_variables.get("DexpreoptGlobalConfig")
variables["Unbundled_build"] = True
variables["Allow_missing_dependencies"] = True
variables["HostMusl"] = False
variables["PartitionVarsForSoongMigrationOnlyDoNotUse"][
    "EnforceArtifactPathRequirements"
] = "false"
rendered = json.dumps(variables, indent=4) + "\n"
with open(variables_path, encoding="utf-8") as stream:
    current = stream.read()
if current != rendered:
    with open(variables_path, "w", encoding="utf-8") as stream:
        stream.write(rendered)

with open(env_path, encoding="utf-8") as stream:
    environment = json.load(stream)
environment = [
    item for item in environment
    if item["Key"] not in ("RUST_PREBUILTS_VERSION", "LLVM_PREBUILTS_VERSION")
]
for item in environment:
    parts = item["Value"].split(":")
    item["Value"] = ":".join(
        source + part[4:] if part == "/src" or part.startswith("/src/") else part
        for part in parts
    )
environment.append({"Key": "RUST_PREBUILTS_VERSION", "Value": rust_version})
rendered = json.dumps(sorted(environment, key=lambda item: item["Key"]), indent=4) + "\n"
with open(env_path, encoding="utf-8") as stream:
    current = stream.read()
if current != rendered:
    with open(env_path, "w", encoding="utf-8") as stream:
        stream.write(rendered)
PY
}

install_bootstrap_templates

# 强制重编 soong_build：陈旧的 soong_build 会导致
# unrecognized property "target.linux_glibc_arm64.*" 等错误。
say "Rebuilding soong_build (bootstrap)"
(
  cd "$SRC"
  touch build/soong/android/arch.go \
        build/soong/android/config.go \
        build/soong/cc/config/x86_linux_host.go
  "$NINJA" -j"$JOBS" -f out-android17-partial/soong/bootstrap.ninja \
    out-android17-partial/host/linux-arm64/bin/soong_build
)
[[ -x "$SOONG_BUILD" ]] || die "soong_build not produced: $SOONG_BUILD"

[[ -x "$OUT/soong/dexpreopt-aosp_arm64.config" ]] || \
  echo '{"DisablePreopt":true,"DisablePreoptBootImages":true,"DisableGenerateProfile":true}' > "$OUT/soong/dexpreopt-aosp_arm64.config"

say "Generating partial layoutlib graph"
(
  cd "$SRC"
  RUST_PREBUILTS_VERSION="$RUST_VERSION" \
  BUILD_DATETIME_FILE="$OUT/build_date.txt" \
  SOONG_DISABLE_CLIPPY=true \
  "$SOONG_BUILD" \
    --top "$SRC" \
    --soong_out "$OUT/soong" \
    --out "$OUT" \
    --soong_variables "$SOONG_VARS" \
    -o "$GRAPH_NINJA" \
    --partial-analysis-targets=layoutlib_jni \
    --kati_suffix -aosp_arm64 \
    -l "$BP_LIST" \
    --available_env "$AVAILABLE_ENV" \
    --used_env "$USED_ENV" \
    Android.bp
)
touch "$OUT/soong/build.aosp_arm64..ninja"

say "Building layoutlib_jni.so with ${JOBS} jobs"
(
  cd "$SRC"
  "$NINJA" -j"$JOBS" -f "$GRAPH_NINJA" "$LAYOUTLIB_SO"
)
[[ -s "$LAYOUTLIB_SO" ]] || die "layoutlib_jni.so not produced: $LAYOUTLIB_SO"
[[ -s "$RUNTIME_SO" ]] || die "libandroid_runtime.so not produced: $RUNTIME_SO"

# ---------------------------------------------------------------------------
# 4. strip --strip-debug 精简并校验（保留 out 中的原始产物）
# ---------------------------------------------------------------------------
say "Stripping debug symbols into ${OUTPUT_DIR}"
mkdir -p "$OUTPUT_DIR"
for lib in "$LAYOUTLIB_SO" "$RUNTIME_SO"; do
  name="$(basename "$lib")"
  dst="${OUTPUT_DIR}/${name}"
  before="$(stat -c %s "$lib")"
  strip --strip-debug -o "$dst" "$lib"
  after="$(stat -c %s "$dst")"
  echo "  ${name}: ${before} -> ${after} bytes"
done

if [[ -n "$DEPLOY_DIR" ]]; then
  mkdir -p "$DEPLOY_DIR"
  install -m 0755 "${OUTPUT_DIR}/layoutlib_jni.so" "$DEPLOY_DIR/layoutlib_jni.so"
  install -m 0755 "${OUTPUT_DIR}/libandroid_runtime.so" "$DEPLOY_DIR/libandroid_runtime.so"
  say "Deployed to ${DEPLOY_DIR}"
  echo "Note: ensure ${DEPLOY_DIR%/lib64}/icu/icudt78l.dat exists (ICU 78 data)."
fi

echo "Build complete."
echo "Stripped libraries:"
echo "  ${OUTPUT_DIR}/layoutlib_jni.so"
echo "  ${OUTPUT_DIR}/libandroid_runtime.so"
