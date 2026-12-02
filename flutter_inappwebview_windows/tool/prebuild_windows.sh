#!/usr/bin/env bash
# Rebuild the x64 plugin using its Flutter example on Windows.
# Requires Flutter, Visual Studio with the C++ workload, and NuGet on PATH.
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "$0")/.." && pwd)"
EXAMPLE_DIR="$PLUGIN_DIR/example"
BUILD_DIR="$EXAMPLE_DIR/build/windows/x64"
PLUGIN_OUTPUT="$BUILD_DIR/plugins/flutter_inappwebview_windows/Release"
RUNNER_OUTPUT="$BUILD_DIR/runner/Release"
PREBUILT_DIR="$PLUGIN_DIR/windows/prebuilt/x64/Release"
PLUGIN_NAME="flutter_inappwebview_windows_plugin"

(
    cd "$EXAMPLE_DIR"
    FLUTTER_INAPPWEBVIEW_WINDOWS_FROM_SOURCE=1 flutter build windows --release
)

required_files=(
    "$PLUGIN_OUTPUT/$PLUGIN_NAME.dll"
    "$PLUGIN_OUTPUT/$PLUGIN_NAME.lib"
    "$RUNNER_OUTPUT/WebView2Loader.dll"
    "$RUNNER_OUTPUT/WebView2-LICENSE.txt"
    "$RUNNER_OUTPUT/WebView2-NOTICE.txt"
)
for path in "${required_files[@]}"; do
    if [[ ! -f "$path" ]]; then
        echo "Missing x64 release artifact: $path" >&2
        exit 1
    fi
done

mkdir -p "$PREBUILT_DIR"
cp -f "${required_files[@]}" "$PREBUILT_DIR/"
for extension in exp pdb; do
    if [[ -f "$PLUGIN_OUTPUT/$PLUGIN_NAME.$extension" ]]; then
        cp -f "$PLUGIN_OUTPUT/$PLUGIN_NAME.$extension" "$PREBUILT_DIR/"
    fi
done
printf 'Updated Windows artifacts in %s\n' "$PREBUILT_DIR"
