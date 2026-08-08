
# 🌐 DNS Switcher

> **A lightweight and fast Windows Batch script to quickly switch, customize, and reset IPv4 DNS servers for network adapters.**

<p align="center">
  <img src="https://img.shields.io/badge/PRs-Welcome-brightgreen.svg" alt="PRs Welcome">
  <img src="https://img.shields.io/badge/OS-Windows-0078D6?logo=windows&logoColor=white" alt="OS Support">
  <img src="https://img.shields.io/badge/Shell-Batch-4D4D4D?logo=windows-terminal&logoColor=white" alt="Batch">
  <a href="./LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
  </a>
</p>

---

DNS Switcher is a zero-dependency CLI tool built for Windows that allows developers, gamers, and power users to seamlessly manage, switch, and restore DNS configurations across active or disconnected network adapters with automatic admin escalation and cache flushing.

---

## 🖼️ Preview

An overview of DNS Switcher's interactive terminal user interface and its core configuration sections.

### 🌟 Network Adapter & DNS Selection
```text
============================================================
                       DNS Switcher
============================================================

Available Network Adapters:
--------------------------------------------
    1. Ethernet
        IPv4: 192.168.1.100
        DNS:  8.8.8.8 - 8.8.4.4

    2. Wi-Fi
        IPv4: None / Disconnected
        DNS:  None / Automatic (DHCP)

--------------------------------------------
    0. Exit

Select adapter number: 1

```

---

## 🚀 Getting Started

### Single File Structure

```text
dns-switcher.bat    # Standalone, zero-dependency Batch script for complete DNS management

```

### Installation & Execution

#### Option 1: Direct Download (Recommended)
1. Download the [dns-switcher.bat](https://raw.githubusercontent.com/AlirezaNoorizadeh/DNS-Switcher/main/dns-switcher.bat) script directly.
2. Double-click `dns-switcher.bat` to run (it will automatically request Administrator privileges).

#### Option 2: Clone via Git
```cmd
git clone [https://github.com/AlirezaNoorizadeh/DNS-Switcher.git](https://github.com/AlirezaNoorizadeh/DNS-Switcher.git)
cd DNS-Switcher
dns-switcher.bat
```

> **Note:** Administrator permissions are required to modify network adapter DNS settings. The script automatically prompts for UAC elevation upon launch.

---

## 🌟 Core Features

* ⚡ **Zero-Dependency Execution** - Native Windows Batch implementation; no extra runtimes or heavy installations needed.
* 🔌 **All Adapter Detection** - Detects and lists all local network interfaces (Ethernet, Wi-Fi, VPNs), including disconnected ones.
* 🛡️ **Auto UAC Elevation** - Seamlessly requests administrative privileges on startup.
* 🧹 **Automatic DNS Cache Flush** - Executes `ipconfig /flushdns` immediately after applying new DNS rules for instant effect.
* 🔄 **Easy DHCP Restore** - One-click option to revert any adapter back to automatic default DNS settings (DHCP).
* ⚙️ **Extensible Plain-Text List** - Easily append, modify, or reorder custom DNS servers directly at the bottom of the script.

---

## 🛠️ Technical Implementation

### Architecture

* **Pure Windows Batch (`.bat`)** with embedded PowerShell commands for fast adapter retrieval.
* **ANSI Escaped Color Schemes** for clean visual presentation.
* **Non-destructive Parsing** using dynamic `DATA:` lines that prevent Batch syntax errors with special symbols.

### Included Default DNS Servers

* **Default / Restore:** DHCP (Automatic)
* **Global Providers:** Google DNS, Cloudflare DNS, OpenDNS
* **Anti-Sanction & Local Providers:** Shecan, 403 DNS, Electro, Radar Game

---

## 🎮 How to Use

### 1. Launch & Select Adapter

1. Run `dns-switcher.bat`.
2. Select your desired network interface by entering its corresponding number.

### 2. Apply or Revert DNS

3. Choose a pre-configured DNS provider from the menu list.
4. Select `1` (DHCP) to restore your network adapter to default automatic DNS.

### 3. Add Custom DNS Entries

Open `dns-switcher.bat` in any text editor and scroll to the bottom `DNS LIST DATA SECTION`. Add a new line using this format:

```text
DATA:DNS Name|Primary IP|Secondary IP

```

*Example:*

```text
DATA:Quad9 DNS|9.9.9.9|149.112.112.112

```

---

## 🚦 Requirements

* **OS:** Windows 10 / Windows 11 / Windows Server
* **Permissions:** Administrator access (handled automatically via UAC prompt)

---

## 🔧 Troubleshooting

1. **Script closes immediately upon launch:**
* Ensure the script was saved using UTF-8 or ANSI encoding without invalid control characters.


2. **Access Denied Error:**
* Make sure to accept the UAC prompt when the script requests Administrator privileges.



---

## 📜 License [![MIT License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

This project is licensed under the MIT License.

---

> A lightweight, transparent, and hassle-free utility designed to simplify network DNS switching on Windows.

```

```