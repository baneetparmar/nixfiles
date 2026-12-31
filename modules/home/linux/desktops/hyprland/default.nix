#| The full session uses the DarkWindow plugin, live wallpaper, blur,
#| shadows and animations. Change the display and wallpaper output together.
#| Ax-Shell expects a separate checkout under ~/.config/Ax-Shell.
{ lib, config, inputs, namespace, pkgs, osConfig, ... }:
let
  inherit (lib.${namespace}) enabled;
  mainMod = "SUPER";
  # The 0 key selects workspace 10. Generate both actions from one mapping.
  workspaceBindings = lib.concatMap (number:
    let
      key = if number == 10 then "0" else toString number;
    in
    [
      "${mainMod}, ${key}, workspace, ${toString number}"
      "${mainMod} SHIFT, ${key}, movetoworkspace, ${toString number}"
    ]
  ) (lib.range 1 10);
  screenshot = pkgs.writeShellScript "screenshot" ''
    set -eu
    dir="${config.home.homeDirectory}/Pictures/Screenshots"
    mkdir -p "$dir"
    if [ "$#" -gt 0 ]; then
      region=$(${lib.getExe pkgs.slurp}) || exit 0
      [ -n "$region" ] || exit 0
      set -- -s "$region"
    fi
    exec ${lib.getExe pkgs.wayshot} -f "$dir/$(date +%s-%N).png" "$@"
  '';
