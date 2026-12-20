// Compatibility shim for modular_ntf_nsfw.
//
// The real module include list now lives in ntf_modular/zz_nsfw_module_includes.dm
// and is loaded by ntf_modular/zz_nsfw_bridge.dm after all base definitions. This
// file remains at the conventional module-include path and must not include module
// content: include tooling can auto-tick root module files into tgmc.dme ahead of
// the base definitions, and DM only processes an included file once. Update the
// real include list instead of this file.
