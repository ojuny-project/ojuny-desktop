# ojuny-desktop CI targets

`ci/build` aggregates every derivation in `packages.<system>` plus every
matching `nixosConfigurations` toplevel. `ci/checks` imports the plain test
functions under `tests/` and aggregates the checks they return.

Both target flakes expose one job per system: `hydraJobs.<system>.full` for
`x86_64-linux` and `aarch64-linux`.

## Run locally

Build the aggregate from inside the target directory:

```sh
cd ci/build
nix build .#hydraJobs.x86_64-linux.full
```

```sh
cd ci/checks
nix build .#hydraJobs.x86_64-linux.full
```

Use `aarch64-linux` in place of `x86_64-linux` for the other system. An aarch64
build needs an aarch64 builder in `nix.buildMachines`. The checks aggregate
also reads derivation outputs during evaluation (IFD), so evaluating
`ci/checks#hydraJobs.aarch64-linux.full.drvPath` needs an aarch64 builder or an
aarch64 substituter for the stylix palette and wallpaper derivations.

## Test modules

Every file under `tests/` is a plain function that takes `target`, `pkgs`, `lib`
and `system` and returns an attrset of checks. `ci/checks/flake.nix` imports
them, composes the `default` aggregate and exposes the result per system. The
main flake does not import the test modules and does not expose test checks.

## Check the target shape without building

```sh
nix eval --option allow-import-from-derivation true --option pure-eval true \
  --option flake-registry "" --no-write-lock-file \
  "git+file://$PWD?dir=ci/build#hydraJobs" --apply builtins.attrNames
```

```sh
nix eval --option allow-import-from-derivation true --option pure-eval true \
  --option flake-registry "" --no-write-lock-file \
  "git+file://$PWD?dir=ci/checks#hydraJobs" --apply builtins.attrNames
```

The result is `[ "aarch64-linux" "x86_64-linux" ]`.

## Lock file

`ci/<target>/flake.lock` is generated once with `nix flake lock` inside the
target directory. It locks `target` to `path:../..` with no `narHash`, `rev` or
`lastModified`, so a parent source change stays visible without a lock update.
Do not run `nix flake update` and do not edit the lock.
