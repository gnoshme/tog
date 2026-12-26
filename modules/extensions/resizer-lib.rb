check_gem_installed('mini_magick')

require 'mini_magick'

def resizer_help
  togprint('p', 'The resizer extension allows you to easily (and even automatically) create resized versions of your final images. ')
  togprint('p', "If you are using tog workflows, you can also have tog auto generate a resized file when you do the last POST step in your workflow.")
  togprint('p', "Poweruser Bonus :: Run 'tog resizehere' in ANY directory on your file system and tog will create resized versions of any images found there.")
end


$set_menu << "resize|RESIZE Images"
if $autocreate_resized_when_moving_to_finals == 'yes'
	$post_final_tasks << 'doresize'
end

def doresize original, dir = dirslash($current_set + $resized_image_directory), size=nil
  if Dir.exist?(dir) == false  
    FileUtils.mkdir_p(dir)
  end
  destination = dir + filename(original)
  
  if File.exist?(destination)
    if $resized_skip_if_exists == 'yes'
      # Compare modification times
      source_mtime = File.mtime(original)
      dest_mtime = File.mtime(destination)
      
      if source_mtime > dest_mtime
        puts "RESIZE :: Updating (source newer) :: " + filename(original)
        # Recreate the resize
        image = MiniMagick::Image.open(original)
        if size == nil
          image.resize $resized_image_size
        else
          image.resize size
        end
        image.format "jpg"
        image.write destination
      else
        puts "RESIZE :: Skipping (up to date) :: " + filename(original)
      end
    else
      # Skip check is disabled, always resize
      puts "RESIZE :: " + filename(original)
      image = MiniMagick::Image.open(original)
      if size == nil
        image.resize $resized_image_size
      else
        image.resize size
      end
      image.format "jpg"
      image.write destination
    end
  else
    # Destination doesn't exist, create it
    puts "RESIZE :: " + filename(original)
    image = MiniMagick::Image.open(original)
    if size == nil
      image.resize $resized_image_size
    else
      image.resize size
    end
    image.format "jpg"
    image.write destination
  end
end
