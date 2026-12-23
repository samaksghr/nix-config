{ pkgs, ... }:
# All user apps come from here. Things that need kernel modules, daemons, udev rules or
# file capabilities stay on apt: use apt or the NixOS config.
{
  home.packages = with pkgs; [
    # --- cli basics
    tree
    file
    htop
    jq
    fzf
    ripgrep
    fd
    p7zip
    unzip
    lsof
    exiftool
    wget
    curl

    # --- editor / terminal (configs come from the dotfiles repo)
    neovim
    tmux
    tree-sitter
    wl-clipboard
    xclip
    # LSP servers + formatters used by the nvim config
    clang-tools
    pyright
    ruff
    rust-analyzer
    rustfmt
    lua-language-server
    stylua
    nil
    nixfmt
    bash-language-server
    shfmt
    verible

    # --- dev
    gcc
    gnumake
    python3
    pipx
    poetry
    rustc
    cargo
    nodejs
    pnpm
    patchelf
    cdrkit
    iverilog
    gtkwave
    qemu

    # --- network
    dig
    inetutils
    mtr
    nmap
    tcpdump
    aircrack-ng
    openvpn
    freerdp
    sshpass
    ngrok
    xhost

    # --- security / reverse engineering
    gdb
    radare2
    binwalk
    binutils
    ghidra
    burpsuite
    one_gadget
    pwninit
    metasploit
    aflplusplus
    reptor

    # --- gui apps
    discord
    vscode
    obsidian
    joplin-desktop
    blender
    postman
    flameshot
    # jetbrains.clion  # nixpkgs currently marks it insecure (CVE-2026-111497, NixOS/nixpkgs#590447) — re-enable once fixed

    # --- fonts
    nerd-fonts.jetbrains-mono
  ];
}
