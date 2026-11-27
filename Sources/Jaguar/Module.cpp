#include <mach/mach_types.h>
#include <mach/kmod.h>

extern "C" kern_return_t OSRuntimeInitializeCPP(kmod_info_t *, void *);
extern "C" kern_return_t OSRuntimeFinalizeCPP(kmod_info_t *, void *);

static kern_return_t startModule(kmod_info_t *info, void *data)
{
    return OSRuntimeInitializeCPP(info, data);
}

static kern_return_t stopModule(kmod_info_t *info, void *data)
{
    return OSRuntimeFinalizeCPP(info, data);
}

extern "C" {
KMOD_EXPLICIT_DECL(org.legacyhid.Flow2Keyboard, "0.1.2", startModule, stopModule)
}
