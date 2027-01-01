# 0002 · Share request header stores in small guest images

Proposed on 2026-12-30 for the x86-64 Ny entry binding.

## Problem

The Windows ROT13 guest needs several rite calls within a fixed code
budget. Repeating the same stores for each 40-byte header consumes space
that the guest needs for its input loop.

## Decision

Assemble with `--defsym anomalous_ny_compact_headers=1` to share the
header stores. Each gate keeps its own interrupt and checked return
address. The linker places the helper alongside the rite stubs.
Header selection is independent of the console memory map in ADR 0001.

## Tradeoffs

The shared stores save instruction bytes at the cost of a call and
return per request. Existing builds keep inline stores by default.
Both forms must agree on payload sizes, rights and trace identifiers.

## Verification

Assemble the default, large and expanded maps with and without the
compact selector. Compare code sizes with `size -A`, inspect the map
markers with `nm -P` and check that selector value two is rejected.
With the matching Windows tools and OS pins, run
`../../djinn run -- windows-x64-short-write-smoke` in the mounted unit.
