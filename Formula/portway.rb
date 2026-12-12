class Portway < Formula
  desc "Compression-first HTTP forwarder"
  homepage "https://github.com/rath/portway"
  url "https://github.com/rath/portway/releases/download/v0.7.1/portway-aarch64-apple-darwin.tar.gz"
  version "0.7.1"
  sha256 "f4b8637a7c882d339c9323ff06c013bfef7202c32a0faad4bb06b03ce8c3abef"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/rath/portway/releases/download/v0.7.1/portway-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6604ac406dd3fa61a97756d0759924125afd2c093467dd1f0f1cb72cbc4ca27f"
    end

    on_intel do
      url "https://github.com/rath/portway/releases/download/v0.7.1/portway-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d4c1c4d51fda5c56670e289555931931e0e7f71579e61c0503cf76ba43b24539"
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
