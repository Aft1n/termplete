class Termplete < Formula
  desc "Terminal autocomplete that learns your choices"
  homepage "https://github.com/aft1n/termplete"
  version "0.1.2"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/aft1n/termplete/releases/download/v0.1.2/termplete-0.1.2-aarch64-apple-darwin.tar.gz"
      sha256 "92897370e4b04e1031da1956abd053e8a911a1ba7b6576c46ee7bcd0d3b7d9bd"
    elsif Hardware::CPU.intel?
      url "https://github.com/aft1n/termplete/releases/download/v0.1.2/termplete-0.1.2-x86_64-apple-darwin.tar.gz"
      sha256 "621ba48a563cf57c1f558f77844dcc2f0f3d719ecd17b9c3e2e7d3f896753020"
    else
      odie "TermPlete supports Apple Silicon and Intel Macs"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/aft1n/termplete/releases/download/v0.1.2/termplete-0.1.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "760bc9e64256721e94e1224c533677fdaa27bae10d1b3b7b4706e3a3f8da1b92"
    elsif Hardware::CPU.intel?
      url "https://github.com/aft1n/termplete/releases/download/v0.1.2/termplete-0.1.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3a7c35328862a3dbfe3f22745f5c34615c1d15b8a79a015fc1e2689a7ae7b63f"
    else
      odie "TermPlete supports ARM64 and x86_64 Linux"
    end
  end

  def install
    bin.install "termplete", "tp"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/termplete --version")
    assert_match version.to_s, shell_output("#{bin}/tp --version")
  end
end
