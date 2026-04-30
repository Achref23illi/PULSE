#!/usr/bin/env ruby
# Locks the PULSE target to iPhone iOS only.
# Removes macOS / visionOS from supported platforms and disables the
# "Designed for iPad" auto-platform variants.

require 'xcodeproj'

project_path = File.expand_path('../../PULSE.xcodeproj', __FILE__)
project = Xcodeproj::Project.open(project_path)

iphone_settings = {
  'SUPPORTED_PLATFORMS'                       => 'iphoneos iphonesimulator',
  'SDKROOT'                                   => 'iphoneos',
  'TARGETED_DEVICE_FAMILY'                    => '1', # iPhone only
  'SUPPORTS_MACCATALYST'                      => 'NO',
  'SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD'     => 'NO',
  'SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD'      => 'NO',
}

project.targets.each do |target|
  target.build_configurations.each do |config|
    iphone_settings.each do |k, v|
      config.build_settings[k] = v
    end
    puts "  set #{target.name}/#{config.name}"
  end
end

# Apply same to the project-level configurations.
project.build_configurations.each do |config|
  iphone_settings.each do |k, v|
    config.build_settings[k] = v
  end
end

project.save
puts ""
puts "Done. SUPPORTED_PLATFORMS, SDKROOT, TARGETED_DEVICE_FAMILY locked to iPhone."
