<#
.SYNOPSIS
    Rebuild the x64 plugin using its Flutter example on Windows.
.NOTES
    Requires Flutter, Visual Studio with the C++ workload, and NuGet on PATH.
#>
$ErrorActionPreference = 'Stop'

$pluginDir = Resolve-Path "$PSScriptRoot/.."
$exampleDir = Join-Path $pluginDir 'example'
$buildDir = Join-Path $exampleDir 'build/windows/x64'
$pluginOutput = Join-Path $buildDir 'plugins/flutter_inappwebview_windows/Release'
$runnerOutput = Join-Path $buildDir 'runner/Release'
$prebuiltDir = Join-Path $pluginDir 'windows/prebuilt/x64/Release'
$pluginName = 'flutter_inappwebview_windows_plugin'

$previousFromSource = $env:FLUTTER_INAPPWEBVIEW_WINDOWS_FROM_SOURCE
Push-Location $exampleDir
try {
    $env:FLUTTER_INAPPWEBVIEW_WINDOWS_FROM_SOURCE = '1'
    flutter build windows --release
    if ($LASTEXITCODE -ne 0) { throw "Flutter build failed (exit $LASTEXITCODE)" }
} finally {
    $env:FLUTTER_INAPPWEBVIEW_WINDOWS_FROM_SOURCE = $previousFromSource
    Pop-Location
}

$requiredFiles = @(
    (Join-Path $pluginOutput "$pluginName.dll")
    (Join-Path $pluginOutput "$pluginName.lib")
    (Join-Path $runnerOutput 'WebView2Loader.dll')
    (Join-Path $runnerOutput 'WebView2-LICENSE.txt')
    (Join-Path $runnerOutput 'WebView2-NOTICE.txt')
)
foreach ($path in $requiredFiles) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "Missing x64 release artifact: $path"
    }
}

New-Item -ItemType Directory -Force -Path $prebuiltDir | Out-Null
Copy-Item -Force -LiteralPath $requiredFiles -Destination $prebuiltDir
foreach ($extension in @('exp', 'pdb')) {
    $path = Join-Path $pluginOutput "$pluginName.$extension"
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        Copy-Item -Force -LiteralPath $path -Destination $prebuiltDir
    }
}
Write-Host "Updated Windows artifacts in $prebuiltDir"
