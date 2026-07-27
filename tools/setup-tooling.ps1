<#
.SYNOPSIS
  Bootstraps the tooling this template needs: Python -> uv -> Graphify, plus a
  best-effort Obsidian desktop install. Idempotent -- safe to re-run; every step
  is skipped if already satisfied.

.NOTES
  Used by the setup-tooling skill (.cursor/skills, .claude/skills). Run this
  script directly, or ask the agent to "set up tooling" / "bootstrap graphify".
#>

$ErrorActionPreference = "Continue"

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "    OK: $msg" -ForegroundColor Green }
function Write-Skip($msg) { Write-Host "    skip: $msg" -ForegroundColor DarkGray }
function Write-Warn2($msg) { Write-Host "    warn: $msg" -ForegroundColor Yellow }

# 1. Python -------------------------------------------------------------------
Write-Step "Checking Python"
$python = Get-Command python -ErrorAction SilentlyContinue
if (-not $python) { $python = Get-Command python3 -ErrorAction SilentlyContinue }

if ($python) {
    Write-Ok (& $python.Source --version 2>&1)
} else {
    Write-Step "Python not found -- installing via winget"
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if ($winget) {
        winget install --id Python.Python.3.12 -e --source winget --accept-package-agreements --accept-source-agreements
        Write-Ok "Python install attempted via winget. Open a new shell if 'python' still isn't found (PATH refresh)."
    } else {
        Write-Warn2 "winget not available. Install Python manually from https://python.org/downloads/ then re-run this script."
        exit 1
    }
}

# 2. uv (isolated tool installer/runner) --------------------------------------
Write-Step "Checking uv"
$uv = Get-Command uv -ErrorAction SilentlyContinue
if ($uv) {
    Write-Ok (& $uv.Source --version 2>&1)
} else {
    Write-Step "uv not found -- installing via the official installer"
    try {
        Invoke-RestMethod https://astral.sh/uv/install.ps1 | Invoke-Expression
        # uv installs to ~/.local/bin (or %USERPROFILE%\.local\bin) -- add to PATH for this session.
        $uvBin = Join-Path $env:USERPROFILE ".local\bin"
        if (Test-Path $uvBin) { $env:PATH = "$uvBin;$env:PATH" }
        Write-Ok "uv installed. New shells will pick it up automatically; this session's PATH was patched."
    } catch {
        Write-Warn2 "Automatic uv install failed: $($_.Exception.Message)"
        Write-Warn2 "Install manually: https://docs.astral.sh/uv/getting-started/installation/"
        exit 1
    }
}

# 3. Graphify -------------------------------------------------------------------
Write-Step "Checking graphify"
$graphify = Get-Command graphify -ErrorAction SilentlyContinue
if ($graphify) {
    Write-Ok (& $graphify.Source --version 2>&1)
} else {
    Write-Step "graphify not found -- installing via 'uv tool install graphifyy'"
    uv tool install graphifyy
    if ($LASTEXITCODE -eq 0) {
        Write-Ok "graphify installed."
    } else {
        Write-Warn2 "uv tool install graphifyy failed (exit $LASTEXITCODE). See https://github.com/safishamsi/graphify"
    }
}

# 4. Graphify's own agent skill (query/update/explain/path workflow) -----------
Write-Step "Installing Graphify's bundled skill for Cursor and Claude Code"
if (Get-Command graphify -ErrorAction SilentlyContinue) {
    graphify install --platform cursor
    graphify install --platform claude
    Write-Ok "Graphify skill installed for both platforms (safe to re-run; it self-repairs/updates)."
} else {
    Write-Warn2 "Skipped -- graphify CLI isn't available yet."
}

# 5. Obsidian (best-effort -- GUI app, optional) ---------------------------------
Write-Step "Checking Obsidian (optional, used for the human-facing Vault)"
$obsidianInstalled = (Get-ChildItem "$env:LOCALAPPDATA\Obsidian" -ErrorAction SilentlyContinue) -ne $null
if ($obsidianInstalled) {
    Write-Ok "Obsidian already installed."
} else {
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if ($winget) {
        Write-Step "Installing Obsidian via winget (best-effort; skip if it fails)"
        winget install --id Obsidian.Obsidian -e --source winget --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -eq 0) { Write-Ok "Obsidian installed." }
        else { Write-Warn2 "Obsidian install skipped/failed -- download manually from https://obsidian.md if you want it." }
    } else {
        Write-Warn2 "winget not available -- download Obsidian manually from https://obsidian.md if you want it."
    }
}

Write-Step "Done. Summary:"
Write-Host "  python:   $(if (Get-Command python -ErrorAction SilentlyContinue) {'present'} else {'MISSING'})"
Write-Host "  uv:       $(if (Get-Command uv -ErrorAction SilentlyContinue) {'present'} else {'MISSING'})"
Write-Host "  graphify: $(if (Get-Command graphify -ErrorAction SilentlyContinue) {'present'} else {'MISSING'})"
Write-Host "  obsidian: $(if ($obsidianInstalled) {'present'} else {'not confirmed (optional)'})"
