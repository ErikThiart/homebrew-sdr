# Homebrew formula for libmsi2500.
#
# Lives in a tap (github.com/ErikThiart/homebrew-sdr, Formula/msi2500-sdr.rb):
#   brew install ErikThiart/sdr/msi2500-sdr
# packaging/homebrew/update.sh fills in url and sha256 for a release tag.
class Msi2500Sdr < Formula
  desc "Waveglass Core: driver for Mirics MSi2500/MSi001 USB SDR receivers"
  homepage "https://github.com/ErikThiart/waveglass-core"
  url "https://github.com/ErikThiart/waveglass-core/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "0431729d73073aab88d03272e1632e81a0b412cfaeb7d92a4607c5b8fda53f72"
  license "MIT"
  head "https://github.com/ErikThiart/waveglass-core.git", branch: "main"

  bottle do
    root_url "https://github.com/ErikThiart/waveglass-core/releases/download/v1.0.2"
    rebuild 1
    sha256 cellar: :any, arm64_tahoe:   "acb12bb370682a49cde1a7e55c96bbad36a4c497f12e2aaa434da6c81789696a"
    sha256 cellar: :any, arm64_sequoia: "59ccba873322c9317e69100a0721c5bba0cfef49c29b7f28aaaac44bd0d2db8c"
    sha256 cellar: :any, sequoia:       "73ec13774eaafc89d468c6fb237f4ef055a443ac88cc13496094ba8b74d93053"
  end

  depends_on "pkg-config" => [:build, :test]
  depends_on "libusb"

  def install
    system "make", "PREFIX=#{prefix}"
    system "make", "install", "PREFIX=#{prefix}"
    doc.install "README.md", "CHANGELOG.md", "docs/API.md", "docs/DSP.md"
  end

  def caveats
    <<~EOS
      No driver install is needed on macOS. Plug the receiver in and run:
        msi_info
      For SoapySDR applications (GQRX, SDR++, CubicSDR), build the module from
      the source's soapy/ folder; see the README.
    EOS
  end

  test do
    (testpath/"t.c").write <<~C
      #include <msi2500.h>
      #include <stdio.h>
      #include <string.h>
      int main(void) {
        uint32_t bw[8];
        if (strcmp(msi_version(), MSI2500_VERSION)) return 1;
        if (msi_list_bandwidths(bw, 8) != 8) return 2;
        printf("%s %d\\n", msi_version(), msi_device_count());
        return 0;
      }
    C
    flags = shell_output("pkg-config --cflags --libs libmsi2500").chomp.split
    system ENV.cc, "t.c", "-o", "t", *flags
    assert_match version.to_s, shell_output("./t")
  end
end
