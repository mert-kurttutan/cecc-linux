# Casper Excalibur Control Center for Linux (CECC Linux)

For the website, please see: <https://cecc.mert-kurttutan.com>

Linux port of Casper Excalibur Control Center software.

Scope:
- provide cli and gui based version of Control Center Software
- Aim is to have a version that is featuer complete.

## Installation

### Debian Package

On Debian-based distributions such as Ubuntu, download the `.deb` from the
release page and install it with apt:

```sh
wget https://github.com/mert-kurttutan/cecc-linux/releases/download/v0.1.41/excalibur-control-center_0.1.41_amd64.deb
sudo apt install ./excalibur-control-center_0.1.41_amd64.deb
```

The Debian package installs the GUI, CLI, permissions, and `casper-wmi` through
DKMS. Install matching kernel headers for your running kernel to build the
driver. If the driver build fails, the app remains installed; inspect
`/var/lib/dkms/casper-wmi/<version>/build/make.log` and retry with
`sudo dkms autoinstall` after resolving the build issue.

### RPM Package

On RPM-based distributions such as Fedora, download the `.rpm` from the release
page and install it with dnf:

```sh
wget https://github.com/mert-kurttutan/cecc-linux/releases/download/v0.1.41/excalibur-control-center-0.1.41-1.x86_64.rpm
sudo dnf install ./excalibur-control-center-0.1.41-1.x86_64.rpm
```

The RPM installs the GUI, CLI, udev permission rules, the sysfs permission
helper, and the `casper-wmi` driver through DKMS. Install the matching
`kernel-devel` package for your running kernel to build the driver. If the
build fails, the app remains installed; inspect
`/var/lib/dkms/casper-wmi/<version>/build/make.log` and retry with
`sudo dkms autoinstall` after resolving the build issue.

### Solus Package

Download the `.eopkg` asset for your release from the
[GitHub Releases page](https://github.com/mert-kurttutan/cecc-linux/releases),
then install it with `eopkg`:

```sh
sudo eopkg install ./excalibur-control-center-<version>-1-1-x86_64.eopkg
```

The Solus package installs the GUI, CLI, udev permissions, and `casper-wmi`
DKMS source. Driver installation is a separate step because Solus kernel DKMS
and header support must be available for the running kernel. If DKMS and
matching headers are installed, run:

```sh
sudo excalibur-control-center-install-driver
sudo usermod -aG excalibur "$USER"
```

Before removing or upgrading the Solus package, remove the registered DKMS
driver while its source is still installed:

```sh
sudo excalibur-control-center-remove-driver
sudo eopkg remove excalibur-control-center
```

The driver removal command unloads the module and removes its DKMS registrations
for all kernels. Solus package recipes do not support automatic removal hooks.

Log out and back in after adding your user to the `excalibur` group. If the
driver setup command reports missing DKMS or headers, the app can still be
used for status and any controls exposed by another compatible driver, but
`casper-wmi` hardware controls will not be available.

After installing either package, add your user to the `excalibur` group and log
out and back in:

```sh
sudo usermod -aG excalibur "$USER"
```

Run the GUI:

```sh
excalibur-control-center-gui
```

### Full Installer Script

For the default installation method use the following in terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/mert-kurttutan/cecc-linux/main/scripts/driver-bash/install-release.sh | sudo bash
```


Install a specific release:

```sh
curl -fsSL https://raw.githubusercontent.com/mert-kurttutan/cecc-linux/main/scripts/driver-bash/install-release.sh | sudo bash -s -- --version v0.0.2
```

Nushell versions:

```sh
curl -fsSL https://raw.githubusercontent.com/mert-kurttutan/cecc-linux/main/scripts/driver-nu/install-release.nu | sudo nu --stdin -c 'nu -c ($in + "\nmain")'

curl -fsSL https://raw.githubusercontent.com/mert-kurttutan/cecc-linux/main/scripts/driver-nu/install-release.nu | sudo nu --stdin -c 'nu -c ($in + "\nmain --version v0.0.2")'
```

The installer must run with `sudo` because it installs system packages, the
DKMS driver, udev permission rules, and application binaries under
`/usr/local/bin`.

## Demo

![Excalibur Control Center demo](docs/example-demo.gif)

## Development

Rust workspace commands are run from `excalibur-control-center/`:

```sh
cd excalibur-control-center
```

Install development dependencies on Ubuntu:

```sh
sudo apt update
sudo apt install build-essential pkg-config libfontconfig1-dev
```

Optional NVIDIA GPU frequency support requires NVML (`libnvidia-ml.so.1`).
On conventional Linux distributions such as Ubuntu, this is normally provided by
the proprietary NVIDIA driver packages. If the driver is installed correctly and
`nvidia-smi` works, the app can usually load NVML at runtime and display NVIDIA
GPU frequency. If NVML is not available, the GPU frequency field shows `--`.

On NixOS, the NVIDIA driver libraries live in Nix store paths and are not always
visible to dynamically-loaded libraries by default. The project flake handles
this for development by adding the host NVIDIA driver package to
`LD_LIBRARY_PATH` inside `nix develop`, so `nvml-wrapper` can find
`libnvidia-ml.so.1` when NVIDIA support is enabled on the host.

Run the CLI:

```sh
cargo run -p excalibur-control-center-cli
```

Run common CLI commands:

```sh
cargo run -p excalibur-control-center-cli -- status
cargo run -p excalibur-control-center-cli -- cpu frequency
cargo run -p excalibur-control-center-cli -- gpu get
cargo run -p excalibur-control-center-cli -- system list
cargo run -p excalibur-control-center-cli -- system set gaming
cargo run -p excalibur-control-center-cli -- system set performance
cargo run -p excalibur-control-center-cli -- keyboard list
cargo run -p excalibur-control-center-cli -- keyboard get all
```

Generate a read-only support report for bug reports:

```sh
cargo run -p excalibur-control-center-cli -- doctor
cargo run -p excalibur-control-center-cli -- doctor --include-dmesg
```

Run the GUI:

```sh
cargo run -p excalibur-control-center-gui
```

Build everything:

```sh
cargo build
```

## License

This repository is mixed-license. There is no single license for the whole
tree.

If you use, copy, or redistribute the whole repository, you must comply with
the license terms of each part.

The userspace application code in `excalibur-control-center/` is licensed under
the MIT License.

The kernel driver code in `casper-wmi/` is licensed under GPL-2.0-or-later, as
marked by the SPDX headers in those source files.

Casper WMI driver work is based on and credits:
- <https://github.com/Mustafa-eksi/casper-wmi>
