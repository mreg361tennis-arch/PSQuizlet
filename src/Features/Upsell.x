#import "../Utils.h"

// No Quizlet Plus upsell: the Upgrade tab, and any nav-bar button titled "Upgrade", are removed.
// This only hides promotion; it does not unlock any Plus feature.

static BOOL PSIIsUpgradeTitle(NSString *title) {
    return [title caseInsensitiveCompare:@"Upgrade"] == NSOrderedSame;
}

// The tab bar's Upgrade tab (Home, Create, Library, Upgrade)
%hook _TtC7Quizlet24LoggedInTabBarController
- (void)setViewControllers:(NSArray<UIViewController *> *)viewControllers animated:(BOOL)animated {
    if (![PSIUtils getBoolPref:@"hide_upgrade"]) return %orig;

    NSMutableArray *kept = [NSMutableArray array];
    for (UIViewController *controller in viewControllers) {
        if (!PSIIsUpgradeTitle(controller.tabBarItem.title)) [kept addObject:controller];
    }

    %orig(kept.count > 0 ? kept : viewControllers, animated);
}
%end

// "Upgrade" buttons in navigation bars (the set page, Profile, and the like)
static NSArray<UIBarButtonItem *> *PSIWithoutUpgrade(NSArray<UIBarButtonItem *> *items) {
    if (![PSIUtils getBoolPref:@"hide_upgrade"] || items.count == 0) return items;

    NSMutableArray *kept = [NSMutableArray array];
    for (UIBarButtonItem *item in items) {
        if (!PSIIsUpgradeTitle(item.title)) [kept addObject:item];
    }

    return kept;
}

%hook UINavigationItem
- (void)setRightBarButtonItems:(NSArray<UIBarButtonItem *> *)items animated:(BOOL)animated {
    %orig(PSIWithoutUpgrade(items), animated);
}

- (void)setRightBarButtonItem:(UIBarButtonItem *)item animated:(BOOL)animated {
    if (item && PSIIsUpgradeTitle(item.title) && [PSIUtils getBoolPref:@"hide_upgrade"]) {
        %orig(nil, animated);
        return;
    }

    %orig;
}

- (void)setLeftBarButtonItems:(NSArray<UIBarButtonItem *> *)items animated:(BOOL)animated {
    %orig(PSIWithoutUpgrade(items), animated);
}
%end

///////////////////////////////////////////////////////////

// The full-screen "Q+ Unlimited" upsell (shown on launch and after some flows). It always offers "Skip for now",
// so dismissing it on sight is the same as skipping; no feature is affected.
static void PSIDismissUpsell(UIViewController *controller) {
    if (![PSIUtils getBoolPref:@"hide_upgrade"]) return;

    [controller dismissViewControllerAnimated:NO completion:nil];
    [controller.navigationController popViewControllerAnimated:NO];
}

%hook _TtC7Quizlet30UpgradeScreenHostingController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    PSIDismissUpsell((UIViewController *)self);
}
%end

%hook _TtC7Quizlet24PlusUpsellViewController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    PSIDismissUpsell((UIViewController *)self);
}
%end

// The "Choose your plan" / "Get Quizlet Plus" paywall is a Superwall paywall (SWKPaywallViewController).
// Quizlet shows it on launch and on various triggers; dismissing it is the same as tapping its close button.
%hook SWKPaywallViewController
- (void)viewWillAppear:(BOOL)animated {
    %orig;
    PSIDismissUpsell((UIViewController *)self);
}
%end
