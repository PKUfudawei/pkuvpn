# 北京大学 VPN 命令行工具

**中文** | [English](README.en.md)

使用 OpenConnect 连接北京大学校园网，方便访问校内资源、SSH 和 VS Code Remote - SSH。

## 安装

macOS / Linux 安装 OpenConnect；Windows 请参阅下方的 Windows 使用说明：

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

Windows 用户可安装 [OpenConnect GUI](https://github.com/openconnect/openconnect-gui/releases) 或 Windows 版 OpenConnect CLI。也可使用[北大官方 VPN 客户端](https://its.pku.edu.cn/service_1_vpn_client.jsp)。

## macOS / Linux 使用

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

## Windows 使用（待实机验证）

在 PowerShell 5.1 或更新版本中运行：

```powershell
.\pkuvpn.ps1
```

脚本在 PATH 和 Program Files 下的 `OpenConnect` / `OpenConnect-GUI` 目录中查找客户端，优先使用 CLI，找不到时使用 GUI。可通过 `-Client Cli` 或 `-Client Gui` 明确选择；找到客户端后连接失败，不会自动切换到另一个客户端。

### OpenConnect GUI

首次使用时，在 GUI 中新建并保存配置：

- 名称：`PKU`（也可通过 `-Profile` 指定其他名称）。
- 地址：`https://vpn.pku.edu.cn`。
- 协议：Pulse / Juniper Pulse（`pulse`）；若没有该选项，需要支持此协议的版本。

退出已有 GUI 实例后运行：

```powershell
.\pkuvpn.ps1 -Client Gui
# 自定义配置名称或安装位置
.\pkuvpn.ps1 -Client Gui -Profile 'PKU VPN' -ExecutablePath 'D:\VPN\openconnect-gui.exe'
```

启动器使用 GUI 的 `--server <配置名称>` 接口，不向 GUI 传入 CLI 的 `--protocol` 参数。在 GUI 窗口中完成验证并断开连接；关闭 PowerShell 不等于断开 GUI 的 VPN。配置不存在时请先在 GUI 中创建。GUI 已运行时，部分版本可能不会处理新的自动连接请求，可退出后重试。

此接口已根据上游源码核对，但尚未验证 issue #4 所述的 1.6.2 安装包；若出现 `unknown option`，请检查客户端版本，或在 GUI 内手动连接。

### OpenConnect CLI

在管理员 PowerShell 中运行（需安装支持 `pulse` 的 Windows CLI 及相应隧道驱动、路由脚本）：

```powershell
.\pkuvpn.ps1 -Client Cli -Username YOUR_PKU_ID
# 不在 PATH 或默认安装目录时
.\pkuvpn.ps1 -Client Cli -ExecutablePath 'D:\VPN\openconnect.exe'
```

按提示登录，按 `Ctrl+C` 断开。`-Username` 仅用于 CLI，`-Profile` 仅用于 GUI。启动器不安装驱动、不保存密码，也不自动提权。

若 PowerShell 阻止运行下载的脚本，先检查文件内容，再使用 `Unblock-File .\pkuvpn.ps1` 解除下载标记；其他执行策略限制请按本机或组织政策处理。

Windows 启动器的客户端选择和参数传递可自动测试，但 VPN 登录、驱动和路由仍需 Windows 实机验证。在 WSL 中使用 Linux 脚本不代表 Windows 应用也会通过 VPN。

## 可选：快捷命令（macOS / Linux）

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
