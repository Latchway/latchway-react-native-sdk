require "json"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))

Pod::Spec.new do |spec|
  spec.name = "LatchwayReactNative"
  spec.version = package["version"]
  spec.summary = package["description"]
  spec.homepage = package["homepage"]
  spec.license = { type: "Apache-2.0", file: "LICENSE" }
  spec.author = { "Latchway Contributors" => "security@latchway.dev" }
  spec.source = { git: "https://github.com/Latchway/latchway-react-native-sdk.git", tag: "v#{spec.version}" }
  spec.platforms = { ios: "15.0" }
  spec.source_files = "ios/**/*.{h,m,mm,swift}"
  # React Native's generated TurboModule spec is a C++ header. It is an
  # implementation detail discovered by class name at runtime and must not be
  # exposed through the framework umbrella module, where Clang may scan it as
  # plain Objective-C and fail to resolve C++ standard-library headers.
  spec.private_header_files = "ios/RCTNativeLatchway.h"
  spec.requires_arc = true
  spec.swift_version = "6.0"
  spec.pod_target_xcconfig = {
    "CLANG_CXX_LANGUAGE_STANDARD" => "c++20",
    "DEFINES_MODULE" => "YES",
    # When the app target also links the Latchway Swift package, Xcode builds one
    # shared framework outside this pod's build directory: in PackageFrameworks for
    # builds, and in the products root for archives.
    "FRAMEWORK_SEARCH_PATHS" => '$(inherited) "${PODS_CONFIGURATION_BUILD_DIR}" "${PODS_CONFIGURATION_BUILD_DIR}/PackageFrameworks"',
  }

  # CocoaPods trunk accepts no new versions, so React Native 0.75+ gets the iOS
  # SDK through Swift Package Manager. Older hosts, and Podfiles that set
  # `$LatchwayDisableSPM = true`, declare the pod from its Git tag instead.
  if respond_to?(:spm_dependency, true) && !$LatchwayDisableSPM
    spm_dependency(spec,
      url: "https://github.com/Latchway/latchway-ios-sdk.git",
      requirement: { kind: "exactVersion", version: "2.0.2" },
      products: ["Latchway", "LatchwayAppAttest"])
  else
    spec.dependency "Latchway/AppAttest", "2.0.2"
  end
  if respond_to?(:install_modules_dependencies, true)
    install_modules_dependencies(spec)
  else
    spec.dependency "React-Core"
  end
end
