# Homebrew formula for libmsi2500.
#
# Lives in a tap (github.com/ErikThiart/homebrew-sdr, Formula/msi2500-sdr.rb):
#   brew install ErikThiart/sdr/msi2500-sdr
# packaging/homebrew/update.sh fills in url and sha256 for a release tag.
class Msi2500Sdr < Formula
  desc "Waveglass Core: driver for Mirics MSi2500/MSi001 USB SDR receivers"
  homepage "https://github.com/ErikThiart/waveglass-core"
  url "https://github.com/ErikThiart/waveglass-core/archive/refs/tags/v1.0.3.tar.gz"
  sha256 "42a8072a4233efcbeae1dab457dd4c0334afeb84071ae56e7891b4131f7e7874"
  license "MIT"
  head "https://github.com/ErikThiart/waveglass-core.git", branch: "main"

  bottle do
    root_url "https://github.com/ErikThiart/homebrew-sdr/releases/download/msi2500-sdr-1.0.3"
    sha256 cellar: :any, arm64_tahoe:   "8c499dd4393ad9124cdb966d5e03026c191d3c0435e526dc68672532337ba5c0"
    sha256 cellar: :any, arm64_sequoia: "bd51423dfb7357b56b29547ee4f6a51fe46b52632b6c1dbe443fd64766ac72d9"
    sha256 cellar: :any, sequoia:       "7b22f135cf62717e91e7752ef031228d7e804f62f1feb9af32cc9d1a66b1506b"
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
