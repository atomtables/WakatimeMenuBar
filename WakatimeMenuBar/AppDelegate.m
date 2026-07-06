//
//  AppDelegate.m
//  WakatimeMenuBar
//
//  Created by Adithiya Venkatakrishnan on 4/07/2026.
//  Copyright (c) 2026 Adithiya Venkatakrishnan. All rights reserved.
//

#import "AppDelegate.h"

@interface AppDelegate () {
    NSString* apiurl;
    NSString* apiKey;
    NSStatusItem* granted;
}

@property (weak) IBOutlet NSMenu *menu;
@property (weak) IBOutlet NSMenuItem* last7days;
@property (weak) IBOutlet NSMenuItem* editors;
@property (weak) IBOutlet NSMenuItem* languages;
@property (weak) IBOutlet NSMenuItem* machines;
@property (weak) IBOutlet NSMenuItem* projects;
@property (weak) IBOutlet NSMenuItem* showsApiUrl;

@end

@implementation AppDelegate

- (BOOL)makeNetworkRequestWithPath:(NSString*)path completion:(void(^)(NSDictionary*))completion {
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"%@%@?api_key=%@", apiurl, path, apiKey]];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setValue:[NSString stringWithFormat:@"Bearer: %@", apiKey] forHTTPHeaderField:@"Authorization"];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask =
    [session dataTaskWithRequest:request
               completionHandler:^(NSData * data,
                                   NSURLResponse * response,
                                   NSError * error) {
                   if (error) {
                       NSLog(@"Network request error: %@, %@, %@", error.localizedDescription, url, error);
                       completion(nil);
                       return;
                   }
                   
                   // Safely cast response to verify the HTTP server status
                   NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
                   if (httpResponse.statusCode == 200) {
                       
                       // Option B: Parse the binary data as structured JSON
                       NSError *jsonError = nil;
                       NSDictionary *jsonDictionary = [NSJSONSerialization JSONObjectWithData:data
                                                                                      options:0
                                                                                        error:&jsonError];
                       if (!jsonError) {
                           NSLog(@"Parsed JSON Dictionary: %@", jsonDictionary);
                           completion(jsonDictionary);
                       }
                   } else {
                       NSLog(@"Server returned unexpected status code: %ld", (long)httpResponse.statusCode);
                       completion(nil);
                   }
               }];
    
    // 5. Explicitly start the network task (tasks begin in a paused state)
    [dataTask resume];
    
    return true;
}

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    
    NSError *error;
    
    // this is to read the api url
    NSString* filePath = [@"~/.wakatime.cfg" stringByExpandingTildeInPath];
    NSFileHandle* handle = [NSFileHandle fileHandleForReadingAtPath:filePath];
    NSString* string = [[NSString alloc] initWithData:[handle readDataToEndOfFile] encoding:NSUTF8StringEncoding];
    [handle closeFile];
    
    NSRegularExpression* regex = [[NSRegularExpression alloc] initWithPattern:@"api_url = (.+)" options:NSRegularExpressionCaseInsensitive | NSRegularExpressionUseUnixLineSeparators error:&error];
    NSArray* matches = [regex matchesInString:string options:0 range:NSMakeRange(0, [string length])];
    if ([matches count] != 1) {
        NSLog(@"error getting api url");
        abort();
    }
    for (NSTextCheckingResult *match in matches) {
        NSRange matchRange = [match rangeAtIndex:1];
        NSString *matchString = [string substringWithRange:matchRange];
        apiurl = matchString;
    }
    
    NSRegularExpression* regex2 = [[NSRegularExpression alloc] initWithPattern:@"api_key = (.+)" options:NSRegularExpressionCaseInsensitive | NSRegularExpressionUseUnixLineSeparators error:&error];
    NSArray* matches2 = [regex2 matchesInString:string options:0 range:NSMakeRange(0, [string length])];
    if ([matches2 count] != 1) {
        NSLog(@"error getting api key");
        abort();
    }
    for (NSTextCheckingResult *match in matches2) {
        NSRange matchRange = [match rangeAtIndex:1];
        NSString *matchString = [string substringWithRange:matchRange];
        apiKey = matchString;
    }
