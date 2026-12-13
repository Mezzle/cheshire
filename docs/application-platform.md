# Can Cheshire replace Sky Home on the original OS?

**UK Sky Glass Gen 1, LT065-f3 · 13 December 2026.** Sky's own Dolby Vision test code describes how to give another programme the screen while keeping Linux and the TV drivers running. That makes a temporary alternative UI a credible engineering goal. The test assumes the operator can already run privileged software. I found no owner-facing way to start such a session, install a launcher or select it on wake.

## What Sky's test does

In the [published kit](source-kit.md), look under `sources/arm-rdk-linux-gnueabi/gstreamer1.0-plugins-base-1.10.4-r0/`.

1. The July 2021 patch `0001-gst-DolbyVision_testapp.patch:14–33` includes a user guide. Its example starts from a root shell on `sky-llama-panel`. USB holds the list of test cases and the media files. The operator starts the helper manually.
2. The nested recipe's `gstreamer1.0-plugins-base_1.10.4.bbappend:4–16` includes the test patches, installs `dv-test-app.sh` under `/lib/rdk/` and adds that directory's contents to the package. This establishes packaging intent. We have no matching retail image manifest.
3. In `dv-test-app.sh:3–17` a comment identifies the current Sky UI. The script stops `sky-appsservice` and starts a Westeros compositor on the Wayland display `main0`. It requests a 1920 × 1080 graphics surface with 3840 × 2160 output at 60 Hz. These dimensions describe the test session.
4. Lines 40–100 use an interactive terminal, GStreamer, the Westeros video sink and RDK TV picture settings. The script expects Dolby Vision controls to remain available after the UI stops. The exit branch at lines 103–105 terminates the test compositor without explicitly restarting Sky's service.

This is source evidence for a separate display session. It does **not** demonstrate USB app installation, automatic launch, reliable restoration of Sky Home or successful execution on a retail TV. The helper is unsuitable as a recovery procedure.

## What normally runs?

The `collectd-5.5.0-r0` recipe's `collectd_%.bbappend:1–8` installs `collectd-llama.conf`. Line 131 enables process monitoring. Lines 819–832 name `appsserviced`, `epg_ui`, `WPEFramework`, `WPEWebProcess`, `WPENetworkProcess`, `SkyCobalt`, `controlMgr` and others. These are names Sky expected to monitor. They do not establish parentage, startup order, or which process draws Home. In particular, the service name in the test and the process name in monitoring are different.

I found no corresponding Sky service definition, app catalogue, owner package format or default launcher setting in the material reviewed. We cannot tell whether Home itself is a web app. A web prototype and a replacement system UI have different requirements.

## What Cheshire could reuse

| Goal | Evidence in the ARM packages | Remaining question |
| --- | --- | --- |
| Navigate a web UI | In `linux-meson`, `mesontm2_llama_revb.dtsi:1129–1154` maps arrows, Enter, Escape and Home. The `wpe-webkit` patch `0051-play-pause-mapping.patch` maps Play and Pause to the same media event. | Which keys reach the active app? [Sky's remote rules](https://docs.developer.comcast.com/docs/remote-specifications) reserve Home for Sky. A Linux key mapping alone gives an app no control over it. |
| Render a native UI | The `qtwayland` patch `0001-update-egl-path_llama.patch` adapts the Wayland EGL client. Sky's test uses Westeros. | Can a development build accept an independent Wayland client, give it focus and return to Sky cleanly? |
| Play media | In the `gst-plugins-rdk-aamp` recipe, `aamp-common.inc:2–4` makes WPE JavaScript bindings conditional on the `rdkbrowser2` feature. | Which playback interfaces does an approved app get? Local test video does not demonstrate Plex installation or Direct Play. |
| Select Xbox | The [receiver driver](board-support.md#xbox-and-panel) and Rev B hardware description cover HDMI input. The tempting `fbscripts-1.0-r0/set_display_mode.sh:3–11` reads the HDMI **transmitter** and changes output mode. | No app-facing input selection, audio routing or last-input-on-wake mechanism was identified. Picture controls in the Dolby test do not establish these capabilities. |

## Can we test a web UI?

In the `wpe-webkit` recipe, `wpe-webkit.inc:28–39` defaults to Westeros when Wayland is selected. Its default features include accelerated canvas, Fetch, Media Source, encrypted media and video. In `wpe-webkit_2.22.2.bb:166` the Westeros option disables direct Linux input handling. This is another reason to test which keys reach JavaScript. The build can override those defaults.

The same recipe selects the media key patch at line 51 and a WebDriver integration patch at line 84. But lines 212–214 **remove WPEWebDriver unless the distribution enables it**. The automation patch is evidence of development tooling, insufficient to claim a test facility on a shop-bought set.

## What about installing an app?

Both T962X3 Rev B device trees (v13 and CAD2, lines 20–21) include `partition_mbox_normal_P_32.dtsi`. Lines 100–104 allocate 2 GiB to `user_apps`. The TM2 override in `base-files-3.0.14-r89`'s nested `base-files_%.bbappend:1–14` adds two fstab entries for that same device, `/data` and `/media/apps`. This is one allocation. The directory name does not tell us whether it holds application binaries, caches or both.

The Llama kernel recipe `linux-meson_4.9.bbappend:23–28` includes the partition file and `sky-container-support.cfg`, which specifies namespaces and resource controls. The inventory also contains `crun`. I found no code connecting that partition to an owner installer or showing that Sky Home runs in a container.

[Comcast's development guide](https://docs.developer.comcast.com/docs/development-stack-tools) describes registered web apps running in WPE. [Partner onboarding](owner-installation.md#what-sky-offers) remains the documented lead for app testing. It offers no evidence of a retail launcher preference.

## Decision for a donor TV

Before buying hardware, establish whether a UK development device can run a custom app and whether its app permissions include selecting a live HDMI input. For a true Home replacement, look for the service definition and startup policy for the matching build. The decisive test would be a reversible display session that accepts remote input, switches to an Xbox with sound, survives standby and returns to Sky. Launching a web app alone would leave those system behaviours unresolved.

## Scope

Static review of the [kit inventory and archive](source-kit.md#reproduce-the-inventory), ARM package patches, scripts, configuration and the contents of all 158 ARM `*-recipe.tar.gz` archives. Search terms included `sky-appsservice`, `appsserviced`, `epg_ui`, `Westeros`, `rdkbrowser2`, `user_apps`, `Firebolt`, `RDKShell` and `HDMIInput`. This was not an exhaustive review of all nested upstream code. No vendor scripts ran and no TV was contacted.
