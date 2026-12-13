# Secure boot status on UK Sky Glass Gen 1

**65-inch LT065-f3, 13 December 2026.** I found no public instructions for an owner or authorised repairer to check whether a retail set enforces secure boot. Sky may provide a service diagnostic privately. Both its availability and the set’s enforcement state remain unknown.

## What Sky documents

- **Owner.** Under Settings → System management → [System info](https://www.sky.com/help/articles/sky-software-updates), Sky identifies the hardware and build versions. [Voice Guidance](https://www.sky.com/help/articles/voice-guidance) reads menus aloud. Neither guide describes a secure boot indicator.
- **UK repairer.** [Sky names ServiceTech](https://www.sky.com/help/articles/sky-glass-tv-repairs) as its official repair centre. Professional repairers can apply for access to manuals and repair information. Registration requires approval. The public page lists no secure boot check. I could not assess the restricted manuals.
- **Published source.** [Sky’s software kit](https://www.sky.com/opensourcesoftware/SkyGlass/) includes [LT065-f3 panel definitions](source-kit.md#exact-model-match). The [Linux and U-Boot diagnostics](diagnostic.md) establish what the source can report. The panel match cannot establish which diagnostics Sky shipped or who can use them.

## What the platform tools report

[Comcast](https://docs.developer.comcast.com/docs/development-stack-tools) describes RDK Appserviced Gateway as an app debugging tool for development devices. It documents no owner or repairer access on UK retail Glass sets.

RDK’s [getBootTypeInfo](https://github.com/rdkcentral/rdkservices/blob/main/docs/api/SystemPlugin.md#getBootTypeInfo) gives `BOOT_UPDATE` as an example. The [implementation](https://github.com/rdkcentral/rdkservices/blob/main/SystemServices/SystemServices.cpp) compares firmware slot metadata. This classifies the boot and says nothing about signature enforcement.

## What would settle it

A Sky or ServiceTech report would need to identify the board revision and software build, name the status field and explain its values. It should distinguish whether the boot ROM authenticates the bootloader and whether the bootloader checks the kernel in normal and recovery boots. A successful update alone establishes neither.
