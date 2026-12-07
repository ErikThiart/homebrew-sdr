# Homebrew tap for Waveglass

```bash
brew install ErikThiart/sdr/msi2500-sdr
```

That installs [Waveglass Core](https://github.com/ErikThiart/waveglass-core), the open-source driver for USB radio receivers built on the Mirics MSi2500 chip (SDRplay RSP1 and its many clones): the `libmsi2500` library, its headers and pkg-config file, and the `msi_*` command-line tools. Plug the receiver in and run `msi_info` to check it's found.

For the Mac app, see [erikthiart.com/waveglass](https://erikthiart.com/waveglass/). A workflow here checks for a new Waveglass Core release every day, moves the formula to it and builds the bottles, so `brew upgrade` picks it up. Bug reports belong in [Waveglass Core](https://github.com/ErikThiart/waveglass-core/issues).