in
{
  config = lib.mkIf osConfig.${namespace}.desktops.hyprland.enable {
    wayland.windowManager.hyprland = {
      configType = "hyprlang";
      enable = true;
      # NixOS supplies Hyprland and its portal. Home Manager writes the session
      # settings here. UWSM manages startup on this host.
      package = null;
      portalPackage = null;
      systemd.enable = false;
      systemd.variables = [ "--all" ];
      plugins = [
        inputs.hypr-darkwindow.packages.${pkgs.stdenv.hostPlatform.system}.Hypr-DarkWindow
      ];
      importantPrefixes = [
        "$"
        "bezier"
        "name"
        "source"
        "output"
      ];
    };
    ${namespace} = {
      services = {
        hyprlock = enabled;
        hypridle = enabled;
        hyprsunset = enabled;
      };
      misc = {
        hyprcursor-phinger = enabled;
        ax-shell = enabled;
      };
    };

    home.packages = with pkgs; [
      nvtopPackages.full
      sassc
      slurp
      wayshot
      hyprcursor
      hyprpicker
      wf-recorder
      wl-clipboard
      inotify-tools
      gtk-session-lock
      python312Packages.gpustat
      unstable.linux-wallpaperengine
    ];

    wayland.windowManager.hyprland.settings = {
      # DP-2 also appears in the wallpaper command and the Gamescope module.
      # Check the output name with hyprctl monitors when changing displays.
      monitorv2 = {
        output = "DP-2";
        mode = "1920x1080@144";
        position = "0x0";
        bitdepth = 10;
        cm = "hdr";
        supports_hdr = true;
        supports_wide_color = true;

        max_luminance = 400;
        max_avg_luminance = 400;

        sdr_max_luminance = 210;

        sdrbrightness = 1;
        sdrsaturation = 1.4;
      };

      env = [
        "XCURSOR_SIZE,24"
        "XCURSOR_THEME,phinger-cursors-dark"
        "HYPRCURSOR_SIZE,24"
        "HYPRCURSOR_THEME,phinger-cursors-dark"
        "XDG_SESSION_TYPE,wayland"
        "WLR_NO_HARDWARE_CURSORS,1"
        "WLR_RENDERER_ALLOW_SOFTWARE,1"
      ];

      # The Ax-Shell module supplies run-widget. Its main.py must already
      # exist in the user's configuration directory at login.
      exec-once = [
        "uwsm app -- clipse -listen"
        "uwsm app -- run-widget ~/.config/Ax-Shell/main.py"
        "uwsm app -- ${pkgs.unstable.linux-wallpaperengine}/bin/linux-wallpaperengine -r DP-2 -s 3355301528"
      ];

      input = {
        kb_layout = "us";
        follow_mouse = 1;
        sensitivity = 0.6;
        force_no_accel = true;

        touchpad = {
          natural_scroll = false;
        };
      };

      general = {
        gaps_in = 5;
        gaps_out = 5;
        border_size = 0;
        "col.active_border" = "rgba(19014101) rgba(5b448aff) 90deg";
        layout = "dwindle";
        allow_tearing = true;
      };

      binds = {
        movefocus_cycles_fullscreen = true;
      };

      decoration = {
        rounding = 10;
        active_opacity = 0.92;
        inactive_opacity = 0.92;

        shadow = {
          enabled = true;
          range = 4;
          render_power = 1;
          color = "rgba(1a1a1aee)";
        };

        blur = {
          enabled = true;
          size = 8;
          passes = 2;
          special = true;
          popups = true;
          new_optimizations = true;
          ignore_opacity = true;
        };
      };
      animations = {
        enabled = true;
        bezier = [
          "linear, 0, 0, 1, 1"
          "md3_standard, 0.2, 0, 0, 1"
          "md3_decel, 0.05, 0.7, 0.1, 1"
          "md3_accel, 0.3, 0, 0.8, 0.15"
          "overshot, 0.05, 0.9, 0.1, 1.1"
          "crazyshot, 0.1, 1.5, 0.76, 0.92"
          "hyprnostretch, 0.05, 0.9, 0.1, 1.0"
          "fluent_decel, 0.1, 1, 0, 1"
          "easeInOutCirc, 0.85, 0, 0.15, 1"
          "easeOutCirc, 0, 0.55, 0.45, 1"
          "easeOutExpo, 0.16, 1, 0.3, 1"
        ];

        animation = [
          "windows, 1, 3, md3_decel, popin 60%"
          "border, 1, 10, default"
          "fade, 1, 2.5, md3_decel"
          "workspaces, 1, 3.5, easeOutExpo, slide"
          "specialWorkspace, 1, 3, md3_decel, slidevert"
        ];

      };

      dwindle = {
        pseudotile = false;
        preserve_split = true;
      };

      misc = {
        force_default_wallpaper = 0;
        animate_manual_resizes = true;
        disable_hyprland_logo = true;
      };

      windowrulev2 = [
        "plugin:shadewindow chromakey, class:.*"
        "opacity 0.999, class:.*"
        "maximize, class: ^(com.interversehq.qView)$"
        "float, class: ^(clipboardManager)$"
        "size 800 600, class: ^(clipboardManager)$"
        "center, class: ^(clipboardManager)$"
        "stayfocused, class: ^(clipboardManager)$"
      ];

      layerrule = [
        "noanim,fabric"
      ];

      render = {
        "cm_auto_hdr" = 2;
        "direct_scanout" = 2;
        "new_render_scheduling" = false;
      };

      experimental = {
        xx_color_management_v4 = true;
      };

      bind = [
        "${mainMod}, RETURN, exec, uwsm app -- kitty"
        "${mainMod}, Q, killactive,"
        "${mainMod}, W, exec, uwsm app -- firefox --new-window"
        "${mainMod}, E, exec, uwsm app -- nautilus -w"
        "CONTROLALT, V, togglefloating,"
        "${mainMod}, P, pseudo,"
        "${mainMod}, J, togglesplit,"
        "${mainMod}, L, exec, pidof hyprlock || hyprlock"
        "${mainMod}_SHIFT, F, fullscreen, 0"
        "${mainMod}, F, fullscreen, 1"
        "${mainMod}, Space, exec, pkill rofi || rofi -show drun -run-command \"uwsm app -- {cmd}\""
        "Alt, Space, exec, fabric-cli exec ax-shell \"notch.open_notch('launcher')\""
        "${mainMod}, S, exec, ${screenshot}"
        "${mainMod}_SHIFT, S, exec, ${screenshot} region"
        "${mainMod},V, exec, uwsm app -- kitty --class clipboardManager -e fish -c 'clipse'"

        "${mainMod}, left, movefocus, l"
        "${mainMod}, right, movefocus, r"
        "${mainMod}, up, movefocus, u"
        "${mainMod}, down, movefocus, d"

        "${mainMod}, slash, togglespecialworkspace, magic"
        "${mainMod}_SHIFT, slash, movetoworkspace, special:magic"

        "${mainMod}, mouse_down, workspace, e+1"
        "${mainMod}, mouse_up, workspace, e-1"
        "CONTROLALT, Delete, exec, fabric-cli exec ax-shell \"notch.open_notch('power')\""
      ] ++ workspaceBindings;

      bindl = [ ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" ];

      bindel = [
        ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"
      ];

      bindm = [
        "${mainMod}, mouse:272, movewindow"
        "${mainMod}, mouse:273, resizewindow"
      ];
    };
  };
}
