/* The vessel lives in the user window this kernel maps, above the 512 GiB
   boundary, because the first page-table entry is the kernel's own branch and
   a user mapping there is refused. Reaching that window needs the large code
   model: the small one materializes every address as a 32-bit absolute and
   cannot be linked here at all.

   The default binding reserves two code pages. Post-boot console
   bindings can select eight or thirty-two code pages. */
OUTPUT_FORMAT(elf64-x86-64)
OUTPUT_ARCH(i386:x86-64)
ENTRY(anomalous_ny_vessel_entry)
PHDRS {
    image PT_LOAD FLAGS(5);
    state PT_LOAD FLAGS(6);
}
SECTIONS {
    . = 0x600000001000;
    anomalous_ny_vessel_image_start = .;
    .text : ALIGN(16) {
        KEEP(*(.text.ny_vessel_entry))
        KEEP(*(.text.ny_vessel_rite))
        KEEP(*(.text.ny_vessel_header))
        . = ALIGN(16);
        anomalous_ny_vessel_compiledcode_start = .;
        *(.text .text.* .ltext .ltext.*)
        anomalous_ny_vessel_compiledcode_end = .;
    } :image
    .rodata : ALIGN(16) { *(.rodata .rodata.* .lrodata .lrodata.*) } :image
    anomalous_ny_vessel_image_end = .;

    . = DEFINED(anomalous_ny_vessel_expanded) ? 0x600000021000 :
        DEFINED(anomalous_ny_vessel_large) ? 0x600000009000 : 0x600000003000;
    .bss (NOLOAD) : ALIGN(16) {
        anomalous_ny_vessel_state_start = .;
        KEEP(*(.bss.ny_vessel_state))
        *(.bss .bss.* .lbss .lbss.* COMMON)
        anomalous_ny_vessel_state_end = .;
    } :state

    /* The host checks this exact extent against the binding. The arena
       occupies separate pages after all zero-initialized state. */
    . = DEFINED(anomalous_ny_vessel_expanded) ? 0x6000000c1000 :
        DEFINED(anomalous_ny_vessel_large) ? 0x60000000b000 : 0x600000004000;
    .arena (NOLOAD) : {
        anomalous_ny_vessel_arena_start = .;
        . += DEFINED(anomalous_ny_vessel_expanded) ? 0x40000 :
        DEFINED(anomalous_ny_vessel_large) ? 0x4000 : 0x1000;
        anomalous_ny_vessel_arena_end = .;
    } :state

    .forbidden (NOLOAD) : {
        *(.data .data.* .ldata .ldata.* .data.rel.ro .data.rel.ro.*)
        *(.tdata .tdata.* .tbss .tbss.*)
        *(.got .got.* .plt .plt.* .iplt .igot.*)
        *(.init .fini .init_array .init_array.* .fini_array .fini_array.*)
        *(.preinit_array .preinit_array.* .ctors .dtors)
        *(.interp .dynamic .dynsym .dynstr .hash .gnu.hash)
        *(.rela .rela.* .rel .rel.*)
    }
    /DISCARD/ : { *(.comment .eh_frame .eh_frame.* .eh_frame_hdr .note.GNU-stack .note.gnu.property) }
}
ASSERT(!(DEFINED(anomalous_ny_vessel_large) && DEFINED(anomalous_ny_vessel_expanded)),
       "Ny vessel has conflicting console layouts")
ASSERT(anomalous_ny_vessel_entry == 0x600000001000, "Ny vessel entry moved")
ASSERT(anomalous_ny_vessel_image_end <= anomalous_ny_vessel_state_start,
       "Ny vessel RX exceeds the selected code extent")
ASSERT(anomalous_ny_vessel_compiledcode_end > anomalous_ny_vessel_compiledcode_start,
       "Ny vessel compiled code is absent")
ASSERT(anomalous_ny_vessel_state_start ==
       (DEFINED(anomalous_ny_vessel_expanded) ? 0x600000021000 :
        DEFINED(anomalous_ny_vessel_large) ? 0x600000009000 : 0x600000003000),
       "Ny vessel state moved")
ASSERT(anomalous_ny_vessel_state_end <= anomalous_ny_vessel_arena_start,
       "Ny vessel state exceeds the selected extent")
ASSERT(anomalous_ny_vessel_arena_start ==
       (DEFINED(anomalous_ny_vessel_expanded) ? 0x6000000c1000 :
        DEFINED(anomalous_ny_vessel_large) ? 0x60000000b000 : 0x600000004000),
       "Ny vessel arena moved")
ASSERT(anomalous_ny_vessel_arena_end ==
       (DEFINED(anomalous_ny_vessel_expanded) ? 0x600000101000 :
        DEFINED(anomalous_ny_vessel_large) ? 0x60000000f000 : 0x600000005000),
       "Ny vessel arena must end at the mailbox")
ASSERT(SIZEOF(.forbidden) == 0, "Ny vessel has unsupported sections")
