{ pkgs, ... }:
# The desktop on NixOS: Hyprland (compositor, installed by the system), waybar (bar),
# fuzzel (launcher), mako (notifications), hyprlock/hypridle (lock screen).
# Docs: https://wiki.hypr.land — every line below is a documented option; edit freely.
let
  mod = "SUPER";
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    package = null; # provided by the system (fleet.workstation.desktop = "hyprland")
    portalPackage = null;
    settings = {
      monitor = ", preferred, auto, 1";

      exec-once = [
        "waybar"
        "nm-applet --indicator"
        "bitwarden"
      ];

      general = {
        gaps_in = 5;
        gaps_out = 10;
        border_size = 2;
        "col.active_border" = "rgba(89b4faee) rgba(cba6f7ee) 45deg";
        "col.inactive_border" = "rgba(45475aaa)";
        layout = "dwindle";
      };

      decoration = {
        rounding = 10;
        blur = {
          enabled = true;
          size = 6;
          passes = 2;
        };
        shadow.enabled = false;
      };

      animations = {
        enabled = true;
        bezier = "ease, 0.25, 0.1, 0.25, 1";
        animation = [
          "windows, 1, 4, ease, slide"
          "fade, 1, 4, ease"
          "workspaces, 1, 4, ease, slide"
        ];
      };

      input = {
        kb_layout = "us";
        follow_mouse = 1;
        touchpad.natural_scroll = true;
      };

      misc.disable_hyprland_logo = true;

      bind = [
        "${mod}, Return, exec, alacritty"
        "${mod}, D, exec, fuzzel"
        "${mod}, Q, killactive"
        "${mod}, F, fullscreen"
        "${mod}, V, togglefloating"
        "${mod}, L, exec, hyprlock"
        "${mod} SHIFT, E, exit"
        ", Print, exec, grim -g \"$(slurp)\" - | wl-copy"

        "${mod}, left, movefocus, l"
        "${mod}, right, movefocus, r"
        "${mod}, up, movefocus, u"
        "${mod}, down, movefocus, d"
      ]
      # SUPER+1..9 = workspace, SUPER+SHIFT+1..9 = move the window there
      ++ builtins.concatLists (
        builtins.genList (
          i:
          let
            ws = toString (i + 1);
          in
          [
            "${mod}, ${ws}, workspace, ${ws}"
            "${mod} SHIFT, ${ws}, movetoworkspace, ${ws}"
          ]
        ) 9
      );

      bindm = [
        "${mod}, mouse:272, movewindow"
        "${mod}, mouse:273, resizewindow"
      ];

      # volume / brightness / media keys (work on a locked screen too)
      bindel = [
        ", XF86AudioRaiseVolume, exec, wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
        ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ", XF86MonBrightnessUp, exec, brightnessctl set 5%+"
        ", XF86MonBrightnessDown, exec, brightnessctl set 5%-"
      ];
      bindl = [
        ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ", XF86AudioPlay, exec, playerctl play-pause"
      ];
    };
  };

  programs.waybar = {
    enable = true;
    settings.main = {
      layer = "top";
      height = 32;
      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ "clock" ];
      modules-right = [
        "pulseaudio"
        "network"
        "battery"
        "tray"
      ];
      clock.format = "{:%a %d %b  %H:%M}";
      battery.format = "{icon} {capacity}%";
      battery.format-icons = [
        ""
        ""
        ""
        ""
        ""
      ];
      network.format-wifi = "  {essid}";
      network.format-ethernet = "󰈀";
      network.format-disconnected = "󰖪";
      pulseaudio.format = "{icon} {volume}%";
      pulseaudio.format-icons.default = [
        ""
        ""
        ""
      ];
    };
    style = ''
      * { font-family: "JetBrainsMono Nerd Font"; font-size: 13px; border: none; }
      window#waybar { background: rgba(30, 30, 46, 0.85); color: #cdd6f4; }
      #workspaces button { padding: 0 8px; color: #6c7086; }
      #workspaces button.active { color: #89b4fa; }
      #pulseaudio, #network, #battery, #tray, #clock { padding: 0 10px; }
    '';
  };

  programs.fuzzel = {
    enable = true;
    settings.main = {
      font = "JetBrainsMono Nerd Font:size=12";
      terminal = "alacritty -e";
    };
    settings.colors = {
      background = "1e1e2eee";
      text = "cdd6f4ff";
      selection = "89b4faff";
      selection-text = "1e1e2eff";
      border = "89b4faff";
    };
    settings.border = {
      width = 2;
      radius = 10;
    };
  };

  services.mako = {
    enable = true;
    settings = {
      background-color = "#1e1e2e";
      text-color = "#cdd6f4";
      border-color = "#89b4fa";
      border-radius = 10;
      default-timeout = 5000;
    };
  };

  programs.hyprlock.enable = true;
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
      };
      listener = [
        {
          timeout = 300;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 600;
          on-timeout = "hyprctl dispatch dpms off";
          on-resume = "hyprctl dispatch dpms on";
        }
      ];
    };
  };

  home.packages = with pkgs; [
    grim
    slurp
    brightnessctl
    playerctl
    pavucontrol
    networkmanagerapplet
  ];
}
