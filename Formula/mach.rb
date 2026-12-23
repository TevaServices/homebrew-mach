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
#   0.15.0            the release version (no leading v)
#   v0.15.0          the release tag (v-prefixed)
#   cfab68e6c07c5aa0012a4cedb360a770a8c138e221ea824e7d9fac9e715ca9a1  859d731b46d5af1684fa90bc44a4c5ff6c48c71b80cb5afb1e79fd3880889c16  07ec7adb473b6f93741b315ba1a15a384390942d7595d4a7217d5aa4e51bdae1  e8e4828b9aa83be7bbfa09e0bfb21620ab446ba33038396f25ef832b9ec7c850
class Mach < Formula
  desc "mach agent — outbound-only remote access daemon (remote CLI access to enrolled machines)"
  homepage "https://github.com/TevaServices/mach"
  version "0.15.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/TevaServices/mach/releases/download/v0.15.0/mach_0.15.0_darwin_amd64.zip"
      sha256 "07ec7adb473b6f93741b315ba1a15a384390942d7595d4a7217d5aa4e51bdae1"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.15.0/mach_0.15.0_darwin_arm64.zip"
      sha256 "e8e4828b9aa83be7bbfa09e0bfb21620ab446ba33038396f25ef832b9ec7c850"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.15.0/mach_0.15.0_linux_amd64.zip"
      sha256 "cfab68e6c07c5aa0012a4cedb360a770a8c138e221ea824e7d9fac9e715ca9a1"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.15.0/mach_0.15.0_linux_arm64.zip"
      sha256 "859d731b46d5af1684fa90bc44a4c5ff6c48c71b80cb5afb1e79fd3880889c16"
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