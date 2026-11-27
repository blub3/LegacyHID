#include <mach/mach_types.h>
#include <mach/kmod.h>

extern kern_return_t _start(kmod_info_t *, void *);
extern kern_return_t _stop(kmod_info_t *, void *);

kmod_start_func_t *_realmain = 0;
kmod_stop_func_t *_antimain = 0;

KMOD_EXPLICIT_DECL(org.legacyhid.Flow2Keyboard, "0.1.0", _start, _stop)
