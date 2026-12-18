class Portway < Formula
  desc "Compression-first HTTP forwarder"
  homepage "https://github.com/rath/portway"
  url "https://github.com/rath/portway/releases/download/v0.9.0/portway-aarch64-apple-darwin.tar.gz"
  version "0.9.0"
  sha256 "b6e43624add14bf47b54bafb00dfb725878ded786ced68ccd775e64fb88d6813"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/rath/portway/releases/download/v0.9.0/portway-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a78a16846826f1889aeeef9af4430a7c2e0fdd8e34440c9f2520e6d93929feb0"
    end

    on_intel do
      url "https://github.com/rath/portway/releases/download/v0.9.0/portway-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "91bd5bd3b42bd1850b2cbac88af54b8b7f5c738cf53ab64c7773246eae6a13e3"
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
