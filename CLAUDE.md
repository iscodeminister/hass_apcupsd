# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository status

This repository is a pre-implementation scaffold. It currently contains only the README and does not yet have source code, Home Assistant app metadata, a container definition, dependency manifests, tests, or CI configuration.

The intended product is a Home Assistant **App** that installs and runs APCUPSD to monitor an APC UPS. Do not treat it as a Python Home Assistant integration or introduce a `custom_components/` architecture unless a companion integration is explicitly designed later.

## Development commands

No build, lint, format, type-check, test, single-test, run, or package commands are established yet. Do not infer commands such as `pytest`, `ruff`, or Docker/Home Assistant validation commands until the corresponding configuration exists. Update this section when the project adds its toolchain and CI workflow.

## Intended architecture

The only established data flow is:

```text
Home Assistant app configuration
    -> connection mode and mode-specific settings
    -> APCUPSD
    -> APC UPS over local USB or a network connection
```

The implementation will need to establish these boundaries:

- **Home Assistant packaging:** app metadata, supported architectures, startup policy, permissions, and the options schema.
- **Runtime packaging:** install APCUPSD and provide its container/process entrypoint.
- **Configuration translation:** validate Home Assistant options and translate them into APCUPSD configuration. USB and network settings should form distinct mode-specific configurations rather than an undifferentiated set of options.
- **UPS transport:** support both the local USB and network connection modes promised by the README.
- **Status integration:** define how APCUPSD status becomes available to Home Assistant. The repository currently specifies no MQTT, NIS, REST, ingress, discovery, entity, or companion-integration mechanism; do not assume one.

There is currently no implemented module structure or repository-specific coding convention to preserve. As implementation files are added, keep the option-to-APCUPSD-directive mapping explicit and update this document with the actual build, validation, test, and single-test commands.
