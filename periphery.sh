#!/bin/bash
export PATH=/opt/homebrew/bin:/usr/local/bin:$PATH

minSupportedVersion="3.0.0"

if ! which periphery >/dev/null; then
    echo "Couldn't find Periphery. Use Homebrew to install it."
    exit 1
fi

installedVersion=$(periphery version)
if ! printf "%s\n%s" "$minSupportedVersion" "$installedVersion" | sort -V | head -n 1 | grep -q "$minSupportedVersion"; then
    echo "Periphery's version should be greater than $minSupportedVersion."
    exit 1
fi

cd "$PROJECT_DIR"

# `--no-superfluous-ignore-comments` should be removed once the issue https://github.com/peripheryapp/periphery/issues/1081 is fixed
periphery scan \
    --no-superfluous-ignore-comments \
    --project Journal.xcodeproj \
    --schemes Journal ShareExtension \
    --format xcode | tee periphery_results.txt
