# Can we sign Cheshire ourselves?

**UK Sky Glass Gen 1 LT065-f3, 13 December 2026.** We can sign a build for our own verification. We have no evidence of a supported way to make a retail set trust that signature. The [offline kernel](offline-build.md) is a build result, not a signed retail update.

## Separate decisions

1. The chip may authenticate the first boot stages. A chip status report alone cannot tell us which kernels the subsequent loader accepts.
2. A trusted vendor loader could allow an owner key for the OS while keeping the first stage locked. [Android documents this as optional](https://source.android.com/docs/security/features/verifiedboot/device-state#user-settable-root-of-trust). The design is a useful comparison. Sky Glass runs RDK and we have no evidence it implements that option.
3. The installer may impose its own package rules. [Sky's recovery process](retail-boot-evidence.md) exposes no file selector. Even a trusted kernel signature would leave the installation mechanism to establish.

[U-Boot's signature documentation](https://docs.u-boot.org/en/v2024.04/usage/fit/signature.html) illustrates why the verification key must already be trusted. It does not identify the retail Glass image format. The [RDK-V porting guide](https://wiki.rdkcentral.com/spaces/RDK/pages/90116704/RDK-V%2B3.0%2B-%2BOEM%2BPorting%2BGuide) assigns boot and update integration to the OEM.

## Evidence from Sky's release

Under the [inventoried kit](source-kit.md), the BL33 archive in `sources/arm-rdk-linux-gnueabi/u-boot-1.99-r1/` has SHA-256 `fe87ed2a4aedf062260eef612429a3c6ae44dd1d298327057b6c909f61ba3c3a`. Paths below omit its `git/` prefix.

- The Llama recipe selects `0013-rdk-tm2-revb-support-llama-cad1.3.patch`. Despite the filename, its verification note explicitly names Sky Llama CAD2.0 revisions A and B. It changes the T962X3 AB301 board code. A separate Llama Bluetooth wake patch changes the corresponding board header.
- `board/amlogic/configs/tm2_t962x3_ab301_v1.h:678` defines `CONFIG_CMD_EFUSE`. `common/Makefile` uses that setting to include the file containing the [status handler](diagnostic.md#a-separate-status-query-in-u-boot). This connects that handler to a Llama board candidate. It does not establish the final production build or a customer interface.
- The source includes Android Verified Boot library code. `common/cmd_avb.c` implements a public-key validation callback and registers it at line 378. The key sources described there are integrated at build or firmware packaging time. I found no owner enrolment flow in that implementation.
- A text review of BL33 C and header files, defconfigs, Makefiles, Kconfig and text documentation found no `avb_custom_key` or user-settable root of trust wording. The supplied U-Boot patches did not establish an owner key interface either. This is a limited negative result. Different implementations, private service tools and later releases remain possible.
- Sky's [licence notices](https://www.sky.com/opensourcesoftware/SkyGlass/SkyGlass_ossl.html) include generic licence text mentioning installation information and authorisation keys. That wording supplies no product-specific enrolment instructions.

## Evidence still needed

[Sky's open-source page](https://www.sky.com/opensourcesoftware/SkyGlass/) lists ossenquiries@bskyb.com for source questions. The most useful facts to request are the production configuration corresponding to the UK build, whether owners can add or revoke a public verification key for the kernel, and whether Sky offers a developer signing or temporary boot route. Ask [ServiceTech](retail-diagnostics.md) separately about a documented, read-only status report covering both chip and kernel checks. No enquiry has been sent.
