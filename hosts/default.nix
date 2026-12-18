# 每台 Mac 一行：主机名 = { 芯片架构; 用户名; }
# 新 Mac：运行 ./bootstrap.sh 会告诉你该加哪一行。
{
  "duanxinyandeMac-mini" = { system = "aarch64-darwin"; user = "xinyan"; };
}

# 某台机器需要独有的设置时，新建 hosts/<主机名>.nix，会自动被加载。
