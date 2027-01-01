class ComboSwitcher < Formula
  desc "Keyboard launcher and switcher for macOS apps, windows, tabs and tmux"
  homepage "https://latentbyte.com/products/combo-switcher"
  url "https://github.com/latentbyte/homebrew-tap/releases/download/combo-switcher-v0.1.5/combo-switcher-0.1.5-darwin-arm64.tar.gz"
  version "0.1.5"
  sha256 "7df4e7fab00019d26a309e7714e09b57e306060cdde89c821a43cca665117008"

  # the tap repo also tags other products (webcam-mods-v*); match only this one
  livecheck do
    url :stable
    regex(/^combo-switcher[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  # bundles its own zmenu build
  conflicts_with "zmenu", because: "both install a zmenu binary"

  def install
    bin.install "combo-switcher", "cs-cli", "zmenu"
  end

  service do
    run [opt_bin/"combo-switcher", "--daemon"]
    # launchd has no shell PATH; this one finds zmenu, AeroSpace, yabai and tmux
    environment_variables PATH: std_service_path_env
    keep_alive true
    log_path var/"log/combo-switcher.log"
    error_log_path var/"log/combo-switcher.log"
  end

  def caveats
    <<~EOS
      Start the daemon now and at login:
        brew services start combo-switcher
      Then open the menu:
        cs-cli toggle

      combo-switcher has no hotkey of its own. To bind one in
      AeroSpace, skhd or Hammerspoon, run:
        combo-switcher hotkey
      It shows the change and asks before writing. With none of those,
      it prints the macOS Shortcuts steps for #{opt_bin}/cs-cli toggle.

      Check your setup:
        combo-switcher doctor

      Free for 14 days. Then buy at
        https://latentbyte.com/products/combo-switcher#pricing
      and run:
        combo-switcher activate
    EOS
  end

  test do
    assert_match "combo-switcher", shell_output("#{bin}/combo-switcher version")
    assert_path_exists bin/"zmenu"
  end
end
