{
  pkgs,
  lib,
  inputs,
  config,
  ...
}:
{
  options.erebus.desktop.niri.enable = lib.mkEnableOption "Niri, configured with DMS.";

  imports = [ inputs.niri.nixosModules.niri ];

  config = lib.mkIf config.erebus.desktop.niri.enable {
    programs.niri = {
      enable = true;
      package = pkgs.niri; # Use nixpkgs version instead of one from flake
    };

    services.gnome.gnome-keyring.enable = lib.mkDefault true;
    erebus.programs.dms.enable = true;

    home-manager.sharedModules = lib.singleton (hmAttrs: {
      programs.niri = {
        enable = true;

        settings = {
          input = {
            keyboard.xkb = "gb";
            mouse = {
              accel-speed = 0.6;
              accel-profile = "flat";
            };
          };

          output."DP-3" = {
            mode = "3440x1440";
            scale = 1.0;
            position = {
              x = 0;
              y = 0;
            };
          };

          prefer-no-csd = true;

          binds =
            with hmAttrs.config.lib.niri.actions;
            let
              sh = spawn "sh" "-c";
              dms = sh ''dms ipc call'';
              pctl = sh lib.getExe pkgs.playerctl;
            in
            (lib.mapAttrs' (key: command: lib.nameValuePair "Mod+${key}".action command) {
              "Return" = spawn "ghostty";
              "Space" = dms "spotlight toggle";
              "F" = spawn "zen";
              "E" = spawn "nautilus";
              "O" = toggle-overview;

              "Shift+S" = screenshot;
              "Shift+Q" = close-window;

              "Shift+F" = fullscreen-window;

              "Left" = focus-window-left;
              "Right" = focus-window-right;
              "Up" = focus-window-up;
              "Down" = focus-window-down;

              # "Shift+Left" = move-window-left;
              # "Shift+Right" = move-window-right;
              "Shift+Up" = move-window-up;
              "Shift+Down" = move-window-down;
              "Shift+Space" = toggle-window-floating;
            })
            // (lib.genAttrs builtins.genList (x: "${x + 1}") 9 focus-workspace)
            // (lib.genAttrs builtins.genList (x: "Shift+${x + 1}") 9 move-column-to-workspace)
            // (lib.mapAttrs'
              (
                key: command:
                lib.nameValuePair key {
                  action = command;
                  allow-when-locked = true;
                }
              )
              {
                "XF86AudioRaiseVolume" = dms "audio" "increment" "2";
                "XF86AudioLowerVolume" = dms "audio" "decrement" "2";
                "XF86Launch9" = pctl "-p" "spotify" "volume" "0.02+";
                "XF86Launch8" = pctl "-p" "spotify" "volume" "0.02-";
                "XF86AudioNext" = pctl "next";
                "XF86AudioPrev" = pctl "previous";
                "XF86AudioPlay" = pctl "play-pause";
              }
            );
        };
      };
    });
  };
}
