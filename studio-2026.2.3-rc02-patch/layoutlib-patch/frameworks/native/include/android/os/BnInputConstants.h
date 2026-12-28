/*
 * This file is auto-generated.  DO NOT MODIFY.
 * Using: out-android17-partial/host/linux-arm64/bin/aidl --lang=cpp -Weverything -Wno-missing-permission-annotation --min_sdk_version current --ninja -d out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/staging/android/os/IInputConstants.cpp.d -h out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/include/staging -o out-android17-partial/soong/.intermediates/frameworks/native/libs/input/inputconstants-cpp-source/gen/staging -Nframeworks/native/libs/input frameworks/native/libs/input/android/os/IInputConstants.aidl
 *
 * DO NOT CHECK THIS FILE INTO A CODE TREE (e.g. git, etc..).
 * ALWAYS GENERATE THIS FILE FROM UPDATED AIDL COMPILER
 * AS A BUILD INTERMEDIATE ONLY. THIS IS NOT SOURCE CODE.
 */
#pragma once

#include <binder/IInterface.h>
#include <android/os/IInputConstants.h>
#include <android/os/BnInputConstants.h>
#include <binder/Delegate.h>


namespace android {
namespace os {
class LIBBINDER_EXPORTED BnInputConstants : public ::android::BnInterface<IInputConstants> {
public:
  explicit BnInputConstants();
  ::android::status_t onTransact(uint32_t _aidl_code, const ::android::Parcel& _aidl_data, ::android::Parcel* _aidl_reply, uint32_t _aidl_flags) override;
};  // class BnInputConstants

class LIBBINDER_EXPORTED IInputConstantsDelegator : public BnInputConstants {
public:
  explicit IInputConstantsDelegator(const ::android::sp<IInputConstants> &impl) : _aidl_delegate(impl) {}

  ::android::sp<IInputConstants> getImpl() { return _aidl_delegate; }
private:
  ::android::sp<IInputConstants> _aidl_delegate;
};  // class IInputConstantsDelegator
}  // namespace os
}  // namespace android
