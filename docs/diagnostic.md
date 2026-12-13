# Reading the Llama secure boot diagnostic

**The published code exposes a raw value. The retail setting is unknown.** This is a static review of [Sky’s source kit](source-kit.md). No commands were sent to a TV.

## How to obtain a meaningful answer

[Sky’s System info page](https://www.sky.com/help/articles/sky-software-updates) gives the hardware and build versions. Ask Sky or an authorised service engineer whether that combination reports secure boot enforcement, which boot stages it covers, and whether the owner can load an independent kernel. The versions alone cannot answer those questions. No owner-facing status screen or supported retail shell was established.

If an engineer already has an authorised Linux diagnostic shell on a matching build with sysfs mounted at `/sys`, the source predicts this read-only query:

```sh
cat /sys/class/efuse/efuse_lic0
```

The expected output is labelled `[efuse_lic0]` and contains eight hexadecimal digits. A successful read needs a documented interpretation for that silicon revision. The patch prints the whole word and gives no bit definition. Treat a missing file, access error or undecoded value as **unknown**. A reading from a donor board only describes that donor.

## How the path was derived

References below use the `linux-meson-4.9.113+gite5908f30e2-r2` package. Line numbers for C files refer to the unpatched kernel archive.

- `series:120` selects `0001-Add-support-to-read-secure-boot-efuse.patch`. It adds `__ATTR_RO(efuse_lic0)` to the class attributes. Its read handler returns `-EACCES` if no register resource was mapped. The handler has no write operation.
- `drivers/amlogic/efuse/efuse64.c:40,600–602,739` names the class `efuse`, attaches the attributes and registers it. `drivers/base/class.c:122–129,206,588` places those files directly on the class. This predicts the path above without a device subdirectory.
- `drivers/amlogic/efuse/Makefile` selects this driver for ARM64 or ARM64_A32 with AMLOGIC_EFUSE enabled. The supplied `arch/arm/configs/meson64_a32_defconfig:45,246` selects both ARM64_A32 and AMLOGIC_EFUSE. The retail kernel configuration remains unverified.
- Both Rev B T962X3 trees enable the eFuse node (`tm2_revb_t962x3_llama_drm_v13.dts:2044` and `tm2_revb_t962x3_llama_drm_cad2.dts:2113`). Their shared `mesontm2_llama_revb.dtsi:1768–1777` declares the LIC0 resource. The Rev A tree also enables the node (`tm2_reva_t962x3_llama_drm.dts:2079`), but its supplied `mesontm2_llama.dtsi:1689–1698` omits the resource. The board revision therefore matters even for a read. The node’s `okay` status refers to the driver, not secure boot enforcement.

## A separate status query in U-Boot

Sky's `u-boot-1.99-r1-bl33.tar.gz` contains a more direct candidate. In `git/common/cmd_efuse.c:253–300`, the read-only **query SecureBoot** handler returns 1 for enabled and 0 for disabled. These are the handler's return values. It does not print a status line. Its inclusion depends on `CONFIG_CMD_EFUSE` in `git/common/Makefile`. There is no evidence here that Sky exposes the command to owners or even compiled it into retail firmware.

The TM2 header `git/arch/arm/include/asm/arch-tm2/secure_apb.h` defines the status query's `AO_SEC_SD_CFG10` and the Linux driver's `EFUSE_LIC0` separately. **Do not apply the U-Boot interpretation to the Linux reading.** An authorised service report would need to identify the source of the status and which boot stages it covers.

The [offline kernel build](offline-build.md) links `efuse_lic0_show` into the ARM kernel. That confirms inclusion in our reconstruction only. No register has been read on a TV.
