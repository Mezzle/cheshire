# Sky Glass source kit

Checked 13 December 2026. Sky links a [Software Platform Kit](https://www.sky.com/opensourcesoftware/SkyGlass/downloads.html) and [licence notices](https://www.sky.com/opensourcesoftware/SkyGlass/SkyGlass_ossl.html) from its [open-source page](https://www.sky.com/opensourcesoftware/SkyGlass/). The kit is a collection of source packages. Sky does not identify the installed firmware release of an individual TV on that page.

## Reproduce the inventory

Run in a scratch directory. The download is about 2.42 GB. Listing the archive does not run the build tools it contains.

```sh
curl -fL https://www.sky.com/opensourcesoftware/downloads/SkyGlass/skyglass_spk.tar.bz2 -o skyglass_spk.tar.bz2
shasum -a 256 skyglass_spk.tar.bz2
tar -tjf skyglass_spk.tar.bz2 > inventory.txt
awk -F/ 'NF == 4 && $4 == "" {print $2 "/" $3}' inventory.txt | sort -u > packages.txt
```

Sky's server reported 2,419,136,863 bytes and a Last-Modified date of 2 May 2024. That date describes the download and cannot establish the build date of a TV's software.

The downloaded archive has SHA-256 `f7b50155347698b3da2fe9c41866452f3469bf7e4a701ec7642513e34f608b88`. The [inventory](packages.txt) records 232 distinct package directories across 2,950 archive entries. Of those directories, 159 target ARM RDK, 71 sit under x86-64 Linux and two are architecture-independent. This counts source directories, not installed packages.

## What the archive establishes

Under `sources/arm-rdk-linux-gnueabi/` the kit includes a vendor kernel package named `linux-meson-4.9.113+gite5908f30e2-r2`. This identifies the kernel source in this kit. It does not tell us what is running on the living-room TV.

The kernel package contains several device trees for the Llama family. Start with `tm2_revb_t962x3_llama_drm_v13.dts` and `tm2_revb_t962x3_llama_drm_cad2.dts`. Both match the processor in [Comcast’s Gen 1 specifications](https://docs.developer.comcast.com/docs/device-specs). A match on processor alone cannot select a board revision. The same package contains T962E2 variants.

The package also includes `0001-Workaround-for-HDMI-input-lockup.patch`, `0029-individual-speaker-volume-control.patch` and `0001-local-dimming-zone-test-from-sysfs.patch`. These are leads for driver review. Their names alone cannot establish that any particular build applied them.

The separate `u-boot-1.99-r1` package contains Llama patches. Its presence establishes that Sky distributed bootloader sources. It gives no assurance that a production set accepts a locally built image.

## Exact model match

Both panel includes contain a node named **LT065-f3**. This is stronger evidence than matching the processor or a spare-parts listing.

- In `mesontm2_t962x3_llama-panel.dtsi` and `mesontm2_t962x3_llama-panel_cad2.dtsi`, lines 982–1026 describe 3840 × 2160 active pixels, a 10-bit link setting, eight V-by-One lanes, two regions and backlight index 8. The link setting alone does not establish the panel's native bit depth.
- The backlight entry uses a 16 × 7 grid (lines 1317 and 1324 respectively), matching Comcast’s 112 zones. The CAD2 entry names `ldim_as3824_65`.
- The two profiles differ in signal drive and panel start-up delays. Do not treat them as interchangeable. Neither identifies the LCD cell manufacturer.
- The Rev B v13 and CAD2 board files include their respective panels at line 22. They declare an HDMI receiver compatible with `amlogic, hdmirx_tm2_b` at lines 885 and 919 respectively, and reference three TAS5805 audio endpoints at lines 373 and 382. This is evidence for an input path relevant to Xbox. A device tree describes hardware, and cannot show that a new OS can switch inputs or play the audio.

To check the panel entries from the original download, run this in the scratch directory:

```sh
kernel=sources/arm-rdk-linux-gnueabi/linux-meson-4.9.113+gite5908f30e2-r2
tar -xOjf skyglass_spk.tar.bz2 "$kernel/mesontm2_t962x3_llama-panel_cad2.dtsi" | sed -n '982,1026p;1311,1327p'
```

## Follow-up

The [driver review](board-support.md) traced HDMI input, local dimming and audio. The [offline build](offline-build.md) linked those drivers into the kernel. The [installation review](owner-installation.md) found no documented way to boot that kernel on a retail set.
