# Can SoftCat put Cheshire on a retail Sky Glass?

**UK Gen 1 LT065-f3, 13 December 2026.** I found no documented way for an owner to add a private app to the retail catalogue. Comcast says a package signed by its development gateway works only on debug builds. The best lead for trying the UI on real hardware is a hosted page in a managed test session. That would leave installation on the living-room TV unresolved.

## What Sky published

The [Sky kit](source-kit.md) contains two relevant references. Both are in files shipped alongside source archives.

| Evidence under `sources/arm-rdk-linux-gnueabi/` | What it establishes |
| --- | --- |
| `collectd-5.5.0-r0/collectd-llama.conf:819 to 832` | Sky configured process monitoring for `appsserviced` and `epg_ui` separately. The list gives no parent process or start order. |
| `gstreamer1.0-plugins-base-1.10.4-r0/dv-test-app.sh:3 to 17` | Sky's [Dolby Vision helper](application-platform.md) stops the systemd unit `sky-appsservice` before starting a test compositor. It assumes privileged access. |

The process, unit and Comcast's **Appserviced Gateway** have similar names. To connect them we would need the unit's executable and dependencies or a matching Sky service description. The search below found neither a service definition linking them nor a SoftCat client by name. We cannot tell whether `appsserviced` handles catalogue updates, owns Home or starts the browser. The [two mount points for `user_apps`](application-platform.md#what-about-installing-an-app) tell us where a filesystem can appear, not what triggers installation.

## What the development gateway does

[Comcast's Gateway guide](https://docs.developer.comcast.com/v2-0/docs/rdk-appserviced-gateway) describes these separate decisions on supported development devices.

1. **Package.** The installer accepts a widget or converts a directory or archive into one. It expects a valid `config.xml` and recognises `signature1.xml`. Accepting an upload says nothing about whether a production device will trust the result. The gateway uses debug certificates for its own signatures. Comcast explicitly excludes production builds from accepting those signatures.
2. **Catalogue.** On builds with SoftCat enabled, the device periodically checks a remote catalogue. Synchronisation can replace a local version with the listed one. By default it can remove apps absent from that catalogue. A successful local install need not survive the next sync.
3. **Launch.** The guide identifies membership in the signed catalogue and app entitlements as distinct launch conditions. It distinguishes installed, running and suspended apps. Opening a deep link in an existing app does not add an app to the catalogue.
4. **System controls.** Even if Cheshire launches, [HDMI selection and Home](westeros.md#what-an-app-can-request) have separate permission and input rules.

The widget signature and the catalogue signature cover different things. The guide supplies no retail catalogue schema, signing process for independent owners or evidence that Gen 1 runs this exact configuration. It gives no reason to expect that hosting a web page alone will create a tile.

## How closely does this match Glass?

* [Comcast's development stack](https://docs.developer.comcast.com/docs/development-stack-tools) includes Sky Glass and describes the Gateway. Its [Gateway compatibility table](https://docs.developer.comcast.com/docs/development-device-matrix) lists X Class and Xumo TVs using the same T962X3 processor as [Gen 1](sky-glass-gen1.md#known-hardware), but does not list Sky Glass. Shared silicon cannot establish which development services a build includes.
* [RDK's app manager tests](https://wiki.rdkcentral.com/spaces/RDK/pages/464908806/RDK%2BApp%2BManagers%2BTest%2BCases) use Sky SoftCat widget references in package download examples. The installation and storage cases distinguish download, installation by package ID and version, and storage creation. These are test specifications for RDK-E with particular plugins enabled. They neither identify the retail Glass build nor equate RDK's AppManager with Sky's daemon.
* [TV Labs' Entertainment OS documentation](https://docs.tvlabs.ai/platform/platforms/entertainment_os) describes Gateway access for managed devices. Its connection tool launches installed apps and does not offer direct build sideloading. This is a different access arrangement from having a retail set on the same network.

## The smallest useful hardware trial

[TV Labs' WebDriver guide](https://docs.tvlabs.ai/platform/integrations/appium/entertainment-os-webdriver) explicitly names Sky Glass and Stream. It describes an app ID already installed or supplied through an App Trials catalogue. A trial code selects a catalogue for the lab device to sync before launch. The lab restores the default catalogue during session cleanup. The guide does not identify who can issue a code for Cheshire or say that an owner can apply one at home.

For an authorised test app, the lab can open a hosted URL inside its WPE runtime. That would let us test a Cheshire page with real remote navigation and check where Home returns. It would establish neither a separately installed Cheshire package nor permission to replace the launcher. The [local Westeros test](westeros.md) covers only the compositor and synthetic keyboard events.

Before buying a donor or paying for lab time, establish two things.

* Can TV Labs supply UK Gen 1 hardware, confirm its model and build, and provide an approved test app for a private hosted page? The public guide does not promise that inventory or access.
* Does Sky Partner Management support a private App Trials entry for an independent developer on an owner-supplied LT065-f3? If it requires a provisioned device, which build, package profile and signing route apply? [Comcast directs non-North-American developers to Sky](https://docs.developer.comcast.com/docs/ibis-platform-tool). Its [onboarding process](https://docs.developer.comcast.com/docs/onboarding-process) starts with an invitation.

No TV, lab session, catalogue server or widget download was used. No enquiries were sent.

## Reproduce the source search

I verified the [kit SHA-256](source-kit.md#reproduce-the-inventory) and searched all 2,019 regular files under the ARM and architecture-independent source directories. This included the decompressed streams of 321 gzip, bzip2 and xz archives. The check covers names and text at this depth. It excludes host packages, further compressed payloads inside those streams and unpublished binaries.

Run this search from the extracted kit root with ripgrep and the decompressors installed.

```sh
rg --no-config --no-ignore --hidden -a -z -i -o --no-heading --no-line-number --with-filename \
  'soft[-_ ]?cat[a-z_-]*|apps?[-_]?service[a-z_-]*|apps?[-_]?catalog[a-z_-]*|apps?trial[a-z_-]*|rdkems|durableapp[a-z_-]*|rdkshell|residentapp|sky-apps[a-z_-]*' \
  sources/arm-rdk-linux-gnueabi sources/allarch-rdk-linux
```

Fourteen files matched. Twelve archives contained references to Softcatalà, the translation community. The WebKit archive also contained unrelated `appservices` strings in a university URL and Apple platform code. The other two files are the monitoring configuration and test helper above. A search by name cannot rule out a differently named implementation.
