# Changelog

## 1.4.1 - 2026-12-28
- fix: PagedSheet stops responding after switching to a route of the same height without animation ([#679](https://github.com/fujidaiti/smooth_sheets/pull/679)) - [4f7256d](https://github.com/fujidaiti/smooth_sheets/commit/4f7256dfb08115ed885835d3d3df0a47f80fd8eb)
- fix: Sheet follows the wrong snap point when snap points overlap ([#677](https://github.com/fujidaiti/smooth_sheets/pull/677)) - [26a9f86](https://github.com/fujidaiti/smooth_sheets/commit/26a9f86251aa649a6a168188ab57a7c537cd4b38)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.4.1) for more details.

## 1.4.0 - 2026-11-23
- feat: Add onDismiss callback to SheetKeyboardDismissible ([#663](https://github.com/fujidaiti/smooth_sheets/pull/663)) - [8eb87ef](https://github.com/fujidaiti/smooth_sheets/commit/8eb87efbadf5a5b9c6ae61b6e3c8fafc5500afad)
- fix: Sheet offset lags behind its height for one frame when the iOS swipe back gesture starts ([#666](https://github.com/fujidaiti/smooth_sheets/pull/666)) - [6115af7](https://github.com/fujidaiti/smooth_sheets/commit/6115af7d26709b8e3d2f1d95c91c3f3bc412600d)
- fix: Modal sheet is not dismissed by a slow swipe past the dismissal offset ([#658](https://github.com/fujidaiti/smooth_sheets/pull/658)) - [3a983b7](https://github.com/fujidaiti/smooth_sheets/commit/3a983b70563a2a162a9e206b2109098ec579cb28)
- fix: SheetController.value throws before the sheet is laid out ([#657](https://github.com/fujidaiti/smooth_sheets/pull/657)) - [7173cad](https://github.com/fujidaiti/smooth_sheets/commit/7173cad80612f7b25f8761349d3a1bd5704a2781)
- fix: PagedSheet's default Android transition fades through the surface color ([#653](https://github.com/fujidaiti/smooth_sheets/pull/653)) - [abdaa42](https://github.com/fujidaiti/smooth_sheets/commit/abdaa428a14339b419be0072ff985954f07f1783)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.4.0) for more details.

## 1.3.2 - 2026-11-16
- fix: SheetDraggable ignores the gesture settings of the MediaQuery ([#644](https://github.com/fujidaiti/smooth_sheets/pull/644)) - [5a8f742](https://github.com/fujidaiti/smooth_sheets/commit/5a8f742b9849bc6cb8b98844a71a1ec0465a71e7)
- fix: Sheet drag is lost when a non-primary scroll position relays out ([#642](https://github.com/fujidaiti/smooth_sheets/pull/642)) - [00ea771](https://github.com/fujidaiti/smooth_sheets/commit/00ea7716a8bdf1e21e24f1a0d3f986da59081d59)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.3.2) for more details.

## 1.3.1 - 2026-11-09
- fix: Margin of error for scroll-top detection in scrollSyncMode: .onlyFromTop is too narrow ([#641](https://github.com/fujidaiti/smooth_sheets/pull/641)) - [e9e3e2b](https://github.com/fujidaiti/smooth_sheets/commit/e9e3e2b0109661c850ed9af8825606ccb8da5882)
- fix: Crash when running on a platform not defined in TargetPlatform ([#639](https://github.com/fujidaiti/smooth_sheets/pull/639)) - [b0432a6](https://github.com/fujidaiti/smooth_sheets/commit/b0432a665592fac30dd3ec2803b49670dbb26e95)
- fix: Sheet does not snap when released with a retained scroll offset ([#640](https://github.com/fujidaiti/smooth_sheets/pull/640)) - [84c7383](https://github.com/fujidaiti/smooth_sheets/commit/84c7383b802897422c7c4e8b788ece7a8bf91f69)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.3.1) for more details.

## 1.3.0 - 2026-10-06
- Migrate to material_ui ([#618](https://github.com/fujidaiti/smooth_sheets/pull/618)) - [e07447c](https://github.com/fujidaiti/smooth_sheets/commit/e07447c74a5528639b38b2e06db2ab30d34bf3ef)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.3.0) for more details.

## 1.2.1 - 2026-10-06
- fix: Prevent sheet from exceeding bounds when dragging non-overflowing scrollable content ([#613](https://github.com/fujidaiti/smooth_sheets/pull/613)) - [12e3a1c](https://github.com/fujidaiti/smooth_sheets/commit/12e3a1c0a5c25d901fc96adf5a652ad987c4ab86)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.2.1) for more details.

## 1.2.0 - 2026-09-07
- build: Bump navigator_resizable from 3.0.2 to 3.1.0 to fix these issues: ([#605](https://github.com/fujidaiti/smooth_sheets/pull/605)) - [f315d5d](https://github.com/fujidaiti/smooth_sheets/commit/f315d5ddf16eb1de6a722d020ff5d0616e2c4ed7)
  - A crash that occurs in the middle of a route transition.
  - An assertion error when multiple routes are popped while a push transition is still running.
- build: Bump the minimum supported Flutter SDK version to 3.41.0.

See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.2.0) for more details.

## 1.1.2 - 2026-08-23
- fix: Avoid Widget Inspector crash on drag-disabled sheets ([#595](https://github.com/fujidaiti/smooth_sheets/pull/595)) - [beb86c7](https://github.com/fujidaiti/smooth_sheets/commit/beb86c703e6522dad7b9545a2920051b2fbf875f)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.1.2) for more details.

## 1.1.1 - 2026-08-11
- fix: SheetContentScaffold semantics child order matches paint order so overlapping bars are not obscured by assistive technologies ([#583](https://github.com/fujidaiti/smooth_sheets/pull/583)) - [7039b9c
](https://github.com/fujidaiti/smooth_sheets/commit/7039b9c8e6d142614a894460b36865bf497b3050)
- fix: Avoid crash when a SheetModel is detached during layout ([#582](https://github.com/fujidaiti/smooth_sheets/pull/582)) - [5fe51cc](https://github.com/fujidaiti/smooth_sheets/commit/5fe51cc41e255574d37000677ea0518378bfec99)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.1.1) for more details.

## 1.1.0 - 2026-08-02
- feat: Add ModalSheetRouteMixin.sheetVisibility to observe how much of a sheet is visible in a modal route ([#576](https://github.com/fujidaiti/smooth_sheets/pull/576)) - [d8b826b](https://github.com/fujidaiti/smooth_sheets/commit/d8b826bee73eb637a3da041c7d00ec5040fd5504)
- fix: Modal barrier fade too subtle for small sheets ([#577](https://github.com/fujidaiti/smooth_sheets/pull/577)) - [473daa9](https://github.com/fujidaiti/smooth_sheets/commit/473daa966fef628e005037ea144f549602742bb1)
- fix: Null check operator error in _LazySheetModelView.setModel due to uninitialized old model offset ([#571](https://github.com/fujidaiti/smooth_sheets/pull/571)) - [bbdc96c](https://github.com/fujidaiti/smooth_sheets/commit/bbdc96c102677937d838a6a7541304b9e842b154)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.1.0) for more details.

## 1.0.3 - 2026-06-21
- fix: Assertion error in SheetContentScaffold when height is zero ([#558](https://github.com/fujidaiti/smooth_sheets/pull/558)) - [ba7bd77](https://github.com/fujidaiti/smooth_sheets/commit/ba7bd775cd0d39c89a18ec50e58feaf78c30669c)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.0.3) for more details.

## 1.0.2 - 2026-04-22
- fix: False positive layout overflow assertion ([#545](https://github.com/fujidaiti/smooth_sheets/pull/545)) - [a1b2d03](https://github.com/fujidaiti/smooth_sheets/commit/a1b2d03dae33a1c71bb1c8c7128668ecb0299311)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.0.2) for more details.

## 1.0.1 - 2026-04-21
- fix: Avoid constraint violation and report layout overflow in SheetContentScaffold ([#539](https://github.com/fujidaiti/smooth_sheets/pull/539)) - [488b569](https://github.com/fujidaiti/smooth_sheets/commit/488b569d0587bc7633e8b7cdb010d19b19aa5b98)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.0.1) for more details.

## 1.0.0 - 2026-04-09
- feat: Add PagedSheetRouteTheme to make per-route parameters inheritable ([#527](https://github.com/fujidaiti/smooth_sheets/pull/527)) - [8a215f7](https://github.com/fujidaiti/smooth_sheets/commit/8a215f7052803ffa27fbc502fe7047d88af7f6af)
- feat: Add deviceKinds to SheetDragConfiguration ([#528](https://github.com/fujidaiti/smooth_sheets/pull/528)) - [5a76bba](https://github.com/fujidaiti/smooth_sheets/commit/5a76bba06fde14473c570c76abfa637e8b576c87)
- feat: Allow to manage scroll controllers outside the sheet ([#523](https://github.com/fujidaiti/smooth_sheets/pull/523)) - [3c57c32](https://github.com/fujidaiti/smooth_sheets/commit/3c57c32182d0d24e49af156a0a32c589e610898a)
- fix: Android predictive back gesture triggers jaggy route pop animation in PagedSheet ([#526](https://github.com/fujidaiti/smooth_sheets/pull/526)) - [6dd9f3f](https://github.com/fujidaiti/smooth_sheets/commit/6dd9f3f4daa2b0f0f8f90df16a152c101a7c8a7c)
- fix: Assertion error occurs when predictive back gesture commits route pop on Android ([#525](https://github.com/fujidaiti/smooth_sheets/pull/525)) - [77fe2c0](https://github.com/fujidaiti/smooth_sheets/commit/77fe2c0aa9394207c51edd254076b2e93907d2a0)
- fix: Inconsistent BouncingSheetPhysics resistance in over-drag vs. ballistic animation ([#522](https://github.com/fujidaiti/smooth_sheets/pull/522)) - [0e74132](https://github.com/fujidaiti/smooth_sheets/commit/0e741324d30e9af9256e1ce2570a940645acc11f)
- fix: Use drag devices from inherited scroll config ([#513](https://github.com/fujidaiti/smooth_sheets/pull/513)) - [0796b1a](https://github.com/fujidaiti/smooth_sheets/commit/0796b1a8719a26338ddfa3a66961cd5c1f1d609e)
- fix: `SteplessSnapGrid` ignores on-screen keyboard appearance ([#515](https://github.com/fujidaiti/smooth_sheets/pull/515)) - [b872c74](https://github.com/fujidaiti/smooth_sheets/commit/b872c74f332bb6e484ac225ca482dede02d7c4b9)
- fix: `Navigator.replace` does not update position and size of PagedSheet ([#508](https://github.com/fujidaiti/smooth_sheets/pull/508)) - [9b38b6c](https://github.com/fujidaiti/smooth_sheets/commit/9b38b6c0c64cb824303d3436af0dcb106adb62d4)
- fix: Account for viewPadding in SheetContentScaffold bar constraints ([#507](https://github.com/fujidaiti/smooth_sheets/pull/507)) - [e133442](https://github.com/fujidaiti/smooth_sheets/commit/e1334420d3a55bceee334ef4a6fb660b76c70f3c)
- fix: Ballistic animation ends abruptly right after releasing over-dragged sheet ([#506](https://github.com/fujidaiti/smooth_sheets/pull/506)) - [4c4bf56](https://github.com/fujidaiti/smooth_sheets/commit/4c4bf560368dc588ee6df7ee5332661f72ce553a)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v1.0.0) for more details.

## 0.17.0 - 2026-02-23
- feat: Add Sheet.padding for flexible padding control ([#479](https://github.com/fujidaiti/smooth_sheets/pull/479)) - [3f057a0](https://github.com/fujidaiti/smooth_sheets/commit/3f057a006c3f968316a1edc91412890d195961ee)


> [!IMPORTANT]
> - `shrinkChildToAvoidDynamicOverlap` and `shrinkChildToAvoidStaticOverlap` have been removed from `Sheet`, `PagedSheet`. Use the `padding` parameter instead.
> - `viewportDynamicOverlap` and `viewportStaticOverlap` have been removed from `ViewportLayout`, `SheetLayoutSpec`, `SheetMetrics`, and related classes.
> - `staticOverlap`, `dynamicOverlap`, `contentDynamicOverlap`, and `contentStaticOverlap` getters have been removed from `SheetMetrics`.
> - `SheetLayoutSpec.contentBaseline` getter has been removed.


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.17.0) for more details.

## 0.16.0 - 2026-01-12
- feat: Allow modal sheet to have dynamic viewport padding ([#458](https://github.com/fujidaiti/smooth_sheets/pull/458)) - [0dd7041](https://github.com/fujidaiti/smooth_sheets/commit/0dd7041df9024cf6f393f8d1b828932f48530406)
- feat: Add custom barrier support for modal sheets - [b846084](https://github.com/fujidaiti/smooth_sheets/commit/b84608417e8f9a2f5727310421fb4dcfe29e581f)
- feat: Simplify BouncingSheetPhysics configuration ([#467](https://github.com/fujidaiti/smooth_sheets/pull/467)) - [fe2d73f](https://github.com/fujidaiti/smooth_sheets/commit/fe2d73f41b6a1f692eeddd89f1c785d7b758dee6)
- fix: Remove thresholdVelocityToInterruptBallisticScroll ([#464](https://github.com/fujidaiti/smooth_sheets/pull/464)) - [2fdd3bd](https://github.com/fujidaiti/smooth_sheets/commit/2fdd3bd0ad2cce7243523cade885a4dd3075bd75)
- fix: Unexpected bouncing animation with ClampingScrollPhysics ([#363](https://github.com/fujidaiti/smooth_sheets/pull/363)) ([#432](https://github.com/fujidaiti/smooth_sheets/pull/432)) - [29ba25d](https://github.com/fujidaiti/smooth_sheets/commit/29ba25d688a03f2a81ef87ac45f45eb39936c5ab)


> [!IMPORTANT]
> - The `padding` properties have been removed from modal
sheet routes and pages.
> - `BouncingBehavior` and its subclasses have been removed.
> - `behavior` and `frictionCurve` have been removed.
> - `SheetScrollConfiguration.thresholdVelocityToInterruptBallisticScroll` was removed.


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.16.0) for more details.

## 0.15.0 - 2025-09-09
- feat: Changed SwipeDismissSensitivity to use a SheetOffset as the minimum drag value ([#415](https://github.com/fujidaiti/smooth_sheets/pull/415)) - [aba6f2f](https://github.com/fujidaiti/smooth_sheets/commit/aba6f2f5c9c416b8934eeec80710acfb19ce6885)
- fix: NavigatorEventObserver assertion error when pop during push transition ([#416](https://github.com/fujidaiti/smooth_sheets/pull/416)) - [4004500](https://github.com/fujidaiti/smooth_sheets/commit/40045009b2da1081106a0970fea1330e47a8906d)


> [!IMPORTANT]
> - Added `SwipeDismissSensitivity.dismissalOffset` and `SwipeDismissSensitivity.minDragDistance` was removed instead.
> - Requires Flutter SDK 3.29 or higher.


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.15.0) for more details.

## 0.14.0 - 2025-07-14
- feat: Add toning overlay effect to cupertino modal sheets ([#403](https://github.com/fujidaiti/smooth_sheets/pull/403)) - [2242916](https://github.com/fujidaiti/smooth_sheets/commit/2242916fa3617db6da4bf6f0f715df907f04ff3f)
- feat: Add delegateUnhandledOverscrollToChild flag to enable pull-to-refresh in sheets ([#402](https://github.com/fujidaiti/smooth_sheets/pull/402)) - [4c40073](https://github.com/fujidaiti/smooth_sheets/commit/4c40073bfaca07a63a69323623a36d1465a5ff69)
- fix: Sheet position not update when app window resized ([#400](https://github.com/fujidaiti/smooth_sheets/pull/400)) - [a8ea080](https://github.com/fujidaiti/smooth_sheets/commit/a8ea0803407c1fb8dca9b3087cf06f5f2ae8a1b8)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.14.0) for more details.

## 0.13.0 - 2025-06-16
- feat: Add SheetScrollHandlingBehavior for precise control over scroll gesture handling ([#393](https://github.com/fujidaiti/smooth_sheets/pull/393)) - [ee7f2a6](https://github.com/fujidaiti/smooth_sheets/commit/ee7f2a61beccbcc2f1c3268e007bba648b1bee80)
- feat: Add utility functions to show modal sheets ([#380](https://github.com/fujidaiti/smooth_sheets/pull/380)) - [25a901c](https://github.com/fujidaiti/smooth_sheets/commit/25a901c461d1a6c80adea4fd95f32b3668cc4813)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.13.0) for more details.

## 0.12.0 - 2025-05-19
- feat: Add SheetPopScope to enable/disable the swipe gesture in modals from within build method ([#359](https://github.com/fujidaiti/smooth_sheets/pull/359)) - [6766534](https://github.com/fujidaiti/smooth_sheets/commit/6766534f7b2daca7d48f449bd155373fe800fa25)
- fix: Crashes when popping a non-modal sheet route just below a modal sheet route ([#357](https://github.com/fujidaiti/smooth_sheets/pull/357)) - [cb9a174](https://github.com/fujidaiti/smooth_sheets/commit/cb9a174e58f7cd03bc4ef808d036d12e06a8f7cb)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.12.0) for more details.

## 0.11.5 - 2025-05-12
- fix: SheetNotification not dispatched during PagedSheet route transitions ([#352](https://github.com/fujidaiti/smooth_sheets/pull/352)) - [609ac4b](https://github.com/fujidaiti/smooth_sheets/commit/609ac4b6c68b208586efdc8c4102f68c119a7005)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.11.5) for more details.

## 0.11.4 - 2025-05-05
- fix: Assertion error when push CupertinoModalSheetRoute during closing animation ([#347](https://github.com/fujidaiti/smooth_sheets/pull/347)) - [0dbf6ee](https://github.com/fujidaiti/smooth_sheets/commit/0dbf6ee4f103525f58fca2c1b4eff009486d9ef5)
- fix: Changing swipeDismissible dynamically causes a layout error ([#344](https://github.com/fujidaiti/smooth_sheets/pull/344)) - [3aeb05b](https://github.com/fujidaiti/smooth_sheets/commit/3aeb05be63b55c3d182a52fdf90305748ab73bf0)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.11.4) for more details.

## 0.11.3 - 2025-04-21
- fix: PagedSheet cannot be dragged when the drag starts at shared top/bottom bar built in builder callback ([#323](https://github.com/fujidaiti/smooth_sheets/pull/323)) - [2ba8d35](https://github.com/fujidaiti/smooth_sheets/commit/2ba8d35268f1dbce899804d8ce0fe7aa4cb8acbe)
- fix: Unstable route transition in PagedSheet when pop a route during snapping animation ([#322](https://github.com/fujidaiti/smooth_sheets/pull/322)) - [62e96ee](https://github.com/fujidaiti/smooth_sheets/commit/62e96ee481b5421c87308274dc2047d5e0b8021d)
- fix: PagedSheet ignores initialOffset when using auto_route and the first page is fullscreen ([#321](https://github.com/fujidaiti/smooth_sheets/pull/321)) - [cdecf41](https://github.com/fujidaiti/smooth_sheets/commit/cdecf417f9532d84951154cecff1dc64fb721fc6)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.11.3) for more details.

## 0.11.2 - 2025-04-17
- fix: Bottom bar is hidden despite `BottomBarVisibility.always(ignoreBottomInset: true)` ([#313](https://github.com/fujidaiti/smooth_sheets/pull/313)) - [faa7883](https://github.com/fujidaiti/smooth_sheets/commit/faa78833f442c35b8f12ef4afb6da382f2c7439f)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.11.2) for more details.

## 0.11.1 - 2025-04-13
- fix: Initial offset of PagedSheet is ignored when using auto_route ([#310](https://github.com/fujidaiti/smooth_sheets/pull/310)) - [fd83555](https://github.com/fujidaiti/smooth_sheets/commit/fd83555ad54ea8774f91dcad55ed545fa5ea6dd1)


See [the release note](https://github.com/fujidaiti/smooth_sheets/releases/tag/v0.11.1) for more details.

## 0.11.0 Apr 5, 2025

**This version contains breaking changes.** See the [migration guide](https://github.com/fujidaiti/smooth_sheets/blob/main/notes/migration-guide-0.11.x.md) for more details.

> [!IMPORTANT]
> Version 0.11.x requires Flutter SDK version **3.27.0** or higher.

### Bug fixes

- Question about sheet draggable [#300](https://github.com/fujidaiti/smooth_sheets/issues/300)  
- `StickyBottomBarVisibility` positioned incorrectly for constrained sheets [#297](https://github.com/fujidaiti/smooth_sheets/issues/297)  
- StickyBottomBarVisibility bottom bar hidden when used in navigation [#292](https://github.com/fujidaiti/smooth_sheets/issues/292)  
- Using `go_router.go()` method to close a sheet don't seems to reset animation state [#211](https://github.com/fujidaiti/smooth_sheets/issues/211)  

### New features

- Add option to stretch actual sheet height when overdragging [#286](https://github.com/fujidaiti/smooth_sheets/issues/286)  
- Add `margin` property to sheet widget [#282](https://github.com/fujidaiti/smooth_sheets/issues/282)  
- Support iOS native modal sheet stretching behavior [#169](https://github.com/fujidaiti/smooth_sheets/issues/169)  
- Support transparent space around sheet [#76](https://github.com/fujidaiti/smooth_sheets/issues/76)  

### Improvements

- Reimplement `CupertinoModalSheetRoute` and `Page` with `ModalRoute.delegatedTransition` [#293](https://github.com/fujidaiti/smooth_sheets/issues/293)  
- Merge `ScrollableSheet` and `DraggableSheet` into a single widget to simplify the API and codebase [#285](https://github.com/fujidaiti/smooth_sheets/issues/285)  
- Support shared bottom & top bars in `NavigationSheet` [#280](https://github.com/fujidaiti/smooth_sheets/issues/280)  
- Make sheet size independent of its child size [#278](https://github.com/fujidaiti/smooth_sheets/issues/278)  
- Refine sheet structure and public APIs [#276](https://github.com/fujidaiti/smooth_sheets/issues/276)  
- Make `NavigationSheet` independent of `NavigatorObserver` [#172](https://github.com/fujidaiti/smooth_sheets/issues/172)  

## 0.10.0 Sep 28, 2024

**This version contains breaking changes.** See the [migration guide](https://github.com/fujidaiti/smooth_sheets/blob/main/notes/migration-guide-0.10.x.md) for more details.

- Fix: Touch is ignored issue not fixed for top edge (#212)
- Fix: Closing keyboard slows down snapping animation (#193)
- Fix: Dynamically changing sheet height doesn't respect snapping constraints (#226)
- Fix: Snapping effect doesn't work when closing keyboard on non-fullscreen sheet (#192)
- Fix: Unwanted bouncing when opening or closing the on-screen keyboard on ScrollableSheet (#245)

## 0.9.4 Aug 31, 2024

- Add `SwipeDismissSensitivity`, a way to customize sensitivity of swipe-to-dismiss action on modal sheet (#222)

## 0.9.3 Aug 19, 2024

- Fix: Press-and-hold gesture in PageView doesn't stop momentum scrolling (#219)

## 0.9.2 Aug 14, 2024

- Fix: Keyboard visibility changes disrupt route transition animation in NavigationSheet (#215)

## 0.9.1 Jul 30, 2024

- Fix: Sometimes touch is ignored when scrollable sheet reaches edge (#209)

## 0.9.0 Jul 24, 2024

This version contains some breaking changes. See the [migration guide](https://github.com/fujidaiti/smooth_sheets/blob/main/docs/migration-guide-0.9.x.md) for more details.

- Dispatch a notification when drag is cancelled (#204)
- Prefer composition style for SheetKeyboardDismissible (#197)
- Fix: NavigationSheet throws assertion error when starting to scroll in list view during page transition (#199)
- Refactor notification dispatch mechanism (#202)
- Fix: Momentum scrolling continues despite press and hold in list view (#196)
- Refactor: Lift sheet context up (#201)

## 0.8.2 Jul 11, 2024

- Fix: Opening keyboard interrupts sheet animation (#189)

## 0.8.1 Jun 23, 2024

- Fix: Cupertino style modal transition not working with NavigationSheet (#182)

## 0.8.0 Jun 22, 2024

This version contains some breaking changes. See the [migration guide](https://github.com/fujidaiti/smooth_sheets/blob/main/docs/migration-guide-0.8.x.md) for more details.

- Make stretching behavior of StretchingSheetPhysics more customizable (#171)
- Rename "stretching" to "bouncing" (#173, #177)
- Fix: bouncing physics doesn't respect bounds where sheet can bounce (#178)

## 0.7.3 Jun 9, 2024

- Fix: DropdownButton doesn't work in NavigationSheet (#139)

## 0.7.2 Jun 9, 2024

- Fix: Attaching SheetController to NavigationSheet causes "Null check operator used on a null value" (#151)
- Fix: SheetController attached to NavigationSheet always emits minPixels = 0.0 (#163)

## 0.7.1 Jun 1, 2024

- Fix: Unwanted bouncing effect when opening keyboard on NavigationSheet (#153)

## 0.7.0 May 30, 2024

This version contains some breaking changes. See the [migration guide](https://github.com/fujidaiti/smooth_sheets/blob/main/docs/migration-guide-0.7.x.md) for more details.

- Fix: Unable to build with Flutter versions `< 3.22.0` (#141)
- Increase min SDK versions (#147)
- Remove basePhysics from SheetThemeData (#148)

## 0.6.0 May 26, 2024

This version contains some breaking changes. See the [migration guide](https://github.com/fujidaiti/smooth_sheets/blob/main/docs/migration-guide-0.6.x.md) for more details.

- SheetDismissible not working with NavigationSheet (#137)
- Add a way to handle dismissing modal sheet events in one place (#130)
- SheetDismissible never trigger pull-to-dismiss action if ListView's scroll offset is halfway (#84)
- SheetDismissible not working with infinite looping scroll widget (#80)
- Can't overdrag modal sheet during pull-to-dismiss action (#53)
- Sometimes Pull-to-dismiss action is not triggered on modal sheet (#52)

## 0.5.3 May 6, 2024

- Fix an assertion error when specific page transition scenarios in declarative 'NavigationSheet' (#94)

## 0.5.2 May 5, 2024

- Fix a crash during the first build of `NavigationSheet` with a path that contains multiple routes such as `/a/b/c` (#109)

## 0.5.1 May 4, 2024

- Re-export `NavigationSheetRoute` that is unintentionally omitted in v0.5.0 (#110)

## 0.5.0 May 4, 2024

This version contains some breaking changes. See the [migration guide](https://github.com/fujidaiti/smooth_sheets/blob/main/docs/migration-guide-0.5.x.md) for more details.

- Attach default controller to sheet if not explicitly specified (#102)
- Reimplement core architecture (#106)

## 0.4.2 Apr 21, 2024

- Add new SheetNotifications for drag events (#92)
- Add SheetTheme (#93)
- Add a way to specify default physics and default ancestor physics (#96)

## 0.4.1 Mar 20, 2024

- Fix mistakes in the documentation of `BottomBarVisibility` and `ConditionalStickyBottomBarVisibility` which may mislead readers.

## 0.4.0 Mar 20, 2024

- Add `BottomBarVisibility` widgets (#15, #19)

## 0.3.4 Mar 9, 2024

- Fix crash when clicking on the modal barrier while dragging the sheet (#54)

## 0.3.3 Feb 29, 2024

- Add `InterpolationSimulation` (#55)

## 0.3.2 Feb 27, 2024

- Documentation updates

## 0.3.1 Feb 26, 2024

- Documentation updates

## 0.3.0 Feb 24, 2024

- Add iOS 15 style modal sheet transition (#21)
- Improve the sheet motion while opening/closing the keyboard (#27)
- Add `settings` and `fullscreenDialog` params to the constructors of modal sheet routes and pages (#28)
- Physics improvements (#32)
- Add conditional modal sheet popping feature (#39)
- Remove `enablePullToDismiss` (#44)

## 0.2.0 Jan 29, 2024

- Add a showcase that uses TextFields in a sheet (#2)
- Dispatch a Notification when the sheet extent changes (#4)
- Add a way to dismiss the on-screen keyboard when the sheet is dragged (#8)

## 0.1.0

- Initial release
