class Portway < Formula
  desc "Compression-first HTTP forwarder"
  homepage "https://github.com/rath/portway"
  url "https://github.com/rath/portway/releases/download/v0.7.0/portway-aarch64-apple-darwin.tar.gz"
  version "0.7.0"
  sha256 "e27d4357b1fb608eed3ffeed1cd45b5c0861f8317a08ef4c21f748659d3090ca"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/rath/portway/releases/download/v0.7.0/portway-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9eaf6ad498667d9326699cd454dd3d018e4013e52d653609fdc44a1fb8cb405c"
    end

    on_intel do
      url "https://github.com/rath/portway/releases/download/v0.7.0/portway-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "deb6d2ef42b9fa73b12b4db71478e3557b5d2e1d665091ae08b578a861ec25ef"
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
