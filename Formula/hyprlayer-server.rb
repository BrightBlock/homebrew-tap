# Formula, not a cask: this is a CLI-shaped binary, not an .app bundle.
# Lives in BrightBlock/homebrew-tap. The version, both sha256 values and the
# launchd plist body are substituted by `cargo xtask release`, which takes
# the plist from packaging/launchd/ so the two can never drift. Placeholders
# are spelled only where they are substituted, never in prose -- a mention in
# a comment would be rewritten too.
# ASCII only: Tailwind v4's oxide Ruby pre-processor aborts on a non-ASCII .rb.
class HyprlayerServer < Formula
  desc "Hyprlayer runtime as a headless server, reached over a local socket or SSH"
  homepage "https://www.hyprlayer.dev"
  version "0.10.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/BrightBlock/hyprlayer-app/releases/download/server-v#{version}/hyprlayer-server-aarch64-apple-darwin"
      sha256 "4f09e5dd21b68681a5c3bb364507e363e01b2bae5ec80c472dd59ac764a9076e"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/BrightBlock/hyprlayer-app/releases/download/server-v#{version}/hyprlayer-server-x86_64-unknown-linux-gnu"
      sha256 "e3f876d2ed7d555b6782ee8e679ab048a5ef3ca5822685bdd02ae83b40d2359a"
    end
  end

  AGENT_PLIST = <<~PLIST
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">
    <dict>
      <key>Label</key>
      <string>ai.brightblock.hyprlayer.server</string>

      <!-- @BIN@ is the absolute path to hyprlayer-server. There is no correct
           default (/opt/homebrew/bin, /usr/local/bin and /usr/bin are all real
           install prefixes), so the consumer substitutes it: the Homebrew formula
           renders it at install time, and a hand install edits it. -->

      <!-- A LaunchAgent in ~/Library/LaunchAgents, never a LaunchDaemon: the
           relocated Keychain lookup shells `security find-generic-password`, which
           needs an unlocked login keychain that only a user session has (ADR-0009). -->
      <key>ProgramArguments</key>
      <array>
        <string>@BIN@</string>
        <string>serve</string>
      </array>

      <!-- Loading the agent is the choice to run it, so it starts at load and at each login.
           Only a crash restarts it: `hyprlayer-server stop`, an update's stop and a start that
           finds the profile's server already running all stay stopped. (Keeping a job alive on its
           exit status would imply RunAtLoad and restart every failed start.) -->
      <key>RunAtLoad</key>
      <true/>

      <key>KeepAlive</key>
      <dict>
        <key>Crashed</key>
        <true/>
      </dict>

      <!-- Aqua for a desktop login, Background for a host reached only over ssh. -->
      <key>LimitLoadToSessionType</key>
      <array>
        <string>Aqua</string>
        <string>Background</string>
      </array>

      <key>StandardOutPath</key>
      <string>/tmp/hyprlayer-server.out.log</string>
      <key>StandardErrorPath</key>
      <string>/tmp/hyprlayer-server.err.log</string>
    </dict>
    </plist>
  PLIST

  def install
    bin.install Dir["hyprlayer-server-*"].first => "hyprlayer-server"
    # Placed, never loaded. The caveats tell the user how, because installing
    # must not start a server: one server owns the profile, and the desktop
    # starts its own.
    # OS.mac?, not an on_macos block: that DSL is class-level only.
    if OS.mac?
      (prefix/"ai.brightblock.hyprlayer.server.plist")
        .write(AGENT_PLIST.gsub("@BIN@", (opt_bin/"hyprlayer-server").to_s))
    end
  end

  # Deliberately no `service` block. ADR-0009 requires a LaunchAgent in the
  # user's session -- `security find-generic-password` needs an unlocked login
  # keychain, which a brew-managed daemon does not have.
  def caveats
    <<~EOS
      hyprlayer-server is installed but not running, by design.

      Run it directly:
        hyprlayer-server serve

      Or load it as a user agent (never a LaunchDaemon -- the Keychain lookup
      needs an unlocked login keychain):
        cp #{opt_prefix}/ai.brightblock.hyprlayer.server.plist ~/Library/LaunchAgents/
        launchctl load ~/Library/LaunchAgents/ai.brightblock.hyprlayer.server.plist

      The desktop app ships its own copy and starts it for you; this package is
      for a machine you reach over SSH.
    EOS
  end

  test do
    assert_match "usage: hyprlayer-server", shell_output("#{bin}/hyprlayer-server bogus 2>&1", 2)
  end
end
