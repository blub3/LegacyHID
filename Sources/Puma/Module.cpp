#include <mach/mach_types.h>
#include <mach/kmod.h>

extern "C" kern_return_t OSRuntimeInitializeCPP(kmod_info_t *, void *);
extern "C" kern_return_t OSRuntimeFinalizeCPP(kmod_info_t *, void *);

static kern_return_t startModule(kmod_info_t *info, void *data)
{
    // Keep an explicit call site for branch verification with the Puma compiler.
    volatile kern_return_t result = OSRuntimeInitializeCPP(info, data);
    return result;
}

static kern_return_t stopModule(kmod_info_t *info, void *data)
{
    // Keep an explicit call site for branch verification with the Puma compiler.
    volatile kern_return_t result = OSRuntimeFinalizeCPP(info, data);
    return result;
}

extern "C" {
KMOD_EXPLICIT_DECL(org.legacyhid.Flow2KeyboardPuma, "0.1.0", startModule, stopModule)
}
