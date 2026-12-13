# Can the retail LT065-f3 boot an owner-built OS?

**Unproven as of 13 December 2026.** Keep the TV on stock firmware. The public kit contains a UK build recipe and evidence of integrity checks. It does not establish which images the retail board accepts. [Sky’s recovery procedure](retail-boot-evidence.md) covers interrupted updates. It gives no assurance that recovery will still work after changing a bootloader.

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

## Decision for Cheshire

The lowest-impact milestone would be running a temporary owner-built kernel with the original bootloader and storage intact. Replacing the loader is a separate question. A documented owner boot facility or a reproducible demonstration on a matching retail board would change the assessment. Record the board revision, stock build, evidence that the new kernel ran, and how the original system was restored. A recovery screen or a successful compilation alone cannot demonstrate that.

Keep Android and Linux behind the same boot decision. If the retail board cannot load an owner kernel, changing OS will not resolve that constraint. Retain the replacement board as the fallback.
