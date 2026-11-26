# 🦇 BatScript

A fast, multithreaded TCP port scanner written in pure Python, with banner grabbing and a Batman-themed terminal UI.

Built as a hands-on learning project while studying networking and Linux fundamentals on TryHackMe.

![BatScript scanning a Kali Linux target and grabbing its SSH banner](screenshot.png)


---

## Features

- **Multithreaded scanning:** 200 concurrent threads scan 1,024 ports in under a second
- **Service detection:** maps open ports to known service names (`ssh`, `http`, etc.)
- **Banner grabbing:** reads the first response a service sends to identify software and version
- **Live progress bar** and color-coded results
- **Zero dependencies:** uses only the Python standard library

## How It Works

1. **TCP connect scan:** for each port, BatScript attempts a full TCP handshake with `socket.connect_ex()`. A return value of `0` means the port is open.
2. **Service lookup:** `socket.getservbyport()` matches the port number to its registered service name.
3. **Banner grab:** on open ports, the scanner listens briefly for any data the service sends on connect. Services like SSH and FTP announce their software version this way.
4. **Concurrency:** `ThreadPoolExecutor` runs many connection attempts in parallel, since most of the time is spent waiting on network timeouts.

## Requirements

- Python 3.7+
- Linux, macOS, or Windows (tested on Ubuntu and Kali Linux under WSL2)

## Usage

```bash
git clone https://github.com/EhtesamulSifat/BatScript.git
cd BatScript
chmod +x BatScript.sh
```

Scan your own machine (ports 1–1024, the default):

```bash
./BatScript.sh
```

Scan a specific target and port range:

```bash
./BatScript.sh <target> <start_port> <end_port>
./BatScript.sh 127.0.0.1 1 65535
```

## Example Output

```
  Target: 127.0.0.1 (127.0.0.1)
  Ports : 1-1024  (1024 total)

  [████████████████████████████████████████] 1024/1024

  PORT    SERVICE         BANNER
  --------------------------------------------------
  22      ssh             SSH-2.0-OpenSSH_10.4p1 Debian-5

  🦇 1 open port(s) in 0.24s
```

## Lab Setup

Tested in a home lab with two WSL2 distributions on the same host:

| Role | System | Setup |
|---|---|---|
| Scanner | Ubuntu (WSL2) | runs `BatScript.sh` |
| Target | Kali Linux (WSL2) | `sudo service ssh start` to expose port 22 |

The banner returned by the target (`OpenSSH_10.4p1 Debian-5`) shows how version disclosure helps with reconnaissance: an attacker can check that exact version against CVE databases. That's one reason hardened servers limit what their banners reveal.

## What I Learned

- How TCP handshakes work and how an open port differs from a closed one
- Why there are 65,535 ports (16-bit port numbers) and what the well-known ports are for
- Using Python sockets and thread pools for network I/O
- Banner grabbing as a reconnaissance technique, and how defenders reduce information leakage
- Linux script basics: shebang lines, `chmod +x`, and running executables

## Roadmap

- [ ] Command-line flags with `argparse` (`--timeout`, `--threads`)
- [ ] Export results to JSON/CSV
- [ ] UDP scanning
- [ ] Scan a CIDR range (e.g., `192.168.1.0/24`)

## ⚠️ Legal Disclaimer

This tool is for **educational purposes and authorized testing only**. Only scan systems you own or have explicit written permission to test. Unauthorized port scanning may violate laws and terms of service.

## Author

**Ehtesamul Hoq Sifat**
Cybersecurity Analytics & Operations student, Penn State Abington
[LinkedIn](https://linkedin.com/in/ehtesamulhsifat007) · [GitHub](https://github.com/EhtesamulSifat)
