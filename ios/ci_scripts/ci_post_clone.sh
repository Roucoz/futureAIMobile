#!/bin/sh
# Xcode Cloud — runs after the repository is cloned.
# Installs Node + JS dependencies + CocoaPods so a React Native project can build.
set -e

REPO_ROOT="${CI_PRIMARY_REPOSITORY_PATH:-$(cd "$(dirname "$0")/../.." && pwd)}"
echo "Repository root: $REPO_ROOT"
cd "$REPO_ROOT"

# Make Homebrew available regardless of how the image sets PATH.
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# --- Node / JS dependencies -------------------------------------------------
if ! command -v node >/dev/null 2>&1; then
  echo "Node not found — installing via Homebrew…"
  brew install node
fi
node -v
npm -v

echo "Installing JS dependencies…"
npm ci --no-audit --no-fund

# --- CocoaPods --------------------------------------------------------------
# React Native 0.85 requires CocoaPods >= 1.16: older versions derive module
# names from `header_dir`, so React-RuntimeCore and React-jsitooling both emit
# `module react_runtime` and the build fails with "Redefinition of module".
# Homebrew's CocoaPods ships its own Ruby, which avoids Xcode Cloud's system
# Ruby (2.6) not having the Bundler version pinned in Gemfile.lock.
if ! command -v pod >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "Installing CocoaPods via Homebrew…"
    brew install cocoapods
  else
    echo "Homebrew unavailable — falling back to the Bundler pinned in Gemfile.lock…"
    BUNDLER_VERSION="$(awk '/BUNDLED WITH/ { getline; gsub(/ /, ""); print }' "$REPO_ROOT/Gemfile.lock")"
    gem install bundler -v "$BUNDLER_VERSION" --user-install
    export PATH="$(ruby -e 'print Gem.user_dir')/bin:$PATH"
    bundle config set --local path 'vendor/bundle'
    bundle install
  fi
fi

POD_VERSION="$(pod --version 2>/dev/null || echo 0)"
POD_MAJOR="$(echo "$POD_VERSION" | cut -d. -f1)"
POD_MINOR="$(echo "$POD_VERSION" | cut -d. -f2)"
echo "CocoaPods version: $POD_VERSION"
if [ "${POD_MAJOR:-0}" -lt 1 ] || { [ "${POD_MAJOR:-0}" -eq 1 ] && [ "${POD_MINOR:-0}" -lt 16 ]; }; then
  echo "⚠ CocoaPods $POD_VERSION is too old for React Native 0.85 (need >= 1.16) — upgrading…"
  brew upgrade cocoapods || brew install cocoapods
  echo "CocoaPods version after upgrade: $(pod --version)"
fi
pod --version

echo "Installing CocoaPods dependencies…"
cd "$REPO_ROOT/ios"
pod install --repo-update

echo "✅ Post-clone setup complete"
