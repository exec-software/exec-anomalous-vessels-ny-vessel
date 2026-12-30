# 0001 · Select the expanded console map at assembly time

Accepted on 2026-12-29 for x86-64 post-boot console programs.

## Problem

The 32 KiB code and 8 KiB state layout cannot hold a 16-bit image
histogram. The C port also needs a larger shared arena. A program with
few instructions can still require all that storage.

## Decision

Assemble `entry.S` with `--defsym anomalous_console_expanded=1` to publish
`anomalous_ny_vessel_expanded` as a global absolute one. Reject conflicting
or invalid selectors. Keep entry at `0x600000001000`. Reserve 128 KiB of
RX, followed by 640 KiB of zero-filled state and a 256 KiB Ny arena. The
mailbox starts at `0x600000101000`. The kernel supplies the guarded stack.
The linker and assembly must agree on the arena and mailbox before a
program can be reviewed.

## Tradeoffs

The new map requires a matching loader and allocation library. Every task
using it reserves the complete extents. Existing compact and large builds
retain their original addresses, marker conventions and instruction bytes.

## Verification

Assemble each selector and inspect the absolute symbols with `nm -P`.
Compare the compact and large objects with the preceding version. Reject
both selectors together and an expanded selector with value two. Link
all three hello-world variants and inspect their LOADs with `readelf -lW`.
Run Dimension's `make cc-expanded` against the matching OS checkout.
