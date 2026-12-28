/*
 * This file is auto-generated.  DO NOT MODIFY.
 * Using: out-android17-partial/host/linux-arm64/bin/aidl --lang=cpp -Weverything -Wno-missing-permission-annotation --min_sdk_version current --ninja -d out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/staging/android/os/PointerCaptureMode.cpp.d -h out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/include/staging -o out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/staging -Nframeworks/native/libs/input frameworks/native/libs/input/android/os/PointerCaptureMode.aidl
 *
 * DO NOT CHECK THIS FILE INTO A CODE TREE (e.g. git, etc..).
 * ALWAYS GENERATE THIS FILE FROM UPDATED AIDL COMPILER
 * AS A BUILD INTERMEDIATE ONLY. THIS IS NOT SOURCE CODE.
 */
#pragma once

#include <array>
#include <binder/Enums.h>
#include <cstdint>
#include <string>

namespace android {
namespace os {
enum class PointerCaptureMode : int32_t {
  UNCAPTURED = 0,
  ABSOLUTE = 1,
  RELATIVE = 2,
};
}  // namespace os
}  // namespace android
namespace android {
namespace os {
[[nodiscard]] static inline std::string toString(PointerCaptureMode val) {
  switch(val) {
  case PointerCaptureMode::UNCAPTURED:
    return "UNCAPTURED";
  case PointerCaptureMode::ABSOLUTE:
    return "ABSOLUTE";
  case PointerCaptureMode::RELATIVE:
    return "RELATIVE";
  default:
    return std::to_string(static_cast<int32_t>(val));
  }
}
}  // namespace os
}  // namespace android
namespace android {
namespace internal {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wc++17-extensions"
template <>
constexpr inline std::array<::android::os::PointerCaptureMode, 3> enum_values<::android::os::PointerCaptureMode> = {
  ::android::os::PointerCaptureMode::UNCAPTURED,
  ::android::os::PointerCaptureMode::ABSOLUTE,
  ::android::os::PointerCaptureMode::RELATIVE,
};
#pragma clang diagnostic pop
}  // namespace internal
}  // namespace android
