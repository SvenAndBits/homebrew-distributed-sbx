# The Claude Desktop helper, as a Homebrew formula.
#
# Rendered from this file by `packaging/homebrew/render.sh`, which fills in the
# version and the checksums from the release's own SHA256SUMS. Do not edit the
# copy in the tap: it is overwritten by the next release.
#
# Installed on its own, not by `distributed-doctor install` (ADR 0061).
require_relative "../lib/github_cli_download_strategy"

class DistributedClaudeDesktop < Formula
  desc "List the hub's topics as SSH hosts in Claude Desktop"
  homepage "https://github.com/SvenAndBits/distributed-sbx"
  version "1.1.0"
  license :cannot_represent

  depends_on macos: :tahoe

  on_macos do
    on_arm do
      url "https://github.com/SvenAndBits/distributed-sbx/releases/download/v1.1.0/distributed-claude-desktop_1.1.0_darwin_arm64.tar.gz",
          using: GitHubCliDownloadStrategy
      sha256 "c9457b0b4060b3069e529f5a1fec25c68a114b66cba5cbee3ab7ee87ca9a4eb2"
    end
    on_intel do
      url "https://github.com/SvenAndBits/distributed-sbx/releases/download/v1.1.0/distributed-claude-desktop_1.1.0_darwin_amd64.tar.gz",
          using: GitHubCliDownloadStrategy
      sha256 "4e451dd0825a3e89040463fd65725450d04e355e0b17cdb7aa3f0d3c68618a91"
    end
  end

  # No `depends_on "gh"`, deliberately: the download happens before dependencies
  # are installed, and this download needs `gh` to authenticate. The tap's
  # README says to install and log into `gh` first.

  def install
    bin.install "distributed-claude-desktop"
  end

  def caveats
    <<~TEXT
      Log in to the hub once, then start the service that keeps Claude
      Desktop's SSH hosts in step with the hub's topics:
        distributed-claude-desktop login --hub https://hub.example.com
        brew services start distributed-claude-desktop

      `distributed-claude-desktop logout` removes everything the helper wrote;
      the service stays running and idle until the next login.
    TEXT
  end

  # Runs as the operator: the helper writes ~/.claude/settings.json and
  # ~/.ssh/config and keeps its login under ~/.config/distributed. The
  # ProxyCommand it writes is this service's own path, opt_bin, which stays the
  # same across upgrades.
  service do
    run [opt_bin/"distributed-claude-desktop", "sync"]
    keep_alive true
    working_dir var
    log_path var/"log/distributed-claude-desktop.log"
    error_log_path var/"log/distributed-claude-desktop.log"
    environment_variables PATH: std_service_path_env
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/distributed-claude-desktop --version")
  end
end
