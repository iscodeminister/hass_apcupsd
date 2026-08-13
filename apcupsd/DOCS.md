# APCUPSD App documentation

## About

This App runs APCUPSD and makes its Network Information Server (NIS) available on TCP port 3551. Home Assistant's **APC UPS Daemon** integration connects to that endpoint and creates the UPS entities.

The App is monitoring-only. Its shutdown handler deliberately prevents APCUPSD from powering off the container or the Home Assistant host, and it never invokes UPS `killpower`.

## Installation

1. Add `https://github.com/iscodeminister/hass_apcupsd` as an App repository.
2. Install **APCUPSD** from **Settings → Apps**.
3. Select and configure either USB or network mode.
4. Start the App and check its log for startup errors.
5. Add the **APC UPS Daemon** integration in Home Assistant.
6. Enter the Home Assistant host's IP address and the host port assigned to the App (3551 by default). Do not enter `localhost`.

## Configuration

### `connection_mode`

- `usb`: APCUPSD discovers an APC UPS connected to the Home Assistant host over USB.
- `network`: APCUPSD obtains status from another machine running an APCUPSD NIS server.

The App always has raw USB access because Home Assistant App hardware permissions cannot be enabled conditionally. Network-only users should account for this permission when deciding whether to install the combined App.

### `network_host`

Hostname or IPv4 address of the upstream APCUPSD NIS server. This is required when `connection_mode` is `network`. Do not include a port; configure it separately with `network_port`. IPv6 literals are not supported by APCUPSD's network driver. Do not use the address of an APC network-management card unless that device is actually running an APCUPSD NIS server; SNMP and PCNET cards use different APCUPSD drivers.

### `network_port`

TCP port of the upstream APCUPSD NIS server. The default is `3551`.

### `ups_name`

A short identifier reported by APCUPSD. It may contain letters, numbers, underscores, and hyphens and must be at most 8 characters.

### `poll_interval`

Seconds between requests to the upstream server in network mode. The default is `10`.

## Network port

The App exposes APCUPSD NIS on TCP port 3551. NIS has no authentication or encryption. Keep the port on trusted networks and never expose it to the public Internet. If port 3551 conflicts with another service, change the host-side port in the App's Network settings and use that port in the Home Assistant integration.

## Troubleshooting

### The integration cannot connect

- Confirm the App is running and its watchdog is healthy.
- Use the Home Assistant host IP address, not `localhost`.
- Confirm the integration uses the App's assigned host port.
- Check firewalls if the upstream APCUPSD server is on another machine.

### USB UPS is not detected

- Confirm Home Assistant OS can see the UPS and no other process owns it.
- Restart the App after reconnecting the USB cable.
- Check the App and Supervisor logs for USB or AppArmor denials.
- USB passthrough cannot be validated reliably with Docker Desktop on macOS; test it on Home Assistant OS or another Linux host.

### Network mode fails to start

`network_host` must be set and cannot contain whitespace. The target must accept APCUPSD NIS connections on the configured TCP port.

### Inspect status

From a system with APCUPSD tools installed:

```sh
apcaccess status HOME_ASSISTANT_IP:3551
```

A UPS status such as `ONBATT` indicates a power condition, not an unhealthy App. Connection failure indicates an App, port, or network problem.

## Support

Report issues at <https://github.com/iscodeminister/hass_apcupsd/issues>.

## License

MIT License. See the repository's `LICENSE` file.
