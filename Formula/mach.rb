# Homebrew formula template for the mach tap (TevaServices/homebrew-mach).
#
# Rendered by scripts/brew-bump.sh from the goreleaser artifacts of a
# release run — NEVER hand-edited in the tap. The service block is the
# Homebrew service DSL (docs.brew.sh, "Service Configuration"): it generates
# the launchd plist on macOS and a systemd unit on Linuxbrew.
#
# keep_alive successful_exit: false is the supervision contract
# (AGENTS.md invariant 22): only a FAILURE restarts; a clean exit (a
# retire, or an update handoff) stops the service. Same semantic as
# packaging/systemd/machd.service's Restart=on-failure.
#
# Placeholders (substituted, kept off a templating DSL on purpose: brew
# formulas are Ruby, {{ }} would collide):
#   0.16.0            the release version (no leading v)
#   v0.16.0          the release tag (v-prefixed)
#   1b8d5c38424fbe0c4161021bbd5a79e8304ed4cbacc1908da398a598610ca2ff  774ad0188aac56d8e130488423908ebee42c532cf5f4684fb5e00cd2932325dd  293c2f21fef9789d15f16a91ea4513ea6d6ba70e97a31e503a608b89781ac5d5  fc2eb558d4370c48f3247874bf1e9776596e82d8f04445846a6dfa77fa92c556
class Mach < Formula
  desc "mach agent — outbound-only remote access daemon (remote CLI access to enrolled machines)"
  homepage "https://github.com/TevaServices/mach"
  version "0.16.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/TevaServices/mach/releases/download/v0.16.0/mach_0.16.0_darwin_amd64.zip"
      sha256 "293c2f21fef9789d15f16a91ea4513ea6d6ba70e97a31e503a608b89781ac5d5"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.16.0/mach_0.16.0_darwin_arm64.zip"
      sha256 "fc2eb558d4370c48f3247874bf1e9776596e82d8f04445846a6dfa77fa92c556"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.16.0/mach_0.16.0_linux_amd64.zip"
      sha256 "1b8d5c38424fbe0c4161021bbd5a79e8304ed4cbacc1908da398a598610ca2ff"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.16.0/mach_0.16.0_linux_arm64.zip"
      sha256 "774ad0188aac56d8e130488423908ebee42c532cf5f4684fb5e00cd2932325dd"
    end
  end

  def install
    bin.install "mach"
    # Installed-client marker: the standalone binary refuses permanent
    # enrollment; the brew client may enroll and run as the service.
    (var/"mach").mkpath
    (var/"mach/.installed").write "homebrew\n"
  end

  service do
    run [opt_bin/"mach", "run"]
    keep_alive successful_exit: false
    log_path var/"log/mach.log"
    error_log_path var/"log/mach.log"
    environment_variables MACH_STATE_DIR: "#{var}/mach"
  end

  test do
    system "#{bin}/mach", "version"
  end
end