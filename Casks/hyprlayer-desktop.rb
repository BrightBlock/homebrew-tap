cask "hyprlayer-desktop" do
  version "0.9.4"
  sha256 "d2fd17ebc54e74523263e15341977cccdb70842949d6499153bc17701b7d6691"

  url "https://github.com/BrightBlock/hyprlayer-app/releases/download/v#{version}/Hyprlayer_#{version}_aarch64.dmg"
  name "Hyprlayer"
  desc "Native desktop app for spec-driven development"
  homepage "https://brightblock.ai/hyprlayer/"

  # The app ships its own signed in-app updater (Tauri), so Homebrew shouldn't
  # treat a self-updated copy as outdated.
  auto_updates true

  app "Hyprlayer.app"
end
