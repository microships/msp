# The Microship Protocol

[MSP 0.2.1](sigil/intro.md) connects circuit engineering to microservice engineering through **Design → Assembly → Distribution (DAD)**. Studio owns MSN and MSM for Design, Assembly owns MSA and Catalog uses MST to describe microship types.

The [published MSP 0.1.2 beta](https://github.com/microships/msp/tree/v0.1.2) remains the reference for conformance. This edition introduces Distribution and leaves the beta requirements in the earlier paper. It uses *Exit* for the required side called *outro* in that edition. The current readers are [MSN at Studio](https://studio.microships.org/msn/) and [MSA at Assembly](https://assembly.microships.org/msa/).

| Phase | Reference | Status |
| --- | --- | --- |
| Design | [MSN 2.1.1](https://github.com/microships/msn/tree/v2.1.1) | Reference for the 2.1.0 language |
| Design | [MSM 0.1.0](https://github.com/microships/msm/tree/v0.1.0) | Structural model using MSN 2.1.0 |
| Assembly | [MSA 0.4.0](https://github.com/microships/msa/tree/v0.4.0) | MSP 0.1.2 baseline |
| Distribution | [MST 0.1.0](https://github.com/microships/mst/tree/v0.1.0) | Class, size and structural complexity |

## Build

Run `make dist` from this repository with [Sigil](https://github.com/microships/sigil) installed. The self-contained HTML is written to `sigil/dist/index.html`. The edition opens in `copper-dark` and includes `copper-light` in the theme selector. Build from the matching Git tag when preparing a published edition.

## Reference index

[Open the GitHub references](sigil/index.toml). Run `make dist` to build `sigil/dist/index.html` and `sigil/dist/index.toml` together. The source index on `main` supports discovery. Resolve stable Git tags for the actual reading list or use the edition required by the component. See the [developer guide](https://github.com/microships/agents/blob/main/developer.md).

## License

Copyright © 2026 Lucas Nicolás Masiero. All rights reserved. See [LICENSE](LICENSE).
