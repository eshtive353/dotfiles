#!/usr/bin/env bash
# macOS System Preferences defaults
# Run once on a new machine, then restart.

set -euo pipefail

# Close System Preferences to prevent override
osascript -e 'tell application "System Preferences" to quit' 2>/dev/null || true

echo "Applying macOS defaults..."

# ─── Finder ───────────────────────────────────────────────────────────────────
defaults write com.apple.finder AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"  # Search current folder by default
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# ─── Dock ─────────────────────────────────────────────────────────────────────
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock tilesize -int 48

# ─── Keyboard ─────────────────────────────────────────────────────────────────
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# ─── Trackpad ─────────────────────────────────────────────────────────────────
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true

# ─── Screenshots ──────────────────────────────────────────────────────────────
mkdir -p "$HOME/screenshots"
defaults write com.apple.screencapture location -string "$HOME/screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# ─── Safari (development features) ───────────────────────────────────────────
# Note: On modern macOS, Safari preferences live in a sandboxed container.
# These writes may fail silently — enable the Develop menu manually via
# Safari > Settings > Advanced > "Show features for web developers".
defaults write com.apple.Safari IncludeDevelopMenu -bool true 2>/dev/null || true
defaults write com.apple.Safari WebKitDeveloperExtrasEnabledPreferenceKey -bool true 2>/dev/null || true

# ─── Activity Monitor ────────────────────────────────────────────────────────
defaults write com.apple.ActivityMonitor ShowCategory -int 0  # Show all processes

# ─── Misc ─────────────────────────────────────────────────────────────────────
# Disable the "Are you sure you want to open this application?" dialog
defaults write com.apple.LaunchServices LSQuarantine -bool false

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Restart affected applications
for app in "Finder" "Dock" "SystemUIServer" "Safari"; do
  killall "${app}" &>/dev/null || true
done

echo "macOS defaults applied. Some changes require a logout/restart."
