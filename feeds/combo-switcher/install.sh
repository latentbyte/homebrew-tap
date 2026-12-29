#!/bin/sh
# install combo-switcher without Homebrew, from the release feed
#
# usage: curl -fsSL <host>/install.sh | sh
#
# puts the binaries in ~/.local/opt/combo-switcher, links them into ~/.local/bin and
# starts a LaunchAgent. This copy then updates itself with `combo-switcher update`.
# env: CS_INSTALL_DIR, CS_BIN_DIR, CS_NO_SERVICE=1 (skip the LaunchAgent), CS_UPDATE_FEED_URL
set -eu

feed="${CS_UPDATE_FEED_URL:-https://raw.githubusercontent.com/latentbyte/homebrew-tap/main/feeds/combo-switcher/latest.json}"
sign_cert="6b10ed2b5964b8c9afdd02b832dffce799548641"
macos_min="13.0"
dir="${CS_INSTALL_DIR:-$HOME/.local/opt/combo-switcher}"
bindir="${CS_BIN_DIR:-$HOME/.local/bin}"
label="com.latentbyte.combo-switcher"
bins="combo-switcher cs-cli zmenu"

fail() {
    echo "install: $*" >&2
    exit 1
}

[ "$(uname -s)" = "Darwin" ] && [ "$(uname -m)" = "arm64" ] || fail "only Apple silicon Macs are supported"
macos="$(sw_vers -productVersion)"
[ "${macos%%.*}" -ge "${macos_min%%.*}" ] ||
    fail "combo-switcher needs macOS ${macos_min%.0} or later. This Mac has macOS $macos"
case "$feed" in @*) fail "this script has no release feed; set CS_UPDATE_FEED_URL" ;; esac

# Homebrew owns its own copy; two installs would fight over the daemon and the PATH
for cellar in /opt/homebrew/Cellar /usr/local/Cellar; do
    if [ -d "$cellar/combo-switcher" ]; then
        fail "combo-switcher is installed with Homebrew. Update with: brew upgrade latentbyte/tap/combo-switcher"
    fi
done

# a second LaunchAgent running the daemon crash-loops against the first one's socket
agents="$HOME/Library/LaunchAgents"
if [ -z "${CS_NO_SERVICE:-}" ] && [ -d "$agents" ]; then
    for other in "$agents"/*.plist; do
        [ -f "$other" ] || continue
        [ "$(basename "$other" .plist)" = "$label" ] && continue
        if grep -q 'combo-switcher' "$other" && grep -q -e '--daemon' "$other"; then
            fail "another combo-switcher daemon is set to start at login: $other. Remove it first: launchctl bootout gui/$(id -u) $other && rm $other"
        fi
    done
fi
# the links below replace whatever sits at these paths; stop for real files, eg a source build
for b in $bins; do
    if [ -e "$bindir/$b" ] || [ -L "$bindir/$b" ]; then
        if [ ! -L "$bindir/$b" ] || [ "$(readlink "$bindir/$b")" != "$dir/$b" ]; then
            fail "$bindir/$b is not this install's link (a source build?). Move or remove it, then rerun"
        fi
    fi
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL "$feed" -o "$tmp/latest.json"
field() { plutil -extract "$1" raw -o - "$tmp/latest.json"; }
version="$(field version)"
url="$(field assets.darwin-arm64.url)"
sha="$(field assets.darwin-arm64.sha256)"

echo "downloading combo-switcher $version"
curl -fsSL "$url" -o "$tmp/release.tar.gz"
got="$(shasum -a 256 "$tmp/release.tar.gz" | awk '{print $1}')"
[ "$got" = "$sha" ] || fail "download does not match the published sha256"

mkdir "$tmp/x"
tar -xzf "$tmp/release.tar.gz" -C "$tmp/x" --strip-components 1
for b in $bins; do
    [ -f "$tmp/x/$b" ] || fail "release is missing $b"
    codesign --verify --strict -R "=identifier \"com.hamidzr.$b\" and certificate root = H\"$sign_cert\"" "$tmp/x/$b" ||
        fail "$b is not signed by Latent Byte"
done

mkdir -p "$dir" "$bindir"
for b in $bins; do
    # copy then rename, so a running daemon never sees a half-written binary
    cp "$tmp/x/$b" "$dir/.$b.new"
    mv -f "$dir/.$b.new" "$dir/$b"
    ln -sf "$dir/$b" "$bindir/$b"
done
printf '{"channel":"direct","version":"%s"}\n' "$version" > "$dir/install.json"

if [ -z "${CS_NO_SERVICE:-}" ]; then
    plist="$HOME/Library/LaunchAgents/$label.plist"
    mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
    cat > "$plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>$label</string>
    <key>ProgramArguments</key>
    <array><string>$dir/combo-switcher</string><string>--daemon</string></array>
    <key>EnvironmentVariables</key>
    <dict><key>PATH</key><string>$dir:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string></dict>
    <key>RunAtLoad</key><true/>
    <key>KeepAlive</key><true/>
    <key>StandardOutPath</key><string>$HOME/Library/Logs/combo-switcher.log</string>
    <key>StandardErrorPath</key><string>$HOME/Library/Logs/combo-switcher.log</string>
</dict>
</plist>
PLIST
    launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "$plist"
fi

cat <<DONE
installed combo-switcher $version in $dir

Open the menu:
  $bindir/cs-cli toggle
combo-switcher has no hotkey of its own. Bind one in AeroSpace, skhd,
Hammerspoon or macOS Shortcuts with:
  $bindir/combo-switcher hotkey
Check your setup:
  $bindir/combo-switcher doctor
Update later with:
  $bindir/combo-switcher update
DONE
case ":$PATH:" in *":$bindir:"*) ;; *) echo "note: $bindir is not on your PATH" ;; esac
