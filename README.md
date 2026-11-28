# Tarn-Nix

An unofficial Nix package for [Tarn](https://github.com/Quavon-dev/tarn-browser) on `x86_64-linux`. It repackages the official Debian 13 binary, verifies its SHA-256 hash, and uses GTK 4, WebKitGTK 6.0, and GStreamer from Nixpkgs. No Tarn compilation, container, or Debian installation is required.

## Try or install

```sh
nix run github:Yuna404/tarn-nix
nix profile add github:Yuna404/tarn-nix
```

If the browser fails to render on NVIDIA under Wayland, try the compatibility variant:

```sh
nix run github:Yuna404/tarn-nix#tarn-nvidia
nix profile add github:Yuna404/tarn-nix#tarn-nvidia
```

Install only one variant. Both provide `tarn` and the same desktop entry. Fully quit Tarn before switching: later launches normally hand their URLs to the already running instance.

The NVIDIA variant sets GTK's renderer to `gl` and disables WebKit's DMA-BUF renderer to work around `EGL_NOT_INITIALIZED` reproduced on an RTX 5080 under Wayland. It does not force software rendering or disable WebKit's sandbox. NixOS still provides the graphics drivers. To retest DMA-BUF after a driver update:

```sh
WEBKIT_DISABLE_DMABUF_RENDERER=0 nix run github:Yuna404/tarn-nix#tarn-nvidia
```

## Declarative installation

Add the input to your flake:

```nix
inputs.tarn.url = "github:Yuna404/tarn-nix";
```

Pass `inputs` into your modules through `specialArgs` (NixOS) or `extraSpecialArgs` (Home Manager), then add this to your Home Manager configuration:

```nix
{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.tarn.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
```

For system-wide installation, use `environment.systemPackages` instead of `home.packages`. Replace `.default` with `.tarn-nvidia` to use the NVIDIA variant.

## Updates

GitHub Actions checks for a stable Tarn release every six hours. It verifies the upstream Debian asset's SHA-256 digest and builds both variants before pushing a version bump. It does not update this repository's Nixpkgs lock.

- **User profile:** run `nix profile upgrade tarn` (or `nix profile upgrade tarn-nvidia`).
- **NixOS or Home Manager flake:** run `nix flake update tarn` in your configuration repository, then reapply it.

Tarn installs its signed blocking lists separately. Desktop portals and AT-SPI are provided by your desktop session. Read Aloud is available when `spd-say` is on `PATH`.

## Upstream binary

The package retains the upstream desktop launcher, icon, license and third-party notices. Tarn is licensed under GPL-3.0-or-later; the binary itself is downloaded from the upstream release and is not stored in this repository.
