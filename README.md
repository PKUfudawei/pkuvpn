# 北京大学 VPN 命令行工具

**中文** | [English](README.en.md)

使用 OpenConnect 连接北京大学校园网，方便访问校内资源、SSH 和 VS Code Remote - SSH。

## 安装

需要 macOS 或 Linux，以及 OpenConnect：

```bash
# macOS（Homebrew）
brew install openconnect

# Debian / Ubuntu
sudo apt update && sudo apt install openconnect

# Fedora
sudo dnf install openconnect
```

下载脚本：

```bash
git clone https://github.com/PKUfudawei/pkuvpn.git
cd pkuvpn
```

Windows 用户可使用 [OpenConnect GUI](https://github.com/openconnect/openconnect-gui/releases)。该客户端独立于本脚本；在 WSL 中运行脚本不代表 Windows 应用也会通过 VPN。

## 使用

```bash
./pkuvpn.sh
```

按提示输入本机 sudo 密码（如需要）、北大账号和密码，并完成服务端要求的验证。密码输入时通常不会显示字符，无需在脚本中保存密码，也无需预先手动连接一次。

保持终端运行，按 `Ctrl+C` 断开 VPN。脚本支持传入 OpenConnect 参数，例如指定账号：

```bash
./pkuvpn.sh --user YOUR_PKU_ID
```

连接成功后，可访问校内资源，例如：

```bash
ssh your_username@your_lab_server
```

VS Code Remote - SSH 可使用同一 SSH 地址。实际可访问范围取决于 VPN 下发的路由和账号权限。脚本不配置 Clash 或其他代理；若同时使用代理或 TUN 模式，需要自行配置路由与分流。

## 可选：快捷命令

将以下内容加入 `~/.zshrc` 或 `~/.bashrc`，替换为仓库的实际绝对路径：

```bash
alias pkuvpn='"/absolute/path/to/pkuvpn/pkuvpn.sh"'
```

重新打开终端，或运行 `source ~/.zshrc` / `source ~/.bashrc`，即可使用 `pkuvpn` 连接。

## 参考

- [北京大学 VPN 服务介绍](https://its.pku.edu.cn/service_1_vpn.jsp)
- [北京大学 VPN 客户端安装说明](https://its.pku.edu.cn/service_1_vpn_client.jsp)
- [OpenConnect 文档](https://www.infradead.org/openconnect/)

## 许可证

[MIT](LICENSE)
