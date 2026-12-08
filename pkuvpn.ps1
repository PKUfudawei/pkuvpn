#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Auto', 'Cli', 'Gui')]
    [string]$Client = 'Auto',
    [string]$ExecutablePath,
    [ValidateNotNullOrEmpty()]
    [string]$Profile = 'PKU',
    [string]$Username
)

$ErrorActionPreference = 'Stop'
$executable = $null

function Find-VpnClient([string]$Name) {
    $command = Get-Command "$Name.exe" -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($command) { return $command.Source }

    foreach ($root in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if (-not $root) { continue }
        foreach ($folder in @('OpenConnect', 'OpenConnect-GUI')) {
            $candidate = Join-Path $root "$folder\$Name.exe"
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
        }
    }
}

try {
    if ($ExecutablePath) {
        if ($Client -eq 'Auto') {
            throw 'Specify -Client Cli or -Client Gui when using -ExecutablePath.'
        }
        $executable = (Resolve-Path -LiteralPath $ExecutablePath).ProviderPath
        if (-not (Test-Path -LiteralPath $executable -PathType Leaf)) {
            throw 'ExecutablePath must point to a client executable.'
        }
    } else {
        if ($Client -in @('Auto', 'Cli')) {
            $executable = Find-VpnClient 'openconnect'
            if ($executable) { $Client = 'Cli' }
        }
        if (-not $executable -and $Client -in @('Auto', 'Gui')) {
            $executable = Find-VpnClient 'openconnect-gui'
            if ($executable) { $Client = 'Gui' }
        }
        if (-not $executable) {
            throw 'Client not found. Install OpenConnect CLI or GUI, or specify -Client and -ExecutablePath. See README.md.'
        }
    }

    if ($Client -eq 'Gui') {
        if ($Username) { throw '-Username is only supported with -Client Cli. Configure GUI credentials in the GUI.' }
        # --server refers to a saved profile name, not a VPN URL.
        $clientArguments = @('--server', $Profile)
        Write-Host "Connecting GUI profile '$Profile'. Complete login and disconnect in the GUI."
    } else {
        if ($PSBoundParameters.ContainsKey('Profile')) {
            throw '-Profile is only supported with -Client Gui.'
        }
        $clientArguments = @('--protocol=pulse')
        if ($Username) { $clientArguments += @('--user', $Username) }
        $clientArguments += 'https://vpn.pku.edu.cn'
        Write-Host 'Connecting with OpenConnect CLI. Administrator privileges and VPN drivers may be required.'
    }

    $LASTEXITCODE = 0
    & $executable @clientArguments
    if ($null -ne $LASTEXITCODE) { exit $LASTEXITCODE }
} catch {
    Write-Error $_ -ErrorAction Continue
    exit 1
}
