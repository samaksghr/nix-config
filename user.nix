# Everything personal lives here. Edit this file, not the modules.
rec {
  username = "dajaaj";
  homeDirectory = "/home/${username}";

  # true on Ubuntu / any non-NixOS distro (GNOME stays, GPU helper…); false on NixOS (adds the Hyprland desktop config).
  genericLinux = true;

  # Where this repo is cloned. ~/.config/home-manager is HM's default lookup path.
  configDir = "${homeDirectory}/.config/home-manager";

  # nvim + tmux config repo. Cloned over HTTPS on first switch (no SSH key needed yet),
  # then the push URL is switched to SSH so you can commit back.
  dotfiles = {
    dir = "${homeDirectory}/private/dotfiles";
    url = "https://github.com/samaksghr/dotfiles.git";
    pushUrl = "git@github.com:samaksghr/dotfiles.git";
  };

  # Git identities, selected by folder (replaces the old direnv .envrc files).
  # `key` is the public key that the Bitwarden agent must use for that folder.
  identities = {
    personal = {
      name = "antoine.mayol";
      email = "antoinemayol@yahoo.com";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHsXcj+/xJ2+k6svbrLSODMXz7tOyQfv8wv8bTAD4Nr7";
    };
    private = {
      name = "samaksghr";
      email = "CHANGE-ME@example.invalid"; # TODO: your private email
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMeehwpLDp4oQ7/hAqutngC60n53dSeoqJItpgffHztq";
    };
  };

  # Extra public keys used only by SSH host blocks (not tied to a git folder)
  extraKeys = {
    vps = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGw5uSBkYIgjKEYnISGZHnCApDlJl1pHCMW0CedUZjMM";
    dockers = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIyOvUOacd0x/kGeirfs41Z+tKdzbOtwkhO6JnABGMrr";
    backup = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILuBTzaI4s4mjUFBonQ22e4FIH6XwbytrZfvvQb/roTv";
  };

  # SSH hosts (`ssh vps`, `ssh proxmox`…). IdentityFile points to a public key that the
  # Bitwarden agent holds the private part of: either one of the keys above (written to
  # ~/.ssh/<name>.pub) or a file you manage yourself.
  sshHosts = {
    vps = {
      HostName = "151.80.133.75";
      User = "debian";
      Port = 45510;
      IdentityFile = "~/.ssh/vps.pub";
    };
    hl-external = {
      HostName = "10.0.30.5";
      User = "admin";
      IdentityFile = "~/.ssh/dajaaj-workzone.id_ed25519";
    };
    hl-internal = {
      HostName = "10.0.20.10";
      User = "admin";
      IdentityFile = "~/.ssh/dajaaj-workzone.id_ed25519";
    };
    "git.dajaaj.fr" = {
      HostName = "git.dajaaj.fr";
      User = "dajaaj";
      Port = 29755;
      IdentityFile = "~/.ssh/GITEA_SSH_KEY_DAJAAJ.pub";
    };
    proxmox = {
      HostName = "192.168.1.19";
      User = "root";
      IdentityFile = "~/.ssh/proxmox.pub";
    };
  };
}
