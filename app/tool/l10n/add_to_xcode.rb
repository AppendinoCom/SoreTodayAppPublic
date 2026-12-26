# Puts the texts of the watch, the lock screen and the iOS permission
# questions into ios/Runner.xcodeproj:
# - Words.swift, WordsTexts.swift and Words.json in every target that shows
#   them (the app, its Live Activity, the watch app and its widgets),
# - InfoPlist.strings of every language in the app and the watch app.
# Run it after adding a language (and tool/watch/add_watch_target.rb runs it):
#   GEM_HOME=/opt/homebrew/opt/cocoapods/libexec ruby app/tool/l10n/add_to_xcode.rb
require 'xcodeproj'

ios = File.expand_path('../../ios', __dir__)
project = Xcodeproj::Project.open(File.join(ios, 'Runner.xcodeproj'))
targets = %w[Runner SoreTodayLiveActivity SoreTodayWatch SoreTodayWatchWidgets].to_h do |name|
  [name, project.targets.find { |t| t.name == name }]
end

def add(phase, ref)
  phase.add_file_reference(ref) unless phase.files_references.include?(ref)
end

sources = project.main_group['WatchCore']
shared = %w[Words.swift WordsTexts.swift].map do |name|
  sources.files.find { |f| f.path == name } || sources.new_file(name)
end
words = project.main_group['Words'] || project.main_group.new_group('Words', 'Words')
table = words.files.find { |f| f.path == 'Words.json' } || words.new_file('Words.json')
table.last_known_file_type = 'text.json'
targets.each_value do |target|
  shared.each { |ref| add(target.source_build_phase, ref) }
  add(target.resources_build_phase, table)
end

%w[Runner SoreTodayWatch].each do |name|
  group = project.main_group[name]
  strings = group.children.find { |c| c.display_name == 'InfoPlist.strings' } ||
            group.new_variant_group('InfoPlist.strings')
  Dir[File.join(ios, name, '*.lproj', 'InfoPlist.strings')].sort.each do |file|
    region = File.basename(File.dirname(file), '.lproj')
    unless strings.files.any? { |f| f.name == region }
      strings.new_file("#{region}.lproj/InfoPlist.strings").name = region
    end
    regions = project.root_object.known_regions
    project.root_object.known_regions = regions + [region] unless regions.include?(region)
  end
  add(targets[name].resources_build_phase, strings)
end

project.save
