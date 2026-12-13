# Cheshire

Can a first-generation Sky Glass run a launcher that puts the Xbox first and lets you install Plex?

Start with the original 65-inch LT065-f3 board. Prefer Android if its TV drivers are available. Linux with installable apps is also worth investigating. A replacement mainboard is the fallback.

## What would count as working?

1. From standby, return to the last HDMI input. From Home, reach the Xbox in one press. Keep the other inputs available.
2. Install and update a media app. Play a known local file in Plex and check the server dashboard for Direct Play.
3. Check the remote, sound and backlight across a standby cycle. Test 4K, HDR and multichannel sound separately.

## Research

The [offline build](docs/offline-build.md) produced a 32-bit ARM kernel and a CAD2 device tree. The v13 tree still fails. See [secure boot diagnostics](docs/diagnostic.md) and [Android compatibility](docs/android-gap.md).

**Boot remains unproven.** The [installation review](docs/owner-installation.md) found no supported way to load an owner-built OS on a UK retail set.

The [owner signing review](docs/owner-signing.md) and [retail diagnostics review](docs/retail-diagnostics.md) distinguish build options from controls available on the TV. See [the bootloader and kernel evidence](docs/boot-recipes.md) and [what retail recovery does](docs/retail-boot-evidence.md).

- [Sky's source kit](docs/source-kit.md) records what Sky shipped and how to reproduce the inventory.
- [Gen 1 feasibility](docs/sky-glass-gen1.md) covers the hardware and OS options.

No prototype has run on a TV. Establish a documented boot and recovery route before testing on a donor board. Keep the working set untouched.

[Board support evidence](docs/board-support.md) covers the read-only diagnostic, Xbox input, display, sound and Plex decoder firmware.
