/* Capture parsed HID input from the Flow 2 without seizing the device. */
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/hid/IOHIDLib.h>
#include <mach/mach.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define MAX_ELEMENTS 4096
#define INTERFACES 3

struct element {
    int page, usage, report;
    IOHIDElementCookie cookie;
};

struct stream {
    IOHIDDeviceInterface **device;
    IOHIDQueueInterface **queue;
    struct element elements[MAX_ELEMENTS];
    unsigned count;
    int ready;
};

static int number(CFDictionaryRef dict, CFStringRef key)
{
    CFTypeRef value = CFDictionaryGetValue(dict, key);
    int result = -1;
    if (value && CFGetTypeID(value) == CFNumberGetTypeID())
        CFNumberGetValue(value, kCFNumberIntType, &result);
    return result;
}

static int interface_number(io_service_t service)
{
    CFMutableDictionaryRef props;
    int index = -1;
    if (IORegistryEntryCreateCFProperties(service, &props, kCFAllocatorDefault, 0))
        return -1;
    if (number(props, CFSTR("VendorID")) == 0x388d &&
        number(props, CFSTR("ProductID")) == 0x0023) {
        io_registry_entry_t parent;
        if (!IORegistryEntryGetParentEntry(service, kIOServicePlane, &parent)) {
            CFMutableDictionaryRef usb;
            if (!IORegistryEntryCreateCFProperties(parent, &usb, kCFAllocatorDefault, 0)) {
                index = number(usb, CFSTR("bInterfaceNumber"));
                CFRelease(usb);
            }
            IOObjectRelease(parent);
        }
    }
    CFRelease(props);
    return index;
}

static void add_elements(struct stream *s, CFArrayRef elements)
{
    CFIndex i;
    for (i = 0; i < CFArrayGetCount(elements) && s->count < MAX_ELEMENTS; ++i) {
        CFDictionaryRef item = CFArrayGetValueAtIndex(elements, i);
        CFTypeRef children = CFDictionaryGetValue(item, CFSTR("Elements"));
        int type = number(item, CFSTR("Type"));
        int cookie = number(item, CFSTR("ElementCookie"));
        int page = number(item, CFSTR("UsagePage"));
        int usage = number(item, CFSTR("Usage"));
        struct element *element;
        int keyboard_key = page == 7 &&
            (usage == 4 || usage == 7 || usage == 22 || usage == 58 || usage == 225);
        int consumer_key = page == 12 && usage == 0x70;

        if (children && CFGetTypeID(children) == CFArrayGetTypeID())
            add_elements(s, children);
        if (s->count == MAX_ELEMENTS)
            break;
        element = &s->elements[s->count];
        if (type < 1 || type > 4 || cookie < 0 || (!keyboard_key && !consumer_key))
            continue;
        element->cookie = (IOHIDElementCookie)(uintptr_t)cookie;
        element->page = page;
        element->usage = usage;
        element->report = number(item, CFSTR("ReportID"));
        if (!(*s->queue)->addElement(s->queue, element->cookie, 0))
            ++s->count;
    }
}

static int start(io_service_t service, struct stream *s)
{
    IOCFPlugInInterface **plugin = NULL;
    CFArrayRef elements = NULL;
    SInt32 score;
    CFMutableDictionaryRef props;
    if (IOCreatePlugInInterfaceForService(service, kIOHIDDeviceUserClientTypeID,
        kIOCFPlugInInterfaceID, &plugin, &score))
        return 0;
    (*plugin)->QueryInterface(plugin, CFUUIDGetUUIDBytes(kIOHIDDeviceInterfaceID),
                              (LPVOID *)&s->device);
    IODestroyPlugInInterface(plugin);
    if (!s->device || (*s->device)->open(s->device, 0))
        return 0;

    s->queue = (*s->device)->allocQueue(s->device);
    if (!s->queue || (*s->queue)->create(s->queue, 0, 1024))
        return 0;

    if (IORegistryEntryCreateCFProperties(service, &props, kCFAllocatorDefault, 0))
        return 0;
    elements = CFDictionaryGetValue(props, CFSTR("Elements"));
    if (elements && CFGetTypeID(elements) == CFArrayGetTypeID())
        add_elements(s, elements);
    CFRelease(props);
    return s->count && !(*s->queue)->start(s->queue);
}

int main(void)
{
    struct stream streams[INTERFACES];
    mach_port_t master;
    kern_return_t match;
    io_iterator_t iterator;
    io_service_t service;
    time_t end;
    unsigned i;
    int active = 0;
    AbsoluteTime zero;
    memset(&zero, 0, sizeof(zero));
    memset(streams, 0, sizeof(streams));
    setvbuf(stdout, NULL, _IOLBF, 0);
    if (IOMasterPort(MACH_PORT_NULL, &master))
        return 1;
    match = IOServiceGetMatchingServices(master, IOServiceMatching("IOUSBHIDDriver"), &iterator);
    mach_port_deallocate(mach_task_self(), master);
    if (match)
        return 1;
    while ((service = IOIteratorNext(iterator))) {
        int index = interface_number(service);
        if (index >= 0 && index < INTERFACES && index != 1) {
            int ready = start(service, &streams[index]);
            streams[index].ready = ready;
            active += ready;
            printf("interface=%d queued=%u ready=%d\n", index, streams[index].count, ready);
        }
        IOObjectRelease(service);
    }
    IOObjectRelease(iterator);
    if (!active)
        return 2;
    puts("READY: capturing for 180 seconds");
    end = time(NULL) + 180;
    while (time(NULL) < end) {
        for (i = 0; i < INTERFACES; ++i) {
            struct stream *s = &streams[i];
            IOHIDEventStruct event;
            unsigned pending = 0;
            if (!s->ready)
                continue;
            while (pending++ < 1024) {
                unsigned j;
                memset(&event, 0, sizeof(event));
                if ((*s->queue)->getNextEvent(s->queue, &event, zero, 0))
                    break;
                for (j = 0; j < s->count; ++j) {
                    const struct element *e = &s->elements[j];
                    if (e->cookie == event.elementCookie) {
                        printf("interface=%u page=%x usage=%x report=%d value=%ld\n",
                               i, e->page, e->usage, e->report, (long)event.value);
                        break;
                    }
                }
                if (event.longValueSize)
                    free(event.longValue);
            }
        }
        usleep(20000);
    }
    for (i = 0; i < INTERFACES; ++i) {
        struct stream *s = &streams[i];
        if (s->queue) {
            (*s->queue)->stop(s->queue);
            (*s->queue)->dispose(s->queue);
            (*s->queue)->Release(s->queue);
        }
        if (s->device) {
            (*s->device)->close(s->device);
            (*s->device)->Release(s->device);
        }
    }
    puts("DONE");
    return 0;
}
