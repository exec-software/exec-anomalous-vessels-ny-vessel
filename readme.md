# anomalous-vessels-ny-vessel

This pre-alpha package supplies the x86-64 entry, linker script, Ny guest
and Matrix reply used to test the native rite ABI. It mounts at
`vessels/ny-vessel` in [Anomalous](https://github.com/exec-software/exec-anomalous).
The Dimension C and C++ toolchain also links against this binding.

## Build and test

Run `./setup.sh --components` in the Anomalous root to fetch the reviewed
revisions. The root supplies the workspace, toolchain selection and integration
targets. Follow its prerequisites for the selected target. To try local changes,
edit the mounted checkout and run these commands from this unit's directory.

```sh
../../djinn run -- ny-vessel-image
../../djinn run -- ny-vessel-smoke
```

## Console memory layouts

Assemble normally for the original 8 KiB code and constants, 4 KiB of
zeroed state and 4 KiB shared arena. The post-boot console loader can
also admit a 32 KiB code extent, 8 KiB of state and a 16 KiB arena. Use
Dimension's `vessel-link --large` for that layout. It assembles `entry.S`
with `--defsym anomalous_console_large=1` and selects the matching
runtime library. The binding exports an absolute marker so `vessel.ld`
places state and arena at the addresses used by startup. Both layouts
retain the same entry, separate RX and RW loads, and checked gate sites.

Only the larger binding changes the mailbox and snapshot addresses.
The standard Ny test and single-program embedded image use the original
layout. Compare the two LOADs with `readelf -lW` and run Dimension's
`make cc-large` against a matching loader to check both in one boot.

## Package the source

Use the [Execute Starter Kit](https://github.com/exec-software/exec/blob/b1544f1ca078d34c90cca51ac9e07c5f2b9795e1/docs/projects.md)
with `KIT` set to its absolute checkout path. Inspection, checking and
source packaging work in a standalone clone. The build and test recipes
use the commands above.

```sh
"$KIT/.execute/djinn.an" inspect --project "$PWD"
"$KIT/.execute/djinn.an" check --project "$PWD"
"$KIT/.execute/djinn.an" package --project "$PWD"
```

The initial commit preserves the exact [original source tree](https://github.com/exec-software/exec-anomalous/tree/bf6f6efb24af3ba1030d6426e3b54ba278bbeab0/vessels/anomalous-ny-vessel).
Earlier changes remain in the [Anomalous history](https://github.com/exec-software/exec-anomalous/commits/bf6f6efb24af3ba1030d6426e3b54ba278bbeab0/vessels/anomalous-ny-vessel).
