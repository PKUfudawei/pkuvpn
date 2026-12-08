# Peking University VPN CLI

[中文](README.md) | **English**

Connect to the PKU campus network with OpenConnect to access internal resources, SSH, and VS Code Remote - SSH.

## Installation

Requires macOS or Linux and OpenConnect:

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

Windows users can use [OpenConnect GUI](https://github.com/openconnect/openconnect-gui/releases) independently of this script. Running the script in WSL does not imply that Windows applications will use the VPN.

## Usage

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

## Optional shortcut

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
