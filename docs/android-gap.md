# Android on the original Sky Glass board

**Treat Android as a board port.** Sky's published configuration already enables Android's Binder inter-process communication driver. That is useful for a port, but a [generic Android system image](https://source.android.com/docs/core/tests/vts/gsi) expects a compatible Android vendor implementation. I found no evidence of one for this TV in the files reviewed.

## What the source kit contains

Static review on 13 December 2026. Paths refer to the [inventoried kit](source-kit.md) under `sources/arm-rdk-linux-gnueabi/`. The kernel package is `linux-meson-4.9.113+gite5908f30e2-r2`. Its `defconfig` is an input to a build. It cannot identify the running TV's configuration.

- **Architecture.** Lines 5, 398, 435 and 547 select ARM, ARM64_A32, CPU_V7 and AEABI. Start with a 32-bit ARM kernel target. Check the final kernel ELF and the userspace ABI before choosing an Android build or Plex client. The processor model alone cannot guarantee support for a 64-bit-only app.
- **Android facilities.** Lines 5235–5237 enable Binder IPC and name `binder,hwbinder,vndbinder`. Lines 4791, 4795 and 5712 enable ashmem, ION and SELinux. The nested kernel contains `git/drivers/android/binder.c`. The presence of these features does not establish a working Android framework or device security policy.
- **Graphics.** Lines 1748 and 1753–1754 select Meson DRM, its panel driver and ION integration. The outer kit also includes a Dvalin package with a Llama Mali monitoring patch. Neither identifies an Android [buffer allocator](https://source.android.com/docs/core/graphics/arch-bq-gralloc) or [Hardware Composer](https://source.android.com/docs/core/graphics/hwc) implementation.
- **Video.** Kernel patch series entry 31 imports Android R video changes, including changes to the VDIN input interface. In the nested `media-modules-gitb0fa93eba1-r0` archive, `git/drivers/amvdec_ports/test/Android.mk` builds the `vcode_m2m` test executable and links `libamffmpeg`. That build file establishes an Android test target. It leaves integration with the Android media framework unresolved.

## What would change the assessment?

The outer archive listing, [package list](packages.txt) and nested kernel and media module listings contain no file named `BoardConfig.mk`, `AndroidProducts.mk`, `vendor.img`, `system.img`, `manifest.xml` or `audio_policy_configuration.xml`. This check does not cover every nested archive or Sky's private software.

1. **Find a matching vendor implementation.** Look for an authoritative T962X3 TV board support package with the Android release, CPU ABI, [device manifest](https://source.android.com/docs/core/architecture/vintf/objects) and compatible graphics and audio components. Check that the panel and amplifier revisions match. A set-top box on the same chip would still leave HDMI reception unresolved.
2. **Prove the Xbox path.** Trace the [receiver driver](board-support.md) into a manufacturer [TV input](https://source.android.com/docs/devices/tv) and the [audio HAL and policy](https://source.android.com/docs/core/audio/implement). Require switching from an app to HDMI and back with synchronised audio. A launcher shortcut alone cannot supply this path.
3. **Prove the Plex path separately.** Establish a compatible [Android media component](https://source.android.com/docs/core/media) for the H.264 and HEVC decoders. Verify client installation and hardware decoding separately. A server reporting Direct Play cannot establish hardware acceleration on the TV.

An offline kernel build can confirm the architecture, configuration and compile-time dependencies. It cannot settle [retail boot acceptance](boot-recipes.md) or substitute for these Android components.

## What survived configuration

In the [offline reconstruction](offline-build.md), Binder, ashmem and ION survive and the kernel links Binder. The Llama fragment turns off AUDIT, a dependency of SECURITY_SELINUX in `security/selinux/Kconfig`. Consequently SELinux drops out despite its presence in the base defconfig. A separate build with AUDIT and SECURITY_SELINUX restored links the SELinux objects. That compile test supplies neither Android policy nor a working Android system.
