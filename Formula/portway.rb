class Portway < Formula
  desc "Compression-first HTTP forwarder"
  homepage "https://github.com/rath/portway"
  url "https://github.com/rath/portway/releases/download/v0.6.0/portway-aarch64-apple-darwin.tar.gz"
  version "0.6.0"
  sha256 "623977ad05a36972b1f41100db0a1703ce8538ce0e023fb53bea3440e45f7813"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/rath/portway/releases/download/v0.6.0/portway-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "d71cedf00936551af56d1280d44bc777ab27b3cad3cecca8b8dbe36f70e86592"
    end

    on_intel do
      url "https://github.com/rath/portway/releases/download/v0.6.0/portway-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "df639c6bae2618f1c91dee0639b3f084b1e3dada4f1c97f85c55ae838e02097f"
    end
  end

  def install
    bin.install "portway"
  end

  test do
    assert_equal "portway #{version}", shell_output("#{bin}/portway --version").strip
    help = shell_output("#{bin}/portway --help")
    assert_match "--web", help
    assert_match "--tui", help
    assert_match "--attach", help
    assert_match "--apply", shell_output("#{bin}/portway setup --help")
    assert_match "--url", shell_output("#{bin}/portway doctor --help")

    ENV["CODEX_HOME"] = (testpath/"codex").to_s
    ENV["CLAUDE_CONFIG_DIR"] = (testpath/"claude").to_s
    shell_output("#{bin}/portway setup --client both --url http://127.0.0.1:8787 --apply")
    assert_match 'model_provider = "portway"', (testpath/"codex/portway.config.toml").read
    assert_match "http://127.0.0.1:8787/anthropic", (testpath/"claude/settings.json").read
  end
end
