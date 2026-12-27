{ config, pkgs, lib, ... }:

let
  # Absolute path to this dotfiles checkout on the real filesystem.
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  # Live symlink straight back into the repo (edits apply without a rebuild),
  # mirroring the old `install.sh link` behaviour.
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  imports = [ ./editor.nix ];

  home.stateVersion = "24.11";

  programs.home-manager.enable = true;
  # *.symlink files -> ~/.<name>  (was: find -name '*.symlink' in install.sh)
  home.file = {
    ".zshrc".source = link "zsh/zshrc.symlink";
    ".zshenv".source = link "zsh/zshenv.symlink";
    ".zprofile".source = link "zsh/zprofile.symlink";
    ".tmux.conf".source = link "tmux/tmux.conf.symlink";
    ".gitconfig".source = link "git/gitconfig.symlink";
    ".gitignore_global".source = link "git/gitignore_global.symlink";
    ".rgrc".source = link "rgrc.symlink";
    # Pi agent dir is ~/.pi/agent. Runtime (auth, sessions, cache) stays in
    # this tree and is gitignored; see pi/agent/.gitignore.
    ".pi".source = link "pi";
    # Skills install into ~/.agents. Same live symlink as .pi.
    ".agents".source = link "agents";
  };

  # config/* dirs -> ~/.config/<name>  (was: symlink config/* in install.sh)
  xdg.configFile = {
    "nvim".source = link "config/nvim";
    "wezterm".source = link "config/wezterm";
    "alacritty".source = link "config/alacritty";
    "ghostty".source = link "config/ghostty";
    "kitty".source = link "config/kitty";
    "rio".source = link "config/rio";
    # only the toml; runtime socks/logs stay in ~/.config/herdr/
    "herdr/config.toml".source = link "config/herdr/config.toml";
  };

  home.packages = with pkgs; [
    bat
    cloc
    fd
    fzf
    gh
    git
    gnupg
    gnugrep
    gnused
    highlight
    htop
    jq
    fastfetch
    python3
    ripgrep
    shellcheck
    tmux
    tree
    wdiff
    wget
    zsh
    lazygit
    nodejs_24
    beam28Packages.erlang
    beam28Packages.elixir_1_20
    go
    bun
    zig_0_16
    kubectl
    k9s
    kubernetes-helm
    postgresql
    cmake
    llvm
    lld
    coreutils
    # localstack
    ngrok
    parallel
    ffmpeg
    uv
    rtk
    just
    zoxide
    hugo
    mosh
    agent-browser
    herdr
  ];
}
