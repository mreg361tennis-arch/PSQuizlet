#import "../Utils.h"
#import <objc/runtime.h>

// No ads: requests to the ad servers Quizlet uses fail, so no banner, flashcard, interstitial or video ad fills.
// Nothing from Quizlet Plus is unlocked; this only stops advertising, not paid features.

// Ad-serving, mediation and ad-verification hosts. A host matches the domain and its subdomains.
static NSArray<NSString *> *PSIBlockedHosts(void) {
    static NSArray *hosts;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        hosts = @[
            // Google Ad Manager / AdMob / DFP (Quizlet's primary ad server) and its mediation
            @"doubleclick.net", @"doubleclick-cn.net", @"googlesyndication.com", @"googleadservices.com",
            @"adsenseformobileapps.com", @"imasdk.googleapis.com", @"mediation.goog", @"admob-gmats.uc.r.appspot.com",
            @"fundingchoicesmessages.google.com",
            // Amazon Publisher Services (APS / TAM)
            @"amazon-adsystem.com", @"advertising.a2z.com",
            // Nimbus (Adsbynimbus) header bidding
            @"adsbynimbus.com",
            // Prebid Server (Rubicon/Magnite)
            @"prebid-server.rubiconproject.com", @"prebidmobile.io",
            // Meta Audience Network
            @"an.facebook.com",
            // Ad verification / measurement (viewability, brand safety)
            @"moatads.com", @"adsafeprotected.com", @"scorecardresearch.com", @"omsdk.goog"
        ];
    });

    return hosts;
}

static BOOL PSIIsAdRequest(NSURLRequest *request) {
    NSString *host = request.URL.host.lowercaseString;
    if (!host) return NO;

    for (NSString *blocked in PSIBlockedHosts()) {
        if ([host isEqualToString:blocked] || [host hasSuffix:[@"." stringByAppendingString:blocked]]) return YES;
    }

    return NO;
}

@interface PSIAdBlockProtocol : NSURLProtocol
@end

@implementation PSIAdBlockProtocol

+ (BOOL)canInitWithRequest:(NSURLRequest *)request {
    if ([PSIUtils getBoolPref:@"log_requests"]) {
        PSILog(@"Request %@ %@", request.HTTPMethod, request.URL.absoluteString);
    }

    return [PSIUtils getBoolPref:@"block_ads"] && PSIIsAdRequest(request);
}

+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request {
    return request;
}

- (void)startLoading {
    PSILog(@"Blocked ad request to %@%@", self.request.URL.host, self.request.URL.path);

    [self.client URLProtocol:self didFailWithError:[NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCannotConnectToHost userInfo:nil]];
}

- (void)stopLoading {
}

@end

// Sessions only consult the protocol classes in their configuration, so add ours to every one
%hook NSURLSessionConfiguration
- (NSArray *)protocolClasses {
    NSArray *classes = %orig ?: @[];
    if ([classes containsObject:[PSIAdBlockProtocol class]]) return classes;

    return [@[[PSIAdBlockProtocol class]] arrayByAddingObjectsFromArray:classes];
}
%end

///////////////////////////////////////////////////////////

// With ads blocked, the home feed's ad slot can't fill, so Quizlet draws an "Error loading ad" placeholder card
// (home_feed_error_loading_ad) in its place. Collapse that section so no empty or errored card is left behind.
@interface _TtC7Quizlet26HomePageAdSectionView : UIView
@end

%hook _TtC7Quizlet26HomePageAdSectionView
- (CGSize)intrinsicContentSize {
    return [PSIUtils getBoolPref:@"block_ads"] ? CGSizeZero : %orig;
}

- (CGSize)sizeThatFits:(CGSize)size {
    return [PSIUtils getBoolPref:@"block_ads"] ? CGSizeZero : %orig;
}

- (CGSize)systemLayoutSizeFittingSize:(CGSize)targetSize withHorizontalFittingPriority:(UILayoutPriority)horizontalFittingPriority verticalFittingPriority:(UILayoutPriority)verticalFittingPriority {
    return [PSIUtils getBoolPref:@"block_ads"] ? CGSizeZero : %orig;
}

- (void)didMoveToWindow {
    %orig;
    if (![PSIUtils getBoolPref:@"block_ads"] || self.window == nil) return;

    self.hidden = YES;
    if (objc_getAssociatedObject(self, _cmd)) return;
    objc_setAssociatedObject(self, _cmd, @(YES), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    NSLayoutConstraint *height = [self.heightAnchor constraintEqualToConstant:0];
    height.priority = UILayoutPriorityRequired - 1;
    height.active = YES;
}
%end

%ctor {
    [NSURLProtocol registerClass:[PSIAdBlockProtocol class]];

    %init;
}
