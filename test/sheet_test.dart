import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smooth_sheets/smooth_sheets.dart';

import 'src/flutter_test_x.dart';

void main() {
  group('Drag Configuration Test', () {
    Widget boilerplate({
      required SheetDragConfiguration dragConfiguration,
    }) {
      return SheetViewport(
        child: Sheet(
          key: Key('sheet'),
          initialOffset: SheetOffset(1),
          snapGrid: SheetSnapGrid(
            snaps: [SheetOffset.absolute(100), SheetOffset(1)],
          ),
          dragConfiguration: dragConfiguration,
          child: SizedBox.fromSize(
            size: Size.fromHeight(300),
          ),
        ),
      );
    }

    testWidgets(
      'Sheet is draggable when dragConfiguration is explicitly provided',
      (tester) async {
        await tester.pumpWidget(
          boilerplate(dragConfiguration: SheetDragConfiguration()),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.fling(find.byId('sheet'), Offset(0, 50), 1000);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          500,
          reason: 'Sheet should have snapped to the lower snap point',
        );
      },
    );

    testWidgets(
      'Sheet is not draggable when dragConfiguration is disabled',
      (tester) async {
        await tester.pumpWidget(
          boilerplate(dragConfiguration: SheetDragConfiguration.disabled),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.fling(
          find.byId('sheet'),
          Offset(0, 50),
          1000,
          // The sheet shouldn't even receive gesture events.
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          300,
          reason: 'Sheet should not have moved',
        );
      },
    );

    testWidgets(
      'Child widgets are still interactive when drag is disabled',
      (tester) async {
        var tapCount = 0;
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SheetViewport(
              child: Sheet(
                dragConfiguration: SheetDragConfiguration.disabled,
                child: SizedBox(
                  height: 300,
                  child: Material(
                    child: Center(
                      child: ElevatedButton(
                        onPressed: () => tapCount++,
                        child: Text('Tap me'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Tap me'));
        expect(tapCount, 1);
      },
    );

    testWidgets(
      'Scrollable widgets are still scrollable when drag is disabled',
      (tester) async {
        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);
        await tester.pumpWidget(
          SheetViewport(
            child: Sheet(
              dragConfiguration: SheetDragConfiguration.disabled,
              child: SizedBox(
                height: 300,
                child: SingleChildScrollView(
                  key: Key('scrollable'),
                  controller: scrollController,
                  child: SizedBox(
                    width: double.infinity,
                    height: 1000,
                  ),
                ),
              ),
            ),
          ),
        );
        expect(scrollController.offset, 0);

        await tester.fling(find.byId('scrollable'), Offset(0, -200), 1000);
        await tester.pumpAndSettle();
        expect(
          scrollController.offset,
          greaterThan(200),
          reason: 'Scrollable should have scrolled',
        );
      },
    );
  });

  group('deviceKinds', () {
    Widget boilerplate({
      required SheetDragConfiguration dragConfiguration,
    }) {
      return SheetViewport(
        child: Sheet(
          key: Key('sheet'),
          initialOffset: SheetOffset(1),
          snapGrid: SheetSnapGrid(
            snaps: [SheetOffset.absolute(100), SheetOffset(1)],
          ),
          dragConfiguration: dragConfiguration,
          child: SizedBox.fromSize(
            size: Size.fromHeight(300),
          ),
        ),
      );
    }

    testWidgets(
      'Overrides inherited ScrollBehavior.dragDevices if specified',
      (tester) async {
        await tester.pumpWidget(
          ScrollConfiguration(
            behavior: ScrollBehavior().copyWith(
              dragDevices: {PointerDeviceKind.touch},
            ),
            child: boilerplate(
              dragConfiguration: SheetDragConfiguration(
                deviceKinds: {PointerDeviceKind.mouse},
              ),
            ),
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.drag(
          find.byId('sheet'),
          Offset(0, 150),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          500,
          reason: 'Sheet should have moved with mouse drag',
        );

        await tester.drag(
          find.byId('sheet'),
          Offset(0, -150),
          kind: PointerDeviceKind.touch,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          500,
          reason: 'Sheet should not have moved with touch drag',
        );
      },
    );

    testWidgets(
      'Falls back to inherited ScrollBehavior.dragDevices if not specified',
      (tester) async {
        await tester.pumpWidget(
          ScrollConfiguration(
            behavior: ScrollBehavior().copyWith(
              dragDevices: {PointerDeviceKind.mouse},
            ),
            child: boilerplate(
              dragConfiguration: SheetDragConfiguration(deviceKinds: null),
            ),
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.drag(
          find.byId('sheet'),
          Offset(0, 150),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          500,
          reason: 'Sheet should have moved with mouse drag',
        );

        await tester.drag(
          find.byId('sheet'),
          Offset(0, -150),
          kind: PointerDeviceKind.touch,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          500,
          reason: 'Sheet should not have moved with touch drag',
        );
      },
    );
  });

  group('gestureSettings', () {
    Widget boilerplate({required MediaQueryData mediaQueryData}) {
      return MediaQuery(
        data: mediaQueryData,
        child: SheetViewport(
          child: Sheet(
            key: Key('sheet'),
            initialOffset: SheetOffset(1),
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(100), SheetOffset(1)],
            ),
            // A competing recognizer keeps the vertical drag from being
            // accepted before it exceeds the touch slop.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (_) {},
              child: SizedBox.fromSize(size: Size.fromHeight(300)),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'Honors the touch slop of the inherited MediaQuery',
      (tester) async {
        await tester.pumpWidget(
          boilerplate(
            mediaQueryData: MediaQueryData(
              gestureSettings: DeviceGestureSettings(touchSlop: 4),
            ),
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        final gesture = await tester.startGesture(
          tester.getCenter(find.byId('sheet')),
        );
        await gesture.moveBy(Offset(0, 6));
        await tester.pump();
        await gesture.moveBy(Offset(0, 6));
        await tester.pump();
        expect(
          tester.getRect(find.byId('sheet')).top,
          greaterThan(300),
          reason: 'Sheet should have moved past the custom touch slop',
        );
        await gesture.up();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Uses the default touch slop if the MediaQuery has no gesture settings',
      (tester) async {
        await tester.pumpWidget(
          boilerplate(mediaQueryData: MediaQueryData()),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        final gesture = await tester.startGesture(
          tester.getCenter(find.byId('sheet')),
        );
        await gesture.moveBy(Offset(0, 12));
        await tester.pump();
        expect(
          tester.getRect(find.byId('sheet')).top,
          300,
          reason: 'Sheet should not move within the default touch slop',
        );
        await gesture.up();
        await tester.pumpAndSettle();
      },
    );
  });

  group('Initial Build Layout Test', () {
    testWidgets(
      'snapGrid is respected on first build with multiple snap points',
      (tester) async {
        await tester.pumpWidget(
          SheetViewport(
            child: Sheet(
              key: Key('sheet'),
              initialOffset: SheetOffset(0.2),
              snapGrid: SheetSnapGrid(
                snaps: [SheetOffset(0.5), SheetOffset(1)],
              ),
              child: SizedBox.fromSize(
                size: Size.fromHeight(600),
              ),
            ),
          ),
        );
        expect(
          tester.getRect(find.byId('sheet')),
          Rect.fromLTWH(0, 300, 800, 600),
          reason: 'Sheet should snap to nearest snap point (offset=0.5)',
        );
      },
    );

    testWidgets(
      'initialOffset within snapGrid is preserved',
      (tester) async {
        await tester.pumpWidget(
          SheetViewport(
            child: Sheet(
              key: Key('sheet'),
              initialOffset: SheetOffset(0.2),
              snapGrid: SheetSnapGrid(
                snaps: [SheetOffset(0.2), SheetOffset(1)],
              ),
              child: SizedBox.fromSize(
                size: Size.fromHeight(600),
              ),
            ),
          ),
        );
        expect(
          tester.getRect(find.byId('sheet')),
          Rect.fromLTWH(0, 480, 800, 600),
        );
      },
    );
  });

  group('When snap points overlap', () {
    // SheetOffset(1) and SheetOffset.absolute(300) overlap when the content
    // height is 300. The grid prefers the latter when there is a tie.
    const overlappingSnapGrid = SheetSnapGrid(
      snaps: [
        SheetOffset.absolute(100),
        SheetOffset(1),
        SheetOffset.absolute(300),
      ],
    );

    Future<void> pumpSheet(
      WidgetTester tester, {
      required double contentHeight,
      SheetOffset initialOffset = const SheetOffset(1),
      SheetSnapGrid snapGrid = overlappingSnapGrid,
      SheetController? controller,
      Widget? content,
    }) {
      return tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SheetViewport(
            child: Sheet(
              key: Key('sheet'),
              controller: controller,
              initialOffset: initialOffset,
              snapGrid: snapGrid,
              scrollConfiguration: SheetScrollConfiguration(),
              child: SizedBox(height: contentHeight, child: content),
            ),
          ),
        ),
      );
    }

    double getSheetTop(WidgetTester tester) =>
        tester.getRect(find.byId('sheet')).top;

    testWidgets('Sheet follows initialOffset after a content resize', (
      tester,
    ) async {
      await pumpSheet(tester, contentHeight: 300);
      expect(getSheetTop(tester), 300);

      await pumpSheet(tester, contentHeight: 500);
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('Sheet does not follow initialOffset outside snapGrid '
        'after a content resize', (tester) async {
      const initialOffset = SheetOffset.absolute(300);
      const snapGrid = SheetSnapGrid(snaps: [SheetOffset(0.5), SheetOffset(1)]);
      await pumpSheet(
        tester,
        contentHeight: 300,
        initialOffset: initialOffset,
        snapGrid: snapGrid,
      );
      expect(getSheetTop(tester), 300);

      await pumpSheet(
        tester,
        contentHeight: 500,
        initialOffset: initialOffset,
        snapGrid: snapGrid,
      );
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('Sheet keeps following the same snap point '
        'after a tap on scrollable content', (tester) async {
      final content = ListView(
        key: Key('list'),
        children: const [SizedBox(height: 1000)],
      );
      await pumpSheet(tester, contentHeight: 300, content: content);
      await tester.tap(find.byId('list'));
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 300);

      await pumpSheet(tester, contentHeight: 500, content: content);
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('Sheet keeps following the same snap point '
        'after being dragged and returning to it', (tester) async {
      await pumpSheet(tester, contentHeight: 300);
      final gesture = await tester.startGesture(Offset(400, 400));
      await gesture.moveBy(Offset(0, 50));
      await tester.pump(Duration(seconds: 1));
      expect(getSheetTop(tester), greaterThan(300));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 300);

      await pumpSheet(tester, contentHeight: 500);
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('Sheet keeps following the same snap point when the content '
        'is resized while returning to it', (tester) async {
      await pumpSheet(tester, contentHeight: 300);
      final gesture = await tester.startGesture(Offset(400, 400));
      await gesture.moveBy(Offset(0, 50));
      await tester.pump(Duration(seconds: 1));
      await gesture.up();
      await tester.pump();
      await tester.pump(Duration(milliseconds: 16));
      expect(getSheetTop(tester), greaterThan(300));

      await pumpSheet(tester, contentHeight: 500);
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('Sheet follows the destination of animateTo', (tester) async {
      final controller = SheetController();
      addTearDown(controller.dispose);
      const initialOffset = SheetOffset.absolute(100);
      await pumpSheet(
        tester,
        contentHeight: 300,
        initialOffset: initialOffset,
        controller: controller,
      );
      expect(getSheetTop(tester), 500);

      unawaited(controller.animateTo(SheetOffset(1)));
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 300);

      await pumpSheet(
        tester,
        contentHeight: 500,
        initialOffset: initialOffset,
        controller: controller,
      );
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('Sheet follows the destination of animateTo '
        'even if it is already at that position', (tester) async {
      final controller = SheetController();
      addTearDown(controller.dispose);
      const initialOffset = SheetOffset.absolute(300);
      await pumpSheet(
        tester,
        contentHeight: 300,
        initialOffset: initialOffset,
        controller: controller,
      );
      expect(getSheetTop(tester), 300);

      await controller.animateTo(SheetOffset(1));
      await pumpSheet(
        tester,
        contentHeight: 500,
        initialOffset: initialOffset,
        controller: controller,
      );
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('Sheet follows the destination of animateTo '
        'even if its content is scrolling at that position', (tester) async {
      final controller = SheetController();
      addTearDown(controller.dispose);
      const initialOffset = SheetOffset.absolute(300);
      final content = SingleChildScrollView(
        key: Key('scrollable'),
        // Lets the sheet drive the scroll view.
        primary: true,
        child: SizedBox(width: double.infinity, height: 5000),
      );
      await pumpSheet(
        tester,
        contentHeight: 300,
        initialOffset: initialOffset,
        controller: controller,
        content: content,
      );
      final scrollPosition = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      await tester.fling(find.byId('scrollable'), Offset(0, -100), 2000);
      await tester.pump();
      await tester.pump(Duration(milliseconds: 16));
      expect(getSheetTop(tester), 300);
      expect(scrollPosition.isScrollingNotifier.value, isTrue);

      await controller.animateTo(SheetOffset(1));
      await tester.pumpAndSettle();
      await pumpSheet(
        tester,
        contentHeight: 500,
        initialOffset: initialOffset,
        controller: controller,
        content: content,
      );
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('Sheet keeps following the same snap point after animateTo '
        'returns it to that position with a non-snap destination', (
      tester,
    ) async {
      final controller = SheetController();
      addTearDown(controller.dispose);
      await pumpSheet(tester, contentHeight: 300, controller: controller);
      final gesture = await tester.startGesture(Offset(400, 400));
      await gesture.moveBy(Offset(0, 50));
      await tester.pump();
      expect(getSheetTop(tester), greaterThan(300));

      // Resolves to 300, but is not in the snap grid.
      unawaited(controller.animateTo(SheetOffset.proportionalToViewport(0.5)));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 300);

      await pumpSheet(tester, contentHeight: 500, controller: controller);
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });

    testWidgets('animateTo with the current position does not change the '
        'snap point to follow if the destination is not a snap point', (
      tester,
    ) async {
      final controller = SheetController();
      addTearDown(controller.dispose);
      await pumpSheet(tester, contentHeight: 300, controller: controller);
      expect(getSheetTop(tester), 300);

      // Resolves to 300, but is not in the snap grid.
      await controller.animateTo(SheetOffset.proportionalToViewport(0.5));
      await pumpSheet(tester, contentHeight: 500, controller: controller);
      await tester.pumpAndSettle();
      expect(getSheetTop(tester), 100);
    });
  });
}
