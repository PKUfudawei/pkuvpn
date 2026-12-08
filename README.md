<h1 align="center">北京大学 VPN 命令行工具</h1>
<p align="center"><strong>中文</strong> | <a href="README.en.md">English</a></p>

使用 OpenConnect 连接北京大学校园网，访问校内资源、SSH 和 VS Code Remote - SSH。支持 macOS / Linux 命令行，以及 Windows CLI / GUI 启动。

## 下载

```bash
git clone https://github.com/PKUfudawei/pkuvpn.git
cd pkuvpn
```

## macOS / Linux

安装 OpenConnect：

```bash
# macOS（Homebrew）
brew install openconnect
# Debian / Ubuntu
sudo apt update && sudo apt install openconnect
# Fedora
sudo dnf install openconnect
```

运行脚本，按提示输入本机 sudo 密码及北大账号密码，完成验证：

```bash
./pkuvpn.sh
# 可选：指定账号，也可传入其他 OpenConnect 参数
./pkuvpn.sh --user YOUR_PKU_ID
```

保持终端运行，按 `Ctrl+C` 断开。无需在脚本中保存密码或预先手动连接。

<details>
<summary>可选：添加快捷命令</summary>

将以下内容加入 `~/.zshrc` 或 `~/.bashrc`，替换为仓库的实际绝对路径，然后重新打开终端：

```bash
alias pkuvpn='"/absolute/path/to/pkuvpn/pkuvpn.sh"'
```

</details>

## Windows

需要 PowerShell 5.1 或更新版本，以及以下任一客户端。启动器已通过 Windows 模拟客户端测试；真实 VPN 登录、驱动和路由仍待实机验证。

### OpenConnect GUI

安装 [OpenConnect GUI](https://github.com/openconnect/openconnect-gui/releases)，在界面中新建并保存配置：

| 设置 | 值 |
| --- | --- |
| 名称 | `PKU` |
| 地址 | `https://vpn.pku.edu.cn` |
| 协议 | Pulse / Juniper Pulse（`pulse`，需客户端版本支持） |

退出已有 GUI 实例后运行，在 GUI 中完成登录和断开连接：

```powershell
.\pkuvpn.ps1 -Client Gui
# 可选：使用其他已保存的配置
.\pkuvpn.ps1 -Client Gui -Profile 'PKU VPN'
```

启动器通过 `--server <配置名称>` 连接。此接口已核对上游源码，但尚未验证 [issue #4](https://github.com/PKUfudawei/pkuvpn/issues/4) 中的 1.6.2 安装包。

### OpenConnect CLI

安装支持 `pulse` 的 Windows 版 OpenConnect CLI，以及配套隧道驱动和路由脚本。在管理员 PowerShell 中运行：

```powershell
.\pkuvpn.ps1 -Client Cli
# 可选：指定账号
.\pkuvpn.ps1 -Client Cli -Username YOUR_PKU_ID
```

按提示登录，按 `Ctrl+C` 断开。启动器不安装驱动、不保存密码，也不自动提权。

直接运行 `.\pkuvpn.ps1` 会优先查找 CLI，找不到时使用 GUI；连接失败不会自动切换客户端。`-Username` 仅用于 CLI，`-Profile` 仅用于 GUI。

<details>
<summary>客户端查找与常见问题</summary>

- **找不到客户端**：默认搜索 PATH 和 Program Files 下的 `OpenConnect` / `OpenConnect-GUI` 目录。其他位置需同时指定客户端类型和路径：

  ```powershell
  .\pkuvpn.ps1 -Client Gui -ExecutablePath 'D:\VPN\openconnect-gui.exe'
  .\pkuvpn.ps1 -Client Cli -ExecutablePath 'D:\VPN\openconnect.exe'
  ```

- **GUI 未连接或提示参数错误**：确认配置已保存、客户端支持 Pulse 和 `--server`。部分版本在已有实例运行时会忽略新请求，请退出后重试，或在 GUI 中手动连接。关闭 PowerShell 不会断开 GUI 的 VPN。
- **脚本被阻止**：检查下载文件的内容后，可用 `Unblock-File .\pkuvpn.ps1` 解除下载标记；其他执行策略限制请按本机或组织政策处理。
- **使用 WSL**：可按 Linux 说明运行，但不代表 Windows 应用也会通过 VPN。

也可直接使用[北大官方 VPN 客户端](https://its.pku.edu.cn/service_1_vpn_client.jsp)。

</details>

## 访问校内资源

连接后可运行 `ssh your_username@your_lab_server`，或在 VS Code Remote - SSH 中使用同一地址。访问范围取决于 VPN 下发的路由和账号权限。脚本不配置 Clash 等代理；同时使用代理或 TUN 模式时，需要自行配置分流。

## 参考

- [北京大学 VPN 服务介绍](https://its.pku.edu.cn/service_1_vpn.jsp)
- [北京大学 VPN 客户端安装说明](https://its.pku.edu.cn/service_1_vpn_client.jsp)
- [OpenConnect 文档](https://www.infradead.org/openconnect/)

## 许可证

[MIT](LICENSE)
