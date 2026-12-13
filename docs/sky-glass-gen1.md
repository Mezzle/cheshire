# Sky Glass Gen 1 · LT065-f3-blu

**Keep the original board as the first candidate.** Neither AOSP nor Linux has a demonstrated installation route in the public documents reviewed. The first decision is whether an owner can boot an alternative image and restore Sky’s software. The second is whether the TV can still switch between installed apps and live Xbox HDMI input. No device tests were run.

## Known hardware

[Comcast’s Sky Glass Gen 1 specifications](https://docs.developer.comcast.com/docs/device-specs) list an Amlogic T962X3, 4 GB RAM, 32 GB iNAND, a 3840 × 2160 panel at 60 Hz, 112 dimming zones on the 65-inch model and six speakers in a 3.1.2 layout. Stock features include three HDMI inputs, HDCP 2.2, ALLM, CEC, eARC, HDR10 and Dolby Vision. Use 4K60 as the Xbox target. The HDMI 2.1 label alone gives no basis for expecting 120 Hz.

[Sky’s October 2021 disassembly guide](https://static.skyassets.com/contentstack/assets/blt7f2b03fd02c7fe60/blt2e6a148c84298a42/615c8f96c34d415711f7ea93/download?disposition=inline) covers the LT065-f3-zzz family (§1). It lists panel `LVA650V980785560MDX` and main board `317GAAMBC49ZWL` (“Scalar Board”, §4). The diagram distinguishes the main, timing controller (T-Con), driver and power boards (§5.3.1). Treat these as reference parts pending confirmation of the specific set’s revision. Sky provides the guide for professional recycling and gives no panel pinout.

## Original board

**Boot and recovery come first.** Seek a manufacturer-supported way to load an owner-built image and a documented recovery path with matching stock firmware. Both remain unconfirmed. A kernel source release alone would establish neither. Leave flash untouched until both are available.

- **AOSP.** [Google’s generic system image requirements](https://source.android.com/docs/core/tests/vts/gsi) assume a Treble Android device with an unlockable, unlocked bootloader and a flashing route. There is no evidence here of a compatible Android vendor implementation or fastboot on this set. Without those, budget for a board-specific port. [Android’s TV Input Framework](https://source.android.com/docs/devices/tv) relies on a manufacturer system input for HDMI passthrough. An installed app cannot supply the missing receiver and audio drivers.
- **Linux.** The [upstream Amlogic device tree list](https://github.com/torvalds/linux/blob/master/arch/arm64/boot/dts/amlogic/Makefile) has no obvious Sky Glass, LT065 or T962X3 target. [Sky’s kit](source-kit.md) contains vendor device trees naming LT065-f3 and a Linux 4.9.113 source package. Check the firmware and drivers for panel timing, dimming, sound, networking, remote, video decoding and HDMI reception. For example, [SEI610’s HDMI transmitter](https://github.com/torvalds/linux/blob/master/arch/arm64/boot/dts/amlogic/meson-sm1-sei610.dts) drives an external screen. It says nothing about receiving Xbox video.

## Acceptance tests for either OS

1. **TV operation.** Confirm a stable picture, brightness control, sound, network, remote and standby/resume. Install and update an app, then confirm it survives a restart.
2. **Xbox.** Compare against stock on the same port. Check 4K60 picture and synchronised sound, HDR, game latency and ALLM. Switch back and forth from an app, reconnect the console and repeat after standby. Check protected playback separately from gameplay.
3. **Plex.** First confirm a remote-friendly client for the target OS and CPU. [Plex lists Linux HTPC packages](https://support.plex.tv/articles/htpc-getting-started/), but [Flathub’s build](https://github.com/flathub/tv.plex.PlexHTPC/blob/master/flathub.json) targets x86-64 only. For Android, verify installation on the actual build. [Plex’s smart TV format table](https://support.plex.tv/articles/203810286-what-media-formats-are-supported/) excludes Android TV. Try H.264/AAC and high-bitrate 4K HEVC HDR with the intended audio tracks and subtitles. Record [Direct Play, Direct Stream or transcoding](https://support.plex.tv/articles/200430303-streaming-overview/) for each. Server-side video conversion can mask missing hardware decoding.

## Fallback if the original board is blocked

Only pursue a replacement TV controller if its supplier documents compatibility with the exact panel and T-Con, signal mapping, power sequencing, backlight and local dimming, amplifier and speakers. Require installable apps and a documented 4K60 HDMI **input** with low-latency switching. Reapply the same tests. No compatible replacement was established from these sources. Defer purchases until those interfaces are confirmed.

For the boot decision, see [the UK build recipes](boot-recipes.md) and [retail recovery evidence](retail-boot-evidence.md).
