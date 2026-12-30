# anomalous-vessels-ny-vessel

This pre-alpha package supplies the x86-64 entry, linker script, Ny guest
and Matrix reply used to test the native rite ABI. The guest exercises
console I/O, scheduling, display and link requests. Dimension also links
C and C++ programs against this binding. The package mounts at
`vessels/ny-vessel` in [Anomalous](https://github.com/exec-software/exec-anomalous).

## Build and test

Run `./setup.sh --components` in the Anomalous root to fetch the reviewed
revisions. The root supplies the workspace, toolchain selection and integration
targets. Follow its prerequisites for the selected target. To try local changes,
use a separate clone and test the resulting pin from the unit's directory.

```sh
../../djinn run -- ny-vessel-image
../../djinn run -- ny-vessel-smoke
```

## Build a compact binding

The default assembly emits each request header inline. Carriers with a
fixed code budget can define `anomalous_ny_compact_headers=1` before
assembling `entry.S`. This shares the stores for the 40-byte header
and preserves the separate interrupt and return address at every gate.
The register scrub, trace identifiers, payload sizes and reply checks
apply to both forms. Use the supplied linker script to keep the helper
next to the rite stubs. The Windows ROT13 profile exercises this option
through `../../djinn run -- windows-x64-short-write-smoke`.
See [ADR 0002](docs/adr/0002-compact-headers.md).

## Console memory layouts

Dimension selects a complete map when linking a program. The table
shows capacities per task. The kernel allocates and guards the stack.

| Link selection | Code and constants | State | Shared arena | Stack |
| --- | ---: | ---: | ---: | ---: |
| Default | 8 KiB | 4 KiB | 4 KiB | 4 KiB |
| `--large` | 32 KiB | 8 KiB | 16 KiB | 4 KiB |
| `--expanded` | 128 KiB | 640 KiB | 256 KiB | 64 KiB |

Only the post-boot console loader accepts the two optional maps.
Dimension assembles `entry.S` with `--defsym anomalous_console_large=1`
or `--defsym anomalous_console_expanded=1` and links the matching
runtime library. The global marker tells `vessel.ld` which addresses
startup uses. All three use the same entry and separate RX and RW loads.

Compare the loads with `readelf -lW`. Run Dimension's `make cc-large`
and `make cc-expanded` with a matching loader to test mixed programs
and repeated launches. See [ADR 0001](docs/adr/0001-expanded-console.md).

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
