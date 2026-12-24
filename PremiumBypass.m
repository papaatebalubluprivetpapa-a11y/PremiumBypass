#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static IMP orig_objectForKey;
static id new_objectForKey(id self, SEL _cmd, NSString *key) {
    if ([key containsString:@"premium"] || [key containsString:@"Premium"] || [key containsString:@"isPremium"] || [key containsString:@"trial"]) {
        return @YES;
    }
    return ((id(*)(id,SEL,NSString*))orig_objectForKey)(self, _cmd, key);
}

__attribute__((constructor))
static void init() {
    Class cls = [NSUserDefaults class];
    Method m = class_getInstanceMethod(cls, @selector(objectForKey:));
    orig_objectForKey = method_setImplementation(m, (IMP)new_objectForKey);
}
