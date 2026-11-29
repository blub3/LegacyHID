/* LegacyHID: attach a keyboard service to the Flow 2's parsed HID elements. */
#include <IOKit/IOBufferMemoryDescriptor.h>
#include <IOKit/IODataQueueShared.h>
#include <IOKit/IOTimerEventSource.h>
#include <IOKit/IOWorkLoop.h>
#include <IOKit/hidsystem/IOHIKeyboard.h>
#include "IOHIDDevice.h"
#include "IOHIDElement.h"
#include "IOHIDEventQueue.h"
#include "IOHIDLibUserClient.h"
#include "AppleKeymap.inc"

#define super IOHIKeyboard
class Flow2Keyboard : public IOHIKeyboard {
    OSDeclareDefaultStructors(Flow2Keyboard)
    IOHIDDevice *hid;
    IOHIDEventQueue *queue;
    IOMemoryDescriptor *memory;
    IOMemoryMap *mapping;
    IOWorkLoop *loop;
    IOTimerEventSource *timer;
    UInt8 codes[2048];
    bool pressedCookies[2048];
    UInt16 down[128];
    unsigned subscriptions;
    bool timerAttached;
    bool active;

    void subscribe(const OSArray *elements);
    void cleanup();
    void drain();
    static void tick(OSObject *owner, IOTimerEventSource *);

public:
    virtual bool init(OSDictionary *properties = 0);
    virtual bool start(IOService *provider);
    virtual void stop(IOService *provider);
    virtual UInt32 interfaceID() { return 2; }
    virtual UInt32 deviceType() { return 2; }
    virtual const unsigned char *defaultKeymapOfLength(UInt32 *length) {
        return appleKeymap(length);
    }
};

OSDefineMetaClassAndStructors(Flow2Keyboard, IOHIKeyboard)

bool Flow2Keyboard::init(OSDictionary *properties)
{
    if (!super::init(properties))
        return false;
    hid = 0;
    queue = 0;
    memory = 0;
    mapping = 0;
    loop = 0;
    timer = 0;
    timerAttached = false;
    active = false;
    subscriptions = 0;
    memset(codes, 0xff, sizeof(codes));
    memset(pressedCookies, 0, sizeof(pressedCookies));
    memset(down, 0, sizeof(down));
    return true;
}

static UInt32 propertyNumber(const OSObject *object)
{
    const OSNumber *number = OSDynamicCast(OSNumber, object);
    return number ? number->unsigned32BitValue() : 0xffffffff;
}

// Jaguar exposes these fields to subclasses but supplies no public getters.
class JaguarElementFields : public IOHIDElement {
public:
    static bool keyboardUsage(const IOHIDElement *element, UInt32 &usage)
    {
        if (element->*&JaguarElementFields::_usagePage != 7 ||
            element->*&JaguarElementFields::_reportBits != 1)
            return false;
        const UInt32 minimum = element->*&JaguarElementFields::_usageMin;
        const UInt32 maximum = element->*&JaguarElementFields::_usageMax;
        usage = minimum == maximum ? minimum : minimum + element->getRangeIndex();
        return usage < 256;
    }
};

void Flow2Keyboard::subscribe(const OSArray *elements)
{
    if (!elements)
        return;
    for (unsigned i = 0; i < elements->getCount(); ++i) {
        IOHIDElement *element = OSDynamicCast(IOHIDElement, elements->getObject(i));
        if (!element)
            continue;
        subscribe(element->getChildArray());
        IOHIDElementType type = element->getElementType();
        UInt32 cookie = (UInt32)element->getElementCookie();
        UInt32 usage;
        if (type < kIOHIDElementTypeInput_Misc || type > kIOHIDElementTypeInput_ScanCodes ||
            cookie >= sizeof(codes) || !JaguarElementFields::keyboardUsage(element, usage))
            continue;
        UInt8 code = def_usb_2_adb_keymap[usage];
        if (code < 128 && (code != 0 || usage == 4) &&
            codes[cookie] == 0xff &&
            hid->startEventDelivery(queue, element->getElementCookie()) == kIOReturnSuccess) {
            codes[cookie] = code;
            ++subscriptions;
        }
    }
}

