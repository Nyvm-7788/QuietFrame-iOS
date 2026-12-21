# QuietFrame · iPhone preview 0.1

QuietFrame opens Instagram's mobile website inside an independent SwiftUI app for iOS 16+. Tap Home to reach Stories and the feed or Inbox for messages. It has no effect on the official Instagram app. It is unaffiliated with Instagram or Meta.

## Publish from Windows

1. Extract the source ZIP. Open the folder containing project.yml, App, Tools, Tests and .github.
2. In GitHub Desktop, sign in and choose File → New repository. Name it QuietFrame-iOS. Leave README unchecked and select None for Git ignore and License. Click Create repository.
3. Choose Repository → Show in Explorer. Copy the **contents** of the extracted folder here. Leave the repository's own .git folder alone. Confirm project.yml is visible immediately in this window.
4. In GitHub Desktop, check that .github/workflows/build.yml appears in Changes. Enter “First QuietFrame build” in Summary and commit to the current branch.
5. Click Publish repository. Uncheck Keep this code private only if you want everyone to see and copy this code under the MIT license. Check the file list for personal files first. Publish repository.
6. Choose Repository → View on GitHub. Open Actions → Build QuietFrame → the newest run. If it fails, expand the first red step and share its error without any secrets. If Actions shows a setup screen, verify .github/workflows/build.yml is on GitHub at the top level.
7. When the run turns green, download QuietFrame-unsigned from Artifacts at the bottom of the run summary. Extract it to find QuietFrame.ipa.

## Install for personal testing

1. Use the official https://sideloadly.io/ Windows installer and follow its current Apple driver prerequisites. This is a third-party signing tool. Review its sign-in requirements before proceeding.
2. Connect the unlocked iPhone by USB, trust your own computer and select your phone in Sideloadly. Drag in QuietFrame.ipa. Use your own Apple Account in the tool, then click Start. Never put credentials, certificates or verification codes in GitHub or chat.
3. If prompted, trust your developer profile in Settings → General → VPN & Device Management. If required, turn on Developer Mode in Settings → Privacy & Security, restart and confirm. Only install builds you trust.
4. Free signing normally lasts seven days. Refresh with the same Apple Account and bundle ID before expiration. See https://sideloadly.io/faq for refresh requirements.

## First device check

- Sign in directly on the Instagram web page. Embedded login can fail. External links and external login providers are restricted.
- Check a friend's Story, a regular post, Inbox and Back. Try a Reel link in a message and the Explore tab. Reopen the app to check session persistence.
- The script hides known links and video posts with Reel links. Instagram can change markup, display unlabeled videos or misclassify posts. Web video and messages depend on Instagram. The filter is best effort.
- WebKit uses its persistent cookie store. Instagram receives web traffic. QuietFrame includes no analytics or password collection. Log out through Instagram before sharing the device.

## Development

Run node Tests/filter.cjs to test URL rules. On macOS with Xcode and XcodeGen installed, run swift Tools/Icon.swift and then xcodegen generate from the project root. Open QuietFrame.xcodeproj. The workflow builds an unsigned device IPA. No signing secrets are needed in CI.

After a successful phone test, publish a GitHub release from the tested commit under tag v0.1.0. Describe any known issues and attach the unsigned IPA only if you intend to distribute a test binary. The source repository can be public independently of a release.
