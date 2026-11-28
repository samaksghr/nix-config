{ config, lib, pkgs, username, ... }:

{

  config = lib.mkIf config.my.i3.enable {
    home.file.".config/i3/mouse_warp.sh" = {
      executable = true;
      text = ''

        # Get focused window geometry
        eval $(xdotool getactivewindow getwindowgeometry --shell)

        # Move mouse to center of the focused window
        xdotool mousemove $((X + WIDTH / 2)) $((Y + HEIGHT / 2))
      '';
    };

    home.file.".config/i3/config" = {
      text = ''
        exec_always --no-startup-id pkill picom; picom -b
        exec_always --no-startup-id pkill feh; feh --bg-scale ${./wallpaper.png}
        exec --no-startup-id nm-applet
        exec --no-startup-id bitwarden

        set $mod Mod4
        # font pango:monospace 10
        font pango:JetBrainsMono Nerd Font 11

        # Use Mouse+$mod to drag floating windows to their wanted position
        floating_modifier $mod

        bindsym $mod+Return exec ghostty
        bindsym $mod+Shift+q kill

        bindsym $mod+d exec "rofi -modi drun,run -show drun"
        bindsym $mod+Shift+s exec "flameshot gui"
        bindsym Print exec "flameshot gui"

        bindsym $mod+l exec --no-startup-id "~/.config/i3/i3lock.sh"

        bindsym $mod+Shift+c reload
        bindsym $mod+Shift+r restart

        bindsym $mod+Left focus left; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+Right focus right; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+Up focus up; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+Down focus down; exec --no-startup-id ~/.config/i3/mouse_warp.sh




        bindsym $mod+f fullscreen toggle
        bindsym $mod+space focus mode_toggle
        bindsym $mod+Shift+space floating toggle

        bindsym $mod+s splith
        bindsym $mod+v splitv

        set $ws1 "1:١"
        set $ws2 "2:٢"
        set $ws3 "3:٣"
        set $ws4 "4:٤"
        set $ws5 "5:٥"
        set $ws6 "6:٦"
        set $ws7 "7:٧"
        set $ws8 "8:٨"
        set $ws9 "9:٩"
        set $ws0 "10:١٠"

        bindsym $mod+1 workspace $ws1; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+2 workspace $ws2; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+3 workspace $ws3; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+4 workspace $ws4; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+5 workspace $ws5; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+6 workspace $ws6; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+7 workspace $ws7; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+8 workspace $ws8; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+9 workspace $ws9; exec --no-startup-id ~/.config/i3/mouse_warp.sh
        bindsym $mod+0 workspace $ws0; exec --no-startup-id ~/.config/i3/mouse_warp.sh


        bindsym $mod+Shift+1 move container to workspace $ws1
        bindsym $mod+Shift+2 move container to workspace $ws2
        bindsym $mod+Shift+3 move container to workspace $ws3
        bindsym $mod+Shift+4 move container to workspace $ws4
        bindsym $mod+Shift+5 move container to workspace $ws5
        bindsym $mod+Shift+6 move container to workspace $ws6
        bindsym $mod+Shift+7 move container to workspace $ws7
        bindsym $mod+Shift+8 move container to workspace $ws8
        bindsym $mod+Shift+9 move container to workspace $ws9
        bindsym $mod+Shift+0 move container to workspace $ws0


        bar {
          position top
          status_command i3status
          separator_symbol "  "  # fancy separator icon (Nerd Font)

          workspace_buttons yes
          workspace_min_width 25
          strip_workspace_numbers yes
          padding 1px 1px 1px 1px

          font pango:JetBrainsMono Nerd Font 11

          colors {
              background       #1e222a
              statusline       #d3c6aa
              separator        #a7c080

              # Border     Background   Text (Foreground)
              focused_workspace   #a7c080   #a7c080   #1e222a
              active_workspace    #7fbbb3   #7fbbb3   #1e222a
              inactive_workspace  #2e3440   #2e3440   #d3c6aa
              urgent_workspace    #e67e80   #e67e80   #ffffff
              binding_mode        #e69875   #e69875   #1e222a
          }

        }

        # Class         border  bkg      text     indicator child_border
        client.focused  #a7c080 #a7c080 #eceff4   #a7c080   #a7c080
        client.unfocused #3b4252 #3b4252 #d8dee9 #3b4252   #3b4252
        client.urgent   #bf616a #bf616a #eceff4   #bf616a   #bf616a

        new_window pixel 1
        new_float normal

        focus_follows_mouse yes
        mouse_warping none

        gaps inner 6
        gaps outer 10

        # Volume controls
        bindsym XF86AudioRaiseVolume exec --no-startup-id wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+
        bindsym XF86AudioLowerVolume exec --no-startup-id wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
        bindsym XF86AudioMute exec --no-startup-id wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle

        # Media keys (Play/Pause, Next, Previous)
        bindsym XF86AudioPlay exec --no-startup-id playerctl play-pause
        bindsym XF86AudioNext exec --no-startup-id playerctl next
        bindsym XF86AudioPrev exec --no-startup-id playerctl previous

        bindsym XF86MonBrightnessUp exec brightnessctl set +10%
        bindsym XF86MonBrightnessDown exec brightnessctl set 10%-
      '';
    onChange = ''
        ${pkgs.i3}/bin/i3-msg reload
      '';
    };
  };
}
