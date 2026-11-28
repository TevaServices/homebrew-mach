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
#   0.14.1            the release version (no leading v)
#   v0.14.1          the release tag (v-prefixed)
#   93c50e33c49e9309ab06ec957ed334dfece2265574f8e8986c9c89531024c1a1  5d527b963adee33800824f1ddb432b629bbd89741a5db32c5e52405924c17785  b10c6bc319b331e84351bda362d1cc84fe97e006ecdcd6edfb436706477e45b9  2aa20eabad878eb005ebb95150256a89c25bf1fce83893a8c54a9ac0504ccc52
class Mach < Formula
  desc "mach agent — outbound-only remote access daemon (remote CLI access to enrolled machines)"
  homepage "https://github.com/TevaServices/mach"
  version "0.14.1"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/TevaServices/mach/releases/download/v0.14.1/mach_0.14.1_darwin_amd64.zip"
      sha256 "b10c6bc319b331e84351bda362d1cc84fe97e006ecdcd6edfb436706477e45b9"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.14.1/mach_0.14.1_darwin_arm64.zip"
      sha256 "2aa20eabad878eb005ebb95150256a89c25bf1fce83893a8c54a9ac0504ccc52"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.14.1/mach_0.14.1_linux_amd64.zip"
      sha256 "93c50e33c49e9309ab06ec957ed334dfece2265574f8e8986c9c89531024c1a1"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.14.1/mach_0.14.1_linux_arm64.zip"
      sha256 "5d527b963adee33800824f1ddb432b629bbd89741a5db32c5e52405924c17785"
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