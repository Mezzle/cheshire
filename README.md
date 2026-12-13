# Cheshire

Can a first-generation Sky Glass run a launcher that puts the Xbox first and lets you install Plex?

Start with the original 65-inch LT065-f3 board. Prefer Android if its TV drivers are available. Linux with installable apps is also worth investigating. A replacement mainboard is the fallback.

## What would count as working?

1. From standby, return to the last HDMI input. From Home, reach the Xbox in one press. Keep the other inputs available.
2. Install and update a media app. Play a known local file in Plex and check the server dashboard for Direct Play.
3. Check the remote, sound and backlight across a standby cycle. Test 4K, HDR and multichannel sound separately.

## Boot Cheshire Virtual

With Docker running, open a terminal in the repository and run:

```sh
./virtual/run.sh
```

The first build downloads Debian packages. QEMU then boots a 32-bit ARM guest with 256 MiB of RAM and no network. At the BusyBox prompt, try `uname -a` and `cat /etc/os-release`. Type `exit` to power off. Ctrl-C stops the whole VM. Each boot starts with a fresh filesystem.

The script saves the kernel and initramfs in `virtual/out/`. Edit [init](virtual/init) and rerun the script to change the guest. This uses Debian’s armmp kernel on QEMU’s generic Arm board. It tests early userspace only. The Sky kernel, TV drivers and graphical interface are outside this build.

## Research

The [application platform review](docs/application-platform.md) found a Sky engineering test that gives another programme the screen on the existing OS. It assumes privileged access. See [what a Glass owner can request in Great Britain](docs/owner-rights.md) and [how to run the local Westeros input test](docs/westeros.md). We have no confirmed way to set Cheshire as Home on a retail TV.

The [offline build](docs/offline-build.md) produced a 32-bit ARM kernel and a CAD2 device tree. The v13 tree still fails. See [secure boot diagnostics](docs/diagnostic.md) and [Android compatibility](docs/android-gap.md).

**Boot remains unproven.** The [installation review](docs/owner-installation.md) found no supported way to load an owner-built OS on a UK retail set.

The [owner signing review](docs/owner-signing.md) and [retail diagnostics review](docs/retail-diagnostics.md) distinguish build options from controls available on the TV. See [the bootloader and kernel evidence](docs/boot-recipes.md) and [what retail recovery does](docs/retail-boot-evidence.md).

- [Sky's source kit](docs/source-kit.md) records what Sky shipped and how to reproduce the inventory.
- [Gen 1 feasibility](docs/sky-glass-gen1.md) covers the hardware and OS options.

No prototype has run on a TV. Establish a documented boot and recovery route before testing on a donor board. Keep the working set untouched.

[Board support evidence](docs/board-support.md) covers the read-only diagnostic, Xbox input, display, sound and Plex decoder firmware.
