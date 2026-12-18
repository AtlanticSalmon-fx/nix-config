# 用户层：home-manager。你的 dotfiles 和个人工具都写在这里。
{ pkgs, user, ... }:
{
  home.username = user;
  home.homeDirectory = "/Users/${user}";

  home.packages = with pkgs; [
    ripgrep
    fd
    bat
    eza
    jq
    tree
    htop
    gh
    nixfmt
    nil # Nix 语言服务器
  ];

  home.sessionVariables = {
    EDITOR = "vim";
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      size = 50000;
      ignoreDups = true;
      share = true;
    };
    shellAliases = {
      ls = "eza";
      ll = "eza -l --git";
      la = "eza -la --git";
      cat = "bat --paging=never";
      # 改完配置后一键生效
      rebuild = "sudo darwin-rebuild switch --flake ~/nix-config";
    };
  };

  programs.git = {
    enable = true;
    # 改成你自己的
    settings = {
      user.name = "AtlanticSalmon";
      user.email = "184856902+AtlanticSalmon-fx@users.noreply.github.com";
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  programs.starship.enable = true;   # 提示符
  programs.fzf.enable = true;        # Ctrl-R 模糊搜历史
  programs.zoxide.enable = true;     # z <目录片段> 快速跳转
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;        # 进项目目录自动加载 nix 开发环境
  };

  # 自己的配置文件可以这样放进来：
  # home.file.".config/foo/config.toml".source = ./dotfiles/foo.toml;

  home.stateVersion = "26.05"; # 首次安装时的版本，之后不要改
}
