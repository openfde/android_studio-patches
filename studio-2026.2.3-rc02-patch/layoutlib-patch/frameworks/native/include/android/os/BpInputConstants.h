/*
 * This file is auto-generated.  DO NOT MODIFY.
 * Using: out-android17-partial/host/linux-arm64/bin/aidl --lang=cpp -Weverything -Wno-missing-permission-annotation --min_sdk_version current --ninja -d out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/staging/android/os/IInputConstants.cpp.d -h out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/include/staging -o out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/staging -Nframeworks/native/libs/input frameworks/native/libs/input/android/os/IInputConstants.aidl
 *
 * DO NOT CHECK THIS FILE INTO A CODE TREE (e.g. git, etc..).
 * ALWAYS GENERATE THIS FILE FROM UPDATED AIDL COMPILER
 * AS A BUILD INTERMEDIATE ONLY. THIS IS NOT SOURCE CODE.
 */
#pragma once

#include <binder/IBinder.h>
#include <binder/IInterface.h>
#include <utils/Errors.h>
#include <android/os/IInputConstants.h>

namespace android {
namespace os {
class LIBBINDER_EXPORTED BpInputConstants : public ::android::BpInterface<IInputConstants> {
public:
  explicit BpInputConstants(const ::android::sp<::android::IBinder>& _aidl_impl);
  virtual ~BpInputConstants() = default;
};  // class BpInputConstants
}  // namespace os
}  // namespace android
