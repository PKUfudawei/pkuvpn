<h1 align="center">Peking University VPN CLI</h1>
<p align="center"><a href="README.md">中文</a> | <strong>English</strong></p>

Connect to the PKU campus network with OpenConnect for internal resources, SSH, and VS Code Remote - SSH. Supports the macOS / Linux CLI and launching Windows CLI / GUI clients.

## Download

```bash
git clone https://github.com/PKUfudawei/pkuvpn.git
cd pkuvpn
```

## macOS / Linux

Install OpenConnect:

```bash
# macOS (Homebrew)
brew install openconnect
# Debian / Ubuntu
sudo apt update && sudo apt install openconnect
# Fedora
sudo dnf install openconnect
```

Run the script, enter your local sudo password and PKU credentials when prompted, and complete authentication:

```bash
./pkuvpn.sh
# Optional: specify your username or pass other OpenConnect options
./pkuvpn.sh --user YOUR_PKU_ID
```

Keep the terminal running; press `Ctrl+C` to disconnect. No passwords need to be stored in the script, and no separate first-time connection is required.

<details>
<summary>Optional: add a shortcut</summary>

Add the following to `~/.zshrc` or `~/.bashrc`, replacing the path with the repository's actual absolute path, then open a new terminal:

```bash
alias pkuvpn='"/absolute/path/to/pkuvpn/pkuvpn.sh"'
```

</details>

## Windows

Requires PowerShell 5.1 or later and either client below. The launcher passes Windows tests with fake clients; actual VPN authentication, drivers, and routing still require live testing.

### OpenConnect GUI

Install [OpenConnect GUI](https://github.com/openconnect/openconnect-gui/releases), then create and save a profile:

| Setting | Value |
| --- | --- |
| Name | `PKU` |
| Gateway | `https://vpn.pku.edu.cn` |
| Protocol | Pulse / Juniper Pulse (`pulse`; requires a supporting client version) |

Exit any existing GUI instance, then run. Complete login and disconnect in the GUI:

```powershell
.\pkuvpn.ps1 -Client Gui
# Optional: use another saved profile
.\pkuvpn.ps1 -Client Gui -Profile 'PKU VPN'
```

The launcher connects using `--server <profile name>`. This interface was checked against upstream source, but not the 1.6.2 installer reported in [issue #4](https://github.com/PKUfudawei/pkuvpn/issues/4).

### OpenConnect CLI

Install a Windows OpenConnect CLI distribution supporting `pulse`, with its tunnel drivers and routing scripts. Run in an administrator PowerShell:

```powershell
.\pkuvpn.ps1 -Client Cli
# Optional: specify your username
.\pkuvpn.ps1 -Client Cli -Username YOUR_PKU_ID
```

Follow login prompts; press `Ctrl+C` to disconnect. The launcher does not install drivers, store passwords, or elevate privileges automatically.

Running `.\pkuvpn.ps1` alone prefers CLI and uses GUI if CLI is not found; connection failures do not trigger fallback. `-Username` is CLI-only; `-Profile` is GUI-only.

<details>
<summary>Client discovery and troubleshooting</summary>

- **Client not found:** the launcher searches PATH and the `OpenConnect` / `OpenConnect-GUI` directories under Program Files. For other locations, specify both the client type and path:

  ```powershell
  .\pkuvpn.ps1 -Client Gui -ExecutablePath 'D:\VPN\openconnect-gui.exe'
  .\pkuvpn.ps1 -Client Cli -ExecutablePath 'D:\VPN\openconnect.exe'
  ```

- **GUI does not connect or reports an unknown option:** confirm the profile is saved and the client supports Pulse and `--server`. Some versions ignore new requests while already running; exit and retry, or connect manually in the GUI. Closing PowerShell does not disconnect the GUI VPN.
- **Script blocked:** inspect the downloaded file before using `Unblock-File .\pkuvpn.ps1` to remove the download mark. Follow your machine or organization's policy for other execution-policy restrictions.
- **WSL:** follow the Linux instructions, but Windows applications will not necessarily use that VPN.

You can also use the [official PKU VPN client](https://its.pku.edu.cn/service_1_vpn_client.jsp) directly.

</details>

## Accessing campus resources

Once connected, run `ssh your_username@your_lab_server` or use the same destination in VS Code Remote - SSH. Access depends on VPN routes and account permissions. The scripts do not configure proxies such as Clash; configure traffic rules separately when using a proxy or TUN mode alongside the VPN.

## References

- [PKU VPN service introduction](https://its.pku.edu.cn/service_1_vpn.jsp)
- [PKU VPN client installation](https://its.pku.edu.cn/service_1_vpn_client.jsp)
- [OpenConnect documentation](https://www.infradead.org/openconnect/)

## License

[MIT](LICENSE)