bool Flow2Keyboard::start(IOService *provider)
{
    IORegistryEntry *usb = provider->getParentEntry(gIOServicePlane);
    if (!usb || propertyNumber(usb->getProperty("idVendor")) != 0x388d ||
        propertyNumber(usb->getProperty("idProduct")) != 0x0023)
        return false;
    UInt32 interfaceNumber = propertyNumber(usb->getProperty("bInterfaceNumber"));
    IOLog("LegacyHID: startup candidate on Flow 2 interface %lu\n", interfaceNumber);
    if (interfaceNumber != 2)
        return false;
    hid = OSDynamicCast(IOHIDDevice, provider);
    if (!hid) {
        IOLog("LegacyHID: interface 2 provider is not an IOHIDDevice\n");
        return false;
    }

    queue = IOHIDEventQueue::withEntries(256, sizeof(IOHIDElementValue));
    if (queue) {
        memory = queue->getMemoryDescriptor();
        if (memory)
            mapping = memory->map();
    }
    if (!mapping) {
        IOLog("LegacyHID: could not map the interface 2 event queue\n");
        cleanup();
        return false;
    }
    loop = IOWorkLoop::workLoop();
    timer = IOTimerEventSource::timerEventSource(this, tick);
    if (!loop || !timer || loop->addEventSource(timer) != kIOReturnSuccess) {
        IOLog("LegacyHID: could not attach the interface 2 timer\n");
        cleanup();
        return false;
    }
    timerAttached = true;
    const OSArray *elements = OSDynamicCast(OSArray, provider->getProperty("Elements"));
    subscribe(elements);
    IOLog("LegacyHID: interface 2 element roots=%u subscribed=%u\n",
          elements ? elements->getCount() : 0, subscriptions);
    if (!subscriptions) {
        cleanup();
        return false;
    }
    if (!super::start(provider)) {
        IOLog("LegacyHID: IOHIKeyboard startup failed on interface 2\n");
        cleanup();
        return false;
    }
    IOLog("LegacyHID: keyboard service started on interface 2\n");
    active = true;
    queue->start();
    timer->setTimeoutMS(5);
    return true;
}

void Flow2Keyboard::cleanup()
{
    if (timerAttached) {
        loop->removeEventSource(timer);
        timerAttached = false;
    }
    if (queue) {
        queue->stop();
        hid->stopEventDelivery(queue);
    }
    if (timer) timer->release();
    if (loop) loop->release();
    if (mapping) mapping->release();
    if (memory) memory->release();
    if (queue) queue->release();
}

void Flow2Keyboard::stop(IOService *provider)
{
    if (timerAttached) {
        loop->removeEventSource(timer);
        timerAttached = false;
    }
    timer->cancelTimeout();
    active = false;
    AbsoluteTime now;
    clock_get_uptime(&now);
    for (unsigned code = 0; code < sizeof(down) / sizeof(down[0]); ++code) {
        if (down[code])
            dispatchKeyboardEvent(code, false, now);
    }
    cleanup();
    super::stop(provider);
}

void Flow2Keyboard::tick(OSObject *owner, IOTimerEventSource *)
{
    Flow2Keyboard *keyboard = (Flow2Keyboard *)owner;
    keyboard->drain();
    if (keyboard->active)
        keyboard->timer->setTimeoutMS(5);
}

void Flow2Keyboard::drain()
{
    IODataQueueMemory *data = (IODataQueueMemory *)mapping->getVirtualAddress();
    const UInt32 size = data->queueSize;
    for (unsigned i = 0; i < 256; ++i) {
        UInt32 head = data->head;
        UInt32 tail = data->tail;
        if (head == tail || head > size || tail > size)
            return;
        __asm__ volatile("sync" ::: "memory");
        IODataQueueEntry *entry = (IODataQueueEntry *)((UInt8 *)data->queue + head);
        if (size - head < sizeof(UInt32) || entry->size > size - head - sizeof(UInt32)) {
            head = 0;
            entry = data->queue;
        }
        UInt32 length = entry->size;
        if (length < sizeof(IOHIDElementValue) || length > size - head - sizeof(UInt32))
            return;
        IOHIDElementValue event;
        memcpy(&event, &entry->data, sizeof(event));
        __asm__ volatile("sync" ::: "memory");
        data->head = head + sizeof(UInt32) + length;
        UInt32 cookie = (UInt32)event.cookie;
        if (cookie >= sizeof(codes) || codes[cookie] == 0xff)
            continue;
        UInt8 code = codes[cookie];
        bool pressed = event.value[0] != 0;
        if (pressed == pressedCookies[cookie])
            continue;
        pressedCookies[cookie] = pressed;
        if (pressed) {
            if (++down[code] == 1)
                dispatchKeyboardEvent(code, true, event.timestamp);
        } else if (--down[code] == 0) {
            dispatchKeyboardEvent(code, false, event.timestamp);
        }
    }
}
