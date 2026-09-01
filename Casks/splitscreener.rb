# SplitScreener — Homebrew cask.
#
# This file is final and passes `brew style --cask`. See SUBMISSION.md next to
# it for where the file goes, how to test it, and how the upstream pull request works.
#
# Notes on two stanzas that look like omissions and are not:
#
#   No `auto_updates true` — still, and for a reason that CHANGES AT 1.0.2.
#
#   The stanza is a factual claim that the app updates itself, and Homebrew acts on it: a cask
#   marked `auto_updates true` is SKIPPED by `brew upgrade` unless the user passes --greedy.
#   As of 1.0.1 the first half of that claim is finally true — Sparkle 2.9.6 checks daily and
#   installs a verified update when the user clicks Install. (It is not merely "check-only":
#   the download, EdDSA verification and bundle swap were driven end to end before release.)
#
#   It is still the wrong stanza to add TODAY, because of who is out there right now: every
#   existing Homebrew user is on 1.0.0, and 1.0.0 has no updater at all — no Sparkle framework,
#   no feed URL, no code that can ever fetch anything. Their ONLY route to 1.0.1 is
#   `brew upgrade`. Declaring auto_updates in the 1.0.1 cask would make `brew upgrade` skip
#   them, and they would sit on 1.0.0 indefinitely: too old to update itself, and passed over
#   by the only thing that could have updated it.
#
#   So: omit it for 1.0.1, which carries everyone across. Add it in the 1.0.2 cask, by which
#   point every installed copy has a working updater and the claim costs nobody anything.
#
#   `depends_on macos: :sonoma` is macOS 14 and up — a bare symbol already means "this version or
#   newer" in a cask. It must track LSMinimumSystemVersion in build.sh; if the deployment target
#   ever moves, this line moves with it.

cask "splitscreener" do
  version "1.0.1"
  sha256 "363101281813df1a8b7b57db0fdefa8364c0f41fdf30ef216887476972744389"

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
  # one behind is a bug the user does not discover until the next reboot. 1.0.1 only ever creates
  # that registration when the user asks for it, but a cask has to clean up after every version
  # it might be uninstalling, and 1.0.0 registered one on first run without asking.
  uninstall quit:       "com.borysk.splitscreener",
            login_item: "SplitScreener"

  # Alphabetical, as `brew style` requires.
  #
  # The HTTPStorages entries are new in 1.0.1 and are the update check's only footprint: URLSession
  # creates that directory the first time the app fetches the appcast. The 1.0.0 cask left them out
  # and said so in a comment, because 1.0.0 genuinely made no network requests. That is no longer
  # true, and a zap list that does not keep up leaves files behind after --zap.
  #
  # ~/Library/Caches/com.borysk.splitscreener was already here and now earns its place twice over:
  # Sparkle stages a downloaded update in it before installing.
  #
  # No Application Scripts or Containers entry — the app is not sandboxed.
  zap trash: [
    "~/Library/Caches/com.borysk.splitscreener",
    "~/Library/HTTPStorages/com.borysk.splitscreener",
    "~/Library/HTTPStorages/com.borysk.splitscreener.binarycookies",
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
