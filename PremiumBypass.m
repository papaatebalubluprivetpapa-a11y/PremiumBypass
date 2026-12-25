#import <Foundation/Foundation.h>
#import <objc/runtime.h>

static IMP orig_dataTask;

static NSURLSessionDataTask *hooked_dataTask(id self, SEL _cmd, NSURLRequest *req, void (^comp)(NSData*,NSURLResponse*,NSError*)) {
    NSString *url = req.URL.absoluteString.lowercaseString;
    if ([url containsString:@"supabase"] && ([url containsString:@"trial"] || [url containsString:@"upgiw"] || [url containsString:@"device"])) {
        NSString *fake = @"{\"active\":true,\"banned\":false,\"expires_at\":4102444800,\"ok\":true,\"expired\":false,\"no_trial\":false,\"upgiw_is_activated\":true}";
        NSData *data = [fake dataUsingEncoding:NSUTF8StringEncoding];
        NSHTTPURLResponse *resp = [[NSHTTPURLResponse alloc] initWithURL:req.URL statusCode:200 HTTPVersion:@"1.1" headerFields:@{@"Content-Type":@"application/json"}];
        dispatch_async(dispatch_get_main_queue(), ^{ if (comp) comp(data, resp, nil); });
        return nil;
    }
    return ((NSURLSessionDataTask*(*)(id,SEL,NSURLRequest*,void(^)(NSData*,NSURLResponse*,NSError*)))orig_dataTask)(self, _cmd, req, comp);
}

__attribute__((constructor))
static void init() {
    Class sess = [NSURLSession class];
    orig_dataTask = method_setImplementation(class_getInstanceMethod(sess, @selector(dataTaskWithRequest:completionHandler:)), (IMP)hooked_dataTask);
    NSLog(@"[PremiumBypass] Fake response ready");
}
