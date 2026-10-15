# PSQuizlet
**Quizlet without ads.**\
`Version v0.1.0` | `Tested on Quizlet 10.45`

PSQuizlet is an iOS tweak for the Quizlet app: no banner, flashcard, interstitial or video ads while you study, and no rating or tracking prompts. It only removes advertising; nothing from Quizlet Plus is unlocked.

Sister projects: [PSInstagram](https://github.com/pstepanovum/PSInstagram), [PSSoundcloud](https://github.com/pstepanovum/PSSoundcloud), [PSLinkedIn](https://github.com/pstepanovum/PSLinkedIn) and [PSYoutube](https://github.com/pstepanovum/PSYoutube).

---

## What you get
- **No ads**: requests to the ad servers Quizlet uses (Google Ad Manager, Amazon Publisher Services, Nimbus, Prebid, Meta Audience Network and the ad-verification services) fail, so no ad loads on the home, search, flashcard or study screens. Unfilled ad slots collapse the way they already do when no ad is available
- **No rating prompts**: no system "rate this app" sheet
- **No tracking prompt**: iOS's "Allow tracking?" question is answered with Ask App Not to Track, without being shown
- **Settings that don't slip**: backed up to the iOS keychain and restored after a reinstall

## Opening the settings
Hold **four fingers** anywhere on the screen for a second.

## Installing
PSQuizlet is sideloaded: you inject it into a decrypted Quizlet IPA and sign that with your own certificate. It gets its own bundle ID (`com.pstepanovum.psquizlet`), so it installs next to the official Quizlet app.

### Prerequisites
- Xcode with the command-line tools, and [Homebrew](https://brew.sh)
- [Theos](https://theos.dev/docs/installation) with the iOS 16.2 SDK in `~/theos/sdks` ([SDKs](https://github.com/xybp888/iOS-SDKs))
- [cyan](https://github.com/asdfzxcvbn/pyzule-rw) and [zsign](https://github.com/zhlynn/zsign)
- A decrypted Quizlet IPA

> [!NOTE]
> Newer Theos versions ship a Logos change that breaks `%orig` inside macros. Pin Logos to the last working commit:
> ```sh
> cd ~/theos/vendor/logos && git checkout a62370066a97e36d59b200a9fa10c5091f5e8972
> ```

### Setup
```sh
git clone --recurse-submodules https://github.com/pstepanovum/PSQuizlet
cd PSQuizlet
mkdir -p packages certs
```
Then add:
- `packages/com.quizlet.quizlet.ipa`: the decrypted Quizlet IPA
- `certs/dev.p12`: your signing certificate
- `certs/dev.mobileprovision`: its provisioning profile
- `certs/p12-password`: the certificate password

`packages/` and `certs/` are ignored by git.

### Build, sign and install
With your iPhone connected:
```sh
./dev.sh              # build, sign and install
./dev.sh --clean      # full rebuild first
./dev.sh --no-install # only create packages/PSQuizlet-signed.ipa
BUNDLE_ID=com.example.soundcloud ./dev.sh   # use a different bundle ID
```

Shared decrypted IPAs often come with other tweaks already injected. `dev.sh` removes them first (`tools/clean-ipa.py`), so only PSQuizlet runs. It also signs with a minimal set of entitlements taken from your profile, because some reseller profiles contain malformed wildcard entitlements that crash apps.

## Known limitations
- **The first launch after installing closes once.** Quizlet resets its local data on a fresh install; open it again.
- **Updating over an existing install can fail**, in which case `dev.sh` reinstalls it. Your PSQuizlet settings come back from the keychain, but you may need to log in to Quizlet again.
- **App extensions are removed** (share sheet, widgets, rich notifications).
- **Use at your own risk.** Modified clients are against Quizlet's terms of use.

## Credits
The settings screen and the sideloading fixes come from [PSInstagram](https://github.com/pstepanovum/PSInstagram), which is a fork of [SCInsta](https://github.com/SoCuul/SCInsta) by SoCuul. See [NOTICE](NOTICE).

Bundled libraries:
- [FLEXing](https://github.com/SoCuul/FLEXing) / [FLEX](https://github.com/FLEXTool/FLEX): in-app debugging
- [fishhook](https://github.com/facebook/fishhook): symbol rebinding for the keychain fixes

## Disclaimer
PSQuizlet is an independent project, not affiliated with, endorsed by or sponsored by Quizlet. Quizlet is a trademark of its owner and is used here only to describe what this tweak works with.

This repository contains only original tweak source code. It does not include or distribute the Quizlet app or any of its files: to use the tweak, you need your own legally obtained copy of the app. Modified clients may break Quizlet's terms of service; use it at your own risk, for personal and educational purposes.

## License
[GNU General Public License v3.0](LICENSE)
