class Lbcat < Formula
  desc "Let coding agents drive your signed-in browser through the LBcat extension"
  homepage "https://github.com/latentbyte/lbcat"
  license "Apache-2.0"

  on_macos do
    depends_on "terminal-notifier"

    on_arm do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.144/lbcat-4.35.144-darwin-arm64.tar.gz"
      sha256 "b6892dbcb464b74fafd2b3a0c95e7c889f51991c06b1ef76d0297ff671b75fc9"
    end
    on_intel do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.144/lbcat-4.35.144-darwin-amd64.tar.gz"
      sha256 "e0c9bac736023080480530e5fe2f38e3b77c5dd96472abbb8eb5a058066600d2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.144/lbcat-4.35.144-linux-arm64.tar.gz"
      sha256 "efa6bb5140cc98647e60f4e1d39dd6facb93b5c1e1263515174052d75c0f9103"
    end
    on_intel do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.144/lbcat-4.35.144-linux-amd64.tar.gz"
      sha256 "367a3373572d69b641ad4697587ac24b673b97fe29652871a8ab51e49db1870e"
    end
  end

  def install
    bin.install "browser-control", "browser-control-daemon", "lbcat-shim"
    bin.install_symlink "browser-control" => "bctl"
    pkgshare.install "skills"
  end

  def caveats
    s = <<~EOS
      Register the Native Messaging host for your browsers, then restart them:
        #{HOMEBREW_PREFIX}/bin/browser-control install
      For an unpacked LBcat build in a Chromium browser, add its ID from chrome://extensions:
        #{HOMEBREW_PREFIX}/bin/browser-control install --extension-id <id>

      Install the LBcat extension: https://github.com/latentbyte/lbcat#install

      Agent skill for coding agents:
        #{opt_pkgshare}/skills/browser-control
    EOS
    on_linux do
      s += <<~EOS

        browser-control install registers the native host for the Chromium and Firefox
        browsers it finds. Desktop notifications need notify-send (on Debian or Ubuntu,
        the libnotify-bin package).

        Upgraded and the browser no longer connects? Run this once, it repairs the old path:
          #{HOMEBREW_PREFIX}/bin/browser-control doctor
      EOS
    end
    s
  end

  test do
    assert_match "agent-window", shell_output("#{bin}/browser-control --help")
    assert_path_exists bin/"lbcat-shim"
  end
end
