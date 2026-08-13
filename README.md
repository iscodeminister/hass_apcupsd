# Home Assistant APCUPSD App

A Home Assistant App that installs and runs [APCUPSD](https://www.apcupsd.org/) to monitor an APC uninterruptible power supply.

## Features

- Connect to an APC UPS attached to the Home Assistant host over USB.
- Connect to an APCUPSD Network Information Server on another machine.
- Expose APCUPSD NIS for Home Assistant's [APC UPS Daemon integration](https://www.home-assistant.io/integrations/apcupsd/).
- Block APCUPSD host-shutdown and UPS power-cut operations; the App is monitoring-only.

## Installation

Add this URL as a custom App repository in Home Assistant:

```text
https://github.com/iscodeminister/hass_apcupsd
```

Then install **APCUPSD** from **Settings → Apps**. See the [App documentation](apcupsd/DOCS.md) for configuration and integration setup.

## Development

Build the local image for AMD64:

```sh
docker buildx build --platform linux/amd64 --load -t local/apcupsd:dev ./apcupsd
```

Run the configuration-generator tests:

```sh
bash tests/test_apcupsd_config.sh
```

The App targets `amd64` and `aarch64`. USB behavior must be tested on Home Assistant OS or a Linux host; Docker Desktop on macOS does not reproduce Home Assistant OS USB passthrough.

## Status

The App is experimental.
