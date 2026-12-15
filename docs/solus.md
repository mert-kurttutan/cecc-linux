# Solus installation

## Install the package

Download the `.eopkg` asset for your release from the
[GitHub Releases page](https://github.com/mert-kurttutan/cecc-linux/releases),
then install it with `eopkg`:

```sh
sudo eopkg install ./excalibur-control-center-<version>-1-1-x86_64.eopkg
```

The package installs the GUI, CLI, udev permissions, and `casper-wmi` DKMS
source.

## Install the driver

Driver installation is a separate step because Solus kernel DKMS and header
support must be available for the running kernel. If DKMS and matching headers
are installed, run:

```sh
sudo excalibur-control-center-install-driver
```

Add your user to the `excalibur` group and log out and back in:

```sh
sudo usermod -aG excalibur "$USER"
```

If the driver setup command reports missing DKMS or headers, the app can still
be used for status and any controls exposed by another compatible driver, but
`casper-wmi` hardware controls will not be available.

## Remove or upgrade

Before removing or upgrading the package, remove the registered DKMS driver
while its source is still installed:

```sh
sudo excalibur-control-center-remove-driver
sudo eopkg remove excalibur-control-center
```

The driver removal command unloads the module and removes its DKMS registrations
for all kernels. Solus package recipes do not support automatic removal hooks.
