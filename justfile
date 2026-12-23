set shell := ["bash", "-euo", "pipefail", "-c"]

local_modules := "--override-input common path:./modules"
rpi_cache := "https://nixos-raspberrypi.cachix.org"
rpi_key := "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="

default:
    @just --list

commit:
    git add .
    git commit -m $(uuidgen)

push:
    git add .
    git commit -m $(uuidgen)
    git push

sops file:
    EDITOR="code --wait" nix run nixpkgs#sops -- ./modules/nixos/sops/secrets/{{file}}

update host *inputs:
    nix flake update --flake path:./hosts/{{host}} {{inputs}}

check host:
    nix flake check --no-build --no-update-lock-file path:./hosts/{{host}}

check-local host:
    nix flake check --no-build --no-update-lock-file {{local_modules}} path:./hosts/{{host}}

# Check both signed kernel outputs before deploying a new Raspberry Pi pin.
check-kernel:
    nix eval --raw --no-update-lock-file path:./hosts/corvus#nixosConfigurations.corvus.config.boot.kernelPackages.kernel \
        --apply 'k: k.outPath + "\n" + k.modules.outPath + "\n"' | \
        xargs nix store verify --store {{rpi_cache}} --option extra-trusted-public-keys {{rpi_key}} --no-contents --sigs-needed 1

build host target="": (_rebuild "build" host target "")

build-local host target="": (_rebuild "build" host target local_modules)

rebuild command host target="": (_rebuild command host target "")

rebuild-local command host target="": (_rebuild command host target local_modules)

# Bootstrap Cachix on Corvus even when the running generation predates the cache.
_rebuild command host target modules:
    #!/usr/bin/env bash
    set -euo pipefail
    host={{quote(host)}}
    action={{quote(command)}}
    remote=p47hf1nd3r@{{quote(if target == "" { host } else { target })}}
    flake="path:./hosts/$host"
    args=(--flake "$flake#$host" --no-update-lock-file {{modules}})
    if [[ $host == corvus ]]; then
        args+=(--build-host "$remote" --target-host "$remote" --no-reexec
               --option extra-substituters {{rpi_cache}}
               --option extra-trusted-public-keys {{rpi_key}})
    elif [[ $action == build ]]; then
        # With --build-host, nixos-rebuild also passes --no-link to nix eval.
        args+=(--no-link)
    elif [[ $action != dry-build ]]; then
        args+=(--target-host "$remote")
    fi
    if [[ $action != build && $action != dry-build ]]; then
        args+=(--sudo --ask-sudo-password)
    fi
    nix run --no-update-lock-file --inputs-from "$flake" nixpkgs#nixos-rebuild -- "$action" "${args[@]}"
