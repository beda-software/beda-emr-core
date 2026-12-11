# FHIR EMR Implementation Guide


## Local build

### Download ig-publisher

``` bash
./_updatePublisher.sh -f -y
```

### Build static

Needs SUSHI (`npm install -g fsh-sushi`) and Java.

``` bash
scripts/build-ig.sh
```

The script runs SUSHI, fixes its output, then runs the IG Publisher with `-no-sushi`. Its arguments go to the
Publisher (`scripts/build-ig.sh -tx n/a` builds offline). CI uses the same script. Do not build with `_genonce.sh` or
`_build.sh` on their own: `_updatePublisher.sh` replaces them, and they skip the fix.

The fix, `scripts/drop-unrolled-content-reference-types.js`: to constrain the children of a contentReference element
(`PlanDefinition.action.action`), SUSHI unrolls it and writes `type: BackboneElement` in the differential. The script
removes that redundant type, which leaves the differential in the form HL7's own IGs use. With the type, Aidbox treats
the element as a new backbone and reports its inherited children (`title`, `definitionCanonical`, …) as unknown.

### Open index.html

``` bash
open output/index.html
```

## Validation / Testing

The `tests/` directory contains test fixtures (valid and invalid Questionnaire instances) and two ways to validate them against the IG profiles.

### Option 1: FHIR Validator CLI (fast, no Docker required)

Download the validator once:

```bash
bash tests/download_validator.sh
```

Build the IG (requires SUSHI and IG Publisher):

```bash
scripts/build-ig.sh
```

Run all tests in a single JVM call:

```bash
bash tests/validate.sh
```

The script passes all five fixtures to the validator together, splits the output by file, and reports PASS/FAIL for each expected error or clean result.

Resource list and detail page fixtures (`tests/pages`) need only SUSHI output, not a full IG build:

```bash
sushi build .
bash tests/validate_pages.sh
```

Each `*-valid*.json` fixture must validate without errors; each `*-invalid-*.json` fixture breaks one rule and must fail with exactly that error (for example `page-invalid-rlp-2.json` with the `rlp-2` invariant).

### Option 2: HAPI FHIR JPA Server (Docker)

Requires Docker and a built IG (`output/package.tgz` produced by `_genonce.sh`).

```bash
bash tests/run_docker_tests.sh
```

This starts a HAPI FHIR R4 server, loads the IG package at startup via `tests/hapi-application.yaml`, then runs `tests/validate_api.sh` which posts each fixture to the `Questionnaire/$validate` endpoint and checks the response. Containers are torn down automatically on exit.

---

## Releases

Every push builds the IG; the `ig` artifact of the Publish workflow holds the whole `output` folder.

To publish a package, create a GitHub release. The Release workflow builds the IG from the release tag and attaches
`package.tgz` to the release, so it can be downloaded without a GitHub token:

```
https://github.com/beda-software/beda-emr-core/releases/download/<tag>/package.tgz
```

- **Pre-release** (for testing from a branch): pick the branch as the target, use a tag with a suffix such as
  `v4.0.0-preview.1`, and tick "Set as a pre-release". The package version is taken from the tag (`4.0.0-preview.1`),
  so `version` in `sushi-config.yaml` does not need to change.
- **Release**: the tag, for example `v4.0.0`, must match `version` in `sushi-config.yaml`, otherwise the workflow fails.

## Zen project dropped support

It's strongly recommended to migrate to the new IG that located in this repository, 
but if it's not possible to migrate, the zen project was moved to a separate repository https://github.com/beda-software/beda-emr-core-zen-legacy

zen-package.edn should be updated with new url:

```edn
{:deps {beda-emr-core "https://github.com/beda-software/beda-emr-core-zen-legacy.git"
        hl7-fhir-r4-core "https://github.com/zen-fhir/hl7-fhir-r4-core.git"
        hl7-terminology-r4 "git@github.com:zen-fhir/hl7-terminology-r4.git"}}
```


---

## License

Copyright (c) 2025 Ilya Beda, [Beda Software](https://beda.software).

This Implementation Guide, including its pages, profiles, extensions, terminology and examples, is licensed under the [Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0)](https://creativecommons.org/licenses/by-sa/4.0/). See [LICENSE](LICENSE) for the full text.

You may share and adapt this work, also commercially, as long as you give appropriate credit to Ilya Beda and Beda Software, indicate if changes were made, and distribute your contributions under the same license.
