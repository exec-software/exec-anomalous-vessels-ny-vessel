# anomalous-vessels-ny-vessel

This pre-alpha guest exercises console I/O, scheduling, display and link
requests in Anomalous. Ny issues the requests and Matrix composes the
reply. The assembly binding adapts them to the kernel's rite interface. This unit mounts at `vessels/ny-vessel` in
[Anomalous](https://github.com/exec-software/exec-anomalous).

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
