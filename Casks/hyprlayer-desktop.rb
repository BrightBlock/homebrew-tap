cask "hyprlayer-desktop" do
  version "0.10.0"
  sha256 "0e958839677c367affffa57c51897e974ecd3f239dca88d73aa83f63c5fa7c88"

  url "https://github.com/BrightBlock/hyprlayer-app/releases/download/v#{version}/hyprlayer-desktop_#{version}_aarch64.dmg"
  name "Hyprlayer"
  desc "Native desktop app for spec-driven development"
  homepage "https://www.hyprlayer.dev"

  # The app updates itself with a signed in-app updater, so Homebrew shouldn't
  # treat a self-updated copy as outdated.
  auto_updates true

  app "Hyprlayer.app"
end
