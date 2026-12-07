class Zmenu < Formula
  desc "Fast native fuzzy menu for macOS, a dmenu alternative"
  homepage "https://latentbyte.com/products/zmenu"
  # brew style rejects url inside on_arm/on_intel, so pick the tarball here
  if Hardware::CPU.arm?
    url "https://github.com/latentbyte/homebrew-tap/releases/download/zmenu-v0.1.1/zmenu-0.1.1-darwin-arm64.tar.gz"
    sha256 "91222f858266ce38ba872981c2371aa10f75f27393d5a5cad0192d77b4294909"
  else
    url "https://github.com/latentbyte/homebrew-tap/releases/download/zmenu-v0.1.1/zmenu-0.1.1-darwin-amd64.tar.gz"
    sha256 "6733fb6b0fd9122ac1768300d92cc4f2244f97278cadf0cecd973b6bc4a33a73"
  end
  version "0.1.1"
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
