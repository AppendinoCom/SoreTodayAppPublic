# Adds (or re-adds) the Apple Watch app to ios/Runner.xcodeproj:
# - the watchOS app target SoreTodayWatch (com.techcloud.soretoday.watchkitapp),
#   built from ios/SoreTodayWatch and the shared model in
#   ios/WatchCore/Sources/WatchCore,
# - its embedding in Runner ("Embed Watch Content"),
# - the phone's native watch link (ios/Runner/Watch) in Runner,
# - a shared scheme "SoreTodayWatch".
# Run it again after adding or removing Swift files of the watch:
#   DEVELOPMENT_TEAM=<your team> GEM_HOME=/opt/homebrew/opt/cocoapods/libexec \
#     ruby app/tool/watch/add_watch_target.rb
require 'xcodeproj'

IOS = File.expand_path('../../ios', __dir__)
PROJECT = File.join(IOS, 'Runner.xcodeproj')
NAME = 'SoreTodayWatch'
# Your team at Apple, as Xcode writes it in DEVELOPMENT_TEAM.
TEAM = ENV.fetch('DEVELOPMENT_TEAM')
BUNDLE_ID = '$(APP_ID).watchkitapp'
WIDGETS = 'SoreTodayWatchWidgets'
WIDGETS_ID = "#{BUNDLE_ID}.widgets"
LIVE = 'SoreTodayLiveActivity'
LIVE_ID = '$(APP_ID).widgets'
SHARED_LIVE = 'WorkoutActivityAttributes.swift'

project = Xcodeproj::Project.open(PROJECT)
runner = project.targets.find { |t| t.name == 'Runner' }

# Start clean: drop what an earlier run added.
project.targets.select { |t| [NAME, WIDGETS, LIVE].include?(t.name) }.each do |old|
  project.targets.each do |t|
    t.dependencies.select { |d| d.target == old }.each(&:remove_from_project)
  end
  old.product_reference&.remove_from_project
  (project.root_object.attributes['TargetAttributes'] || {}).delete(old.uuid)
  list = old.build_configuration_list
  list.build_configurations.to_a.each(&:remove_from_project)
  old.build_phases.to_a.each do |phase|
    phase.files.to_a.each(&:remove_from_project)
    phase.remove_from_project
  end
  old.remove_from_project
  list.remove_from_project
end
runner.copy_files_build_phases.select { |p| ['Embed Watch Content', 'Embed Live Activity'].include?(p.name) }.each do |phase|
  phase.files.to_a.each(&:remove_from_project)
  phase.remove_from_project
end
phone_names = Dir[File.join(IOS, 'Runner/Watch', '*.swift')].map { |p| File.basename(p) } + [SHARED_LIVE]
runner.source_build_phase.files.to_a
      .select { |f| phone_names.include?(f.file_ref&.path.to_s) }
      .each(&:remove_from_project)
project.files.select { |f| phone_names.include?(f.path.to_s) }.each(&:remove_from_project)
[NAME, WIDGETS, LIVE, 'LiveActivity', 'WatchCore'].each { |g| project.main_group[g]&.remove_from_project }
project.main_group['Runner']['Watch']&.remove_from_project

def swift_files(dir) = Dir[File.join(IOS, dir, '*.swift')].sort

# The phone's side, in Runner.
phone_group = project.main_group['Runner'].new_group('Watch', 'Watch')
swift_files('Runner/Watch').each do |path|
  runner.source_build_phase.add_file_reference(phone_group.new_file(File.basename(path)))
end

# The watch app.
watch = project.new_target(:application, NAME, :watchos, '10.0', nil, :swift)
group = project.main_group.new_group(NAME, NAME)
swift_files(NAME).each do |path|
  watch.source_build_phase.add_file_reference(group.new_file(File.basename(path)))
end
watch.resources_build_phase.add_file_reference(group.new_file('Assets.xcassets'))
group.new_file('Info.plist')
group.new_file("#{NAME}.entitlements")
core = project.main_group.new_group('WatchCore', 'WatchCore/Sources/WatchCore')
swift_files('WatchCore/Sources/WatchCore').each do |path|
  watch.source_build_phase.add_file_reference(core.new_file(File.basename(path)))
end

flutter = project.main_group['Flutter']
xcconfigs = {
  'Debug' => flutter.files.find { |f| File.basename(f.path.to_s) == 'Debug.xcconfig' },
  'Release' => flutter.files.find { |f| File.basename(f.path.to_s) == 'Release.xcconfig' },
}
unless watch.build_configuration_list['Profile']
  profile = watch.build_configuration_list.add_build_configuration('Profile', :release)
  profile.build_settings = watch.build_configuration_list['Release'].build_settings.dup