//    
    NSStatusBar* bar = [NSStatusBar systemStatusBar];
    granted = [bar statusItemWithLength:NSVariableStatusItemLength];
    [granted setHighlightMode:YES];
    [granted setMenu:[self menu]];
    
    // this is to now mount the NSMenu
    NSTimer* timer = [NSTimer timerWithTimeInterval:90 target:self selector:@selector(load) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:timer forMode:NSDefaultRunLoopMode];
    [self load];
    
    NSTimer* timer2 = [NSTimer timerWithTimeInterval:300 target:self selector:@selector(loadlast7days) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:timer2 forMode:NSDefaultRunLoopMode];
    [self loadlast7days];
    
    [[self showsApiUrl] setTitle:apiurl];
}

- (void)load {
    [self makeNetworkRequestWithPath:@"/users/current/statusbar/today" completion:^(NSDictionary* done) {
        if (done == nil) return;
        NSString* currentTime = done[@"data"][@"grand_total"][@"text"];
        NSLog(@"%@", currentTime);
        dispatch_async(dispatch_get_main_queue(), ^{
            if (![[NSCharacterSet decimalDigitCharacterSet] characterIsMember:[currentTime characterAtIndex:0]]) {
                [granted setTitle:@"0s"];
                return;
            }
            [granted setTitle:currentTime];
        });
    }];
}

- (void)loadlast7days {
    [self makeNetworkRequestWithPath:@"/users/current/stats/last_7_days" completion:^(NSDictionary* done) {
        if (done == nil) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            [[self last7days] setTitle:[NSString stringWithFormat:@"%@: %@",done[@"data"][@"human_readable_range"], done[@"data"][@"human_readable_total"]]];
            NSMenuItem* average = [[NSMenuItem alloc] init];
            [average setEnabled:NO];
            [average setTitle:[NSString stringWithFormat:@"Average: %@", done[@"data"][@"human_readable_daily_average"]]];
            [[[self last7days] submenu] removeAllItems];
            [[[self last7days] submenu] addItem:average];
            
            [[[self editors] submenu] removeAllItems];
            [[self editors] setTitle:[NSString stringWithFormat:@"%lu editors active", (unsigned long)[done[@"data"][@"editors"] count]]];
            for (NSDictionary* item in done[@"data"][@"editors"]) {
                NSMenuItem* new = [[NSMenuItem alloc] init];
                [new setEnabled:NO];
                [new setTitle:[NSString stringWithFormat:@"%@: %@", item[@"name"], item[@"text"]]];
                [[[self editors] submenu] addItem:new];
            }
            
            [[[self languages] submenu] removeAllItems];
            [[self languages] setTitle:[NSString stringWithFormat:@"Tried %lu languages", (unsigned long)[done[@"data"][@"languages"] count]]];
            for (NSDictionary* item in done[@"data"][@"languages"]) {
                NSMenuItem* new = [[NSMenuItem alloc] init];
                [new setEnabled:NO];
                [new setTitle:[NSString stringWithFormat:@"%@: %@", item[@"name"], item[@"text"]]];
                [[[self languages] submenu] addItem:new];
            }
            
            [[[self machines] submenu] removeAllItems];
            [[self machines] setTitle:[NSString stringWithFormat:@"Used %lu machines", (unsigned long)[done[@"data"][@"machines"] count]]];
            for (NSDictionary* item in done[@"data"][@"machines"]) {
                NSMenuItem* new = [[NSMenuItem alloc] init];
                [new setEnabled:NO];
                [new setTitle:[NSString stringWithFormat:@"%@: %@", item[@"name"], item[@"text"]]];
                [[[self machines] submenu] addItem:new];
            }
            
            [[[self projects] submenu] removeAllItems];
            [[self projects] setTitle:[NSString stringWithFormat:@"Worked on %lu projects", (unsigned long)[done[@"data"][@"projects"] count]]];
            for (NSDictionary* item in done[@"data"][@"projects"]) {
                NSMenuItem* new = [[NSMenuItem alloc] init];
                [new setEnabled:NO];
                [new setTitle:[NSString stringWithFormat:@"%@: %@", item[@"name"], item[@"text"]]];
                [[[self projects] submenu] addItem:new];
            }
        });
    }];
}


- (void)applicationWillTerminate:(NSNotification *)aNotification {
    // Insert code here to tear down your application
}

@end
