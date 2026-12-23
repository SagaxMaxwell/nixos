{ pkgs, ... }:

{
  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "unlock-screen";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.systemd
      ];
      text = ''
        session=$(loginctl show-user "$(id -u)" --property=Display --value)

        if [[ -z "$session" ]] || [[ $(loginctl show-session "$session" --property=Type --value) != wayland ]]; then
          printf '%s\n' 'No Wayland session found for the current user.' >&2
          exit 1
        fi

        exec loginctl unlock-session "$session"
      '';
    })
  ];

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  home-manager.users.maxwell =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      # Follow the compositor's session target, which publishes the session environment.
      wayland.systemd.target = "umbriel-session.target";

      programs.noctalia = {
        enable = true;
        systemd.enable = true;

        settings = {
          theme = {
            source = "wallpaper";
            mode = "auto";
            shell_mode = "auto";
            pure_black_dark = true;
          };
          location.auto_locate = true;

          weather = {
            enabled = true;
            unit = "celsius";
          };

          calendar.enabled = true;

          nightlight = {
            enabled = true;
            temperature_day = 6500;
            temperature_night = 6000;
          };

          backdrop.enabled = true;

          lockscreen = {
            blurred_desktop = true;
            fingerprint = false;
          };

          idle.behavior = {
            lock = {
              enabled = true;
              timeout = 900;
              action = "lock";
            };
            screen-off = {
              enabled = true;
              timeout = 1200;
              action = "screen_off";
            };
            lock-and-suspend = {
              enabled = true;
              timeout = 1500;
              action = "lock_and_suspend";
            };
          };

          wallpaper = {
            transition_on_startup = true;
            automation = {
              enabled = true;
              interval_seconds = 900;
              order = "random";
              recursive = true;
            };
          };

          bar.default = {
            position = "top";
            auto_hide = false;
            smart_auto_hide = true;
            contact_shadow = true;
            reserve_space = false;
            background_opacity = 0.8;
            compositor_blur = true;

            # Keep the control center at the right end.
            end = [
              "media"
              "tray"
              "notifications"
              "clipboard"
              "network"
              "weather"
              "bluetooth"
              "power_profile"
              "volume"
              "brightness"
              "nightlight"
              "battery"
              "privacy"
              "sysmon"
              "keyboard_layout"
              "session"
              "control-center"
            ];
          };

          widget = {
            media.peek = true;
            tray = {
              drawer = false;
              peek = true;
            };
            network.peek = true;
            weather.peek = true;
            bluetooth.peek = true;
            volume.peek = true;
            brightness.peek = true;
            battery = {
              display_mode = "glyph";
              peek = true;
            };
            sysmon.peek = true;
            keyboard_layout.peek = true;
          };

          dock = {
            enabled = true;
            position = "right";
            auto_hide = false;
            smart_auto_hide = true;
            reserve_space = false;
            background_opacity = 0.8;
            compositor_blur = true;
          };
          notification.background_opacity = 0.8;
          osd.background_opacity = 0.8;

          shell.panel.transparency_mode = "glass";

          desktop_widgets.enabled = false;
          lockscreen_widgets.enabled = false;
        };
      };

      # Clear widget overrides without taking ownership of the writable settings file.
      home.activation.clearNoctaliaWidgets = lib.hm.dag.entryAfter [ "linkGeneration" ] (
        lib.hm.generators.mkImpureConfigMerger {
          inherit pkgs;
          format = "toml";
          empty = "{}";
          jqOperation = "$dynamic | del(.desktop_widgets, .lockscreen_widgets)";
          path = "${config.xdg.stateHome}/noctalia/settings.toml";
          staticSettings = (pkgs.formats.toml { }).generate "empty-noctalia-settings.toml" { };
        }
      );

      # Restart after the time zone changes.
      systemd.user.services.noctalia.Unit.X-Restart-Triggers = lib.optional (
        osConfig.time.timeZone != null
      ) osConfig.time.timeZone;
    };
}
