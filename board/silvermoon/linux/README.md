# Kernel patches

Linux 6.18.64 (kernel.org) plus these patches. The PXA168 / Chumby 8 support
(display, audio, touchscreen, SPI, pin control, DMA, USB, SD/SDIO, reboot) is
Doug Brown's work (https://github.com/dougg3/silvermoon-linux); his authorship
is kept on his patches. The rest are fixes found while bringing up 6.18:
UART and PWM resets, the audio clock, iWMMXt context switching, SDHCI high
speed, Wi-Fi power management and reconnects, reboot by power cycle, the
card-detect pins and the top button.

`linux.config` is Doug Brown's chumby8 kernel config; `generic.fragment`
adds what this distribution needs on top.

To regenerate the patches from a kernel git tree with the series on a branch:

    git format-patch --no-signature -o patches v6.18.64..<branch>
