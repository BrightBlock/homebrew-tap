cask "hyprlayer-desktop" do
  version "0.9.3"
  sha256 "1f865c71ea05d0ba84ecf71812ed5da88d79c87bca483f58efaba2bae6349c70"

  url "https://github.com/BrightBlock/hyprlayer-app/releases/download/v#{version}/Hyprlayer_#{version}_aarch64.dmg"
  name "Hyprlayer"
  desc "Native desktop app for spec-driven development"
  homepage "https://brightblock.ai/hyprlayer/"

  # The app ships its own signed in-app updater (Tauri), so Homebrew shouldn't
  # treat a self-updated copy as outdated.
  auto_updates true

  app "Hyprlayer.app"
end
