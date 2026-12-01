class Portway < Formula
  desc "Compression-first HTTP forwarder"
  homepage "https://github.com/rath/portway"
  url "https://github.com/rath/portway/releases/download/v0.5.0/portway-aarch64-apple-darwin.tar.gz"
  version "0.5.0"
  sha256 "ee69fa97b50328e52ed5aa70958c6f211e1d1ce093df51863e2087aee46a2658"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/rath/portway/releases/download/v0.5.0/portway-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "91ca40d526e0773d720efd6fc6e248f4152d7be0a7daf74b46c4efcdc9e7c77b"
    end

    on_intel do
      url "https://github.com/rath/portway/releases/download/v0.5.0/portway-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "f29bb8f3fc2270d96074e9e0c97a01e77888f7deb28011bfdcf601a57eda4f53"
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
