#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <UIKit/UIKit.h>

// Hook NSUserDefaults for premium flags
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

// Hook common integrity / signature checks (adjust class names if needed)
static IMP orig_isValid;
static BOOL new_isValid(id self, SEL _cmd) {
    return YES;
}

__attribute__((constructor))
static void init() {
    // UserDefaults hooks
    Class ud = [NSUserDefaults class];
    Method m1 = class_getInstanceMethod(ud, @selector(objectForKey:));
    orig_objectForKey = method_setImplementation(m1, (IMP)new_objectForKey);
    
    Method m2 = class_getInstanceMethod(ud, @selector(boolForKey:));
    orig_boolForKey = method_setImplementation(m2, (IMP)new_boolForKey);
    
    // Try to hook common validation methods (may need adjustment)
    Class classes[] = {objc_getClass("AppIntegrity"), objc_getClass("SignatureChecker"), objc_getClass("PremiumValidator"), nil};
    for (int i = 0; classes[i]; i++) {
        Method m = class_getInstanceMethod(classes[i], @selector(isValid));
        if (m) method_setImplementation(m, (IMP)new_isValid);
        m = class_getInstanceMethod(classes[i], @selector(validate));
        if (m) method_setImplementation(m, (IMP)new_isValid);
    }
    
    NSLog(@"[PremiumBypass+] loaded");
}
