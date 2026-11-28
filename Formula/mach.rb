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
#   0.14.0            the release version (no leading v)
#   v0.14.0          the release tag (v-prefixed)
#   a81d53288e84f152bb7535da3cd8cbdb9e0081dd64949f6a4253576226c61df2  bd95f2f8bf5aca80dff8e389402a7c34868fcfe3d78bfb8b259d3e79932977cb  6b1367779e781abbe09d87408b52d4688e34dfe90527508afe25ae14180b182d  f0be5306e47e5f10a6afefe685e089898b78dd5c00f4c7af343e26b840c7b7d2
class Mach < Formula
  desc "mach agent — outbound-only remote access daemon (remote CLI access to enrolled machines)"
  homepage "https://github.com/TevaServices/mach"
  version "0.14.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/TevaServices/mach/releases/download/v0.14.0/mach_0.14.0_darwin_amd64.zip"
      sha256 "6b1367779e781abbe09d87408b52d4688e34dfe90527508afe25ae14180b182d"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.14.0/mach_0.14.0_darwin_arm64.zip"
      sha256 "f0be5306e47e5f10a6afefe685e089898b78dd5c00f4c7af343e26b840c7b7d2"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.14.0/mach_0.14.0_linux_amd64.zip"
      sha256 "a81d53288e84f152bb7535da3cd8cbdb9e0081dd64949f6a4253576226c61df2"
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/TevaServices/mach/releases/download/v0.14.0/mach_0.14.0_linux_arm64.zip"
      sha256 "bd95f2f8bf5aca80dff8e389402a7c34868fcfe3d78bfb8b259d3e79932977cb"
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