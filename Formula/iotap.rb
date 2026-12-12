class Iotap < Formula
  desc "Trace the file and network I/O of processes"
  homepage "https://iotap.told.me"
  url "https://github.com/rath/iotap/releases/download/v0.2.3/iotap-aarch64-apple-darwin.tar.gz"
  sha256 "e9be86d785c6a6658d4aa01b0a8b4b0909870e7891e7fb2f34255efc713f103c"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    depends_on "patchelf" => :build
    depends_on "elfutils"
    depends_on "zlib-ng-compat"

    on_arm do
      url "https://github.com/rath/iotap/releases/download/v0.2.3/iotap-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "037574d6c591e648047924bfaee729665ec2ca8937da24238700bf885da42b96"
    end

    on_intel do
      url "https://github.com/rath/iotap/releases/download/v0.2.3/iotap-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "551179cf67b4d01ce374f07334cfa04ea4dc62adc9e40cff372b489539334176"
    end
  end

  def install
    bin.install "iotap"
    return unless OS.linux?

    # Prebuilt binaries need the same library search paths as a Homebrew build.
    # Homebrew's relocation step selects its loader when the host needs it.
    rpaths = [formula_opt_lib("elfutils"), formula_opt_lib("zlib-ng-compat"), HOMEBREW_PREFIX/"lib"]
    system "patchelf", "--set-rpath", rpaths.join(":"), bin/"iotap"
  end

  def caveats
    <<~EOS
      Tracing needs root: sudo iotap --tui <PID>
      Replaying a recording does not: iotap --replay <FILE>
      Linux tracing needs kernel 5.8 or newer with BPF and syscall tracepoints.
    EOS
  end

  test do
    assert_equal "iotap #{version}", shell_output("#{bin}/iotap --version").strip
    help = shell_output("#{bin}/iotap --help")
    assert_match "--tui", help
    assert_match "--children", help
    assert_match "--replay", help
    (testpath/"invalid.iotaprec").write "not an iotap recording"
    assert_match "not an iotap recording",
                 shell_output("#{bin}/iotap --replay #{testpath}/invalid.iotaprec 2>&1", 1)
  end
end
