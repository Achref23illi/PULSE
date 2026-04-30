#!/usr/bin/env ruby
# Cleans up the Xcode project after files have been added/removed on disk:
#  • Removes any FileReference for .gitkeep files (now deleted on disk).
#  • Removes any FileReference whose backing file no longer exists.
#  • Strips those references from all build phases.
#  • Reports any files that point at PULSEWidgets/ or PULSEWatch Watch App/
#    (those belong in separate extension targets, not the main app).

require 'xcodeproj'

project_path = File.expand_path('../../PULSE.xcodeproj', __FILE__)
project = Xcodeproj::Project.open(project_path)

removed = []
warnings = []

project.files.to_a.each do |file_ref|
  begin
    real_path = file_ref.real_path.to_s
  rescue
    real_path = file_ref.path.to_s
  end

  base = File.basename(real_path)

  # Drop .gitkeep refs.
  if base == '.gitkeep'
    file_ref.remove_from_project
    removed << real_path
    next
  end

  # Drop refs whose file no longer exists on disk.
  if !File.exist?(real_path) && !file_ref.path.to_s.include?('SDKs') && !file_ref.path.to_s.start_with?('Frameworks')
    file_ref.remove_from_project
    removed << "#{real_path} (missing)"
    next
  end

  # Warn about widget / watch sources accidentally added to the main app.
  if real_path.include?('PULSEWidgets/') || real_path.include?('PULSEWatch Watch App/')
    warnings << real_path
  end
end

project.save

puts "Removed #{removed.length} stale file reference(s):"
removed.each { |p| puts "  - #{p}" }

if warnings.any?
  puts ""
  puts "WARNING: these files are referenced by the main app target but should live in their own Widget Extension / Watch App targets:"
  warnings.each { |p| puts "  ! #{p}" }
end
