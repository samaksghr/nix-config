{ config, lib, pkgs, username, ... }:

{
  config = lib.mkIf config.my.i3.enable {

    home.file.".config/i3status/config".text = ''
      general {
          colors = true
          interval = 5
      }

      # Order rearranged: Grouped system info (CPU, RAM, Disk, Battery)
      order += "cpu_usage"
      order += "memory"
      order += "disk /"
      order += "battery all"
      order += "wireless _first_"
      order += "ethernet _first_"
      order += "load"
      order += "tztime local"

      # CPU
      cpu_usage {
          format = "❤️ %usage"
      }

      # RAM (added)
      memory {
          format = "💾 %used / %total"
      }

      # Disk
      disk "/" {
          format = "💽 %avail free"
      }

      # Battery
      battery all {
          format = "🔋 %percentage (%remaining)"
          format_down = "⚡ No Battery"
          last_full_capacity = true
          hide_seconds = true
      }

      # WiFi
      wireless _first_ {
          format_up = "📶 %essid (%quality)"
          format_down = "📡 No WiFi"
      }

      # Ethernet
      ethernet _first_ {
          format_up = "🔌 LAN: %ip"
          format_down = ""
      }

      # Load average
      load {
          format = "📊 Load: %1min"
      }

      # Time
      tztime local {
          format = "🕓 %Y-%m-%d %H:%M"
      }


    '';

  };
}
