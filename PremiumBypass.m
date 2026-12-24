#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static IMP orig_objectForKey;
static IMP orig_boolForKey;
static IMP orig_integerForKey;
static IMP orig_dataTask;

static id hooked_objectForKey(id self, SEL _cmd, NSString *key) {
    NSString *l = [key lowercaseString];
    if ([l containsString:@"premium"] || [l containsString:@"trial"] || [l containsString:@"active"] || 
        [l containsString:@"license"] || [l containsString:@"upgiw"] || [l containsString:@"expires"]) {
        if ([l containsString:@"expires"] || [l containsString:@"until"] || [l containsString:@"time"]) {
            return @(4102444800);
        }
        return @YES;
    }
    return ((id(*)(id,SEL,NSString*))orig_objectForKey)(self, _cmd, key);
}

static BOOL hooked_boolForKey(id self, SEL _cmd, NSString *key) {
    NSString *l = [key lowercaseString];
    if ([l containsString:@"premium"] || [l containsString:@"trial"] || [l containsString:@"active"] || [l containsString:@"license"]) {
        return YES;
    }
    return ((BOOL(*)(id,SEL,NSString*))orig_boolForKey)(self, _cmd, key);
}

static NSInteger hooked_integerForKey(id self, SEL _cmd, NSString *key) {
    NSString *l = [key lowercaseString];
    if ([l containsString:@"expires"] || [l containsString:@"until"]) return 4102444800;
    return ((NSInteger(*)(id,SEL,NSString*))orig_integerForKey)(self, _cmd, key);
}

static NSURLSessionDataTask *hooked_dataTask(id self, SEL _cmd, NSURLRequest *req, void (^comp)(NSData*,NSURLResponse*,NSError*)) {
    NSString *url = req.URL.absoluteString.lowercaseString;
    if ([url containsString:@"supabase"] && ([url containsString:@"trial"] || [url containsString:@"license"] || [url containsString:@"device"] || [url containsString:@"upgiw"])) {
        NSString *fake = @"{\"active\":true,\"banned\":false,\"expires_at\":4102444800,\"ok\":true,\"expired\":false}";
        NSData *data = [fake dataUsingEncoding:NSUTF8StringEncoding];
        NSHTTPURLResponse *resp = [[NSHTTPURLResponse alloc] initWithURL:req.URL statusCode:200 HTTPVersion:@"1.1" headerFields:@{@"Content-Type":@"application/json"}];
        dispatch_async(dispatch_get_main_queue(), ^{ if (comp) comp(data, resp, nil); });
        return nil;
    }
    return ((NSURLSessionDataTask*(*)(id,SEL,NSURLRequest*,void(^)(NSData*,NSURLResponse*,NSError*)))orig_dataTask)(self, _cmd, req, comp);
}

__attribute__((constructor))
static void init() {
    Class ud = [NSUserDefaults class];
    orig_objectForKey = method_setImplementation(class_getInstanceMethod(ud, @selector(objectForKey:)), (IMP)hooked_objectForKey);
    orig_boolForKey = method_setImplementation(class_getInstanceMethod(ud, @selector(boolForKey:)), (IMP)hooked_boolForKey);
    orig_integerForKey = method_setImplementation(class_getInstanceMethod(ud, @selector(integerForKey:)), (IMP)hooked_integerForKey);

    Class sess = [NSURLSession class];
    orig_dataTask = method_setImplementation(class_getInstanceMethod(sess, @selector(dataTaskWithRequest:completionHandler:)), (IMP)hooked_dataTask);
    
    NSLog(@"[PremiumBypass] All hooks ready");
}
