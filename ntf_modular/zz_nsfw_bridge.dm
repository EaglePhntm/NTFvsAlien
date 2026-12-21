// Optional NTF adult content module bridge.
//
// The module itself lives in modular_ntf_nsfw/. This file is part of the NTF
// base include chain so it is loaded after all base definitions. Do not add the
// module's config or include files as top-level includes in tgmc.dme: the
// generated include block is managed by tick/include tooling, which can re-add
// them ahead of the base definitions.
#ifndef NTF_NSFW_BRIDGE_INCLUDED
#define NTF_NSFW_BRIDGE_INCLUDED

// The module include list enforces NTF_NSFW and requires this bridge marker.
// Keeping the bridge and list unconditional keeps the module include graph
// visible to include tooling.
#include "..\modular_ntf_nsfw\config.dm"

// StrongDMM and other SpacemanDMM-based mapping tools build the map
// environment with SPACEMAN_DMM defined. Keep the NSFW module out of that
// environment so raw NSFW types never appear in the mapping list; mapping uses
// the base /obj/effect/map_spawner pairs instead.
#ifdef SPACEMAN_DMM
#undef NTF_NSFW
#endif

#include "zz_nsfw_module_includes.dm"

#endif
