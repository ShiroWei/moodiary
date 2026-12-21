$ErrorActionPreference = 'Stop'
if ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne 'X64') {
    throw 'Build this Windows x64 bundle on a Windows x64 host.'
}

function Invoke-Checked {
    param([string]$Executable, [string[]]$Arguments)
    & $Executable @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Executable exited with code $LASTEXITCODE" }
}

$repo = Split-Path -Parent $PSScriptRoot
$dependency = Join-Path $repo '.local_deps/sqlite3_simple_preview'
$patch = Join-Path $PSScriptRoot 'sqlite3-simple-windows.patch'
$revision = '2d4c9d602cf19e3b0e91af96a348af4af5b2879d'
$override = Join-Path $repo 'pubspec_overrides.yaml'
$lockfile = Join-Path $repo 'pubspec.lock'
$overrideBackup = if (Test-Path -LiteralPath $override) {
    [IO.File]::ReadAllBytes($override)
}
$lockfileBackup = [IO.File]::ReadAllBytes($lockfile)

Push-Location $repo
try {
    if (!(Test-Path -LiteralPath $dependency)) {
        New-Item -ItemType Directory -Force (Split-Path -Parent $dependency) | Out-Null
        Invoke-Checked git @('clone', 'https://github.com/ZhuJHua/sqlite3_simple.git', $dependency)
        Invoke-Checked git @('-C', $dependency, 'checkout', '--detach', $revision)
    }
    if ((git -C $dependency rev-parse HEAD) -ne $revision) {
        throw 'The local SQLite preview dependency is at an unexpected revision.'
    }
    git -C $dependency apply --reverse --check $patch 2>$null
    if ($LASTEXITCODE -ne 0) {
        Invoke-Checked git @('-C', $dependency, 'apply', '--check', $patch)
        Invoke-Checked git @('-C', $dependency, 'apply', $patch)
    }
    [IO.File]::WriteAllText($override, "dependency_overrides:`n  sqlite3_simple:`n    path: .local_deps/sqlite3_simple_preview`n")
    Invoke-Checked flutter @('pub', 'get', '--directory', 'mobile')
    Invoke-Checked dart @('mobile/hook/build.dart', '--generate-license-manifest')
    Set-Location (Join-Path $repo 'mobile')
    Invoke-Checked flutter @('build', 'windows', '--release', '--no-pub')
} finally {
    [IO.File]::WriteAllBytes($lockfile, $lockfileBackup)
    if ($null -ne $overrideBackup) {
        [IO.File]::WriteAllBytes($override, $overrideBackup)
    } elseif (Test-Path -LiteralPath $override) {
        Remove-Item -LiteralPath $override
    }
    Pop-Location
}
