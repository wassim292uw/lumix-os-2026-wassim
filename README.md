# Lumix OS

**Lumix OS** is a community-remix prototype based on Kubuntu 24.04 LTS (64-bit). This repository contains the reproducible project configuration; it does **not** contain a built ISO yet.

## Current scope

- KDE Plasma with Breeze Dark defaults and a custom Lumix wallpaper.
- Bottom panel: retain Plasma's default bottom panel; users can adjust it from Desktop Edit Mode.
- Discover with Flatpak support and Flathub enabled for installing apps on demand.
- A useful starter set for development, creative work, media, and gaming.
- Ubuntu-supported HWE kernel and Mesa/Vulkan/Gamemode components where available. This favors supported drivers and broad hardware compatibility over an unverified custom kernel.
- No penetration-testing or intrusion tool bundles.
- A first-login welcome notice. The upstream installer language selector remains intact; language can also be changed in System Settings.

This is an early, unaudited prototype configuration. Do not install it on a primary machine or distribute it as a production operating system until the resulting ISO has been built, tested, and reviewed.

## Build overview

The project uses the official Kubuntu desktop ISO as its base and [Cubic](https://github.com/PJ-sudo/cubic) for ISO customization. Cubic is interactive; the scripts here download and verify the source ISO and provide the customization payload to use in Cubic's chroot terminal. Building the ISO itself requires a supported Ubuntu/Kubuntu build machine, substantial free disk space, and manual testing in a virtual machine.

### 1. Download the official base ISO

On an Ubuntu/Kubuntu machine with `curl` and `sha256sum` installed:

```bash
./build/download-base-iso.sh
```

The script downloads the official Kubuntu 24.04.3 amd64 image and checks its SHA-256 against the checksum file hosted alongside it. The checksum file is fetched over HTTPS; for release-grade provenance, additionally verify its GPG signature using the official Ubuntu CD image signing key.

### 2. Open it in Cubic

Install and launch Cubic using its official instructions. Create a project from `build/iso/kubuntu-24.04.3-desktop-amd64.iso`. In Cubic's chroot terminal, make the repository's `customize/` directory available (for example, copy it into the project) and run:

```bash
sudo bash customize/install-lumix.sh
```

Cubic's chroot is already root; if `sudo` is unavailable there, run `bash customize/install-lumix.sh` instead. Review the script and package list before running it. Finish the Cubic wizard to generate the ISO.

### 3. Test before sharing

Boot the generated ISO in a disposable VM (e.g. GNOME Boxes or VirtualBox) in both live and installed modes. Check networking, language selection, graphics, Discover/Flatpak, updates, suspend, and a representative game. Keep Secure Boot and hardware compatibility in mind. Only publish after successful testing and a review of Ubuntu/Kubuntu trademark and licensing requirements.

## Repository layout

- `build/download-base-iso.sh` — fetches the official source ISO and verifies its published checksum.
- `customize/install-lumix.sh` — installs the starter packages and applies Lumix branding in the Cubic chroot.
- `customize/packages.txt` — reviewed apt package selection.
- `customize/wallpaper/` — source artwork for the dark blue Lumix identity.

## Notes

- This repository does not download proprietary games or bundle an enormous game library. Install games through Discover/Flathub or their official distributors after installation; this keeps the ISO maintainable and respects licenses.
- The gaming profile uses the Ubuntu HWE kernel track and standard Mesa/Vulkan components. Performance depends on hardware and drivers; no universal “gaming kernel” can guarantee higher FPS.
- System identity preserves Ubuntu's technical `ID`/`ID_LIKE` values to avoid breaking package management and update detection. Visible name and artwork are customized, but removing every upstream reference is neither reliable nor appropriate for a derivative distribution.
- Updates are delivered by the upstream Ubuntu/Kubuntu repositories. The project does not yet operate its own update server or signed Lumix package repository.

## License

Project configuration and original artwork are MIT-licensed. Kubuntu, Ubuntu, KDE, and included applications remain subject to their own trademarks and licenses.
