# 系统层：相当于 NixOS 的 configuration.nix
{ pkgs, self, user, hostname, ... }:
{
  # ---------- Nix 本身 ----------
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" user ];
  };
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    interval = { Weekday = 0; Hour = 3; Minute = 0; }; # 每周日凌晨 3 点
    options = "--delete-older-than 30d";
  };

  nixpkgs.config.allowUnfree = true;

  # ---------- 用户 ----------
  users.users.${user}.home = "/Users/${user}";
  system.primaryUser = user;
  networking.hostName = hostname;
  networking.computerName = hostname;

  # ---------- 全局命令行工具（所有用户可用）----------
  environment.systemPackages = with pkgs; [
    vim
    git
    curl
    wget
  ];

  programs.zsh.enable = true; # 让 nix 的环境在 zsh 里生效

  # sudo 用 Touch ID
  security.pam.services.sudo_local.touchIdAuth = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # ---------- macOS 系统设置（声明式）----------
  system.defaults = {
    dock = {
      autohide = true;
      show-recents = false;
      tilesize = 48;
      mru-spaces = false; # 不按使用频率重排桌面
    };
    finder = {
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv"; # 列表视图
      ShowPathbar = true;
      ShowStatusBar = true;
      FXEnableExtensionChangeWarning = false;
    };
    NSGlobalDomain = {
      AppleShowAllExtensions = true;
      KeyRepeat = 2;          # 按键重复速度（越小越快）
      InitialKeyRepeat = 15;  # 按住多久开始重复
      ApplePressAndHoldEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      "com.apple.swipescrolldirection" = true; # 自然滚动
    };
    trackpad.Clicking = true; # 轻点即点击
    screencapture.location = "~/Pictures/Screenshots";
  };

  # ---------- 图形界面 App：交给 Homebrew（需先装 Homebrew）----------
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # "none" 不会卸载你手动装的东西。想完全由 nix 管理时改成 "zap"。
      cleanup = "none";
    };
    brews = [ ];
    casks = [
      # 按需取消注释或添加
      # "google-chrome"
      # "visual-studio-code"
      # "iterm2"
      # "raycast"
    ];
    masApps = { }; # Mac App Store：名字 = ID
  };

  # 记录当前配置的 git 版本，`darwin-version` 能看到
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # 首次安装时的版本，之后不要改
  system.stateVersion = 6;
}
