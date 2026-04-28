require 'xcodeproj'

project_path = 'SwuDashboardAssistance.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.first

main_group = project.main_group.children.find { |g| g.name == 'SwuDashboardAssistance' || g.path == 'SwuDashboardAssistance' }

if main_group.nil?
  puts "Error: Could not find main group 'SwuDashboardAssistance'"
  exit 1
end

def add_files(dir_path, group, target)
  Dir.glob(File.join(dir_path, '*')).each do |entry|
    name = File.basename(entry)
    
    if File.directory?(entry)
      sub_group = group.children.find { |g| g.path == name || g.name == name } || group.new_group(name, name)
      add_files(entry, sub_group, target)
    elsif entry.end_with?('.swift')
      unless group.children.find { |f| f.path == name || f.name == name }
        file_ref = group.new_reference(name)
        target.add_file_references([file_ref])
        puts "Added #{entry}"
      end
    end
  end
end

['Core', 'Features'].each do |dir_name|
  dir_path = File.join('SwuDashboardAssistance', dir_name)
  if Dir.exist?(dir_path)
    group = main_group.children.find { |g| g.name == dir_name || g.path == dir_name } || main_group.new_group(dir_name, dir_name)
    add_files(dir_path, group, target)
  end
end

project.save
puts "Successfully updated Xcode project"
