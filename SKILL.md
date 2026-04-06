---
name: nxp-provisioning-tools
description: Provides comprehensive access to NXP-specific provisioning, image generation, and board control tools (SPSDK, BCU, RBLHOST) for NXP MCUs and MPUs (e.g., i.MX 95).
---
# NXP Tooling and Board Control

## When to use this skill
- Use this when the user asks to provision the board, generate security keys, create secure boot images, or communicate with the bootloader using SPSDK (Secure Provisioning SDK).
- Use this when the user needs to power cycle, reset, or control GPIOs on EVKs.
- Use this when the user needs to interact with the ROM Bootloader or EdgeLock Enclave.

## How to use it
When assisting the user with board tooling, you must adhere strictly to the following execution rules:

### 1. Tool Locations
- Always look for the primary tools in the `./tooling` directory relative to the project root:
  - **SPSDK:** `./tooling/spsdk`
  - **BCU:** `./tooling/bcu`

### 2. SPSDK Execution Rules
- **CRITICAL:** You CANNOT run SPSDK commands using the global Python environment.
- Before executing any SPSDK command, you MUST activate its dedicated virtual environment using this exact command:
  `source tooling/spsdk/spsdk-env/bin/activate`
- All commands can also be accessed via the unified entry point `spsdk <application>`. Check help using `spsdk --help` or `spsdk <application> --help`.

### 3. BCU & RBLHOST Execution Rules
- **BCU (Board Control Utilities):** Use this for remote board control, including power cycling, resetting, boot mode switching, and power monitoring.
- **RBLHOST:** Use this for interacting with the ROM Bootloader. It is a high-performance Rust implementation acting as an alternative to `spsdk blhost`.
- **Invocation:** These tools are pre-installed in the system `PATH`. You do not need to change directories or activate an environment to use them. Execute them directly (e.g., `bcu reset` or `rblhost --help`).

---

## BCU Utilities Summary

BCU (Board Control Utilities) is the tool used for interacting with NXP evaluation boards (such as `imx95evk19` or `imx95evk15` for the i.MX95).

### Core BCU Commands
* **`bcu reset [BOOTMODE_NAME] [-board=<board_name>]`**: Resets the board and optionally sets the boot mode.
  * **Use case**: Switching between boot modes like eMMC, SD, or serial downloader. Example: `bcu reset sd -board=imx95evk19`.
* **`bcu onoff [-hold=<ms>] [-board=<board_name>]`**: Triggers the ON/OFF button.
  * **Use case**: Power cycling the device remotely.
* **`bcu monitor [-board=<board_name>] [-dump]`**: Monitors power consumption and optionally dumps power statistics.
* **`bcu init / deinit [BOOTMODE_NAME]`**: Enables or disables remote control of the board.

---

## Comprehensive SPSDK Utilities Summary

SPSDK provides several command-line applications for target device communication, provisioning, and image generation. **Always consider running `<tool> --help` to verify subcommands and flags.**

### Image Generation and Cryptography Tools
* **`nxpimage`**: The primary utility for generating TrustZone, MasterBootImage (MBI), Secure Binary (SB), and AHAB containers. Use it to build, export, parse, and sign bootable images.
  * **Use case**: Generate boot templates (`nxpimage bootable-image get-templates -f <family>`), sign AHAB images offline (`nxpimage ahab sign`), configure disk encryption like OTFAD (`nxpimage otfad export`) or BEE.
* **`nxpcrypto`**: Utility for generating and verifying RSA/ECC key pairs, and converting key file formats (PEM/DER/RAW).
  * **Use case**: Generating OEM signing keys and SRK tables for secure boot.
* **`pfr`**: Utility for creation and analysis of Protected Flash Regions (PFR/IFR), including CMPA, CFPA, ROMCFG, and CMACTABLE.

### Device Communication and Provisioning Tools
* **`rblhost`** (and `blhost`): Console scripts to interact with the NXP MCU Bootloader (MBoot). `rblhost` is the recommended, faster Rust-based alternative to `blhost`, offering similar functionalities. Use `rblhost` preferentially if available in the path.
  * **Use case**: Interacting with the ROM bootloader to read/write memory, program fuses (`efuse-program-once`), erase flash, and securely provision the device via UART/USB.
* **`sdphost`**: Console script for the Serial Downloader Protocol (SDP) module.
  * **Use case**: Download bootable images to internal/external RAM in factory manufacturing setups over USB/UART.
* **`sdpshost`**: Console script for the Secure Downloader Protocol (SDPS) module.
* **`nxpdevscan`**: Utility for listing all connected NXP USB and UART devices.
  * **Use case**: Finding the connected board interface before running `blhost` or `sdphost`.
* **`dk6prog`**: Utility for the DK6 Programming tool, used for specific families like JN51xx, QN9090, K32W0xx.

### Advanced Security and Debug Tools
* **`nxpele`**: Utility for communication with the NXP EdgeLock Enclave (ELE).
* **`nxpdebugmbox`**: Utility for performing Debug Authentication to unlock JTAG/SWD access on secure devices.
* **`nxpdevhsm`**: Utility for generating initialization SB files for the Device HSM.
* **`shadowregs`**: Utility for controlling Shadow Registers on supported NXP MCUs.
* **`tpconfig` / `tphost`**: Utilities for Trust Provisioning configuration and host application usage.

---

## Example: Common Workflows for i.MX95 (`mimx9596`)

When working with modern devices like the i.MX95, keep the following patterns in mind:
- **Family Flag:** Always use `-f mimx9596`.
- **Offline Signing (AHAB):** Generate a template (`nxpimage ahab get-template -f mimx9596 --sign`), configure the OEM `srk_set` and `signer` PEM file, and sign via `nxpimage ahab sign`. Fuses do not need to be burnt for this offline operation.
- **Disk Encryption (OTFAD):** Generate a template (`nxpimage otfad get-template`), configure the KEK and AES contexts, and export. The keys are managed in silicon by the OTFAD engine and never stored in system RAM.
- **Inline RAM Encryption:** Tools like `nxpimage` do not generate offline images for Prince/IPED inline RAM encryption engines. This must be provisioned at runtime (e.g., via Trusted Firmware-A configuring the registers) or by relying on OTFAD executing in place from flash.
