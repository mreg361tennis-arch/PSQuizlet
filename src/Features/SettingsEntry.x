#import "../Utils.h"
#import <objc/runtime.h>

// A "PSQuizlet" button on Quizlet's own Settings screen (Profile → Settings), besides the four-finger gesture

@interface PSISettingsOpener : NSObject
+ (instancetype)shared;
- (void)open:(id)sender;
@end

@implementation PSISettingsOpener
+ (instancetype)shared {
    static PSISettingsOpener *opener;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ opener = [PSISettingsOpener new]; });

    return opener;
}

- (void)open:(id)sender {
    UIWindow *window = UIApplication.sharedApplication.keyWindow;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *candidate in ((UIWindowScene *)scene).windows) {
                if (candidate.isKeyWindow) window = candidate;
            }
        }
    }

    [PSIUtils showSettingsVC:window];
}
@end

%hook _TtC7Quizlet31SettingsScreenHostingController
- (void)viewDidAppear:(BOOL)animated {
    %orig;

    UIViewController *controller = (UIViewController *)self;
    if (objc_getAssociatedObject(self, _cmd)) return;
    objc_setAssociatedObject(self, _cmd, @(YES), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UIBarButtonItem *item = [[UIBarButtonItem alloc] initWithTitle:@"PSQuizlet" style:UIBarButtonItemStylePlain target:[PSISettingsOpener shared] action:@selector(open:)];

    NSArray *existing = controller.navigationItem.rightBarButtonItems ?: @[];
    controller.navigationItem.rightBarButtonItems = [@[item] arrayByAddingObjectsFromArray:existing];
}
%end
