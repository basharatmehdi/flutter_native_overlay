#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint flutter_native_overlay.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'flutter_native_overlay'
  s.version          = '0.0.1'
  s.summary          = 'A Flutter plugin for displaying truly native system-level overlays on Android and iOS, with support for drag-to-dismiss, progress bars, avatars, and iOS Live Activities.'
  s.description      = <<-DESC
A Flutter plugin for displaying truly native system-level overlays on Android and iOS, with support for drag-to-dismiss, progress bars, avatars, and iOS Live Activities.
                       DESC
  s.homepage         = 'https://github.com/basharatmehdi/flutter_native_overlay'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Basharat Mehdi' => 'basharatmehdidar@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'flutter_native_overlay_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
