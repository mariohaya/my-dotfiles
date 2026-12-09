#!/usr/bin/env python3

import os
import sys
import fcntl
import time
from pathlib import Path

DEBUG = "--debug" in sys.argv

def log(message):
    if DEBUG:
        print(message, file=sys.stderr)

for path in Path("/sys/class/hidraw").glob("hidraw*"):
    try:
        info = (path / "device/uevent").read_text().lower()

        if not any(pid in info for pid in (
            "00003434:0000d031",
            "00003434:0000d030"
        )):
            continue

        dev = "/dev/" + path.name
        log(f"Found receiver: {dev}")

        desc = (path / "device/report_descriptor").read_bytes()

        if bytes.fromhex("85 51") not in desc:
            log("Skipping: no report 0x51")
            continue

        fd = os.open(dev, os.O_RDWR | os.O_NONBLOCK)

        try:
            for attempt in range(3):
                try:
                    request = bytearray(21)
                    request[0] = 0x51
                    request[1] = 0x06

                    fcntl.ioctl(fd, 0xC0154806, request, True)
                    time.sleep(1)

                    response = bytearray(21)
                    response[0] = 0x51

                    fcntl.ioctl(fd, 0xC0154807, response, True)

                    log(f"Attempt {attempt + 1}: {response.hex(' ')}")
                    log(f"Linked: {bool(response[10] & 8)}")
                    log(f"Battery: {response[11]}")

                    if (
                        response[:2] == bytes.fromhex("51 06")
                        and response[10] & 8
                        and 0 <= response[11] <= 100
                    ):
                        print(response[11])
                        raise SystemExit(0)

                except OSError as error:
                    log(f"Attempt failed: {error}")

        finally:
            os.close(fd)

    except OSError as error:
        log(f"Device error: {error}")

log("No valid battery reading")
raise SystemExit(1)

