class Portway < Formula
  desc "Compression-first HTTP forwarder"
  homepage "https://github.com/rath/portway"
  url "https://github.com/rath/portway/releases/download/v0.6.1/portway-aarch64-apple-darwin.tar.gz"
  version "0.6.1"
  sha256 "b6f9743ae5bbee47d87a53164e78a9548f28f7da763992623d5037c4073874e1"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/rath/portway/releases/download/v0.6.1/portway-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "41adab3cd2f9c22a1b295894332ed500301a549248106677704c2150b3a7e58a"
    end

    on_intel do
      url "https://github.com/rath/portway/releases/download/v0.6.1/portway-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5886be41d3eed229b3a2968974bc9d9eaf9619db7675c5027669cfe27356fe7c"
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
