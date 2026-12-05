class Lbcat < Formula
  desc "Let coding agents drive your signed-in browser through the LBcat extension"
  homepage "https://github.com/latentbyte/lbcat"
  version "4.35.80"
  license "Apache-2.0"

  on_macos do
    depends_on "terminal-notifier"

    on_arm do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.80/lbcat-4.35.80-darwin-arm64.tar.gz"
      sha256 "23a7a41a66f4a7ae480d4a104b019e571694e717fcc27fbccc4cf94d2c3c4062"
    end
    on_intel do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.80/lbcat-4.35.80-darwin-amd64.tar.gz"
      sha256 "d228b1f9865104645bc2cecf3315d443eb6d3b7db9848770e4ecce21636d5d58"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.80/lbcat-4.35.80-linux-arm64.tar.gz"
      sha256 "9a4a7642a6b72c234f075798c5a54c3fcd981695cff86e354cb4d0ad84475671"
    end
    on_intel do
      url "https://github.com/latentbyte/lbcat/releases/download/v4.35.80/lbcat-4.35.80-linux-amd64.tar.gz"
      sha256 "3ef1cde527ba1f9980817fada46e34da0fd38978827c3041131f32a0138d9289"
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
