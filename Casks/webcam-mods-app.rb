cask "webcam-mods-app" do
  version "0.4.0"
  sha256 "941d034d4a4742b743baa6c0ed5c13c8f8eeca21fec8d97ecd5d86a53889b742"

  url "https://github.com/latentbyte/homebrew-tap/releases/download/webcam-mods-v#{version}/webcam-mods-app-#{version}.zip"
  name "Webcam Mods"
  desc "Menu bar app for Webcam Mods virtual camera effects"
  homepage "https://latentbyte.com/products/webcam-mods"

  # the tap repo also tags other products (combo-switcher-v*); match only this one
  livecheck do
    url :url
    regex(/^webcam-mods[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on arch: :arm64
  depends_on formula: "latentbyte/tap/webcam-mods"
  depends_on macos: :ventura

  app "WebcamMods.app"

  # self-signed (no Apple Developer ID): a quarantined copy is blocked by Gatekeeper
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/WebcamMods.app"]
  end

  zap trash: [
    "~/.config/webcam_mods",
    "~/.webcam-mods.conf",
  ]
end
