# NixOS configurations

Each host has an independent flake and lock file. Andromeda (laptop) and
Hydra (desktop) track `nixos-unstable` and integrate Home Manager. Corvus
(Raspberry Pi 4) tracks `nixos-26.11`.

```text
hosts/<host>/flake.nix              Host inputs and nixosConfigurations.<host>
hosts/<host>/flake.lock             Revisions pinned for this host
hosts/<host>/configuration.nix      Host-specific system configuration
hosts/<host>/hardware-configuration.nix
hosts/<host>/home.nix               Host-specific Home Manager configuration
modules/flake.nix                   Shared module and package exports
modules/nixos/                      Reusable NixOS modules
modules/home/                       Reusable Home Manager modules and helpers
modules/home/obsidian/vaults/       Explicitly selected vault configurations
```

## Update and build one host

Run the recipes from this repository. Only `update` changes the selected
lock file. Specify input names to limit an update.

```sh
just update andromeda
just update hydra nixpkgs
just check hydra
just build hydra
```

`check` evaluates the configuration. `build` builds it without activation.
Both workstations build locally, so Hydra can be off. For deployment, supply
the hostname and optionally a different SSH address.

```sh
just rebuild dry-activate hydra 192.168.8.129
just rebuild boot hydra 192.168.8.129
```

See [Hydra setup and storage constraints](docs/hydra.md) before deploying to
the desktop. `AGENTS.md` records the Windows disk boundary.

## Develop shared modules

Every host pins `common` to a GitHub revision of this repository with
`?dir=modules`. Hosts select the exports they need, including any
machine-specific vaults. Local edits under `hosts/<host>/` always apply.
To test unpublished changes under `modules/`, use the recipes that pass
`--override-input common path:./modules` without changing the lock file.

```sh
just check-local andromeda
just build-local andromeda
just rebuild-local dry-activate andromeda
```

Once tested, publish the shared changes to `main`. Run
`just update andromeda common` and review the resulting host lock file.
Repeat for each host when ready. This also applies to encrypted files
edited with `just sops` under `modules/`.

## Corvus

Corvus keeps the Raspberry Pi 4 hardware module and extlinux. The BCM2711
kernel comes from `nixos-raspberrypi`, whose own nixpkgs pin matches its
Cachix builds. Keep that pin independent of the host's stable nixpkgs.

```sh
just update corvus nixpkgs
just check corvus
just check-kernel
just rebuild dry-build corvus
just build corvus
just rebuild boot corvus
```

Use `just update corvus nixos-raspberrypi` to update the kernel separately.
After a kernel update, `just check-kernel` verifies signed cache entries for
both the kernel and its modules. If either is missing, keep the previous
kernel pin to avoid compiling it.

The checks run locally. Corvus builds and deploys over SSH on the Pi itself,
including with `-local` recipes. The recipes pass the cache URL and key for
the first build. Subsequent generations also configure Cachix on Corvus.
Keep a working boot generation available until the new kernel has booted
and networking and storage have been verified.
