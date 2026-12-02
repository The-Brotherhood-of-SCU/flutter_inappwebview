$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$releaseDir = Join-Path $repoRoot 'flutter_inappwebview_windows/example/build/windows/x64/runner/Release'
$exeName = 'flutter_inappwebview_windows_example.exe'
$requiredFiles = @(
    $exeName
    'flutter_inappwebview_windows_plugin.dll'
    'WebView2Loader.dll'
    'WebView2-LICENSE.txt'
    'WebView2-NOTICE.txt'
)
foreach ($file in $requiredFiles) {
    $path = Join-Path $releaseDir $file
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Missing release file $path"
    }
}

$tempDir = $env:RUNNER_TEMP
if (-not $tempDir) {
    $tempDir = [System.IO.Path]::GetTempPath()
}
$probeDir = Join-Path $tempDir "inappwebview-windows-$([guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path $probeDir | Out-Null

$markers = @('primary-ready', 'secondary-ready', 'secondary-closed', 'primary-survived')
$stderrLog = Join-Path $probeDir 'stderr.log'
$stdoutLog = Join-Path $probeDir 'stdout.log'
$previousProbeDir = $env:INAPPWEBVIEW_WINDOWS_PROBE_DIR
$process = $null
$passed = $false
try {
    $env:INAPPWEBVIEW_WINDOWS_PROBE_DIR = $probeDir
    $process = Start-Process -FilePath (Join-Path $releaseDir $exeName) `
        -WorkingDirectory $releaseDir -PassThru `
        -RedirectStandardError $stderrLog -RedirectStandardOutput $stdoutLog

    if (-not $process.WaitForExit(90000)) {
        throw 'Windows WebView smoke test timed out after 90 seconds.'
    }
    if ($process.ExitCode -ne 0) {
        throw "Windows WebView smoke test exited with code $($process.ExitCode)."
    }
    foreach ($marker in $markers) {
        if (-not (Test-Path -LiteralPath (Join-Path $probeDir $marker) -PathType Leaf)) {
            throw "Windows WebView smoke test did not produce marker $marker."
        }
    }

    $passed = $true
    Write-Host "Windows WebView smoke test passed ($($markers -join ', '))."
} finally {
    $env:INAPPWEBVIEW_WINDOWS_PROBE_DIR = $previousProbeDir
    if ($null -ne $process) {
        if (-not $process.HasExited) {
            Stop-Process -InputObject $process -Force -ErrorAction SilentlyContinue
            [void]$process.WaitForExit(5000)
        }
        $process.Dispose()
    }
    if (-not $passed) {
        Write-Host "Windows WebView smoke test diagnostics from $probeDir"
        Get-ChildItem -LiteralPath $probeDir -File | ForEach-Object {
            Write-Host "--- $($_.Name) ---"
            Get-Content -LiteralPath $_.FullName -Tail 100
        }
    }
}
