{ lib, user, ... }:
# One identity per top-level folder: ~/personal, ~/school, ~/private.
# Inside each, git uses that name/email and forces the matching key from the Bitwarden agent.
let
  mkInclude = dir: id: {
    condition = "gitdir:~/${dir}/";
    contents = {
      user = { inherit (id) name email; };
      core.sshCommand = "ssh -i ~/.ssh/${dir}.pub -o IdentitiesOnly=yes";
    };
  };
in
{
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rerere.enabled = true;
      diff.algorithm = "histogram";
    };
    includes = lib.mapAttrsToList mkInclude user.identities;
  };

  # Public keys only: they tell ssh which Bitwarden key to pick. Private keys never touch disk.
  home.file =
    lib.mapAttrs' (
      dir: id: lib.nameValuePair ".ssh/${dir}.pub" { text = id.key + "\n"; }
    ) user.identities
    // lib.mapAttrs' (
      name: key: lib.nameValuePair ".ssh/${name}.pub" { text = key + "\n"; }
    ) user.extraKeys;
}
