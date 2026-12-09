{
  lib,
  umbrielExampleConfig,
  ...
}:

{
  programs.umbriel.enable = true;

  home-manager.users.maxwell = { config, ... }: {
    programs.umbriel = {
      enable = true;

      # Extend the upstream starting configuration.
      settings = lib.recursiveUpdate umbrielExampleConfig {
        keybinds."Mod+Return".action = "spawn ${lib.getExe config.programs.ghostty.package}";

        # Umbriel starts these after publishing the session environment.
        general = {
          autostart = [
            (lib.getExe config.programs.ghostty.package)
            (lib.getExe config.programs.zen-browser.package)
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
          title_bar.mode = "on";
        };
      };
    };
  };
}
