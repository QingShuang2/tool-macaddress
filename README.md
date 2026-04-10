# tool-macaddress

Small scripts for showing the active physical NIC MAC address on Windows and macOS.

This repo avoids virtual adapters such as VPN interfaces and reports the MAC address of an active physical network adapter only.

## Files

- `show-main-mac.cmd`: Windows batch script
- `show-main-mac.sh`: macOS shell script

## Windows

Run:

```cmd
show-main-mac.cmd
```

Behavior:

- Prints the MAC address of the first active physical adapter
- Shows `No active physical network adapter was found.` if none is available
- Pauses before exit

## macOS

Make it executable once:

```bash
chmod +x show-main-mac.sh
```

Run:

```bash
./show-main-mac.sh
```

Behavior:

- Prefers the default active physical interface when available
- Falls back to other active physical hardware ports
- Pauses before exit

## License

MIT. See [LICENSE](LICENSE).
