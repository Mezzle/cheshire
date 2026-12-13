# LT065-f3 boot status and driver evidence

13 December 2026. Static review of the [Sky source kit](source-kit.md). No TV access, compilation or device tests. The [boot recipe](boot-recipes.md) and the retail unit answer different questions.

## Can this unit report secure boot?

The Llama kernel package's `0001-Add-support-to-read-secure-boot-efuse.patch` adds a read-only attribute to `drivers/amlogic/efuse/efuse64.c`. The code prints a raw hexadecimal value. It supplies neither a decoded status nor evidence that Sky exposes the reading to owners. The patch appears in the series at line 120. The current retail kernel and the production configuration remain unknown.

[Sky's System info guide](https://www.sky.com/help/articles/sky-software-updates) identifies hardware and build versions. Use those to ask Sky for a matching service diagnostic or confirmation for the specific unit. Ask separately whether the original loader accepts an owner-built kernel, whether an owner can enrol a signing key, and what recovery Sky supports. A hardware security setting alone cannot settle all three questions. Do not infer a value from a different board, a model number or a recovery screen.

## What we can check without the TV

The paths below are relative to the nested source archives under `sources/arm-rdk-linux-gnueabi/`. The outer package includes patches separately from the original source. The evidence here concerns the source and intended configuration, not a compiled release.

### Xbox and panel

- In `linux-meson-4.9.113+gite5908f30e2-r2`, the nested kernel tarball has SHA-256 `d90c49a7ddbd683c234b3d8b4b0702e63905698bd0192e5cb42b5a637cc7feac`. Under `git/drivers/amlogic/media/`, `vin/tvin/hdmirx/hdmi_rx_drv.c:231` matches the exact Rev B receiver string `amlogic, hdmirx_tm2_b`. The neighbouring `vdin/vdin_drv.c` supplies video input code. Still needed are the userspace path for source selection, audio routing and measured game latency.
- `vout/lcd/lcd_tv/lcd_drv.c` implements V-by-One control. The outer package's `llama.cfg:4` enables AS3824 local dimming and the patch series includes its driver and probe fix. Check the actual revision before selecting panel timings.

### Sound

The device tree names TAS5805 endpoints, but `llama.cfg:1–3` enables TAS5766 and TAS5825 and disables TAS5805. The apparent conflict has an explanation. In `0005-RDK-kernel-add-drivers-for-tas5825-5766.patch:6591–6594` the TAS5825M driver matches the string `ti,tas5805`. The LLAMA-2819 patch adds separate speaker configuration files. Do not use the device tree label alone as a part number. Check the final patched driver and board-specific tuning before testing audio.

### Plex

The `media-modules-gitb0fa93eba1-r0` source tarball has SHA-256 `967aed4c43c16d4fc2bb90a928a6c3b699b999454eb0f472ee579cf6b9abfff3`. Under `git/`:

- `drivers/frame_provider/decoder/h265/vh265.c:12503–12521` requests HEVC firmware. `drivers/common/firmware/firmware_cfg.h:19` names `video_ucode.bin`.
- The archive includes `firmware/video_ucode.bin` (1,804,032 bytes). Its strings include `tm2_hevc_mmu.bin` and `tm2_h264_multi.bin`. That establishes a credible firmware candidate. Loading, compatibility and redistribution rights remain unverified.
- The decoder interfaces in `drivers/amvdec_ports/decoder/` include H.264 and HEVC. A Plex client still needs a working userspace decoder path. Verify hardware acceleration independently of Plex Direct Play, which describes what the server sends.

## Follow-up

The [offline build](offline-build.md) produced the kernel, drivers and CAD2 device tree. The v13 tree still lacks a memory definition.

## Next tests

1. For Android, establish whether a matching vendor implementation exists for HDMI input, audio, graphics and media codecs. Linux driver source alone cannot supply those Android interfaces.
2. Require a documented boot and restore route before a donor-board test. First prove an owner kernel runs, then panel and sound, then switching between HDMI and a local app. Test HEVC locally before adding Plex. Leave the working set untouched.
