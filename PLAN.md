# HW4 Catinder Plan

## Design

- UIKit, two tabs in a `UITabBarController`: Discovery (`nav.discovery`, selected on launch) and Favorites (`nav.favorites`). Tabs stay available while loading.
- Discovery is MVVM. `DiscoveryViewModel` has three states (`loading`, `loaded`, `failed`) and allows only one request at a time. Next and retry use the same service. A request starts only on first load, next and retry, never on a tab switch.
- Buttons that are not available are hidden and disabled. A prototype test showed that a disabled but visible button is still "hittable".
- `FavoritesStore` saves the cats to a JSON file in Application Support right after every change, so they survive when the app is killed. Order is the order of saving; saving twice does nothing.
- `SceneDelegate` reads `CATINDER_SCENARIO` and `CATINDER_RESET`, creates a new `FixtureCatService` and clears favorites when reset is `1`.
- The breed-filter bonus is not done.

## Milestones

- [x] Launch config and identifiers
- [x] Favorites store
- [x] Discovery view model
- [x] Discovery screen and tab bar
- [x] Favorites screen and persistence
- [x] Final review and fixes
- [ ] CI on the pull request

## Acceptance criteria

- Loading: `cat.loading` is visible, next and favorite are not hittable; first cat is `milo`; `fail-first` shows error and retry, retry gives `milo`.
- Next: `luna`, `leo`, `milo`.
- Favorites: empty state, no duplicates, insertion order, remove.
- Persistence: saved and removed cats are correct after relaunch.
- All identifiers and values match `TASKS_AND_GRADES.md`.

## Verification

`xcodebuild -project Catinder.xcodeproj -scheme Catinder -destination 'platform=iOS Simulator,name=iPhone 17' -derivedDataPath /tmp/catinder-derived -parallel-testing-enabled NO test` → `** TEST SUCCEEDED **`, 17 unit and 9 UI tests. CI on the PR checks Xcode 26.3.