end
watch.build_configurations.each do |config|
  config.base_configuration_reference = xcconfigs[config.name == 'Debug' ? 'Debug' : 'Release']
  config.build_settings.merge!(
    'PRODUCT_NAME' => NAME,
    'PRODUCT_BUNDLE_IDENTIFIER' => BUNDLE_ID,
    'INFOPLIST_FILE' => "#{NAME}/Info.plist",
    'GENERATE_INFOPLIST_FILE' => 'YES',
    'INFOPLIST_KEY_CFBundleDisplayName' => 'Sore Today',
    'ASSETCATALOG_COMPILER_APPICON_NAME' => 'AppIcon',
    'INFOPLIST_KEY_WKCompanionAppBundleIdentifier' => '$(APP_ID)',
    'INFOPLIST_KEY_UISupportedInterfaceOrientations' => 'UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown',
    'CODE_SIGN_ENTITLEMENTS' => "#{NAME}/#{NAME}.entitlements",
    'CODE_SIGN_STYLE' => 'Automatic',
    'DEVELOPMENT_TEAM' => TEAM,
    'SDKROOT' => 'watchos',
    'SUPPORTED_PLATFORMS' => 'watchos watchsimulator',
    'TARGETED_DEVICE_FAMILY' => '4',
    'WATCHOS_DEPLOYMENT_TARGET' => '10.0',
    'SWIFT_VERSION' => '5.0',
    'MARKETING_VERSION' => '$(FLUTTER_BUILD_NAME)',
    'CURRENT_PROJECT_VERSION' => '$(FLUTTER_BUILD_NUMBER)',
    'SKIP_INSTALL' => 'YES',
    'ENABLE_PREVIEWS' => 'NO',
    'LD_RUNPATH_SEARCH_PATHS' => ['$(inherited)', '@executable_path/Frameworks'],
    'SWIFT_ACTIVE_COMPILATION_CONDITIONS' => config.name == 'Debug' ? 'DEBUG' : '',
  )
  config.build_settings.delete('IPHONEOS_DEPLOYMENT_TARGET')
end

attributes = project.root_object.attributes['TargetAttributes'] ||= {}
attributes[watch.uuid] = {
  'CreatedOnToolsVersion' => '16.0',
  'DevelopmentTeam' => TEAM,
  'ProvisioningStyle' => 'Automatic',
  'SystemCapabilities' => { 'com.apple.HealthKit' => { 'enabled' => 1 } },
}

# The complications (W14): a WidgetKit extension inside the watch app.
widgets = project.new_target(:app_extension, WIDGETS, :watchos, '10.0', nil, :swift)
widget_group = project.main_group.new_group(WIDGETS, WIDGETS)
swift_files(WIDGETS).each do |path|
  widgets.source_build_phase.add_file_reference(widget_group.new_file(File.basename(path)))
end
widget_group.new_file('Info.plist')
widget_group.new_file("#{WIDGETS}.entitlements")
snapshot = core.files.find { |f| f.path == 'ComplicationSnapshot.swift' }
widgets.source_build_phase.add_file_reference(snapshot)
unless widgets.build_configuration_list['Profile']
  profile = widgets.build_configuration_list.add_build_configuration('Profile', :release)
  profile.build_settings = widgets.build_configuration_list['Release'].build_settings.dup
end
widgets.build_configurations.each do |config|
  config.base_configuration_reference = xcconfigs[config.name == 'Debug' ? 'Debug' : 'Release']
  config.build_settings.merge!(
    'PRODUCT_NAME' => WIDGETS,
    'PRODUCT_BUNDLE_IDENTIFIER' => WIDGETS_ID,
    'INFOPLIST_FILE' => "#{WIDGETS}/Info.plist",
    'GENERATE_INFOPLIST_FILE' => 'YES',
    'INFOPLIST_KEY_CFBundleDisplayName' => 'Sore Today',
    'CODE_SIGN_ENTITLEMENTS' => "#{WIDGETS}/#{WIDGETS}.entitlements",
    'CODE_SIGN_STYLE' => 'Automatic',
    'DEVELOPMENT_TEAM' => TEAM,
    'SDKROOT' => 'watchos',
    'SUPPORTED_PLATFORMS' => 'watchos watchsimulator',
    'TARGETED_DEVICE_FAMILY' => '4',
    'WATCHOS_DEPLOYMENT_TARGET' => '10.0',
    'SWIFT_VERSION' => '5.0',
    'MARKETING_VERSION' => '$(FLUTTER_BUILD_NAME)',
    'CURRENT_PROJECT_VERSION' => '$(FLUTTER_BUILD_NUMBER)',
    'SKIP_INSTALL' => 'YES',
    'APPLICATION_EXTENSION_API_ONLY' => 'YES',
    'LD_RUNPATH_SEARCH_PATHS' => ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks'],
  )
  config.build_settings.delete('IPHONEOS_DEPLOYMENT_TARGET')
