# oc-enable-cancel-print

OpenCreator plugin for the Flashforge Creator 5 / 5 Pro: makes **Cancel** stop a
print while print start is still running (heating, homing, mesh).

> **Disclaimer**
>
> This plugin is provided "as is", without warranty of any kind, express or implied. Whoever installs or uses it does so entirely at
> their own risk and under their own full responsibility. To the maximum extent permitted by law, the author accepts no
> liability of any kind for any damage, loss or injury, direct or indirect, to the printer, to prints, to property, to data or
> to people, arising from installing it, using it or not being able to use it. By installing it you accept these terms.

## Why

Print start is one long G-code command, so a cancel waits until it ends. This
plugin adds a lock-free Klipper command that runs immediately.

## How it works

- `klipper/oc_enable_cancel_print.py`: registers `OC_START_CANCEL_NOW`, which sets
  the cancel flag of `_OC_START_CHECK` and interrupts any heater wait.
- `moonraker/oc_enable_cancel_print.py`: sends that command on every cancel request.

The stock `opencreator_cancel` component is not modified.

## Requirements

- OpenCreator, with the `_OC_START_CHECK` macro
- Kalico with lock-free commands (`gcode.interrupt()`)

## Install

On the SBC:

    oc-plugin install https://github.com/pappicio/oc-tunneled-enable-cancel-print

It installs only there. For the printer (SoC mode) use [oc-enable-cancel-print](https://github.com/pappicio/oc-enable-cancel-print).

Remove: `oc-plugin remove oc-tunneled-enable-cancel-print`

Leftovers of the old manual installer (`oc_cancel_now`) are removed at install time.

## License

GNU GPLv3, see [LICENSE](LICENSE).

## What it installs or checks

The OpenCreator plugins work together, so installing or updating any of them checks that these are present on both
machines, and installs the missing ones:

| Machine | Plugin | What it is for |
|---|---|---|
| Creator 5 (SoC) | [api-server](https://github.com/pappicio/api-server) | dashboard of the Creator, SoC / tunneled switch, sync with the SBC |
| SBC | [oc-plugin manager for SBC](https://github.com/pappicio/oc-plugin-manager-for-SBC-) | `oc-plugin` on the SBC: installs and starts its plugins |
| SBC | [oc-tunneled-mode-monitor](https://github.com/pappicio/oc-tunneled-mode-monitor) | dashboard of the SBC, SoC / tunneled switch, sync with the Creator |

The two machines find each other with OpenCreator's own link ([oc-plugin link](https://opencreatorcfw.github.io/cfw/rpi-klipper/link/)): mDNS is not needed any more. The plugins opencreator-mdns and oc-tunneled-mdns are removed when all the plugins on both machines are up to date.

For itself, this plugin also installs or checks:

- removes the leftovers of the old manual installer

- **At install** it asks the IP address of the Creator (suggested when the two are linked), user `[opencreator]`,
  SSH port `[22]` and password.
- What is already there is updated only when its repository has a newer version; its settings stay. The password goes to `ssh` only and is not stored.
- **An update** asks for the other machine only if something is missing there or too old.
- If the other machine is off or the password is wrong, this plugin is installed all the same.
- During a print nothing of this is installed. To run the check later, from the plugin folder: `sh scripts/oc-peer.sh`
- **Uninstalling** removes only this plugin, never the ones in the table.
