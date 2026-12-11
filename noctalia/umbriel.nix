{
  lib,
  ...
}:

{
  programs.umbriel.enable = true;

  # Umbriel owns every autostart entry. The XDG generator would start desktop
  # files before the compositor publishes its display sockets. See issues.md 12.
  xdg.autostart = {
    enable = lib.mkForce false;
    install = false;
  };

  home-manager.users.maxwell = { config, osConfig, ... }: {
    programs.umbriel = {
      enable = true;

      settings = {
        keybinds."Mod+Return".action = "spawn ${lib.getExe config.programs.ghostty.package}";

        # Umbriel starts these after publishing the session environment.
        general = {
          autostart = [
            (lib.getExe config.programs.ghostty.package)
            (lib.getExe config.programs.zen-browser.package)
            "fcitx5"
            "steam"
            "env WEBKIT_DISABLE_DMABUF_RENDERER=1 ${lib.getExe' osConfig.services.netbird.clients.default.wrapper "netbird-ui"}"
          ];
          xwayland_native_resolution = true;
        };

        output."Philips 32M2N8900X" = {
          mode = "3840x2160@240";
          vrr = "fullscreen";
          hdr = "on";
          color_profile = "edid";
          sdr_transfer = "srgb";
          sdr_gamut = "srgb";
        };

        layout = {
          mode = "scrolling";
          gap = 8;

          # Cancel outer gaps while keeping window spacing.
          struts = {
            left = -8;
            right = -8;
            top = -8;
            bottom = -8;
          };

          extent_presets = [
            0.5
            0.7
            0.9
          ];
          scrolling = {
            default_extent_fraction = 0.7;
            center_underfull_strip = true;
          };
        };

        appearance = {
          border_width = 0;
          drag_opacity = 0.8;
        };
      };
    };
  };
}
