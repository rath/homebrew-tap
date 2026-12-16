class Portway < Formula
  desc "Compression-first HTTP forwarder"
  homepage "https://github.com/rath/portway"
  url "https://github.com/rath/portway/releases/download/v0.8.0/portway-aarch64-apple-darwin.tar.gz"
  version "0.8.0"
  sha256 "5b5c70e2c700b5a61f4a3f923a5073dfad303d881490d006a79a7e484f554ca2"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/rath/portway/releases/download/v0.8.0/portway-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7a93747c5156c1667a20cf9c400263aa061c695fc8c0aa101c184cfe9b0c8dc1"
    end

    on_intel do
      url "https://github.com/rath/portway/releases/download/v0.8.0/portway-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "36ad16c718a9e6fc9092c1717587f39e3fafeefc383aadead88183a681fa8ff6"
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
