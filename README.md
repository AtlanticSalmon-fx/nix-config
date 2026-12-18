# nix-config：我的 Mac，用 Nix 声明

和 NixOS 一样的思路：整台 Mac 的命令行工具、dotfiles、系统设置、图形 App 都写在这个仓库里。换一台 Mac，clone 下来跑一个脚本，环境就一模一样。

- **nix-darwin**：Mac 上的 `configuration.nix`，管系统层（Nix 设置、系统软件、macOS 偏好设置、Homebrew App）
- **home-manager**：管用户层（zsh、git、starship、各种 CLI 工具和配置文件）
- **flake + flake.lock**：锁住所有依赖的版本，每台机器装出来的东西完全一致

## 目录

```
flake.nix                 入口，定义每台 Mac 的配置
flake.lock                版本锁（第一次运行后自动生成，要提交进 git）
hosts/default.nix         机器清单：主机名 → 架构 + 用户名
hosts/<主机名>.nix         （可选）某台机器独有的设置
modules/darwin/default.nix 系统层
modules/home/default.nix   用户层
bootstrap.sh              新 Mac 一键安装
```

## 第一次：在这台 Mac mini 上

1. 确认主机名和架构，和 `hosts/default.nix` 里的一致：
   ```sh
   scutil --get LocalHostName   # 应为 duanxinyandeMac-mini
   uname -m                     # arm64 → aarch64-darwin；x86_64 → x86_64-darwin
   ```
2. 改 `modules/home/default.nix` 里 git 的名字和邮箱。
3. 把这个文件夹放到 `~/nix-config`，变成 git 仓库：
   ```sh
   cd ~/nix-config && git init && git add -A && git commit -m "init"
   ```
4. 运行：
   ```sh
   ./bootstrap.sh
   ```
   它会按需装好 Xcode 命令行工具、Nix、Homebrew，然后应用配置。
5. 推到 GitHub 仓库（公开也可以，前提是里面不放任何密钥），以后所有 Mac 都从这里拉。

> 如果 `~/.zshrc` 之类的文件已存在，home-manager 会把旧文件改名为 `*.before-nix` 备份，不会直接覆盖。

## 换一台新 Mac

```sh
xcode-select --install          # 先装 git
git clone https://github.com/<你>/nix-config ~/nix-config
cd ~/nix-config && ./bootstrap.sh
```

第一次会提示你在 `hosts/default.nix` 加一行（脚本会把那一行打印出来），加完再跑一次就好。记得把这个改动 commit 并 push。

## 日常使用

| 想做什么 | 怎么做 |
| --- | --- |
| 加一个命令行工具 | 在 `modules/home/default.nix` 的 `home.packages` 里加名字，然后 `rebuild` |
| 加一个图形 App | 在 `modules/darwin/default.nix` 的 `homebrew.casks` 里加，然后 `rebuild` |
| 改 macOS 设置 | `system.defaults` 里改，然后 `rebuild` |
| 应用改动 | `rebuild`（别名，等于 `sudo darwin-rebuild switch --flake ~/nix-config`） |
| 更新所有软件 | `nix flake update --flake ~/nix-config && rebuild`，然后提交 `flake.lock` |
| 回滚到上一版 | `sudo darwin-rebuild --rollback` |
| 找包名 | `nix search nixpkgs <名字>` 或 https://search.nixos.org/packages |
| 某个项目的临时环境 | 项目里放 `flake.nix` + `.envrc`（写 `use flake`），direnv 会自动加载 |

## 升级到新的大版本

`flake.nix` 里三处版本号（`nixpkgs-26.05-darwin`、`nix-darwin-26.05`、`release-26.05`）一起改，`bootstrap.sh` 里那一处也改，然后 `nix flake update` 再 `rebuild`。`stateVersion` 两处**不要改**。

## 和 NixOS 的区别（容易踩坑的地方）

- 没有 `nixos-rebuild`，换成 `darwin-rebuild`；需要 `sudo`。
- 图形 App 在 nixpkgs 里很多不支持 macOS，用 `homebrew.casks` 装最省心。
- 系统更新（macOS 大版本升级）有时会覆盖 `/etc/zshrc`，Nix 命令找不到时跑一次 `rebuild` 就能恢复。
- `homebrew.onActivation.cleanup` 默认是 `"none"`，不会动你手动装的 brew 包。想让 nix 完全接管时改成 `"zap"`（会卸载清单外的所有 brew 包）。
