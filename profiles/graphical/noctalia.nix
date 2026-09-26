{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  # Read from xdg.nix's userDirs so renaming a folder there moves these too.
  # Screenshots use the same folder as niri's own screenshot-path (niri.nix).
  userDirs = config.home-manager.users.${config.my.user.name}.xdg.userDirs;
  screenshotsDir = "${userDirs.pictures}/screenshots";
  # The recorder plugin's default is a hardcoded ~/Videos/Recordings (it
  # ignores XDG), and it never creates the folder itself, hence the tmpfiles
  # rule below.
  recordingsDir = "${userDirs.videos}/recordings";
in
{
  hm.systemd.user.tmpfiles.rules = [
    "d ${screenshotsDir} - - - -"
    "d ${recordingsDir} - - - -"
  ];

  hm.imports = [
    inputs.noctalia.homeModules.default
  ];

  environment.systemPackages = [
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.pulseaudio
  ];

  hm.stylix.targets.noctalia.enable = false;

  hm.programs.noctalia = {
    package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;

    enable = true;

    settings = {
      theme = {
        source = "wallpaper";
        community_palette = "GruvboxAlt";
        mode = "dark";
        templates = {
          builtin_ids = [
            "btop"
            "niri"
          ];
          community_ids = [
            "obsidian"
            "vicinae"
            "lazygit"
            "steam"
            "yazi"
            "zathura"
          ];
          enable_builtin_templates = true;
          enable_community_templates = true;
        };
      };

      shell = {
        time_format = "{:%H:%M}";
        font_family = "IosevkaTerm NF";
        app_icon_colorize = true;
        telemetry_enabled = false;
        clipboard_enabled = true;
        clipboard_auto_paste = "off";
        clipboard_history_max_entries = 50;
        avatar_path = config.my.system.profile;
        settings_show_advanced = true;
        screenshot.directory = screenshotsDir;
        animation = {
          enabled = true;
          speed = 4.0;
        };
        shadow.direction = "center";
        screen_corners.enabled = false;
        panel = {
          transparency_mode = "solid";
          launcher_placement = "floating";
          wallpaper_placement = "floating";
          session_placement = "floating";
          control_center_placement = "floating";
          open_near_click_control_center = true;
        };
        session.actions = [
          {
            action = "lock";
            shortcut = "l";
          }
          {
            action = "suspend";
            shortcut = "s";
          }
          {
            action = "command";
            command = "systemctl hibernate";
            label = "Hibernate";
            glyph = "suspend";
            shortcut = "h";
          }
          {
            action = "reboot";
            shortcut = "r";
          }
          {
            action = "logout";
            shortcut = "u";
          }
          {
            action = "shutdown";
            shortcut = "p";
          }
          {
            action = "command";
            command = "systemctl reboot --firmware-setup";
            label = "Reboot to UEFI";
            glyph = "reboot";
            shortcut = "b";
          }
        ];
      };

      widget = {
        workspaces = {
          label_source = "name";
          max_label_chars = 4;
          labels_only_when_occupied = false;
          hide_when_empty = true;
        };
        active_window = {
          max_length = 300;
          # WARNING: what setting is this?
          title_scroll = true;
          display = "icon_and_text";
        };
        tray = {
          hidden = [ "bluetooth" ];
          drawer = true;
        };
        notifications.hide_when_no_unread = false;
        network.show_label = false;
        battery = {
          device = "auto";
          display_mode = "graphic";
          show_label = true;
        };
        clock = {
          format = "{:%a %d/%m %H:%M:%S}";
          tooltip_format = "{:%a %d. %b %H:%M:%S}";
        };
        "control-center" = {
          glyph = "noctalia";
          custom_image = config.my.system.profile;
          custom_image_colorize = true;
        };
        "game_launcher" = {
          type = "alexander/game-launcher:launcher";
        };
        "recorder" = {
          type = "noctalia/screen_recorder";
        };
        "audio_switcher" = {
          type = "blackbartblues/audio-switcher:widget";
        };
      };

      weather = {
        enabled = true;
        unit = "celsius";
        effects = false;
      };

      location = {
        auto_locate = false;
        address = "Lisboa, Portugal";
      };

      idle = {
        behavior_order = [
          "lock"
          "suspend"
        ];
        pre_action_fade_seconds = 0.0;
        behavior = {
          lock = {
            enabled = true;
            timeout = 300;
            action = "lock";
          };
          suspend = {
            enabled = true;
            timeout = 600;
            action = "lock_and_suspend";
          };
        };
      };

      wallpaper = {
        enabled = true;
        directory = "${userDirs.pictures}/wallpapers";
        fill_mode = "crop";
        transition = [
          "fade"
          "wipe"
          "disc"
          "stripes"
          "zoom"
          "honeycomb"
        ];
        transition_duration = 500.0;
        edge_smoothness = 0.05;
        automation = {
          enabled = true;
          interval_seconds = 300;
          order = "random";
          recursive = true;
        };
      };

      bar.default = {
        position = "bottom";
        color = "on_surface";
        # background_opacity = 0.8;
        padding = 20;
        border_width = 0.0;
        capsule_radius = 3;
        widget_spacing = 12;
        margin_ends = 6;
        margin_edge = 6;
        reserve_space = true;
        thickness = 34;
        auto_hide = false;
        capsule = false;
        start = [
          "launcher"
          "workspaces"
          "recorder"
          "game_launcher"
        ];
        center = [
          "media"
        ];
        end = [
          "tray"
          "network"
          "audio_switcher"
          "brightness"
          "bluetooth"
          "battery"
          "clock"
          "session"
        ];
      };

      control_center = {
        sidebar = "compact";
        sidebar_section = "compact";
        shortcuts = [
          { type = "wifi"; }
          { type = "bluetooth"; }
          { type = "notification"; }
          { type = "caffeine"; }
          { type = "clipboard"; }
          { type = "power_profile"; }
        ];
      };

      nightlight = {
        enabled = true;
        force = false;
        temperature_day = 5500;
        temperature_night = 3700;
      };

      calendar = {
        enabled = true;
      };

      lockscreen = {
        blurred_desktop = true;
      };

      lockscreen_widgets = {
        enabled = true;
        schema_version = 2;
        widget_order = [
          "lockscreen-login-box@eDP-1"
          "lockscreen-widget-0000000000000001"
          "lockscreen-widget-0000000000000002"
        ];
        grid = {
          cell_size = 64;
          major_interval = 4;
          visible = true;
        };
        widget = {
          "lockscreen-login-box@eDP-1" = {
            type = "login_box";
            output = "eDP-1";
            cx = config.my.hardware.screen.width / 2;
            cy = config.my.hardware.screen.height * 0.9;
            box_width = 0.0;
            box_height = 0.0;
            rotation = 0.0;
            enabled = true;
          };
          lockscreen-widget-0000000000000001 = {
            type = "fancy_audio_visualizer";
            output = "eDP-1";
            cx = config.my.hardware.screen.width / 2;
            cy = config.my.hardware.screen.height * 0.4;
            box_width = 192.0;
            box_height = 192.0;
            rotation = 0.0;
            enabled = true;
            settings.background = true;
          };
          lockscreen-widget-0000000000000002 = {
            type = "sticker";
            output = "eDP-1";
            cx = config.my.hardware.screen.width / 2;
            cy = config.my.hardware.screen.height * 0.4;
            box_width = 0.0;
            box_height = 0.0;
            rotation = 0.0;
            enabled = true;
            settings = {
              background = true;
              image_path = config.my.system.profile;
              opacity = 1.0;
            };
          };
        };
      };

      notification = {
        enable_daemon = true;
        position = "top_right";
        layer = "overlay";
      };

      osd = {
        position = "right";
        orientation = "vertical";
        position_vertical = "center_right";
      };

      audio = {
        enable_overdrive = false;
        enable_sounds = false;
      };

      system.monitor = {
        enabled = true;
        cpu_poll_seconds = 1.0;
        gpu_poll_seconds = 3.0;
        memory_poll_seconds = 1.0;
        network_poll_seconds = 1.0;
        disk_poll_seconds = 30.0;
        cpu_usage_activity_threshold = 80.0;
        cpu_usage_critical_threshold = 90.0;
        cpu_temp_activity_threshold = 80.0;
        cpu_temp_critical_threshold = 90.0;
        gpu_temp_activity_threshold = 80.0;
        gpu_temp_critical_threshold = 90.0;
        gpu_usage_activity_threshold = 80.0;
        gpu_usage_critical_threshold = 90.0;
        ram_pct_activity_threshold = 80.0;
        ram_pct_critical_threshold = 90.0;
        swap_pct_activity_threshold = 80.0;
        swap_pct_critical_threshold = 90.0;
      };

      desktop_widgets.enabled = false;

      plugins.enabled = [
        "noctalia/screen_recorder"
        "alexander/game-launcher"
        "blackbartblues/audio-switcher"
      ];

      plugin_settings."noctalia/screen_recorder" = {
        # WARNING: using "portal" completely breaks gpu-screen-recorder for some reason
        video_source = "focused";
        directory = recordingsDir; # also where replay-buffer saves land
        filename_pattern = "recording_%Y%m%d_%H%M%S";
        frame_rate = 60;
        video_codec = "h264";
        resolution = "original";
        audio_source = "default_output";
        audio_codec = "opus";
        show_cursor = true;
        color_range = "limited";
        copy_to_clipboard = true;
        hide_inactive = true;
      };
    };
  };
}
