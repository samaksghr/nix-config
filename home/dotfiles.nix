{
  config,
  lib,
  pkgs,
  user,
  ...
}:
# Everything you edit by hand and want to see live lives in the dotfiles repo (user.dotfiles):
# nvim, tmux, alacritty, bash. This file only clones it and links it, out of store, so editing
# ~/private/dotfiles/nvim needs no switch and lazy.nvim can still write lazy-lock.json.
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
        warnEcho "Could not clone ${d.url}: nvim/tmux/alacritty/bash configs will be missing until it is cloned to ${d.dir}"
      fi
    fi
  '';

  # one line per app: ~/.config/<name>  ->  <dotfiles>/<path>
  xdg.configFile."nvim".source = link "nvim";
  xdg.configFile."tmux/tmux.conf".source = link "tmux/tmux.conf";
  xdg.configFile."alacritty".source = link "alacritty";

  home.packages = [ pkgs.alacritty ];
  home.sessionVariables.TERMINAL = "alacritty";

  # bash: aliases, functions and prompt live in <dotfiles>/bash/bashrc (sourced if present)
  programs.bash.initExtra = ''
    [ -f "${d.dir}/bash/bashrc" ] && source "${d.dir}/bash/bashrc"
  '';
}
