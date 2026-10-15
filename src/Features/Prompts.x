#import <StoreKit/StoreKit.h>
#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import "../Utils.h"

// No rate-the-app prompts: Quizlet asks for a review through the system sheet below

// The system "rate this app" sheet
%hook SKStoreReviewController
+ (void)requestReview {
    if ([PSIUtils getBoolPref:@"hide_rating_prompts"]) return;

    %orig;
}

+ (void)requestReviewInScene:(UIWindowScene *)scene {
    if ([PSIUtils getBoolPref:@"hide_rating_prompts"]) return;

    %orig;
}
%end

// "Allow Quizlet to track your activity across other companies' apps and websites?"
// Answered with "Ask App Not to Track" without showing it
%hook ATTrackingManager
+ (void)requestTrackingAuthorizationWithCompletionHandler:(void (^)(ATTrackingManagerAuthorizationStatus))completion {
    if (![PSIUtils getBoolPref:@"hide_tracking_prompt"]) return %orig;

    if (completion) completion(ATTrackingManagerAuthorizationStatusDenied);
}
%end
