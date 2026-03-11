# Requires running in an Admin PowerShell window

$installCppTooling = if ([string]::IsNullOrWhiteSpace($env:INSTALL_CPP_TOOLING)) { "1" } else { $env:INSTALL_CPP_TOOLING }
$installCppDbg = if ([string]::IsNullOrWhiteSpace($env:INSTALL_CPPDBG)) { "1" } else { $env:INSTALL_CPPDBG }

$packages = @("neovim", "git", "tmux", "nodejs")
if ($installCppTooling -eq "1") {
    $packages += @("llvm", "cmake")
}

Write-Output "Installing dependencies with Chocolatey..."
choco install @packages -y

# Create symlink (adjust paths if needed)
$source = "$PWD"
$dest = "$env:LOCALAPPDATA\nvim"

if (Test-Path $dest) {
    Remove-Item $dest -Recurse -Force
}

New-Item -ItemType SymbolicLink -Path $dest -Target $source

# Bootstrap lazy.nvim
$lazyPath = "$env:LOCALAPPDATA\nvim-data\lazy\lazy.nvim"
if (-Not (Test-Path $lazyPath)) {
    git clone https://github.com/folke/lazy.nvim $lazyPath
}

function Get-SemVer($Text) {
    if ($Text -match '(\d+\.\d+\.\d+)') {
        return $Matches[1]
    }
    return $null
}

function Resolve-TargetVersion($PackageName, $RequestedVersion) {
    if ([string]::IsNullOrWhiteSpace($RequestedVersion)) {
        return $null
    }
    if ($RequestedVersion -eq "latest") {
        return (npm view $PackageName version).Trim()
    }
    return $RequestedVersion
}

function Install-Or-UpgradeCli($BinaryName, $PackageName, $InstallFlag, $ForceFlag, $RequestedMinVersion) {
    if ($InstallFlag -eq "0") {
        return
    }

    $targetVersion = Resolve-TargetVersion $PackageName $RequestedMinVersion
    $existing = Get-Command $BinaryName -ErrorAction SilentlyContinue

    if ($existing -and $ForceFlag -ne "1") {
        $installedOutput = & $BinaryName --version 2>$null
        $installedVersion = Get-SemVer $installedOutput

        if (-not $targetVersion) {
            Write-Output "$BinaryName already exists at $($existing.Source). Skipping install."
            return
        }

        if ($installedVersion) {
            $installedSemver = [version]$installedVersion
            $targetSemver = [version]$targetVersion
            if ($installedSemver -ge $targetSemver) {
                Write-Output "$BinaryName $installedVersion already satisfies required version $targetVersion. Skipping install."
                return
            }
            Write-Output "$BinaryName $installedVersion is below required version $targetVersion. Upgrading."
        } else {
            Write-Output "$BinaryName exists at $($existing.Source), but version could not be parsed. Skipping install."
            return
        }
    }

    if ($targetVersion) {
        npm install -g "$PackageName@$targetVersion"
    } else {
        npm install -g $PackageName
    }
}

Install-Or-UpgradeCli "codex" "@openai/codex" $env:INSTALL_CODEX $env:FORCE_INSTALL_CODEX ${env:MIN_CODEX_VERSION}
Install-Or-UpgradeCli "opencode" "opencode-ai" $env:INSTALL_OPENCODE $env:FORCE_INSTALL_OPENCODE ${env:MIN_OPENCODE_VERSION}

if ($installCppDbg -eq "1") {
    $vsCodeCli = Get-Command code -ErrorAction SilentlyContinue
    if (-not $vsCodeCli) {
        $vsCodeCli = Get-Command code-insiders -ErrorAction SilentlyContinue
    }

    if ($vsCodeCli) {
        & $vsCodeCli.Source --install-extension ms-vscode.cpptools --force
    } else {
        Write-Output "VS Code CLI not found. Skipping ms-vscode.cpptools install; OpenDebugAD7 will remain unavailable until the extension is installed."
    }
}

Write-Output "Setup complete. Run 'nvim' from a new terminal. The tmux workspace launcher is only installed on Unix-like systems."
