"""Report Linux process CPU and PSS over three four-second intervals."""

import os
from pathlib import Path
from statistics import median
import sys
import time


def sample(process):
    fields = (process / "stat").read_text().rsplit(")", 1)[1].split()
    ticks = int(fields[11]) + int(fields[12])  # utime + stime
    rollup = (process / "smaps_rollup").read_text().splitlines()
    pss_kib = next(int(line.split()[1]) for line in rollup if line.startswith("Pss:"))
    return time.monotonic(), ticks, pss_kib / 1024, fields[19]  # starttime


def measure(pid):
    process = Path("/proc") / str(pid)
    ticks_per_second = os.sysconf("SC_CLK_TCK")
    then, previous, _, started = sample(process)
    samples = []
    for _ in range(3):
        time.sleep(4)
        now, ticks, pss, current = sample(process)
        if current != started:
            raise SystemExit("Process changed during the measurement")
        cpu = 100 * (ticks - previous) / (ticks_per_second * (now - then))
        samples.append((cpu, pss))
        print(f"{cpu:.1f}% of one core, {pss:.1f} MiB PSS", flush=True)
        then, previous = now, ticks
    cpu, pss = map(median, zip(*samples))
    print(f"Median {cpu:.1f}% of one core, {pss:.1f} MiB PSS")


if __name__ == "__main__":
    if len(sys.argv) != 2 or not sys.argv[1].isdigit():
        raise SystemExit("Usage: python3 measure.py PID")
    measure(int(sys.argv[1]))
