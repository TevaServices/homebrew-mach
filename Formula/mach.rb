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
#   0.13.9            the release version (no leading v)
#   v0.13.9          the release tag (v-prefixed)
#   1bc1109e28cebc396c0ca5132de6741136095259798bc8590bd48a9165510fdd  320aa8af004e8091748c1d3213c8d3f29d004d15c54c48996763c1796e081c09  c8e87806b3f7696d32f57fe3c2bb84c985a6cc60406fa99b8377ef9e3cbc8ce6  b325c8eeba891029fad0b41a2ec2fcdbbfbe6afc5b1d2cdab9806d7a6371db49
class Mach < Formula
  desc "mach agent — outbound-only remote access daemon (remote CLI access to enrolled machines)"
  homepage "https://github.com/TevaServices/mach"
  version "0.13.9"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/TevaServices/mach/releases/download/v0.13.9/mach_0.13.9_darwin_amd64.zip"
      sha256 "c8e87806b3f7696d32f57fe3c2bb84c985a6cc60406fa99b8377ef9e3cbc8ce6"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.13.9/mach_0.13.9_darwin_arm64.zip"
      sha256 "b325c8eeba891029fad0b41a2ec2fcdbbfbe6afc5b1d2cdab9806d7a6371db49"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.13.9/mach_0.13.9_linux_amd64.zip"
      sha256 "1bc1109e28cebc396c0ca5132de6741136095259798bc8590bd48a9165510fdd"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.13.9/mach_0.13.9_linux_arm64.zip"
      sha256 "320aa8af004e8091748c1d3213c8d3f29d004d15c54c48996763c1796e081c09"
    end
  end

  def install
    bin.install "mach"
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