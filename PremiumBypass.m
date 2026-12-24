#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static IMP orig_objectForKey;
static id new_objectForKey(id self, SEL _cmd, NSString *key) {
    if ([key containsString:@"premium"] || [key containsString:@"Premium"] || 
        [key containsString:@"isPremium"] || [key containsString:@"trial"] ||
        [key containsString:@"subscription"] || [key containsString:@"Subscription"]) {
        return @YES;
    }
    return ((id(*)(id,SEL,NSString*))orig_objectForKey)(self, _cmd, key);
}

static IMP orig_boolForKey;
static BOOL new_boolForKey(id self, SEL _cmd, NSString *key) {
    if ([key containsString:@"premium"] || [key containsString:@"Premium"] || 
        [key containsString:@"isPremium"] || [key containsString:@"trial"] ||
        [key containsString:@"subscription"]) {
        return YES;
    }
    return ((BOOL(*)(id,SEL,NSString*))orig_boolForKey)(self, _cmd, key);
}

__attribute__((constructor))
static void init() {
    Class ud = [NSUserDefaults class];
    Method m1 = class_getInstanceMethod(ud, @selector(objectForKey:));
    orig_objectForKey = method_setImplementation(m1, (IMP)new_objectForKey);
    
    Method m2 = class_getInstanceMethod(ud, @selector(boolForKey:));
    orig_boolForKey = method_setImplementation(m2, (IMP)new_boolForKey);
    
    NSLog(@"[PremiumBypass+] loaded");
}
