# Can the retail LT065-f3 boot an owner-built OS?

**Unproven as of 13 December 2026, but there is now a route to test.** Keep the TV on stock firmware. The public kit contains a UK build recipe and evidence of integrity checks. It does not establish which images the retail board accepts. [Sky’s recovery procedure](retail-boot-evidence.md) covers interrupted updates. It gives no assurance that recovery will still work after changing a bootloader.

Sky's 2021 U-Boot source signature-checks kernels loaded with a plain `bootm`, but not with `booti` or with `bootm`'s step-by-step subcommands. If the retail bootloader matches, an owner with access to the U-Boot prompt could boot their own kernel from USB without changing the bootloader or writing to the eMMC. See [an unchecked boot path](#an-unchecked-boot-path-in-sky-u-boot) and [issue #9](https://github.com/Mezzle/cheshire/issues/9).

## What the build files tell us

All references below are to the [Sky kit inventoried here](source-kit.md), under `sources/arm-rdk-linux-gnueabi/`. I read archive members as data. I did not run vendor tools or build, flash or boot an image.

### Bootloader

In `u-boot-1.99-r1/u-boot-1.99-r1-recipe.tar.gz` (SHA-256 `02948e3345f85bbf63397c9736bc01a16ad3072d821b079d8a1b0d85d62f550c`):

- `u-boot_2015.01.bbappend`, lines 7–23, selects Llama and UK-specific changes. The UK changes cover the amplifier, remote and storage layout. The base recipe lists firmware components BL2, BL30 and BL31 separately from U-Boot (BL33) at lines 18–33. Building U-Boot alone would leave other stages unresolved.
- `u-boot_2015.01.bb`, lines 81–115, explicitly branches on the distribution feature `secure-u-boot`. One path packages a BL32 trusted OS component. The other omits that step. Neither path reveals the retail chip’s factory configuration or whether the stock loader accepts an owner-built kernel. The kit's [package inventory](packages.txt) has no separate entries for the referenced OP-TEE scripts or secure BL32 dependency. A self-contained rebuild remains unverified.
- `u-boot-meson.inc`, lines 88–90, copies USB and SD artefacts to a build output directory. That shows what the build produces. It says nothing about which ports or images the retail TV can boot from.

### Kernel and filesystem

In the `linux-meson-4.9.113+gite5908f30e2-r2` package, the nested recipe archive has SHA-256 `421d939c50bb6a1246ae020e003738cca9a5a6d4d83bbfd52c2a7fb531a4243e`. Its `linux-meson_4.9.bbappend` includes the T962X3 board files (lines 13–19), selects a patch to read the secure boot eFuse for Llama (line 55) and conditionally adds two dm-verity patches (lines 59–60). The ability to read a hardware setting does not disclose its value.

[Linux dm-verity](https://docs.kernel.org/admin-guide/device-mapper/verity.html) checks the integrity of stored blocks. Evidence of its use cannot independently establish whether a bootloader authenticates a kernel.

The kernel package’s **series** file lists the eFuse patch at line 120 and both conditional dm-verity patches at lines 123–124. This is stronger evidence than finding the files in the archive alone. The packaged patch list selected them. It still cannot establish runtime enforcement on a specific TV or identify the current retail build.

## An unchecked boot path in Sky U-Boot

Static review on 13 December 2026 of the BL33 archive (SHA-256 `fe87ed2a4aedf062260eef612429a3c6ae44dd1d298327057b6c909f61ba3c3a`) with every patch in `series.subdir.bl33_v2015` applied. All applied cleanly. Paths omit `git/`. Nothing was built or run, and no TV was touched.

### Which boot commands check signatures

- A plain `bootm <addr>` reaches `aml_sec_boot_check` at `common/cmd_bootm.c:208`, and lines 303–321 handle the signed header when the chip reports boot verification. Sky's normal boot (`storeboot`) and every recovery path use this form.
- `bootm` subcommands (`bootm start`, `loados`, `prep`, `go`) return through `do_bootm_subcommand` at line 194, before line 208. The subcommand table (lines 54–68) is unconditional, and neither `do_bootm_states` nor `common/bootm.c` calls `aml_sec_boot_check`. This path probably accepts the same image formats as plain `bootm`, including 32-bit kernels. That is untested.
- `do_booti` at `common/cmd_bootm.c:922` checks only the ARM64 image magic (line 853) before jumping to the kernel. It has no signature check. `board/amlogic/configs/tm2_t962x3_ab301_v1.h:680` enables `CONFIG_CMD_BOOTI`.
- `go` and `bootz` are not built. `CMD_GO` defaults to off in `common/Kconfig:56–58` and the board header sets neither.
- The header enables `CONFIG_CMD_FAT` and `CONFIG_CMD_USB` (lines 684 and 605), so a kernel can be read from a USB stick. `CONFIG_FAT_WRITE` is not set.

### Reaching the U-Boot prompt

Either unchecked path needs someone to type or script it. The source suggests three ways in. Bare line numbers below refer to `board/amlogic/configs/tm2_t962x3_ab301_v1.h`. None is confirmed on a retail set.

1. **Serial console.** UART index 2 at 115200 (lines 53–55), `CONFIG_BOOTDELAY 1` (line 718), and no keyed or silent autoboot setting. A value stored in the eMMC environment can override the delay.
2. **Stored environment.** U-Boot's environment is checksummed, not signed. Writing it over eMMC in-system programming could change `storeboot` directly, or set `upgrade_step=3` so that `upgrade_check` runs `update`. That path loads `aml_autoscript` from a FAT USB stick (`recovery_from_udisk`, lines 306–311), and `common/cmd_autoscript.c` checks only the image CRC.
3. **Linux root.** `reboot update` would reach `update` (line 197), but needs root on the running system.

`upgrade_key` (GPIOAO_3, line 389) and `irremote_update` (line 394) are defined, but nothing in `CONFIG_PREBOOT` (line 404) or elsewhere in BL33 calls them. The source shows no button or remote trigger for owners. BL33 doesn't contain the code that detects Sky's hold-Standby recovery, so whether that recovery reaches the USB script is unknown.

### Limits

- This is the source Sky published in 2021. Later retail bootloaders may remove `booti`, add a check to either path or close the console. Confirm with `version`, `help booti` and `help bootm` at the prompt, or by searching the BL33 binary in an [eMMC backup](https://github.com/Mezzle/cheshire/issues/5).
- `booti` accepts only 64-bit ARM images. The [offline build](offline-build.md) is a 32-bit kernel, so it would need the `bootm` subcommand path or an arm64 rebuild.
- The secure-world stages (BL31, BL32) stay Sky's. DRM and anything depending on Sky's keys will likely remain unavailable.
- Sky's update path calls `defenv_reserv` (`board/amlogic/tm2_t962x3_ab301_v1/tm2_t962x3_ab301_v1.c:622–628`), which may reset a changed environment.

## Decision for Cheshire

The lowest-impact milestone would be running a temporary owner-built kernel with the original bootloader and storage intact. Booting from USB with `booti` or the `bootm` subcommands, typed at the serial console, would meet it. Test that on a donor board first. Replacing the loader is a separate question. A documented owner boot facility or a reproducible demonstration on a matching retail board would change the assessment. Record the board revision, stock build, evidence that the new kernel ran, and how the original system was restored. A recovery screen or a successful compilation alone cannot demonstrate that.

Keep Android and Linux behind the same boot decision. If the retail board cannot load an owner kernel, changing OS will not resolve that constraint. Retain the replacement board as the fallback.
