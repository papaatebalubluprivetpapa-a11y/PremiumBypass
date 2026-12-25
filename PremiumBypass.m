#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static IMP orig_dataTask;

static NSURLSessionDataTask *hooked_dataTask(id self, SEL _cmd, NSURLRequest *req, void (^comp)(NSData*,NSURLResponse*,NSError*)) {
    void (^newComp)(NSData*,NSURLResponse*,NSError*) = ^(NSData *data, NSURLResponse *resp, NSError *err) {
        if (data && !err) {
            NSString *url = req.URL.absoluteString.lowercaseString;
            if ([url containsString:@"supabase"] && ([url containsString:@"trial"] || [url containsString:@"upgiw"] || [url containsString:@"device"])) {
                NSError *e = nil;
                id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:&e];
                if ([json isKindOfClass:[NSDictionary class]]) {
                    NSMutableDictionary *m = [json mutableCopy];
                    m[@"active"] = @YES;
                    m[@"banned"] = @NO;
                    m[@"expires_at"] = @2000000000;
                    m[@"ok"] = @YES;
                    m[@"expired"] = @NO;
                    NSData *newData = [NSJSONSerialization dataWithJSONObject:m options:0 error:nil];
                    if (comp) comp(newData, resp, nil);
                    return;
                }
            }
        }
        if (comp) comp(data, resp, err);
    };
    return ((NSURLSessionDataTask*(*)(id,SEL,NSURLRequest*,void(^)(NSData*,NSURLResponse*,NSError*)))orig_dataTask)(self, _cmd, req, newComp);
}

__attribute__((constructor))
static void init() {
    Class sess = [NSURLSession class];
    orig_dataTask = method_setImplementation(class_getInstanceMethod(sess, @selector(dataTaskWithRequest:completionHandler:)), (IMP)hooked_dataTask);
    NSLog(@"[PremiumBypass] Network hook ready");
}
