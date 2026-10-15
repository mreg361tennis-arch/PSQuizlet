#import "TweakSettings.h"
#import "PSISettingsBackup.h"

@implementation PSITweakSettings

// MARK: - Sections

///
/// This returns an array of sections, with each section consisting of a dictionary
///
/// `"title"`: The section title (leave blank for no title)
///
/// `"rows"`: An array of **PSISetting** classes, potentially containing a "navigationCellWithTitle" initializer to allow for nested setting pages.
///
/// `"footer`: The section footer (leave blank for no footer)

+ (NSArray *)sections {
    return @[
        @{
            @"header": @"Ads",
            @"rows": @[
                [PSISetting switchCellWithTitle:@"Block ads" subtitle:@"No banner, flashcard, interstitial or video ads" defaultsKey:@"block_ads" requiresRestart:YES]
            ],
            @"footer": @"Blocks requests to the ad servers Quizlet uses, so ads never load. Nothing from Quizlet Plus is unlocked."
        },
        @{
            @"header": @"Quizlet Plus",
            @"rows": @[
                [PSISetting switchCellWithTitle:@"Hide upgrade" subtitle:@"Removes the Upgrade tab and every \"Upgrade\" button" defaultsKey:@"hide_upgrade" requiresRestart:YES]
            ],
            @"footer": @"Hides the Quizlet Plus promotion. No Plus feature is unlocked."
        },
        @{
            @"header": @"Prompts",
            @"rows": @[
                [PSISetting switchCellWithTitle:@"Hide rating prompts" subtitle:@"No \"Enjoying Quizlet?\" or rate-the-app popups" defaultsKey:@"hide_rating_prompts"],
                [PSISetting switchCellWithTitle:@"Hide tracking prompt" subtitle:@"Answers iOS's \"Allow tracking?\" prompt with Ask App Not to Track, without showing it" defaultsKey:@"hide_tracking_prompt"]
            ]
        },
        @{
            @"header": @"Debug",
            @"rows": @[
                [PSISetting switchCellWithTitle:@"Enable FLEX gesture" subtitle:@"Hold 5 fingers on the screen to open the FLEX explorer" defaultsKey:@"flex_gesture"],
                [PSISetting switchCellWithTitle:@"Log Quizlet requests" subtitle:@"Writes the path of every Quizlet API request to the system log" defaultsKey:@"log_requests"]
            ]
        },
        @{
            @"header": @"About",
            @"rows": @[
                [PSISetting linkCellWithTitle:@"GitHub" subtitle:@"@pstepanovum" icon:[PSISymbol symbolWithName:@"person.crop.circle"] url:@"https://github.com/pstepanovum"],
                [PSISetting linkCellWithTitle:@"Repository" subtitle:@"pstepanovum/PSQuizlet" icon:[PSISymbol symbolWithName:@"chevron.left.forwardslash.chevron.right"] url:@"https://github.com/pstepanovum/PSQuizlet"]
            ],
            @"footer": [NSString stringWithFormat:@"PSQuizlet %@\n\nQuizlet v%@", PSIVersionString, [PSIUtils appVersionString]]
        }
    ];
}


// MARK: - Title

+ (NSString *)title {
    return @"PSQuizlet Settings";
}


// MARK: - Menus

+ (NSDictionary *)menus {
    return @{};
}

@end
