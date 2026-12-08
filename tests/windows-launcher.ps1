# Run with Windows PowerShell 5.1. The fake client never connects to a VPN.
$ErrorActionPreference = 'Stop'
$launcher = Join-Path (Split-Path $PSScriptRoot -Parent) 'pkuvpn.ps1'
$engine = Join-Path $PSHOME 'powershell.exe'
$temporary = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$originalPath = $env:PATH
$originalProgramFiles = $env:ProgramFiles
$originalProgramFilesX86 = ${env:ProgramFiles(x86)}
$originalOutput = $env:PKUVPN_TEST_OUTPUT
$passed = 0

function Check-Launch {
    param([string]$Name, [string[]]$Options, [int]$Code, [string[]]$Expected)
    Remove-Item -LiteralPath $env:PKUVPN_TEST_OUTPUT -ErrorAction SilentlyContinue
    # Windows PowerShell treats captured native stderr as ErrorRecords.
    # Expected launcher errors must be checked by exit code, not abort the test.
    $ErrorActionPreference = 'Continue'
    $output = & $engine -NoProfile -ExecutionPolicy Bypass -File $launcher @Options 2>&1
    $ErrorActionPreference = 'Stop'
    if ($LASTEXITCODE -ne $Code) { throw "${Name}: unexpected exit code $LASTEXITCODE; $output" }
    if ($null -ne $Expected) {
        $actual = @(Get-Content -LiteralPath $env:PKUVPN_TEST_OUTPUT)
        if ($actual.Count -ne $Expected.Count) {
            throw "${Name}: expected $($Expected.Count) arguments, got $($actual.Count): $actual"
        }
        for ($index = 0; $index -lt $Expected.Count; $index++) {
            if ($actual[$index] -cne $Expected[$index]) {
                throw "${Name}: argument ${index}: expected '$($Expected[$index])', got '$($actual[$index])'"
            }
        }
    } elseif (Test-Path -LiteralPath $env:PKUVPN_TEST_OUTPUT) {
        throw "${Name}: client should not have started"
    }
    $script:passed++
    Write-Host "PASS: $Name"
}

try {
    New-Item -ItemType Directory -Path $temporary | Out-Null
    $stub = Join-Path $temporary 'fake client.exe'
    Add-Type -TypeDefinition @'
using System;
using System.IO;
public class FakeVpnClient {
    public static int Main(string[] args) {
        File.WriteAllLines(Environment.GetEnvironmentVariable("PKUVPN_TEST_OUTPUT"), args);
        return 23;
    }
}
'@ -OutputAssembly $stub -OutputType ConsoleApplication
    $env:PKUVPN_TEST_OUTPUT = Join-Path $temporary 'arguments.txt'
    $env:PATH = $temporary
    $env:ProgramFiles = Join-Path $temporary 'Program Files'
    ${env:ProgramFiles(x86)} = Join-Path $temporary 'Program Files (x86)'
    Check-Launch -Name 'Missing client' -Code 1
    Check-Launch -Name 'Explicit path requires client type' -Options @('-ExecutablePath', $stub) -Code 1
    Check-Launch -Name 'Missing explicit path' -Options @('-Client', 'Cli', '-ExecutablePath', "$temporary\missing.exe") -Code 1
    Check-Launch -Name 'CLI path and username with spaces; exit code' -Options @('-Client', 'Cli', '-ExecutablePath', $stub, '-Username', 'test user') -Code 23 -Expected @('--protocol=pulse', '--user', 'test user', 'https://vpn.pku.edu.cn')
    Check-Launch -Name 'GUI profile with spaces; exit code' -Options @('-Client', 'Gui', '-ExecutablePath', $stub, '-Profile', 'PKU VPN') -Code 23 -Expected @('--server', 'PKU VPN')
    Check-Launch -Name 'Reject GUI username' -Options @('-Client', 'Gui', '-ExecutablePath', $stub, '-Username', 'test') -Code 1
    Check-Launch -Name 'Reject CLI profile' -Options @('-Client', 'Cli', '-ExecutablePath', $stub, '-Profile', 'PKU') -Code 1
    Copy-Item $stub (Join-Path $temporary 'openconnect-gui.exe')
    Check-Launch -Name 'Auto GUI from PATH' -Code 23 -Expected @('--server', 'PKU')
    Check-Launch -Name 'Explicit CLI does not fall back' -Options @('-Client', 'Cli') -Code 1
    Copy-Item $stub (Join-Path $temporary 'openconnect.exe')
    Check-Launch -Name 'Auto prefers CLI' -Code 23 -Expected @('--protocol=pulse', 'https://vpn.pku.edu.cn')
    Check-Launch -Name 'Explicit GUI overrides CLI' -Options @('-Client', 'Gui') -Code 23 -Expected @('--server', 'PKU')
    Remove-Item (Join-Path $temporary 'openconnect.exe'), (Join-Path $temporary 'openconnect-gui.exe')
    $install = Join-Path ${env:ProgramFiles(x86)} 'OpenConnect-GUI'
    New-Item -ItemType Directory -Path $install -Force | Out-Null
    Copy-Item $stub (Join-Path $install 'openconnect-gui.exe')
    Check-Launch -Name 'Program Files x86 discovery' -Code 23 -Expected @('--server', 'PKU')
    Write-Host "$passed tests passed. No VPN connection attempted."
} finally {
    $env:PATH = $originalPath
    $env:ProgramFiles = $originalProgramFiles
    ${env:ProgramFiles(x86)} = $originalProgramFilesX86
    $env:PKUVPN_TEST_OUTPUT = $originalOutput
    Remove-Item -LiteralPath $temporary -Recurse -Force -ErrorAction SilentlyContinue
}

exit 0
