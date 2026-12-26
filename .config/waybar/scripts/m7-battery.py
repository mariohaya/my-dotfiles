#!/usr/bin/env python3

import os
import sys
import json
import time
from pathlib import Path

DEBUG = "--debug" in sys.argv


def log(message):
    if DEBUG:
        print(message, file=sys.stderr)


def emit(battery=None):
    text = ""
    if battery is not None:
        icon = "󰍾" if battery < 30 else "󱕑" if battery > 80 else "󰍽"
        text = f"{battery}% {icon}"
    print(json.dumps({"text": text}), flush=True)


def find_receiver():
    for path in Path("/sys/class/hidraw").glob("hidraw*"):
        try:
            info = (path / "device/uevent").read_text().lower()

            if not any(pid in info for pid in (
                "00003434:0000d031",
                "00003434:0000d030"
            )):
                continue

            desc = (path / "device/report_descriptor").read_bytes()

            if bytes.fromhex("85 54") in desc:
                return "/dev/" + path.name

        except OSError:
            continue

    return None


def monitor(device):
    fd = os.open(device, os.O_RDONLY)

    try:
        log(f"Listening on {device}")

        while True:
            data = os.read(fd, 4096)

            if not data:
                return

            if (
                len(data) >= 8
                and data[:3] == bytes.fromhex("54 e2 01")
                and data[4] == 0
                and data[6:8] in (
                    bytes.fromhex("01 02"),
                    bytes.fromhex("02 02")
                )
                and data[5] <= 100
            ):
                log(data.hex(" "))

                if data[3] == 1:
                    emit(data[5])
                elif data[3] == 2:
                    emit()

    finally:
        os.close(fd)


emit()

try:
    while True:
        device = find_receiver()

        if device:
            try:
                monitor(device)
            except OSError as error:
                log(str(error))

            emit()

        time.sleep(2)

except KeyboardInterrupt:
    pass

