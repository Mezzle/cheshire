# Testing the launcher on the existing OS

The [Sky test script](application-platform.md) starts a separate display session. A normal partner app follows a different lifecycle. Neither path establishes a way to register a new default Home on a retail LT065-f3.

## What an app can request

1. **Admission.** [Comcast's development tools](https://docs.developer.comcast.com/docs/development-stack-tools) require organisation and app registration. [Ibis](https://docs.developer.comcast.com/docs/ibis-platform-tool) directs distributors outside North America to Sky Partner Management. I found no documented UK retail setting to add a local app.
2. **Launch and exit.** [Firebolt Lifecycle](https://docs.developer.comcast.com/docs/170-core-Lifecycle) lets an app signal readiness, observe foreground, background, inactive and suspended states, and finish unloading. [Discovery.launch](https://docs.developer.comcast.com/docs/170-core-Discovery#launch) requests another app by ID and intent. That could support a Plex tile only if the target is available and launch is permitted. It does not install Plex or select a startup app.
3. **Xbox.** [Core HDMIInput](https://docs.developer.comcast.com/docs/170-core-HDMIInput) reports ports and connection state. [Manage HDMIInput.open](https://docs.developer.comcast.com/docs/170-manage-HDMIInput#open) selects an active source and requires the `manages` role for `xrn:firebolt:capability:inputs:hdmi`. [Capabilities](https://docs.developer.comcast.com/docs/170-core-Capabilities) distinguishes platform permission from user consent and current availability. A user saying yes cannot supply a missing operator permission.
4. **Home and wake.** [Sky's button table](https://cdn.document360.io/2ef9e4de-7533-4223-bb1e-95306a730c06/Images/Documentation/Sky-Contolled-behaviour.JPG) assigns Home to Sky and places the app in mini-TV on Sky over IP. Receiving a foreground notification gives an app no right to resume itself after standby.

These are published Firebolt 1.7 interfaces. We have no evidence that this UK model implements every method or grants the management role to partner apps. Ask about that role, default Home and wake policy separately before buying a donor. If only Core is available, budget for manual input selection.

## Reproduce the local test

Run from the repository root with Docker. The build fetches Debian packages and [pinned upstream Westeros](https://github.com/rdkcentral/westeros/tree/3fa64505f4b7ba5a25ae35f6dea163c3f9b05d15). The test runs without network access or host display mounts.

```sh
docker build -t cheshire-westeros:local research/westeros
docker run --rm --network none cheshire-westeros:local
```

The [probe](../research/westeros/probe.cpp) starts the embedded compositor on a private `main0` display at 1920 × 1080. A Wayland client creates a surface and listens for keyboard events. The host sends synthetic Right, Enter and Home. The test disconnects the client, destroys the compositor, checks that a new connection fails, then repeats with the same name. Docker runs it as an unprivileged user with a 15 second timeout.

Observed on Debian arm64 with upstream Westeros 2.1.5, 13 December 2026, excluding library logs:

```text
received 106
received 28
received 102
cycle 1 complete
received 106
received 28
received 102
cycle 2 complete
```

Home reaches this client because our host forwards it. There is no Sky policy process here. The probe exercises Wayland input and restart only. It draws no frames and tests no physical remote, HDMI switching, sound, standby, Sky service restart or retail app admission. It runs separately from Cheshire Virtual and uses no Sky binaries.
