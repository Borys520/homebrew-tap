# SplitScreener — Homebrew cask.
#
# This file is final and passes `brew style --cask`. See SUBMISSION.md next to
# it for where the file goes, how to test it, and how the upstream pull request works.
#
# Notes on two stanzas that look like omissions and are not:
#
#   No `auto_updates true`. That stanza is a factual claim that the app updates itself, and
#   Homebrew acts on it by leaving the installation alone during `brew upgrade`. SplitScreener 1.0
#   has no updater at all, and 1.0.1's is check-only — it opens the release page and installs
#   nothing. Claiming auto_updates would strand every Homebrew user on the version they first
#   installed.
#
#   `depends_on macos: :sonoma` is macOS 14 and up — a bare symbol already means "this version or
#   newer" in a cask. It must track LSMinimumSystemVersion in build.sh; if the deployment target
#   ever moves, this line moves with it.

cask "splitscreener" do
  version "1.0.0"
  sha256 "3c9a275b1e9235c749002e1c0f8d1756c6e2bf5b2ab2a099e654c11ee6d71970"

  url "https://github.com/Borys520/SplitScreener/releases/download/v#{version}/SplitScreener-#{version}.dmg",
      verified: "github.com/Borys520/SplitScreener/"
  name "SplitScreener"
  desc "Tile every window of an app into a grid, and open terminals in one"
  homepage "https://github.com/Borys520/SplitScreener"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "SplitScreener.app"

  # `quit:` stops the running copy before the bundle is replaced or removed.
  # `login_item:` clears the launch-at-login registration the app can create; a cask that leaves
  # one behind is a bug the user does not discover until the next reboot.
  uninstall quit:       "com.borysk.splitscreener",
            login_item: "SplitScreener"

  # Alphabetical, as `brew style` requires. There is no HTTPStorages entry because the app makes
  # no network requests, and no Application Scripts or Containers entry because it is not sandboxed.
  zap trash: [
    "~/Library/Caches/com.borysk.splitscreener",
    "~/Library/Preferences/com.borysk.splitscreener.plist",
    "~/Library/Saved Application State/com.borysk.splitscreener.savedState",
  ]

  caveats <<~EOS
    SplitScreener needs Accessibility permission to move other apps' windows. macOS asks for it,
    not the app. Launch SplitScreener, then switch it on in
    System Settings > Privacy & Security > Accessibility. There is no need to relaunch — the app
    notices within a second.
  EOS
end
