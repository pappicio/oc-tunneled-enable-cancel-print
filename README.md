# oc-enable-cancel-print

OpenCreator plugin for the Flashforge Creator 5 / 5 Pro: makes **Cancel** stop a
print while print start is still running (heating, homing, mesh).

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

- SoC mode: run on the printer. 


- Tunneled mode: run on the SBC, which needs 

`oc-plugin manager for SBC`: https://github.com/pappicio/oc-plugin-manager-for-SBC-

then install plugin with:

    oc-plugin install https://github.com/pappicio/oc-enable-cancel-print

Remove: `oc-plugin remove oc-enable-cancel-print`

Leftovers of the old manual installer (`oc_cancel_now`) are removed at install time.

## License

GNU GPLv3, see [LICENSE](LICENSE).
