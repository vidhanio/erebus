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
          binds =
            with hmAttrs.config.lib.niri.actions;
            let
              sh = spawn "sh" "-c";
              dms = sh ''dms ipc call'';
              pctl = sh ''${lib.getExe pkgs.playerctl}'';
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

                "1" = focus-workspace 1;
                "2" = focus-workspace 2;
                "3" = focus-workspace 3;
                "4" = focus-workspace 4;
                "5" = focus-workspace 5;
                "6" = focus-workspace 6;
                "7" = focus-workspace 7;
                "8" = focus-workspace 8;
                "9" = focus-workspace 9;

                "Shift+1" = move-column-to-workspace 1;
                "Shift+2" = move-column-to-workspace 2;
                "Shift+3" = move-column-to-workspace 3;
                "Shift+4" = move-column-to-workspace 4;
                "Shift+5" = move-column-to-workspace 5;
                "Shift+6" = move-column-to-workspace 6;
                "Shift+7" = move-column-to-workspace 7;
                "Shift+8" = move-column-to-workspace 8;
                "Shift+9" = move-column-to-workspace 9;

                "Shift+Space" = toggle-window-floating;
              })
              // (lib.mapAttrs'
                (
                  key: command:
                  lib.nameValuePair key {
                    action = command;
                    allow-when-locked = true;
                  }
                )
                {
                  "XF86AudioRaiseVolume" = dms "audio increment 2";
                  "XF86AudioLowerVolume" = dms "audio decrement 2";
                  "XF86AudioNext" = pctl "next";
                  "XF86AudioPrev" = pctl "previous";
                  "XF86AudioPlay" = pctl "play-pause";
                  "XF86Launch9" = pctl "-p spotify volume 0.02+";
                  "XF86Launch8" = pctl "-p spotify volume 0.02-";

                }
              );
        };
      };
    });
  };
}
