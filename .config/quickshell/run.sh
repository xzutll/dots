#!/bin/sh
# Starts Quickshell; used by the Hyprland and sway autostart lines.
# It allocates with jemalloc, whose default settings plus the kernel's "always" transparent huge
# pages kept 250-500 MB in use. No huge pages, few arenas and returning freed memory after 1 s: ~160 MB.
export MALLOC_CONF="thp:never,narenas:2,dirty_decay_ms:1000,muzzy_decay_ms:0,background_thread:true"
exec qs "$@"
