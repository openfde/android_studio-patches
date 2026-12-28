/*
 * This file is auto-generated.  DO NOT MODIFY.
 * Using: out-android17-partial/host/linux-arm64/bin/aidl --lang=cpp -Weverything -Wno-missing-permission-annotation --min_sdk_version current --ninja -d out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/staging/android/os/InputConfig.cpp.d -h out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/include/staging -o out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/staging -Nframeworks/native/libs/input frameworks/native/libs/input/android/os/InputConfig.aidl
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
enum class InputConfig : int32_t {
  DEFAULT = 0,
  NO_INPUT_CHANNEL = 1,
  NOT_VISIBLE = 2,
  NOT_FOCUSABLE = 4,
  NOT_TOUCHABLE = 8,
  DEPRECATED_PREVENT_SPLITTING = 16,
  DUPLICATE_TOUCH_TO_WALLPAPER = 32,
  IS_WALLPAPER = 64,
  PAUSE_DISPATCHING = 128,
  TRUSTED_OVERLAY = 256,
  WATCH_OUTSIDE_TOUCH = 512,
  SLIPPERY = 1024,
  DISABLE_USER_ACTIVITY = 2048,
  DROP_INPUT = 4096,
  DROP_INPUT_IF_OBSCURED = 8192,
  SPY = 16384,
  INTERCEPTS_STYLUS = 32768,
  CLONE = 65536,
  GLOBAL_STYLUS_BLOCKS_TOUCH = 131072,
  SENSITIVE_FOR_PRIVACY = 262144,
  DISPLAY_TOPOLOGY_AWARE = 524288,
  DO_NOT_PILFER = 1048576,
};
}  // namespace os
}  // namespace android
namespace android {
namespace os {
[[nodiscard]] static inline std::string toString(InputConfig val) {
  switch(val) {
  case InputConfig::DEFAULT:
    return "DEFAULT";
  case InputConfig::NO_INPUT_CHANNEL:
    return "NO_INPUT_CHANNEL";
  case InputConfig::NOT_VISIBLE:
    return "NOT_VISIBLE";
  case InputConfig::NOT_FOCUSABLE:
    return "NOT_FOCUSABLE";
  case InputConfig::NOT_TOUCHABLE:
    return "NOT_TOUCHABLE";
  case InputConfig::DEPRECATED_PREVENT_SPLITTING:
    return "DEPRECATED_PREVENT_SPLITTING";
  case InputConfig::DUPLICATE_TOUCH_TO_WALLPAPER:
    return "DUPLICATE_TOUCH_TO_WALLPAPER";
  case InputConfig::IS_WALLPAPER:
    return "IS_WALLPAPER";
  case InputConfig::PAUSE_DISPATCHING:
    return "PAUSE_DISPATCHING";
  case InputConfig::TRUSTED_OVERLAY:
    return "TRUSTED_OVERLAY";
  case InputConfig::WATCH_OUTSIDE_TOUCH:
    return "WATCH_OUTSIDE_TOUCH";
  case InputConfig::SLIPPERY:
    return "SLIPPERY";
  case InputConfig::DISABLE_USER_ACTIVITY:
    return "DISABLE_USER_ACTIVITY";
  case InputConfig::DROP_INPUT:
    return "DROP_INPUT";
  case InputConfig::DROP_INPUT_IF_OBSCURED:
    return "DROP_INPUT_IF_OBSCURED";
  case InputConfig::SPY:
    return "SPY";
  case InputConfig::INTERCEPTS_STYLUS:
    return "INTERCEPTS_STYLUS";
  case InputConfig::CLONE:
    return "CLONE";
  case InputConfig::GLOBAL_STYLUS_BLOCKS_TOUCH:
    return "GLOBAL_STYLUS_BLOCKS_TOUCH";
  case InputConfig::SENSITIVE_FOR_PRIVACY:
    return "SENSITIVE_FOR_PRIVACY";
  case InputConfig::DISPLAY_TOPOLOGY_AWARE:
    return "DISPLAY_TOPOLOGY_AWARE";
  case InputConfig::DO_NOT_PILFER:
    return "DO_NOT_PILFER";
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
constexpr inline std::array<::android::os::InputConfig, 22> enum_values<::android::os::InputConfig> = {
  ::android::os::InputConfig::DEFAULT,
  ::android::os::InputConfig::NO_INPUT_CHANNEL,
  ::android::os::InputConfig::NOT_VISIBLE,
  ::android::os::InputConfig::NOT_FOCUSABLE,
  ::android::os::InputConfig::NOT_TOUCHABLE,
  ::android::os::InputConfig::DEPRECATED_PREVENT_SPLITTING,
  ::android::os::InputConfig::DUPLICATE_TOUCH_TO_WALLPAPER,
  ::android::os::InputConfig::IS_WALLPAPER,
  ::android::os::InputConfig::PAUSE_DISPATCHING,
  ::android::os::InputConfig::TRUSTED_OVERLAY,
  ::android::os::InputConfig::WATCH_OUTSIDE_TOUCH,
  ::android::os::InputConfig::SLIPPERY,
  ::android::os::InputConfig::DISABLE_USER_ACTIVITY,
  ::android::os::InputConfig::DROP_INPUT,
  ::android::os::InputConfig::DROP_INPUT_IF_OBSCURED,
  ::android::os::InputConfig::SPY,
  ::android::os::InputConfig::INTERCEPTS_STYLUS,
  ::android::os::InputConfig::CLONE,
  ::android::os::InputConfig::GLOBAL_STYLUS_BLOCKS_TOUCH,
  ::android::os::InputConfig::SENSITIVE_FOR_PRIVACY,
  ::android::os::InputConfig::DISPLAY_TOPOLOGY_AWARE,
  ::android::os::InputConfig::DO_NOT_PILFER,
};
#pragma clang diagnostic pop
}  // namespace internal
}  // namespace android
