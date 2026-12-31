{ lib, config, namespace, inputs, ... }:
lib.${namespace}.mkFeature {
  inherit config namespace;
  path = "services.hyprlock";
  description = "Configure the Hyprland lock screen and its wallpaper.";
  settings = {
    programs.hyprlock = {
      enable = true;
      extraConfig = ''
        # BACKGROUND
        background {
            monitor =
            path = ${inputs.wallpapers.walls.dark-ball-n-rings}
            blur_size = 7
            blur_passes = 1
            noise = 0.0117
            contrast = 1.300
            brightness = 0.800
            vibrancy = 0.2100
            vibrancy_darkness = 0.1
        }

        # GENERAL
        general {
            no_fade_in = false
            grace = 0
            disable_loading_bar = true
        }

        # LOCK-ICON
        label {
            monitor = 
            text = <b>   </b>
            color = rgba(255,255,255,0.6)
            font_size = 60
            font_family = FiraCode Nerd Font
            position = 0, 250
            halign = center 
            valign = center 
          }

        # TIME
        label {
            monitor =
            text = cmd[update:1000] echo "<b><big> $(date +"%-H:%M") </big></b>"
            color = rgba(255, 255, 255, 0.6)
            font_size = 240
            font_family = Noto Sans Regular 
            position = 0, -150
            halign = center 
            valign = center 
        }

        # INPUT FIELD
        input-field {
          monitor =
            size = 250, 50
            outline_thickness = 2
            dots_size = 0.3 
            dots_spacing = 0.64
            dots_center = true
            outer_color = rgba(255, 255, 255, 0.8)
            inner_color = rgba(0, 0, 0, 0.5)
            font_color = rgb(200, 200, 200)
            fade_on_empty = true
            placeholder_text = <i><span foreground="##cdd6f4">Password...</span></i>
            hide_input = false
            position = 0, 150
            halign = center
            valign = bottom
        }
      '';
    };
  };
}
