{
  config,
  lib,
  pkgs,
  user,
  ...
}:
# nvim and tmux configs live in their own repo, cloned to ~/dotfiles.
# They are linked *out of store*, so editing ~/dotfiles/nvim is live (no switch needed)
# and lazy.nvim can still write lazy-lock.json.
let
  d = user.dotfiles;
  link = path: config.lib.file.mkOutOfStoreSymlink "${d.dir}/${path}";
in
{
  home.activation.cloneDotfiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -d "${d.dir}/.git" ]; then
      verboseEcho "Cloning dotfiles into ${d.dir}"
      if run ${lib.getExe pkgs.git} clone "${d.url}" "${d.dir}"; then
        run ${lib.getExe pkgs.git} -C "${d.dir}" remote set-url --push origin "${d.pushUrl}"
      else
        warnEcho "Could not clone ${d.url}: nvim/tmux configs will be missing until it is cloned to ${d.dir}"
      fi
    fi
  '';

  xdg.configFile."nvim".source = link "nvim";
  xdg.configFile."tmux/tmux.conf".source = link "tmux/tmux.conf";
}
