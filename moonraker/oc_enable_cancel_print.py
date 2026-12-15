# Moonraker component: on every cancel request, send OC_START_CANCEL_NOW
# (lock-free command from the Klipper extra oc_enable_cancel_print.py).
# Runs next to the stock opencreator_cancel component, which is left untouched.
#
# This file is free software; you can redistribute it and/or modify it under
# the terms of the GNU GPLv3 license.
from __future__ import annotations
import logging

from typing import TYPE_CHECKING
if TYPE_CHECKING:
    from ..confighelper import ConfigHelper

COMMAND = "OC_START_CANCEL_NOW"


class OcEnableCancelPrint:
    def __init__(self, config: ConfigHelper) -> None:
        self.server = config.get_server()
        self.server.register_event_handler(
            "klippy_apis:cancel_requested", self._on_cancel_requested)
        logging.info("oc_enable_cancel_print: handler registered")

    async def _on_cancel_requested(self) -> None:
        logging.info("oc_enable_cancel_print: cancel event, sending %s", COMMAND)
        klippy_apis = self.server.lookup_component("klippy_apis")
        try:
            res = await klippy_apis.run_gcode(COMMAND)
            logging.info("oc_enable_cancel_print: result %s", res)
        except Exception:
            logging.exception("oc_enable_cancel_print: %s failed", COMMAND)


def load_component(config: ConfigHelper) -> OcEnableCancelPrint:
    return OcEnableCancelPrint(config)
