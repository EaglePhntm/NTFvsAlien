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
#include "zz_nsfw_module_includes.dm"

#endif
