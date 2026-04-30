#!/usr/bin/env ruby
# Adds the privacy usage descriptions PULSE needs to the auto-generated
# Info.plist via INFOPLIST_KEY_* build settings. Also enables Live Activities.

require 'xcodeproj'

project_path = File.expand_path('../../PULSE.xcodeproj', __FILE__)
project = Xcodeproj::Project.open(project_path)

keys = {
  'INFOPLIST_KEY_NSMicrophoneUsageDescription' =>
    'PULSE listens to your voice so the AI coach can answer hands-free during workouts.',
  'INFOPLIST_KEY_NSSpeechRecognitionUsageDescription' =>
    'PULSE turns what you say into text so the coach can understand you.',
  'INFOPLIST_KEY_NSCameraUsageDescription' =>
    'PULSE uses the camera to analyse your form during workouts.',
  'INFOPLIST_KEY_NSMotionUsageDescription' =>
    'PULSE uses motion data to detect reps and rest periods automatically.',
  'INFOPLIST_KEY_NSSupportsLiveActivities' => 'YES',
}

main = project.targets.find { |t| t.name == 'PULSE' }
abort 'PULSE target not found' unless main

main.build_configurations.each do |config|
  keys.each { |k, v| config.build_settings[k] = v }
  puts "  set keys on PULSE/#{config.name}"
end

project.save
puts "Done."
