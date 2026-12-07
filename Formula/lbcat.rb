class Lbcat < Formula
  desc "Let coding agents drive your signed-in browser through the LBcat extension"
  homepage "https://github.com/latentbyte/lbcat"
  version "4.35.103"
  license "Apache-2.0"

  on_macos do
    depends_on "terminal-notifier"

    on_arm do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.103/lbcat-4.35.103-darwin-arm64.tar.gz"
      sha256 "507f667a19a69559a403c654496e9ac6a96a4590f630efccd61f61ac5dff7fd7"
    end
    on_intel do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.103/lbcat-4.35.103-darwin-amd64.tar.gz"
      sha256 "249ae49c8cbb00b851b4f2600f157095b99ad938eeac30eeadb1b3ea1c2c3c96"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.103/lbcat-4.35.103-linux-arm64.tar.gz"
      sha256 "c26c50133d0d328594715106a2504ab80988eff8a0ba6582b3aa4f4293d76fc8"
    end
    on_intel do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.103/lbcat-4.35.103-linux-amd64.tar.gz"
      sha256 "d7469071b4bf36c35e1c7585bb1eb522cf0fc6bbf4717b697ecbea503cabd6c6"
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
        browsers it finds. Desktop notifications are macOS only for now.
      EOS
    end
    s
  end

  test do
    assert_match "agent-window", shell_output("#{bin}/browser-control --help")
    assert_path_exists bin/"lbcat-shim"
  end
end
