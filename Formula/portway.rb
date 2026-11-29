class Portway < Formula
  desc "Compression-first HTTP forwarder"
  homepage "https://github.com/rath/portway"
  url "https://github.com/rath/portway/releases/download/v0.4.4/portway-aarch64-apple-darwin.tar.gz"
  version "0.4.4"
  sha256 "f4872f26669414d01b729c11bd63c3766bc308aeb23e126a2d1c3afc7d82859d"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/rath/portway/releases/download/v0.4.4/portway-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "da90e18e226b85ec7551b1da535381514943e943d6183bbaa964f712285afc68"
    end

    on_intel do
      url "https://github.com/rath/portway/releases/download/v0.4.4/portway-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "194017e01d8e38a030dd481d87e48c2c01573f7212365ca9cc186c70a84a58b0"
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
