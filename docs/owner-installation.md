# Can an owner install Cheshire on a UK LT065-f3?

**No supported route found as of 13 December 2026.** The public material reviewed gives owners no procedure for submitting an OS to Sky for signing, enrolling their own key, booting a temporary kernel or installing an independent image through recovery or repair. Whether the retail board would accept one remains unknown. Keep the original board on stock software.

## What Sky offers

- **Releases.** [Sky’s UK build list](https://www.sky.com/help/articles/sky-software-updates) showed `QS040.069.00P` for Glass Gen 1, Gen 2, Air and Stream. The shared label cannot identify a board image. [Sky’s OS announcement](https://skygroup.sky/en-gb/article/sky-announces-major-free-upgrade-to-the-sky-glass-and-sky-stream-experience-with-the-launch-of-the-new-sky-os) describes the customer upgrade. Neither publishes an LT065-f3 image or a way to choose one.
- **Installation information.** [Sky’s source FAQ](https://www.sky.com/opensourcesoftware/SkyGlass/) directs source enquiries to Sky’s open-source team. The [download page](https://www.sky.com/opensourcesoftware/SkyGlass/downloads.html) lists one Glass platform kit and a postal option. I found no mapping to that QS build or model-specific installation supplement. The [licence notices](https://www.sky.com/opensourcesoftware/SkyGlass/SkyGlass_ossl.html) define “Installation Information” in licence text. They give no Glass procedure for authorising a modified build.
- **Developers.** [Comcast’s partner onboarding](https://docs.developer.comcast.com/docs/onboarding-process) covers organisations and app profiles. Its [Glass development stack](https://docs.developer.comcast.com/docs/development-stack-tools) runs web apps in WPE on RDK. The [Ibis guide](https://docs.developer.comcast.com/docs/ibis-platform-tool) limits its instructions to North America and directs other app distributors to Sky Partner Management. None describes UK retail OS development or image signing.
- **Recovery and repair.** [Sky’s recovery procedure](retail-boot-evidence.md) restarts the software download without offering a file choice. [Sky’s UK repair page](https://www.sky.com/help/articles/sky-glass-tv-repairs) offers professional repairers parts and manuals subject to ServiceTech approval. It gives no public provision for loading customer software. Restricted material was outside this review.

## What the signing tools establish

References use the [cached kit](source-kit.md), under `sources/arm-rdk-linux-gnueabi/u-boot-1.99-r1/`. Paths inside the BL33 and FIP archives omit `git/`. No vendor tools were run.

1. In `u-boot-1.99-r1-fip.tar.gz`, `stool/readme.txt:1–22,45–52` describes Amlogic signing for U-Boot, kernel, recovery and device tree. It lists TM2 but uses a GXL example. It explains how a builder supplies keys and gives no means to enrol one on a retail Glass.
2. In [BL33](owner-signing.md), `board/amlogic/configs/tm2_t962x3_ab301_v1.h:733–750` defines `CONFIG_AML_SECURE_UBOOT` and `CONFIG_AML_CRYPTO_UBOOT`. The `CONFIG_AML_CRYPTO_IMG` definition is commented out. FIP’s `tm2/build.sh:119–128` tests the latter two switches separately for bootloader and boot image signing. These are build choices. They cannot establish factory chip state, whether the production loader verifies kernels, or which update packages the installer trusts.
3. The same header names removable-media and internal recovery paths at lines 297–311. [U-Boot recipe](boot-recipes.md) `u-boot_2015.01.bb` lines 40 and 42 and `series.subdir.bl33_v2015` lines 4 and 6 select recovery and A/B update patches. Their `diff --git` headers show that both change `g12a_u212_v1.h`, a different board header. The recovery patch also changes shared code. None of this establishes a supported temporary boot on the LT065-f3.

## What would change the decision?

For a named UK board revision and QS build, does Sky offer a one-boot image without writing storage, a signing service or a reversible owner key enrolment process? Which keys does the loader accept for normal and recovery kernels, independently of [chip status](diagnostic.md)? Which package signatures and versions will the updater accept, and how would Sky restore the matching stock image if boot failed?
