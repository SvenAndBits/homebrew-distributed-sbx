# The desktop app, as a Homebrew cask.
#
# Rendered from this file by `packaging/homebrew/cask.sh`, which fills in the
# version and the checksum. Do not edit the copy in the tap: it is overwritten
# by the next release.
#
# A cask rather than a formula because this is an application bundle, not a
# binary on a PATH — `brew install --cask distributed` puts it in /Applications
# and `brew uninstall --cask` takes it away again.
#
# Rendered later than the two formulae, and by a different script, because the
# thing it hashes is built by a different job on a different machine: the .dmg
# does not exist yet when `make brew` runs.
require_relative "../lib/github_cli_download_strategy"

cask "distributed" do
  version "1.0.0"
  sha256 "cab7e0809e081d173a8ada824c72104f483acdbcca2ee908d69093ba3ef33bff"

  url "https://github.com/SvenAndBits/distributed-sbx/releases/download/v1.0.0/distributed-app_1.0.0_darwin_arm64.dmg",
      using: GitHubCliDownloadStrategy
  name "Distributed"
  desc "Sandboxed topics across machines"
  homepage "https://github.com/SvenAndBits/distributed-sbx"

  # Apple Silicon only, and said out loud rather than left to fail on download.
  # There is no Intel build: the release workflow runs one macOS runner and it
  # is arm64. An Intel Mac can still run the hub from its formula.
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Distributed.app"

  # Everything Electron leaves behind, including the cookie jar that holds the
  # login.
  zap trash: [
    "~/Library/Application Support/Distributed",
    "~/Library/Caches/Distributed",
    "~/Library/Preferences/com.github.svenandbits.distributed-sbx.plist",
    "~/Library/Saved Application State/com.github.svenandbits.distributed-sbx.savedState",
  ]

  caveats <<~CAVEATS
    The app is ad-hoc signed and is not notarized. If macOS reports the app
    as damaged, remove the quarantine attribute from this installation:

        xattr -dr com.apple.quarantine "/Applications/Distributed.app"
  CAVEATS
end