end
attributes[widgets.uuid] = {
  'CreatedOnToolsVersion' => '16.0',
  'DevelopmentTeam' => TEAM,
  'ProvisioningStyle' => 'Automatic',
  'SystemCapabilities' => { 'com.apple.ApplicationGroups.iOS' => { 'enabled' => 1 } },
}
attributes[watch.uuid]['SystemCapabilities']['com.apple.ApplicationGroups.iOS'] = { 'enabled' => 1 }
watch.add_dependency(widgets)
embed_widgets = watch.new_copy_files_build_phase('Embed Foundation Extensions')
embed_widgets.dst_subfolder_spec = '13'
embed_widgets.add_file_reference(widgets.product_reference).settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

# P2: the Live Activity on the phone's lock screen, an extension of Runner.
shared_group = project.main_group.new_group('LiveActivity', 'LiveActivity')
shared_ref = shared_group.new_file(SHARED_LIVE)
runner.source_build_phase.add_file_reference(shared_ref)
live = project.new_target(:app_extension, LIVE, :ios, '16.2', nil, :swift)
live_group = project.main_group.new_group(LIVE, LIVE)
swift_files(LIVE).each do |path|
  live.source_build_phase.add_file_reference(live_group.new_file(File.basename(path)))
end
live_group.new_file('Info.plist')
live.source_build_phase.add_file_reference(shared_ref)
unless live.build_configuration_list['Profile']
  profile = live.build_configuration_list.add_build_configuration('Profile', :release)
  profile.build_settings = live.build_configuration_list['Release'].build_settings.dup
end
live.build_configurations.each do |config|
  config.base_configuration_reference = xcconfigs[config.name == 'Debug' ? 'Debug' : 'Release']
  config.build_settings.merge!(
    'PRODUCT_NAME' => LIVE,
    'PRODUCT_BUNDLE_IDENTIFIER' => LIVE_ID,
    'INFOPLIST_FILE' => "#{LIVE}/Info.plist",
    'GENERATE_INFOPLIST_FILE' => 'YES',
    'INFOPLIST_KEY_CFBundleDisplayName' => 'Sore Today',
    'CODE_SIGN_STYLE' => 'Automatic',
    'DEVELOPMENT_TEAM' => TEAM,
    'IPHONEOS_DEPLOYMENT_TARGET' => '16.2',
    'TARGETED_DEVICE_FAMILY' => '1,2',
    'SWIFT_VERSION' => '5.0',
    'MARKETING_VERSION' => '$(FLUTTER_BUILD_NAME)',
    'CURRENT_PROJECT_VERSION' => '$(FLUTTER_BUILD_NUMBER)',
    'SKIP_INSTALL' => 'YES',
    'APPLICATION_EXTENSION_API_ONLY' => 'YES',
    'LD_RUNPATH_SEARCH_PATHS' => ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks'],
  )
end
attributes[live.uuid] = {
  'CreatedOnToolsVersion' => '16.0',
  'DevelopmentTeam' => TEAM,
  'ProvisioningStyle' => 'Automatic',
}
runner.add_dependency(live)
embed_live = runner.new_copy_files_build_phase('Embed Live Activity')
embed_live.dst_subfolder_spec = '13'
embed_live.add_file_reference(live.product_reference).settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

# Runner builds and embeds the watch app. The copy goes before Flutter's
# "Thin Binary" script, which would otherwise form a build cycle.
runner.add_dependency(watch)
embed = runner.new_copy_files_build_phase('Embed Watch Content')
embed.dst_subfolder_spec = '16'
embed.dst_path = '$(CONTENTS_FOLDER_PATH)/Watch'
embed.add_file_reference(watch.product_reference).settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
phases = runner.build_phases
[embed, embed_live].each do |phase|
  phases.delete(phase)
  phases.insert(phases.index { |p| p.display_name == 'Thin Binary' } || phases.length, phase)
end

project.save

scheme = Xcodeproj::XCScheme.new
scheme.configure_with_targets(watch, nil, launch_target: true)
scheme.save_as(PROJECT, NAME, true)
puts "Added #{NAME} (#{watch.uuid}) to #{PROJECT}"

# The texts go into the new targets again.
load File.expand_path('../l10n/add_to_xcode.rb', __dir__)
