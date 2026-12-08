# Peking University VPN CLI

[中文](README.md) | **English**

Connect to the PKU campus network with OpenConnect to access internal resources, SSH, and VS Code Remote - SSH.

## Installation

Install OpenConnect on macOS / Linux; for Windows, see the Windows usage section below:

```bash
# macOS (Homebrew)
brew install openconnect

# Debian / Ubuntu
sudo apt update && sudo apt install openconnect

# Fedora
sudo dnf install openconnect
```

Download the script:

```bash
git clone https://github.com/PKUfudawei/pkuvpn.git
cd pkuvpn
```

Windows users can install [OpenConnect GUI](https://github.com/openconnect/openconnect-gui/releases) or a Windows OpenConnect CLI distribution. The [official PKU VPN client](https://its.pku.edu.cn/service_1_vpn_client.jsp) is another option.

## macOS / Linux usage

```bash
./pkuvpn.sh
```

Enter your local sudo password (if requested), PKU username, and PKU password when prompted, and complete any verification required by the server. Password input is usually hidden. No passwords need to be stored in the script, and no separate first-time connection is required.

Keep the terminal running and press `Ctrl+C` to disconnect. You can pass OpenConnect options, for example to specify your username:

```bash
./pkuvpn.sh --user YOUR_PKU_ID
```

Once connected, access internal resources, for example:

```bash
ssh your_username@your_lab_server
```

Use the same SSH destination in VS Code Remote - SSH. Access depends on the routes provided by the VPN and your account permissions. The script does not configure Clash or other proxies; routing and traffic rules must be configured separately when using a proxy or TUN mode alongside it.

## Windows usage (pending live testing)

Run in PowerShell 5.1 or later:

```powershell
.\pkuvpn.ps1
```

The launcher searches PATH and the `OpenConnect` / `OpenConnect-GUI` directories under Program Files. It prefers CLI and uses GUI if CLI is not found. Select explicitly with `-Client Cli` or `-Client Gui`. A connection failure does not trigger fallback to another client.

### OpenConnect GUI

First create and save a profile in the GUI:

- Name: `PKU` (or specify another name with `-Profile`).
- Gateway: `https://vpn.pku.edu.cn`.
- Protocol: Pulse / Juniper Pulse (`pulse`). If unavailable, install a version supporting this protocol.

Exit any existing GUI instance, then run:

```powershell
.\pkuvpn.ps1 -Client Gui
# Custom profile name or installation path
.\pkuvpn.ps1 -Client Gui -Profile 'PKU VPN' -ExecutablePath 'D:\VPN\openconnect-gui.exe'
```

The launcher uses the GUI's `--server <profile name>` interface, rather than passing CLI `--protocol` arguments. Complete authentication and disconnect in the GUI; closing PowerShell does not disconnect the GUI VPN. Create the profile first if it does not exist. Some versions may ignore a new auto-connect request while the GUI is already running; exit and retry.

This interface was checked against upstream source, but not the 1.6.2 installer reported in issue #4. If you receive `unknown option`, check your client version or connect manually in the GUI.

### OpenConnect CLI

Run in an administrator PowerShell (requires a Windows CLI distribution supporting `pulse`, along with its tunnel drivers and routing scripts):

```powershell
.\pkuvpn.ps1 -Client Cli -Username YOUR_PKU_ID
# If not on PATH or in a default installation directory
.\pkuvpn.ps1 -Client Cli -ExecutablePath 'D:\VPN\openconnect.exe'
```

Follow login prompts and press `Ctrl+C` to disconnect. `-Username` is CLI-only; `-Profile` is GUI-only. The launcher does not install drivers, store passwords, or elevate privileges automatically.

If PowerShell blocks a downloaded script, inspect its contents before using `Unblock-File .\pkuvpn.ps1` to remove the download mark. Follow your machine or organization's policy for other execution-policy restrictions.

Client selection and argument forwarding can be tested automatically; VPN authentication, drivers, and routing still require live Windows testing. Running the Linux script in WSL does not imply that Windows applications will use the VPN.

## Optional shortcut (macOS / Linux)

Add the following to `~/.zshrc` or `~/.bashrc`, replacing the path with the repository’s actual absolute path:

```bash
alias pkuvpn='"/absolute/path/to/pkuvpn/pkuvpn.sh"'
```

Open a new terminal, or run `source ~/.zshrc` / `source ~/.bashrc`, then connect with `pkuvpn`.

## References

- [PKU VPN service introduction](https://its.pku.edu.cn/service_1_vpn.jsp)
- [PKU VPN client installation](https://its.pku.edu.cn/service_1_vpn_client.jsp)
- [OpenConnect documentation](https://www.infradead.org/openconnect/)

## License

[MIT](LICENSE)
