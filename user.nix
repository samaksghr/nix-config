# Everything machine/person-specific lives here. Edit this file, not the modules.
rec {
  username = "dajaaj";
  homeDirectory = "/home/${username}";

  # Where this repo is cloned. ~/.config/home-manager is HM's default lookup path.
  configDir = "${homeDirectory}/.config/home-manager";

  # nvim + tmux config repo. Cloned over HTTPS on first switch (no SSH key needed yet),
  # then the push URL is switched to SSH so you can commit back.
  dotfiles = {
    dir = "${homeDirectory}/private/dotfiles";
    url = "https://git.dajaaj.fr/dajaaj/dotfiles.git";
    pushUrl = "git.dajaaj.fr:dajaaj/dotfiles.git";
  };

  # Git identities, selected by folder (replaces the old direnv .envrc files).
  # `key` is the public key that the Bitwarden agent must use for that folder.
  identities = {
    personal = {
      name = "antoine.mayol";
      email = "antoinemayol@yahoo.com";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHsXcj+/xJ2+k6svbrLSODMXz7tOyQfv8wv8bTAD4Nr7";
    };
    school = {
      name = "antoinemayol";
      email = "antoine.mayol@epita.fr";
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILYcPObZildeE8qjX1GWxJeomjyy84fbrpkYwB5HPLHZ";
    };
    private = {
      name = "samaksghr";
      email = ""; # was empty in the old config — set one if git complains
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMeehwpLDp4oQ7/hAqutngC60n53dSeoqJItpgffHztq";
    };
  };

  # Extra public keys used only by SSH host blocks (not tied to a git folder)
  extraKeys = {
    vps = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGw5uSBkYIgjKEYnISGZHnCApDlJl1pHCMW0CedUZjMM";
  };
}
