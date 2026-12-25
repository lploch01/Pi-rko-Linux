#!/usr/bin/env python3
"""Pomiar CPU i RAM bez próbkowania każdego procesu co sekundę."""
import argparse
import json
import os
import subprocess
import time
from pathlib import Path


def snapshot():
    ticks = list(map(int, Path('/proc/stat').read_text().splitlines()[0].split()[1:9]))
    mem = {line.split(':')[0]: int(line.split()[1])
           for line in Path('/proc/meminfo').read_text().splitlines()}
    return sum(ticks), ticks[3] + ticks[4], (mem['MemTotal'] - mem['MemAvailable']) / 1024


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--seconds', default=20, type=int)
    parser.add_argument('--video', type=Path)
    parser.add_argument('--vo', choices=['gpu', 'wlshm'], default='gpu')
    parser.add_argument('--hwdec', choices=['no', 'vaapi-copy', 'auto'], default='auto')
    args = parser.parse_args()
    if not 1 <= args.seconds <= 600:
        parser.error('Zakres pomiaru to 1–600 sekund')
    proc = None
    if args.video:
        proc = subprocess.Popen([
            'mpv', '--no-config', '--no-audio', '--no-input-default-bindings',
            '--geometry=1280x720', '--vo=' + args.vo, '--gpu-context=wayland',
            '--hwdec=' + args.hwdec, '--term-status-msg=decoder=${hwdec-current} drop=${frame-drop-count} early=${decoder-frame-drop-count}',
            '--term-playing-msg=decoder=${hwdec-current} fps=${container-fps}',
            '--term-osd=no', '--', os.fspath(args.video.resolve(strict=True))
        ])
    try:
        if proc:
            time.sleep(2)
        first = prev = snapshot()
        start = time.monotonic()
        cpu = []
        for i in range(1, args.seconds + 1):
            time.sleep(max(0, start + i - time.monotonic()))
            if proc and proc.poll() is not None:
                raise SystemExit('Film zakończył się przed końcem pomiaru')
            now = snapshot()
            cpu.append(100 * (1 - (now[1] - prev[1]) / (now[0] - prev[0])))
            prev = now
        print(json.dumps(dict(seconds=args.seconds, cores=os.cpu_count(),
                              cpu_pct=round(100 * (1 - (now[1]-first[1]) / (now[0]-first[0])), 2),
                              peak_1s_pct=round(max(cpu), 2),
                              ram_MiB=[round(first[2]), round(now[2])])), flush=True)
    finally:
        if proc and proc.poll() is None:
            try:
                proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                proc.terminate()
                proc.wait()


if __name__ == '__main__':
    main()
