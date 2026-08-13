# APCUPSD

Run APCUPSD as a Home Assistant App and expose its Network Information Server to Home Assistant's APC UPS Daemon integration.

The App supports:

- An APC UPS connected to the Home Assistant host over USB.
- An existing APCUPSD Network Information Server on another machine.

See [DOCS.md](DOCS.md) for installation, configuration, and integration setup.

> This App is experimental. It is monitoring-only and intentionally blocks APCUPSD from shutting down the Home Assistant host or cutting UPS power.
