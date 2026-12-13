# Does a Glass owner need Sky's permission?

**Great Britain, 13 December 2026.** This is research for an independently purchased UK Gen 1 TV. Northern Ireland has a different product regulation regime. Check the terms accepted for the particular set before modifying proprietary software. This is general information, not individual legal advice.

Writing an original launcher and testing it against public code locally requires no Sky developer account. Buying the TV gives you the hardware. Rights to copy or adapt software depend on the component, the licence and what you plan to do. Separately, the TV can require an operator grant before it will run an app or let it select an input. [Our local test](westeros.md) needs no such grant.

## What repair rules can get us

[Schedule 19 of the 2021 Ecodesign Regulations as made](https://www.legislation.gov.uk/uksi/2021/745/schedule/19/made) covers electronic displays. Three provisions matter here.

* **Paragraph 18.** Manufacturers, authorised representatives or importers must provide access to the latest firmware for at least eight years after the last unit of the model goes on the market. The latest available firmware security update must be free for that period. Firmware must be free for those dealing with professional repair and reuse, and can otherwise carry a reasonable charge. The text does not specify a downloadable raw image, previous releases, bootloader backup, signing credentials or an owner installation mode.
* **Paragraph 16.** Professional repairers can request information including wiring diagrams, diagnostic codes and lists of test equipment. The supplier can require evidence of competence, electrical safety compliance and insurance. Registration decisions are due within five working days. Once registered, access to requested information is due within one working day. [Sky's UK repair page](https://www.sky.com/help/articles/sky-glass-tv-repairs) describes the application process. Owning a spare TV alone does not qualify someone as a professional repairer.
* **Paragraph 15.** The minimum parts list for end users covers external power supplies and remotes. The professional list is broader. Neither list requires sale of a complete replacement mainboard.

For a repair enquiry, ask how the latest firmware for LT065-f3 is supplied if the normal updater cannot boot, whether offline restoration is supported, and what remains specific to the original board. Replacing a working launcher is a customisation. I found no duty here to support that change.

## Software rights and limits

[Sky's UK streaming subscription contract](https://static.skyassets.com/contentstack/assets/blt7f2b03fd02c7fe60/bltd8bffc189e3ea413/69cceb4d6e0fcb9975506041/download?disposition=inline) covers updates in clauses 4.12 to 4.14 and software ownership, separate end-user terms and open-source licences in 4.17. The reverse engineering restriction in clause 15 of the **loaned equipment** agreement concerns loaned equipment. It would be a mistake to apply it automatically to an owned Glass. The subscription booklet alone cannot settle a second-hand buyer's software terms. Clause 8.1 also restricts alterations to TV content. Keep the experiment separate from subscription streams.

The Copyright, Designs and Patents Act 1988 gives a lawful user of a program limited exceptions.

* [Section 50BA](https://www.legislation.gov.uk/ukpga/1988/48/section/50BA) allows study of underlying ideas and principles during operations the user is entitled to perform. [Section 50A](https://www.legislation.gov.uk/ukpga/1988/48/section/50A) covers necessary backups for lawful use. That does not establish a right to every byte of flash or to distribute a dump.
* [Section 50B](https://www.legislation.gov.uk/ukpga/1988/48/section/50B) narrowly permits necessary decompilation for interoperability of an independent program when the information is not readily available. Limits apply to the parts examined, use and disclosure. [Section 296A](https://www.legislation.gov.uk/ukpga/1988/48/section/296A) voids contract restrictions to the extent they prevent the qualifying acts above. [Section 50C](https://www.legislation.gov.uk/ukpga/1988/48/section/50C) treats other necessary copying or adaptation differently and allows contractual limits.
* [Section 296](https://www.legislation.gov.uk/ukpga/1988/48/section/296) addresses certain dealings in circumvention means and publication of information for programs. [Section 296ZA](https://www.legislation.gov.uk/ukpga/1988/48/section/296ZA) addresses effective measures protecting other works. Neither justifies a blanket conclusion about every boot check. Get case-specific advice before defeating a protection or publishing a method.

## A more specific open-source question

[Sky's licence notices](https://www.sky.com/opensourcesoftware/SkyGlass/SkyGlass_ossl.html) include GPLv3 section 6. Where covered object code is conveyed in a qualifying User Product transaction and someone retains the ability to install modified object code, the corresponding source must come with installation information for that covered work. LGPLv3 section 4(e) has a related, narrower requirement for certain combined works.

Check the **binary actually supplied**. For example, the kit's `libidn_1.33.bb` distinguishes the GPLv3+ command-line package from the library with alternative LGPL terms. The notices also list `swig-native`, a build tool. Neither establishes that a qualifying binary was delivered on this set. Ask Sky which version 3 works were conveyed on the specific build, under which licence, and where any required installation information is provided. This does not establish a right to replace Sky Home or demand Sky's private key.
