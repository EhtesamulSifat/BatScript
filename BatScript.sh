#!/usr/bin/env python3
"""
BATSCAN - a fast, colorful port scanner (Python standard library only).
Only scan machines you own or have permission to test.

Usage:
  python3 batscan.py                 # scan your own machine (127.0.0.1), ports 1-1024
  python3 batscan.py 127.0.0.1 1 65535
"""
import random
import socket
import sys
import time
from concurrent.futures import ThreadPoolExecutor

GREEN, YELLOW, RED, CYAN, DIM, BOLD, RESET = (
    "\033[92m", "\033[93m", "\033[91m", "\033[96m", "\033[2m", "\033[1m", "\033[0m"
)

BANNER = r"""
    ____  ___  ___________ ______ ___    _   __
   / __ )/   |/_  __/ ___// ____//   |  / | / /
  / __  / /| | / /  \__ \/ /    / /| | /  |/ /
 / /_/ / ___ |/ /  ___/ / /___ / ___ |/ /|  /
/_____/_/  |_/_/  /____/\____//_/  |_/_/ |_/
"""


def matrix_intro(lines=12, width=60):
    """Quick Matrix-style rain before the scan starts."""
    chars = "01アイウエオカキクケコ#$%&*"
    for _ in range(lines):
        row = "".join(random.choice(chars) if random.random() < 0.4 else " " for _ in range(width))
        print(GREEN + row + RESET)
        time.sleep(0.04)


def scan_port(target, port, timeout=0.5):
    """Try to connect. If the port answers, it's open. Then grab a banner if one is sent."""
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.settimeout(timeout)
        if s.connect_ex((target, port)) != 0:
            return None
        try:
            service = socket.getservbyport(port, "tcp")
        except OSError:
            service = "unknown"
        try:
            banner = s.recv(100).decode(errors="ignore").strip().splitlines()[0]
        except (OSError, IndexError):
            banner = ""
        return port, service, banner


def progress(done, total, width=40):
    filled = int(width * done / total)
    bar = "█" * filled + DIM + "░" * (width - filled) + RESET
    print(f"\r  {CYAN}[{bar}{CYAN}] {done}/{total}{RESET}", end="", flush=True)


def main():
    target = sys.argv[1] if len(sys.argv) > 1 else "127.0.0.1"
    start = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    end = int(sys.argv[3]) if len(sys.argv) > 3 else 1024

   # matrix_intro()
    print(YELLOW + BOLD + BANNER + RESET)

    try:
        ip = socket.gethostbyname(target)
    except socket.gaierror:
        print(f"{RED}[!] Can't resolve {target}{RESET}")
        return

    ports = range(start, end + 1)
    print(f"  {BOLD}Target:{RESET} {target} ({ip})")
    print(f"  {BOLD}Ports :{RESET} {start}-{end}  ({len(ports)} total)\n")

    t0 = time.time()
    found = []
    with ThreadPoolExecutor(max_workers=200) as pool:
        for i, result in enumerate(pool.map(lambda p: scan_port(ip, p), ports), 1):
            if result:
                found.append(result)
            if i % 25 == 0 or i == len(ports):
                progress(i, len(ports))

    print(f"\n\n  {BOLD}{'PORT':<8}{'SERVICE':<16}BANNER{RESET}")
    print(f"  {DIM}{'-' * 50}{RESET}")
    if not found:
        print(f"  {DIM}No open ports found. Locked up tight.{RESET}")
    for port, service, banner in found:
        print(f"  {GREEN}{port:<8}{RESET}{service:<16}{DIM}{banner[:40]}{RESET}")

    print(f"\n  {YELLOW}🦇 {len(found)} open port(s) in {time.time() - t0:.2f}s{RESET}\n")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print(f"\n{RED}[!] Scan aborted.{RESET}")
