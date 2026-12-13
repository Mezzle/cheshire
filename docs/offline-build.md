# Sky Glass Gen 1 offline kernel build

On 13 December 2026 the reconstructed Llama configuration produced Linux 4.9.113 for 32-bit ARM. No commands were sent to a TV. This tests whether the supplied kernel can compile. It does not produce an installable Sky update or establish retail boot acceptance.

## Results

- The linked `vmlinux` is ELF32 ARM. The compressed `zImage` measured 10,175,880 bytes in this run. The five in-tree modules were ddr_window, zram, gspca_main, lcd and nfs_layout_flexfiles. The separate media build is described below. No Android userspace was built.
- The linked symbol table contains `hdmirx_probe`, `ldim_dev_as3824_probe`, `tas5825m_i2c_probe`, `binder_init` and `efuse_lic0_show`. This goes beyond identifying source files. It establishes that these functions survived configuration and linking.
- The Rev B CAD2 device tree compiled and passed an independent fdtget parse. Its SHA-256 was `d64cfb7b104ca0cafa5dbb3fd147fb5826e0af11b975c9f22a89e20087da48a7`. The merged .config SHA-256 was `eff1b32169a3b3d4a9549d9b5a1b82daa4d0d160e1ead094299f1ca2562d73a4`. These are observations from this toolchain, not vendor reference hashes.
- **Rev B v13 fails.** The shared `mesontm2_llama_revb.dtsi:1118` references `ion_secure_reserved`. CAD2 declares that region at line 123. The supplied v13 tree lacks the definition. Do not invent a reservation from another board revision or force output. This concerns memory layout and says nothing about secure boot.
- The separate [Android configuration check](android-gap.md) links SELinux objects after restoring auditing. The [diagnostic analysis](diagnostic.md) explains why a compiled read handler still leaves the TV's state unknown.

## Reproduce

Use the [Sky kit](source-kit.md) with the recorded SHA-256. From the repository root, set `archive` to the absolute path of the downloaded tarball. The image build uses the network to install Debian packages. Vendor source runs only in disposable containers without networking or writable host mounts. No image or module is installed. The wrapper discards the build tree on exit.

```sh
package=sources/arm-rdk-linux-gnueabi/linux-meson-4.9.113+gite5908f30e2-r2
scratch=$(mktemp -d)
tar -xjf "$archive" -C "$scratch" "$package"
docker build -t cheshire-kernel:bookworm build
build/run.sh "$scratch/$package" probe
build/run.sh "$scratch/$package" kernel
build/run.sh "$scratch/$package" android
```

The optional `v13` mode reproduces the failure and should exit non-zero. The probe checks CAD2, the diagnostic, Binder, audio and HDMI from a fresh extraction. Kernel mode also builds the compressed kernel and modules and checks the linked symbols. Android mode tests only kernel prerequisites.

## Differences from a production build

- [Preparation](../build/prepare.sh) uses the supplied defconfig, selected config fragments and the 188-entry patch series. It approximates the recipe outside Yocto. Some patches apply with offsets or fuzz. GNU patch reported 15 hunks with fuzz in the clean probe. The Bluetooth fragment includes mail metadata that Kconfig ignores with warnings.
- Patch 177 (`0043-tas5825-semaphore-lockup-issue-fix.patch`) expects a duplicate lock in the main volume function and a missing lock in the right channel. After 0042 the duplicate is absent and the right channel already takes the lock. The script verifies the input checksum, omits the redundant removal and treats the existing right-channel acquisition as context. The final main, left and right setters each contain one acquisition, a return check and one release. This is a local reconciliation. Audio behaviour remains untested.
- [Compilation](../build/compile.sh) uses GCC 12.2, ARMv7-A flags and host `-fcommon` for the old device tree compiler. General warnings are non-fatal. Warnings include array bounds diagnostics and writable executable segments. Treat the output as research only. Neither the legacy kernel nor the changes have been validated for deployment.

## Media module build

The [media check](../build/media.sh) applied all 31 entries in the media package patch series and used the 20 module options from its recipe, including the TM2 option. Against the compiled kernel it produced 29 modules including amvdec_h264, amvdec_h265, amvdec_av1 and amvdec_ports. All 693 distinct strong external symbol names reported by nm were present in the combined kernel and module export lists. This checks names only. It does not establish ABI compatibility, firmware loading, hardware decoding or Plex playback.

To repeat this check, extract the sibling package from the same kit into the same scratch directory and run the full build with media enabled.

```sh
tar -xjf "$archive" -C "$scratch" sources/arm-rdk-linux-gnueabi/media-modules-gitb0fa93eba1-r0
build/run.sh "$scratch/$package" media
```
