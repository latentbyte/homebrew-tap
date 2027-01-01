class Zmenu < Formula
  desc "Fast native fuzzy menu for macOS, a dmenu alternative"
  homepage "https://latentbyte.com/products/zmenu"
  # brew style rejects url inside on_arm/on_intel, so pick the tarball here
  if Hardware::CPU.arm?
    url "https://github.com/latentbyte/homebrew-tap/releases/download/zmenu-v0.1.2/zmenu-0.1.2-darwin-arm64.tar.gz"
    sha256 "d00ea866de20700b6f48db18c0117157428bd807e38f8fcab1cf5007e2e80931"
  else
    url "https://github.com/latentbyte/homebrew-tap/releases/download/zmenu-v0.1.2/zmenu-0.1.2-darwin-amd64.tar.gz"
    sha256 "ba5077de545f291ea20258b9a998f06f044698d84a2b6392d984ff2b9c4e501b"
  end
  version "0.1.2"
  license "MIT"

  depends_on macos: :ventura

  conflicts_with "combo-switcher", because: "both install a zmenu binary"

  def install
    bin.install "zmenu", "zmenuctl"
  end

  test do
    assert_match "ipc-protocol", shell_output("#{bin}/zmenu --version")
    assert_path_exists bin/"zmenuctl"
  end
end
