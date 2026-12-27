import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:smooth_sheets/smooth_sheets.dart';

import 'flutter_test_config.dart';
import 'src/flutter_test_x.dart';
import 'src/matchers.dart';
import 'src/test_stateful_widget.dart';

void main() {
  group('PagedSheet Basic Test - Imperative API', () {
    ({
      Widget testWidget,
      Key sheetKey,
      ValueGetter<NavigatorState> getNavigator,
      Rect Function(WidgetTester) getSheetRect,
    })
    boilerplate({required ValueGetter<Route<dynamic>> initialRoute}) {
      final navigatorKey = GlobalKey<NavigatorState>();
      const sheetKey = Key('sheet');
      final testWidget = Directionality(
        textDirection: TextDirection.ltr,
        child: SheetViewport(
          child: PagedSheet(
            key: sheetKey,
            navigator: Navigator(
              key: navigatorKey,
              onGenerateRoute: (_) {
                return initialRoute();
              },
            ),
          ),
        ),
      );

      return (
        testWidget: testWidget,
        sheetKey: sheetKey,
        getNavigator: () {
          return navigatorKey.currentState!;
        },
        getSheetRect: (tester) {
          return tester.getRect(find.byType(PagedSheet));
        },
      );
    }

    testWidgets('The position before a push transition should be restored '
        'when back to that route', (tester) async {
      final env = boilerplate(
        initialRoute: () {
          return PagedSheetRoute(
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(100), SheetOffset(1)],
            ),
            builder: (_) => _TestPage(key: Key('a'), height: 300),
          );
        },
      );

      await tester.pumpWidget(env.testWidget);
      await tester.fling(find.byKey(Key('a')), Offset(0, 50), 500);
      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 100);

      env.getNavigator().push(
        PagedSheetRoute<void>(
          builder: (_) => _TestPage(key: Key('b'), height: 500),
        ),
      );

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

      env.getNavigator().pop();
      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 100);
    });

    testWidgets('Each route should be able to have different initial offset', (
      tester,
    ) async {
      final env = boilerplate(
        initialRoute: () {
          return PagedSheetRoute(
            snapGrid: SheetSnapGrid.stepless(),
            initialOffset: SheetOffset.absolute(100),
            builder: (_) => _TestPage(key: Key('a'), height: 300),
          );
        },
      );

      await tester.pumpWidget(env.testWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 100);

      env.getNavigator().push(
        PagedSheetRoute<void>(
          snapGrid: SheetSnapGrid.stepless(),
          initialOffset: SheetOffset(0.5),
          builder: (_) => _TestPage(key: Key('b'), height: 500),
        ),
      );

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 250);
    });

    testWidgets('Each route should be able to have different snap grid', (
      tester,
    ) async {
      final env = boilerplate(
        initialRoute: () {
          return PagedSheetRoute(
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(100), SheetOffset(1)],
            ),
            builder: (_) => _TestPage(key: Key('a'), height: 300),
          );
        },
      );

      await tester.pumpWidget(env.testWidget);
      await tester.fling(find.byKey(Key('a')), Offset(0, 50), 500);
      await tester.pumpAndSettle();
      expect(
        env.getSheetRect(tester).top,
        testScreenSize.height - 100,
        reason: 'The sheet should snap to the nearest snap point',
      );

      env.getNavigator().push(
        PagedSheetRoute<void>(
          snapGrid: SheetSnapGrid.stepless(),
          builder: (_) => _TestPage(key: Key('b'), height: 500),
        ),
      );

      await tester.pumpAndSettle();
      await tester.drag(find.byKey(Key('b')), Offset(0, 100));
      expect(
        env.getSheetRect(tester).top,
        testScreenSize.height - 400,
        reason:
            'The sheet should stay at the point where it was dragged to, '
            'because the second page has a stepless snap grid.',
      );
    });

    testWidgets(
      'Per-route snap grids are respected on first build for each route',
      (tester) async {
        final env = boilerplate(
          initialRoute: () {
            return PagedSheetRoute(
              initialOffset: SheetOffset(0.8),
              snapGrid: SheetSnapGrid(
                snaps: [SheetOffset(0.5), SheetOffset(1)],
              ),
              builder: (_) => _TestPage(height: 600),
            );
          },
        );

        await tester.pumpWidget(env.testWidget);
        expect(
          env.getSheetRect(tester),
          Rect.fromLTWH(0, 0, 800, 600),
          reason:
              'Sheet should snap to nearest snap point (offset=1.0) '
              'from the initial offset (offset=0.8)',
        );

        env.getNavigator().push(
          PagedSheetRoute<void>(
            initialOffset: SheetOffset(0.3),
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset(0.2), SheetOffset(1)],
            ),
            builder: (_) => _TestPage(height: 300),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          env.getSheetRect(tester),
          Rect.fromLTWH(0, 540, 800, 300),
          reason:
              'The second page should snap to the offset=0.2 snap point, '
              'not the initialOffset=0.3',
        );
      },
    );

    testWidgets(
      'Per-route snap grid is respected even after a route transition '
      'without animation',
      (tester) async {
        late PagedSheetRoute<dynamic> initialRoute;
        final navigatorKey = GlobalKey<NavigatorState>();
        const sheetKey = Key('sheet');
        final testWidget = Directionality(
          textDirection: TextDirection.ltr,
          child: SheetViewport(
            child: PagedSheet(
              key: sheetKey,
              navigator: Navigator(
                key: navigatorKey,
                onGenerateRoute: (_) {
                  initialRoute = PagedSheetRoute(
                    initialOffset: SheetOffset(0.8),
                    snapGrid: SheetSnapGrid(
                      snaps: [SheetOffset(0.5), SheetOffset(1)],
                    ),
                    builder: (_) => _TestPage(key: Key('a'), height: 600),
                  );
                  return initialRoute;
                },
              ),
            ),
          ),
        );

        await tester.pumpWidget(testWidget);
        expect(
          tester.getRect(find.byKey(sheetKey)),
          Rect.fromLTWH(0, 0, 800, 600),
          reason:
              'The sheet should snap to the offset=1.0 snap point, '
              'not the initialOffset=0.8',
        );

        final newRoute = PagedSheetRoute<dynamic>(
          initialOffset: SheetOffset(0.3),
          snapGrid: SheetSnapGrid(snaps: [SheetOffset(0.2), SheetOffset(1)]),
          builder: (_) => _TestPage(key: Key('b'), height: 300),
        );
        // Navigator.replace changes the route without transition animation.
        navigatorKey.currentState!.replace(
          oldRoute: initialRoute,
          newRoute: newRoute,
        );

        await tester.pump();
        expect(
          tester.getRect(find.byKey(sheetKey)),
          Rect.fromLTWH(0, 540, 800, 300),
          reason:
              'The route b should snap to the offset=0.2 snap point '
              'immediately, not the initialOffset=0.3',
        );

        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byKey(sheetKey)),
          Rect.fromLTWH(0, 540, 800, 300),
          reason: 'No visual change should occur after the first frame.',
        );
        expect(find.byKey(Key('b')), findsOneWidget);
      },
    );

    testWidgets('Pointer events should be ignored during a transition', (
      tester,
    ) async {
      final env = boilerplate(
        initialRoute: () {
          return PagedSheetRoute(
            snapGrid: SheetSnapGrid.stepless(),
            builder: (_) => _TestPage(key: Key('a'), height: 300),
          );
        },
      );

      await tester.pumpWidget(env.testWidget);
      env.getNavigator().push(
        PagedSheetRoute<void>(
          snapGrid: SheetSnapGrid.stepless(),
          builder: (_) => _TestPage(key: Key('b'), height: 500),
        ),
      );

      // Forwards the transition animation by half.
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.byKey(env.sheetKey));
      expect(tester.takeException(), isFlutterError);

      await tester.pumpAndSettle();
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
    });

    testWidgets(
      'Each route should be able to have different drag configuration',
      (tester) async {
        final env = boilerplate(
          initialRoute: () {
            return PagedSheetRoute(
              snapGrid: SheetSnapGrid.stepless(),
              dragConfiguration: SheetDragConfiguration(),
              builder: (_) => _TestPage(key: Key('a'), height: 300),
            );
          },
        );

        await tester.pumpWidget(env.testWidget);
        var centerLocation = tester.getCenter(find.byKey(Key('a')));
        var gesture = await tester.startGesture(centerLocation);
        await gesture.moveBy(Offset(0, 50));
        await tester.pumpAndSettle();
        expect(
          env.getSheetRect(tester).top,
          testScreenSize.height - 250,
          reason: 'The first page should be draggable.',
        );

        await gesture.up();
        await tester.pumpAndSettle();
        env.getNavigator().push(
          PagedSheetRoute<void>(
            snapGrid: SheetSnapGrid.stepless(),
            dragConfiguration: SheetDragConfiguration.disabled,
            builder: (_) => _TestPage(key: Key('b'), height: 300),
          ),
        );
        await tester.pumpAndSettle();
        centerLocation = tester.getCenter(find.byKey(Key('b')));
        gesture = await tester.startGesture(centerLocation);
        await gesture.moveBy(Offset(0, 50));
        await tester.pumpAndSettle();
        expect(
          env.getSheetRect(tester).top,
          testScreenSize.height - 300,
          reason: 'The second page should not be draggable.',
        );
      },
    );

    testWidgets(
      'Each route should be able to have different scroll configuration',
      (tester) async {
        final env = boilerplate(
          initialRoute: () {
            return PagedSheetRoute(
              snapGrid: SheetSnapGrid.stepless(),
              scrollConfiguration: SheetScrollConfiguration(),
              builder: (_) =>
                  _TestPage(key: Key('a'), height: 300, isScrollable: true),
            );
          },
        );

        await tester.pumpWidget(env.testWidget);
        var centerLocation = tester.getCenter(find.byKey(Key('a')));
        var gesture = await tester.startDrag(centerLocation);
        await gesture.moveBy(Offset(0, 50));
        await tester.pumpAndSettle();
        expect(
          env.getSheetRect(tester).top,
          testScreenSize.height - 250,
          reason: 'The first page should be draggable.',
        );

        await gesture.up();
        await tester.pumpAndSettle();
        env.getNavigator().push(
          PagedSheetRoute<void>(
            snapGrid: SheetSnapGrid.stepless(),
            scrollConfiguration: null,
            builder: (_) =>
                _TestPage(key: Key('b'), height: 300, isScrollable: true),
          ),
        );
        await tester.pumpAndSettle();
        centerLocation = tester.getCenter(find.byKey(Key('b')));
        gesture = await tester.startDrag(centerLocation);
        await gesture.moveBy(Offset(0, 50));
        await tester.pumpAndSettle();
        expect(
          env.getSheetRect(tester).top,
          testScreenSize.height - 300,
          reason: 'The second page should not be draggable.',
        );
      },
    );

    group('When snap points overlap', () {
      // A transition may end before the sheet is laid out at the final size.
      // The default interval of pumpAndSettle is too long to reproduce this.
      const frameInterval = Duration(milliseconds: 16);

      // These snap points overlap when the content height is 300.
      const snapGrid = SheetSnapGrid(
        snaps: [SheetOffset(1), SheetOffset.absolute(300)],
      );

      Route<void> resizableRoute({
        required String name,
        required ValueNotifier<double> height,
        SheetOffset initialOffset = const SheetOffset(1),
      }) {
        return PagedSheetRoute(
          initialOffset: initialOffset,
          snapGrid: snapGrid,
          builder: (_) => ValueListenableBuilder(
            valueListenable: height,
            builder: (_, value, _) => _TestPage(key: Key(name), height: value),
          ),
        );
      }

      testWidgets('initialOffset of the initial route is preserved', (
        tester,
      ) async {
        final height = ValueNotifier<double>(300);
        addTearDown(height.dispose);
        final env = boilerplate(
          initialRoute: () => resizableRoute(name: 'a', height: height),
        );
        await tester.pumpWidget(env.testWidget);
        expect(env.getSheetRect(tester).top, 300);

        height.value = 500;
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 100);
      });

      testWidgets('initialOffset of a pushed route is preserved', (
        tester,
      ) async {
        final height = ValueNotifier<double>(300);
        addTearDown(height.dispose);
        final env = boilerplate(
          initialRoute: () => PagedSheetRoute<void>(
            builder: (_) => _TestPage(key: Key('a'), height: 400),
          ),
        );
        await tester.pumpWidget(env.testWidget);
        env.getNavigator().push(resizableRoute(name: 'b', height: height));
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 300);

        height.value = 500;
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 100);
      });

      testWidgets('The last settled offset is preserved after a pop', (
        tester,
      ) async {
        final height = ValueNotifier<double>(500);
        addTearDown(height.dispose);
        final env = boilerplate(
          initialRoute: () => resizableRoute(
            name: 'a',
            height: height,
            initialOffset: const SheetOffset.absolute(300),
          ),
        );
        await tester.pumpWidget(env.testWidget);
        expect(env.getSheetRect(tester).top, 300);

        await tester.fling(find.byKey(Key('a')), Offset(0, -50), 1000);
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 100);

        height.value = 300;
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 300);

        env.getNavigator().push(
          PagedSheetRoute<void>(
            builder: (_) => _TestPage(key: Key('b'), height: 400),
          ),
        );
        await tester.pumpAndSettle(frameInterval);
        env.getNavigator().pop();
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 300);

        height.value = 500;
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 100);
      });

      testWidgets('The last settled offset is preserved after a pop '
          'without animation', (
        tester,
      ) async {
        final height = ValueNotifier<double>(500);
        addTearDown(height.dispose);
        final env = boilerplate(
          initialRoute: () => resizableRoute(
            name: 'a',
            height: height,
            initialOffset: const SheetOffset.absolute(300),
          ),
        );
        await tester.pumpWidget(env.testWidget);
        expect(env.getSheetRect(tester).top, 300);

        await tester.fling(find.byKey(Key('a')), Offset(0, -50), 1000);
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 100);

        height.value = 300;
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 300);

        env.getNavigator().push(
          PagedSheetRoute<void>(
            transitionDuration: Duration.zero,
            builder: (_) => _TestPage(key: Key('b'), height: 400),
          ),
        );
        await tester.pumpAndSettle(frameInterval);
        env.getNavigator().pop();
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 300);

        height.value = 500;
        await tester.pumpAndSettle(frameInterval);
        expect(env.getSheetRect(tester).top, 100);
      });
    });

    group('The sheet is at the correct offset after', () {
      late SheetController controller;

      setUp(() => controller = SheetController());
      tearDown(() => controller.dispose());

      Future<NavigatorState> pumpSheet(
        WidgetTester tester, {
        List<SheetOffset> snaps = const [
          SheetOffset.absolute(200),
          SheetOffset(1),
        ],
      }) async {
        final navigatorKey = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            home: SheetViewport(
              child: PagedSheet(
                key: Key('sheet'),
                controller: controller,
                navigator: Navigator(
                  key: navigatorKey,
                  onGenerateRoute: (_) => PagedSheetRoute<void>(
                    initialOffset: SheetOffset.absolute(200),
                    snapGrid: SheetSnapGrid(snaps: snaps),
                    builder: (_) => _TestPage(key: Key('a'), height: 500),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.getTopLeft(find.byId('sheet')).dy, 400);
        return navigatorKey.currentState!;
      }

      PagedSheetRoute<void> createRoute({double height = 500}) =>
          PagedSheetRoute<void>(
            transitionDuration: Duration(milliseconds: 300),
            builder: (_) => _TestPage(key: Key('b'), height: height),
          );

      testWidgets('a route is removed during its push transition', (
        tester,
      ) async {
        final navigator = await pumpSheet(tester);
        final route = createRoute();
        navigator.push(route);
        await tester.pump();
        await tester.pump(Duration(milliseconds: 200));
        navigator.removeRoute(route);
        await tester.pumpAndSettle();
        expect(find.byId('b'), findsNothing);
        expect(tester.getTopLeft(find.byId('sheet')).dy, 400);
      });

      testWidgets('animateTo is called during a pop transition', (
        tester,
      ) async {
        final navigator = await pumpSheet(tester);
        navigator.push(createRoute());
        await tester.pumpAndSettle();
        navigator.pop();
        await tester.pump();
        await tester.pump(Duration(milliseconds: 50));
        unawaited(
          controller.animateTo(
            SheetOffset(1),
            duration: Duration(milliseconds: 100),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byId('b'), findsNothing);
        expect(tester.getTopLeft(find.byId('sheet')).dy, 100);
      });

      testWidgets('animateTo is called during a push transition '
          'and another route is pushed without animation', (tester) async {
        final navigator = await pumpSheet(tester);
        navigator.push(createRoute());
        await tester.pump();
        await tester.pump(Duration(milliseconds: 50));
        unawaited(controller.animateTo(SheetOffset(1)));
        await tester.pump(Duration(milliseconds: 50));
        navigator.push(
          PagedSheetRoute<void>(
            transitionDuration: Duration.zero,
            initialOffset: SheetOffset.absolute(200),
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(200), SheetOffset(1)],
            ),
            builder: (_) => _TestPage(key: Key('c'), height: 400),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byId('c'), findsOneWidget);
        expect(tester.getTopLeft(find.byId('sheet')).dy, 400);
      });

      testWidgets('animateTo is called during a swipe back gesture '
          'and the gesture is canceled', (tester) async {
        final navigator = await pumpSheet(tester);
        navigator.push(
          PagedSheetRoute<void>(
            initialOffset: SheetOffset.absolute(300),
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(300), SheetOffset(1)],
            ),
            builder: (_) => _TestPage(key: Key('b'), height: 500),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.byId('sheet')).dy, 300);

        final gesture = await tester.startGesture(Offset(5, 400));
        await gesture.moveBy(Offset(50, 0));
        await tester.pump();
        await gesture.moveBy(Offset(50, 0));
        await tester.pump();
        expect(navigator.userGestureInProgress, isTrue);
        unawaited(controller.animateTo(SheetOffset(1)));
        await tester.pump();
        await gesture.moveBy(Offset(-90, 0));
        await tester.pump(Duration(seconds: 1));
        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.byId('b'), findsOneWidget);
        expect(tester.getTopLeft(find.byId('sheet')).dy, 100);

        // The request must not affect the previous route.
        navigator.pop();
        await tester.pumpAndSettle();
        expect(find.byId('b'), findsNothing);
        expect(tester.getTopLeft(find.byId('sheet')).dy, 400);
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    });

    group('The last settled offset is restored after a pop '
        'without animation', () {
      late ValueNotifier<double> poppedRouteHeight;

      setUp(() => poppedRouteHeight = ValueNotifier(400));
      tearDown(() => poppedRouteHeight.dispose());

      Future<NavigatorState> pumpSheetAndPushRoute(
        WidgetTester tester, {
        ValueChanged<SheetNotification>? onNotification,
      }) async {
        final env = boilerplate(
          initialRoute: () => PagedSheetRoute(
            initialOffset: SheetOffset.absolute(200),
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(200), SheetOffset(1)],
            ),
            builder: (_) => _TestPage(key: Key('a'), height: 500),
          ),
        );
        await tester.pumpWidget(
          NotificationListener<SheetNotification>(
            onNotification: (notification) {
              onNotification?.call(notification);
              return false;
            },
            child: env.testWidget,
          ),
        );
        expect(env.getSheetRect(tester).top, 400);

        env.getNavigator().push(
          PagedSheetRoute<void>(
            transitionDuration: Duration.zero,
            builder: (_) => ValueListenableBuilder(
              valueListenable: poppedRouteHeight,
              builder: (_, value, _) => _TestPage(key: Key('b'), height: value),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(env.getSheetRect(tester).top, 200);
        return env.getNavigator();
      }

      double getSheetTop(WidgetTester tester) =>
          tester.getRect(find.byType(PagedSheet)).top;

      testWidgets('when the routes have different heights', (tester) async {
        final navigator = await pumpSheetAndPushRoute(tester);
        navigator.pop();
        await tester.pumpAndSettle();
        expect(getSheetTop(tester), 400);
      });

      testWidgets('and listeners are notified of the new content size', (
        tester,
      ) async {
        final notifiedMetrics = <SheetMetrics>[];
        final navigator = await pumpSheetAndPushRoute(
          tester,
          onNotification: (it) => notifiedMetrics.add(it.metrics),
        );
        notifiedMetrics.clear();
        navigator.pop();
        await tester.pumpAndSettle();
        expect(notifiedMetrics.map((it) => it.offset), [200]);
        expect(notifiedMetrics.map((it) => it.contentSize.height), [500]);
      });

      testWidgets('when the routes have the same height', (tester) async {
        final navigator = await pumpSheetAndPushRoute(tester);
        // The pop does not change the layout in this case.
        poppedRouteHeight.value = 500;
        await tester.pumpAndSettle();
        expect(getSheetTop(tester), 100);

        navigator.pop();
        await tester.pumpAndSettle();
        expect(getSheetTop(tester), 400);
      });
    });
  });

  group('PagedSheet with a shared top bar', () {
    late SheetController controller;

    setUp(() => controller = SheetController());
    tearDown(() => controller.dispose());

    Future<NavigatorState> pumpSheet(WidgetTester tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          home: SheetViewport(
            child: PagedSheet(
              controller: controller,
              builder: (_, navigator) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 50),
                  Flexible(child: navigator),
                ],
              ),
              navigator: Navigator(
                key: navigatorKey,
                onGenerateRoute: (_) => PagedSheetRoute<void>(
                  snapGrid: SheetSnapGrid(
                    snaps: [SheetOffset.absolute(200), SheetOffset(1)],
                  ),
                  builder: (_) => _TestPage(key: Key('a'), height: 400),
                ),
              ),
            ),
          ),
        ),
      );
      expect(controller.value, 450);
      return navigatorKey.currentState!;
    }

    Future<List<double>> recordOffsets(WidgetTester tester) async {
      final offsets = <double>[];
      do {
        await tester.pump(Duration(milliseconds: 16));
        offsets.add(controller.value!);
      } while (tester.hasRunningAnimations);
      return offsets;
    }

    testWidgets('does not move during a transition between routes '
        'of the same height', (tester) async {
      final navigator = await pumpSheet(tester);
      navigator.push(
        PagedSheetRoute<void>(
          builder: (_) => _TestPage(key: Key('b'), height: 400),
        ),
      );
      expect(await recordOffsets(tester), everyElement(450));

      navigator.pop();
      expect(await recordOffsets(tester), everyElement(450));
    });

    testWidgets('stays between the initial and final offsets during '
        'a transition between routes of different heights', (tester) async {
      final navigator = await pumpSheet(tester);
      navigator.push(
        PagedSheetRoute<void>(
          builder: (_) => _TestPage(key: Key('b'), height: 300),
        ),
      );
      expect(
        await recordOffsets(tester),
        everyElement(inInclusiveRange(350, 450)),
      );
      expect(controller.value, 350);

      navigator.pop();
      expect(
        await recordOffsets(tester),
        everyElement(inInclusiveRange(350, 450)),
      );
      expect(controller.value, 450);
    });

    for (final duration in [Duration.zero, Duration(milliseconds: 300)]) {
      testWidgets('returns to the last offset after a route is removed '
          'with a transition duration of $duration', (tester) async {
        final navigator = await pumpSheet(tester);
        unawaited(controller.animateTo(SheetOffset.absolute(200)));
        await tester.pumpAndSettle();
        expect(controller.value, 200);

        final route = PagedSheetRoute<void>(
          transitionDuration: duration,
          builder: (_) => _TestPage(key: Key('b'), height: 400),
        );
        navigator.push(route);
        await tester.pump();
        await tester.pump(Duration(milliseconds: 200));
        navigator.removeRoute(route);
        await tester.pumpAndSettle();
        expect(controller.value, 200);
      });
    }
  });

  group('PagedSheet Basic Test - Declarative API', () {
    ({Widget testWidget, ValueNotifier<List<Page<dynamic>>> pagesNotifier})
    boilerplate({required Page<dynamic> initialPage}) {
      final pagesNotifier = ValueNotifier([initialPage]);
      final testWidget = Directionality(
        textDirection: TextDirection.ltr,
        child: SheetViewport(
          child: PagedSheet(
            key: Key('sheet'),
            navigator: ValueListenableBuilder(
              valueListenable: pagesNotifier,
              builder: (context, pages, child) {
                return Navigator(
                  pages: pages,
                  onDidRemovePage: (page) {
                    pagesNotifier.value = [...pages]..remove(page);
                  },
                );
              },
            ),
          ),
        ),
      );

      return (testWidget: testWidget, pagesNotifier: pagesNotifier);
    }

    testWidgets('Each route should be able to have different initial offset', (
      tester,
    ) async {
      final env = boilerplate(
        initialPage: PagedSheetPage(
          snapGrid: SheetSnapGrid.stepless(),
          initialOffset: SheetOffset.absolute(100),
          child: _TestPage(key: Key('a'), height: 300),
        ),
      );

      await tester.pumpWidget(env.testWidget);
      expect(tester.getRect(find.byId('sheet')).top, 500);

      env.pagesNotifier.value = [
        ...env.pagesNotifier.value,
        PagedSheetPage(
          snapGrid: SheetSnapGrid.stepless(),
          initialOffset: SheetOffset(0.5),
          child: _TestPage(key: Key('b'), height: 500),
        ),
      ];
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byId('sheet')).top, 350);
    });
  });

  group('PagedSheet transition test with Imperative API', () {
    ({
      Widget testWidget,
      GlobalKey<NavigatorState> navigatorKey,
      VoidCallback popRoute,
      void Function(String name, double height, [Duration? duration]) pushRoute,
      Rect Function(WidgetTester) getSheetRect,
    })
    boilerplate({
      required String initialRoute,
      required double initialRouteHeight,
      Curve offsetInterpolationCurve = Curves.linear,
    }) {
      final navigatorKey = GlobalKey<NavigatorState>();
      const sheetKey = Key('sheet');
      final testWidget = Directionality(
        textDirection: TextDirection.ltr,
        child: SheetViewport(
          child: PagedSheet(
            key: sheetKey,
            transitionCurve: offsetInterpolationCurve,
            physics: const ClampingSheetPhysics(),
            navigator: Navigator(
              key: navigatorKey,
              initialRoute: initialRoute,
              onGenerateRoute: (_) {
                return PagedSheetRoute(
                  builder: (_) {
                    return _TestPage(
                      key: Key(initialRoute),
                      height: initialRouteHeight,
                    );
                  },
                );
              },
            ),
          ),
        ),
      );

      return (
        testWidget: testWidget,
        navigatorKey: navigatorKey,
        pushRoute: (name, height, [duration]) {
          navigatorKey.currentState!.push(
            PagedSheetRoute<dynamic>(
              transitionDuration: duration ?? const Duration(milliseconds: 300),
              builder: (_) {
                return _TestPage(key: Key(name), height: height);
              },
            ),
          );
        },
        popRoute: () {
          navigatorKey.currentState!.pop();
        },
        getSheetRect: (tester) {
          return tester.getRect(find.byKey(sheetKey));
        },
      );
    }

    testWidgets('On initial build', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(env.testWidget);
      expect(find.byKey(Key('a')), findsOneWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);
    });

    testWidgets('When pushing a route', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(env.testWidget);
      env.pushRoute('b', 500);

      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 350);
      expect(env.getSheetRect(tester).height, 350);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 400);
      expect(env.getSheetRect(tester).height, 400);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 450);
      expect(env.getSheetRect(tester).height, 450);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
    });

    testWidgets('When pushing a route without animation', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(env.testWidget);
      env.pushRoute('b', 500, Duration.zero);

      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
    });

    testWidgets('When pushing multiple routes simultaneously', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(env.testWidget);
      env.pushRoute('b', 500);
      env.pushRoute('c', 200);

      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 275);
      expect(env.getSheetRect(tester).height, 275);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 250);
      expect(env.getSheetRect(tester).height, 250);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 225);
      expect(env.getSheetRect(tester).height, 225);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')).hitTestable(), findsNothing);
      expect(find.byKey(Key('c')), findsOneWidget);
    });

    testWidgets('When popping a route', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(env.testWidget);
      env.pushRoute('b', 500);
      await tester.pumpAndSettle();
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);

      env.popRoute();
      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 450);
      expect(env.getSheetRect(tester).height, 450);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 400);
      expect(env.getSheetRect(tester).height, 400);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 350);
      expect(env.getSheetRect(tester).height, 350);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);
      expect(find.byKey(Key('a')), findsOneWidget);
      expect(find.byKey(Key('b')), findsNothing);
    });

    testWidgets('When popping a route without animation', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(env.testWidget);
      env.pushRoute('b', 500, Duration.zero);
      await tester.pumpAndSettle();
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      env.popRoute();
      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      expect(find.byKey(Key('a')), findsOneWidget);
      expect(find.byKey(Key('b')), findsNothing);
    });

    testWidgets('When popping multiple routes simultaneously', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(env.testWidget);
      env.pushRoute('b', 500);
      env.pushRoute('c', 200);
      await tester.pumpAndSettle();
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')).hitTestable(), findsNothing);
      expect(find.byKey(Key('c')), findsOneWidget);

      env.popRoute();
      env.popRoute();
      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 225);
      expect(env.getSheetRect(tester).height, 225);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 250);
      expect(env.getSheetRect(tester).height, 250);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 275);
      expect(env.getSheetRect(tester).height, 275);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);
      expect(find.byKey(Key('a')), findsOneWidget);
      expect(find.byKey(Key('b')), findsNothing);
      expect(find.byKey(Key('c')), findsNothing);
    });

    testWidgets('When replacing a route via Navigator.replace', (tester) async {
      late PagedSheetRoute<dynamic> initialRoute;
      final navigatorKey = GlobalKey<NavigatorState>();
      const sheetKey = Key('sheet');
      final testWidget = Directionality(
        textDirection: TextDirection.ltr,
        child: SheetViewport(
          child: PagedSheet(
            key: sheetKey,
            navigator: Navigator(
              key: navigatorKey,
              onGenerateRoute: (_) {
                initialRoute = PagedSheetRoute(
                  builder: (_) => _TestPage(key: Key('a'), height: 300),
                );
                return initialRoute;
              },
            ),
          ),
        ),
      );

      await tester.pumpWidget(testWidget);
      expect(
        tester.getRect(find.byKey(sheetKey)),
        Rect.fromLTWH(0, 300, 800, 300),
      );

      final newRoute = PagedSheetRoute<dynamic>(
        builder: (_) => _TestPage(key: Key('b'), height: 500),
      );
      navigatorKey.currentState!.replace(
        oldRoute: initialRoute,
        newRoute: newRoute,
      );

      await tester.pump();
      expect(
        tester.getRect(find.byKey(sheetKey)),
        Rect.fromLTWH(0, 100, 800, 500),
        reason:
            'The sheet should immediately jump to the new route '
            'without animation.',
      );

      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(sheetKey)),
        Rect.fromLTWH(0, 100, 800, 500),
        reason: 'No visual change should occur after the first frame.',
      );
      expect(find.byKey(Key('b')), findsOneWidget);
    });

    testWidgets('When iOS swipe back gesture is performed', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: TargetPlatform.iOS),
          child: env.testWidget,
        ),
      );
      env.pushRoute('b', 500);
      await tester.pumpAndSettle();

      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

      // Start a swipe back gesture
      final pointerLocation = Offset(5, testScreenSize.height - 250);
      final gesture = await tester.startGesture(pointerLocation);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(env.navigatorKey.currentState!.userGestureInProgress, isTrue);

      final sheetTopHistory = <double>[];
      // Move the finger toward the right side of the screen.
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(200, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      // End the swipe back gesture.
      await gesture.up();
      // Then a backward transition should be performed.
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.byKey(Key('a')), findsOneWidget);
      expect(find.byKey(Key('b')), findsNothing);
      expect(sheetTopHistory, isMonotonicallyIncreasing);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
    });

    testWidgets('When iOS swipe back gesture is canceled', (tester) async {
      final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: TargetPlatform.iOS),
          child: env.testWidget,
        ),
      );
      env.pushRoute('b', 500);
      await tester.pumpAndSettle();
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);

      // Start a swipe back gesture
      final pointerLocation = Offset(5, testScreenSize.height - 250);
      final gesture = await tester.startGesture(pointerLocation);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(env.navigatorKey.currentState!.userGestureInProgress, isTrue);

      final sheetTopHistory = <double>[];
      // Move the finger toward the right side of the screen.
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);

      expect(sheetTopHistory, isMonotonicallyIncreasing);
      sheetTopHistory.clear();

      // Cancel the swipe back gesture.
      await gesture.up();
      // Then a forward transition should be performed.
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pumpAndSettle();

      expect(sheetTopHistory, isMonotonicallyDecreasing);
      expect(find.byKey(Key('a')), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
    });

    testWidgets(
      'When Android predictive back gesture is performed',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
        await tester.pumpWidget(env.testWidget);
        env.pushRoute('b', 500);
        await tester.pumpAndSettle();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.startAndroidBackGesture(touchOffset: [5.0, 300]);
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.updateAndroidBackGestureProgress(
          x: 100.0,
          y: 300,
          progress: 0.3,
        );
        await tester.pump();
        expect(
          env.getSheetRect(tester).top,
          testScreenSize.height - 500,
          reason:
              'Sheet position should not change while gesture is in progress.',
        );

        await tester.updateAndroidBackGestureProgress(
          x: 200.0,
          y: 300,
          progress: 0.6,
        );
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        final sheetTopHistory = <double>[];
        await tester.commitAndroidBackGesture();
        await tester.pump();
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pump(Duration(milliseconds: 50));
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pump(Duration(milliseconds: 50));
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pump(Duration(milliseconds: 50));
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pump(Duration(milliseconds: 50));
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pumpAndSettle();

        expect(find.byKey(Key('a')), findsOneWidget);
        expect(find.byKey(Key('b')), findsNothing);
        expect(sheetTopHistory, isMonotonicallyIncreasing);
        expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      },
    );

    testWidgets(
      'When Android predictive back gesture is canceled',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        final env = boilerplate(initialRoute: 'a', initialRouteHeight: 300);
        await tester.pumpWidget(env.testWidget);
        env.pushRoute('b', 500);
        await tester.pumpAndSettle();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.startAndroidBackGesture(touchOffset: [5.0, 300]);
        await tester.pump();

        await tester.updateAndroidBackGestureProgress(
          x: 100.0,
          y: 300,
          progress: 0.3,
        );
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.cancelAndroidBackGesture();
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.pump(Duration(milliseconds: 100));
        expect(
          env.getSheetRect(tester).top,
          testScreenSize.height - 500,
          reason:
              'Sheet is already at the target position, so it should not '
              'move while the route pop transition is running.',
        );

        await tester.pumpAndSettle();
        expect(find.byKey(Key('a')), findsNothing);
        expect(find.byKey(Key('b')), findsOneWidget);
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      },
    );

    testWidgets(
      'Should use the same curve for offset and size transition animations',
      (tester) async {
        const nonLinearCurve = Curves.easeIn;
        final env = boilerplate(
          initialRoute: 'a',
          initialRouteHeight: 300,
          offsetInterpolationCurve: nonLinearCurve,
        );
        await tester.pumpWidget(env.testWidget);
        env.pushRoute('b', 500);

        Rect rectAt(double t) => Rect.lerp(
          Rect.fromLTWH(0, 300, 800, 300),
          Rect.fromLTWH(0, 100, 800, 500),
          nonLinearCurve.transform(t),
        )!;

        await tester.pump();
        expect(env.getSheetRect(tester), rectAt(0));
        await tester.pump(Duration(milliseconds: 75));
        expect(env.getSheetRect(tester), rectAt(0.25));
        await tester.pump(Duration(milliseconds: 75));
        expect(env.getSheetRect(tester), rectAt(0.5));
        await tester.pump(Duration(milliseconds: 75));
        expect(env.getSheetRect(tester), rectAt(0.75));
        await tester.pump(Duration(milliseconds: 75));
        expect(env.getSheetRect(tester), rectAt(1));
        await tester.pumpAndSettle();
        expect(env.getSheetRect(tester), rectAt(1));
      },
    );
  });

  group('PagedSheet transition test with Pages API', () {
    ({
      Widget testWidget,
      GlobalKey<NavigatorState> navigatorKey,
      ValueSetter<List<Page<dynamic>>> setPages,
      Rect Function(WidgetTester) getSheetRect,
    })
    boilerplate({required List<Page<dynamic>> initialPages}) {
      const sheetKey = Key('sheet');
      final navigatorKey = GlobalKey<NavigatorState>();
      final statefulKey =
          GlobalKey<TestStatefulWidgetState<List<Page<dynamic>>>>();
      final testWidget = Directionality(
        textDirection: TextDirection.ltr,
        child: SheetViewport(
          child: PagedSheet(
            key: sheetKey,
            transitionCurve: Curves.linear,
            physics: const ClampingSheetPhysics(),
            navigator: TestStatefulWidget(
              key: statefulKey,
              initialState: initialPages,
              builder: (context, pages) {
                return Navigator(
                  key: navigatorKey,
                  onDidRemovePage: (_) {},
                  pages: pages,
                );
              },
            ),
          ),
        ),
      );

      return (
        testWidget: testWidget,
        navigatorKey: navigatorKey,
        setPages: (pages) {
          statefulKey.currentState!.state = pages;
        },
        getSheetRect: (tester) {
          return tester.getRect(find.byKey(sheetKey));
        },
      );
    }

    Page<dynamic> createPage({
      required String name,
      required double height,
      Duration transitionDuration = const Duration(milliseconds: 300),
    }) {
      return PagedSheetPage(
        name: name,
        key: ValueKey('Page($name)'),
        transitionDuration: transitionDuration,
        child: _TestPage(key: Key(name), height: height),
      );
    }

    testWidgets('On initial build', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final env = boilerplate(initialPages: [pageA]);
      await tester.pumpWidget(env.testWidget);
      expect(find.byKey(Key('a')), findsOneWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);
    });

    testWidgets('On initial build with multiple routes', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final pageB = createPage(name: 'b', height: 500);
      final pageC = createPage(name: 'c', height: 200);
      final env = boilerplate(initialPages: [pageA, pageB, pageC]);
      await tester.pumpWidget(env.testWidget);
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')).hitTestable(), findsNothing);
      expect(find.byKey(Key('c')), findsOneWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);
    });

    testWidgets('When pushing a route', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final env = boilerplate(initialPages: [pageA]);
      await tester.pumpWidget(env.testWidget);

      final pageB = createPage(name: 'b', height: 500);
      env.setPages([pageA, pageB]);

      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 350);
      expect(env.getSheetRect(tester).height, 350);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 400);
      expect(env.getSheetRect(tester).height, 400);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 450);
      expect(env.getSheetRect(tester).height, 450);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
    });

    testWidgets('When pushing a route without animation', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final env = boilerplate(initialPages: [pageA]);
      await tester.pumpWidget(env.testWidget);

      final pageB = createPage(
        name: 'b',
        height: 500,
        transitionDuration: Duration.zero,
      );
      env.setPages([pageA, pageB]);

      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
    });

    testWidgets('When pushing multiple routes simultaneously', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final env = boilerplate(initialPages: [pageA]);
      await tester.pumpWidget(env.testWidget);

      final pageB = createPage(name: 'b', height: 500);
      final pageC = createPage(name: 'c', height: 200);
      env.setPages([pageA, pageB, pageC]);

      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 275);
      expect(env.getSheetRect(tester).height, 275);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 250);
      expect(env.getSheetRect(tester).height, 250);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 225);
      expect(env.getSheetRect(tester).height, 225);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);

      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')).hitTestable(), findsNothing);
      expect(find.byKey(Key('c')), findsOneWidget);
    });

    testWidgets('When popping a route', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final pageB = createPage(name: 'b', height: 500);
      final env = boilerplate(initialPages: [pageA, pageB]);
      await tester.pumpWidget(env.testWidget);
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);

      env.setPages([pageA]);
      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 450);
      expect(env.getSheetRect(tester).height, 450);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 400);
      expect(env.getSheetRect(tester).height, 400);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 350);
      expect(env.getSheetRect(tester).height, 350);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      expect(find.byKey(Key('a')), findsOneWidget);
      expect(find.byKey(Key('b')), findsNothing);
    });

    testWidgets('When popping a route without animation', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final pageB = createPage(
        name: 'b',
        height: 500,
        transitionDuration: Duration.zero,
      );
      final env = boilerplate(initialPages: [pageA, pageB]);
      await tester.pumpWidget(env.testWidget);
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      env.setPages([pageA]);
      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      expect(find.byKey(Key('a')), findsOneWidget);
      expect(find.byKey(Key('b')), findsNothing);
    });

    testWidgets('When popping multiple routes simultaneously', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final pageB = createPage(name: 'b', height: 500);
      final pageC = createPage(name: 'c', height: 200);
      final env = boilerplate(initialPages: [pageA, pageB, pageC]);
      await tester.pumpWidget(env.testWidget);
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')).hitTestable(), findsNothing);
      expect(find.byKey(Key('c')), findsOneWidget);

      env.setPages([pageA]);
      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 225);
      expect(env.getSheetRect(tester).height, 225);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 250);
      expect(env.getSheetRect(tester).height, 250);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 275);
      expect(env.getSheetRect(tester).height, 275);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      expect(find.byKey(Key('a')), findsOneWidget);
      expect(find.byKey(Key('b')), findsNothing);
      expect(find.byKey(Key('c')), findsNothing);
    });

    testWidgets('When replacing a root route', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final env = boilerplate(initialPages: [pageA]);
      await tester.pumpWidget(env.testWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      final pageB = createPage(name: 'b', height: 500);
      env.setPages([pageB]);

      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      expect(env.getSheetRect(tester).height, 300);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 350);
      expect(env.getSheetRect(tester).height, 350);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 400);
      expect(env.getSheetRect(tester).height, 400);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 450);
      expect(env.getSheetRect(tester).height, 450);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      expect(find.byKey(Key('a')), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
    });

    testWidgets('When replacing the entire page stack', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final pageB = createPage(name: 'b', height: 500);
      final env = boilerplate(initialPages: [pageA, pageB]);
      await tester.pumpWidget(env.testWidget);

      final pageC = createPage(name: 'c', height: 200);
      env.setPages([pageC]);
      await tester.pump();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      expect(env.getSheetRect(tester).height, 500);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 425);
      expect(env.getSheetRect(tester).height, 425);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 350);
      expect(env.getSheetRect(tester).height, 350);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 275);
      expect(env.getSheetRect(tester).height, 275);

      await tester.pump(Duration(milliseconds: 75));
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);

      await tester.pumpAndSettle();
      expect(env.getSheetRect(tester).top, testScreenSize.height - 200);
      expect(env.getSheetRect(tester).height, 200);

      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')).hitTestable(), findsNothing);
      expect(find.byKey(Key('c')), findsOneWidget);
    });

    testWidgets('When iOS swipe back gesture is performed', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final pageB = createPage(name: 'b', height: 500);
      final env = boilerplate(initialPages: [pageA, pageB]);
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: TargetPlatform.iOS),
          child: env.testWidget,
        ),
      );
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

      // Start a swipe back gesture
      final pointerLocation = Offset(5, testScreenSize.height - 250);
      final gesture = await tester.startGesture(pointerLocation);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(env.navigatorKey.currentState!.userGestureInProgress, isTrue);

      final sheetTopHistory = <double>[];
      // Move the finger toward the right side of the screen.
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(200, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      // End the swipe back gesture.
      await gesture.up();
      // Then a backward transition should be performed.
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(find.byKey(Key('a')), findsOneWidget);
      expect(find.byKey(Key('b')), findsNothing);
      expect(sheetTopHistory, isMonotonicallyIncreasing);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
    });

    testWidgets('When iOS swipe back gesture is canceled', (tester) async {
      final pageA = createPage(name: 'a', height: 300);
      final pageB = createPage(name: 'b', height: 500);
      final env = boilerplate(initialPages: [pageA, pageB]);
      await tester.pumpWidget(
        Theme(
          data: ThemeData(platform: TargetPlatform.iOS),
          child: env.testWidget,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(Key('a')).hitTestable(), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);

      // Start a swipe back gesture
      final pointerLocation = Offset(5, testScreenSize.height - 250);
      final gesture = await tester.startGesture(pointerLocation);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(env.navigatorKey.currentState!.userGestureInProgress, isTrue);

      final sheetTopHistory = <double>[];
      // Move the finger toward the right side of the screen.
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await gesture.moveBy(const Offset(50, 0));
      await tester.pumpAndSettle();
      sheetTopHistory.add(env.getSheetRect(tester).top);

      expect(sheetTopHistory, isMonotonicallyIncreasing);
      sheetTopHistory.clear();

      // Cancel the swipe back gesture.
      await gesture.up();
      // Then a forward transition should be performed.
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pump(Duration(milliseconds: 50));
      sheetTopHistory.add(env.getSheetRect(tester).top);
      await tester.pumpAndSettle();

      expect(sheetTopHistory, isMonotonicallyDecreasing);
      expect(find.byKey(Key('a')), findsNothing);
      expect(find.byKey(Key('b')), findsOneWidget);
      expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
    });

    testWidgets(
      'When Android predictive back gesture is performed',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        final pageA = createPage(name: 'a', height: 300);
        final pageB = createPage(name: 'b', height: 500);
        final env = boilerplate(initialPages: [pageA, pageB]);
        await tester.pumpWidget(env.testWidget);
        await tester.pumpAndSettle();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.startAndroidBackGesture(touchOffset: [5.0, 300]);
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.updateAndroidBackGestureProgress(
          x: 100.0,
          y: 300,
          progress: 0.3,
        );
        await tester.pump();
        expect(
          env.getSheetRect(tester).top,
          testScreenSize.height - 500,
          reason:
              'Sheet position should not change while gesture is in progress.',
        );

        await tester.updateAndroidBackGestureProgress(
          x: 200.0,
          y: 300,
          progress: 0.6,
        );
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        final sheetTopHistory = <double>[];
        await tester.commitAndroidBackGesture();
        await tester.pump();
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pump(Duration(milliseconds: 50));
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pump(Duration(milliseconds: 50));
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pump(Duration(milliseconds: 50));
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pump(Duration(milliseconds: 50));
        sheetTopHistory.add(env.getSheetRect(tester).top);
        await tester.pumpAndSettle();

        expect(find.byKey(Key('a')), findsOneWidget);
        expect(find.byKey(Key('b')), findsNothing);
        expect(sheetTopHistory, isMonotonicallyIncreasing);
        expect(env.getSheetRect(tester).top, testScreenSize.height - 300);
      },
    );

    testWidgets(
      'When Android predictive back gesture is canceled',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        final pageA = createPage(name: 'a', height: 300);
        final pageB = createPage(name: 'b', height: 500);
        final env = boilerplate(initialPages: [pageA, pageB]);
        await tester.pumpWidget(env.testWidget);
        await tester.pumpAndSettle();
        expect(find.byKey(Key('a')).hitTestable(), findsNothing);
        expect(find.byKey(Key('b')), findsOneWidget);
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.startAndroidBackGesture(touchOffset: [5.0, 300]);
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.updateAndroidBackGestureProgress(
          x: 100.0,
          y: testScreenSize.height - 250,
          progress: 0.3,
        );
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.cancelAndroidBackGesture();
        await tester.pump();
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);

        await tester.pump(Duration(milliseconds: 100));
        expect(
          env.getSheetRect(tester).top,
          testScreenSize.height - 500,
          reason:
              'Sheet is already at the target position, so it should not '
              'move while the route pop transition is running.',
        );

        await tester.pumpAndSettle();
        expect(find.byKey(Key('a')), findsNothing);
        expect(find.byKey(Key('b')), findsOneWidget);
        expect(env.getSheetRect(tester).top, testScreenSize.height - 500);
      },
    );
  });

  group('PagedSheetRouteTheme Inheritance Test', () {
    ({
      Widget testWidget,
      ValueGetter<NavigatorState> getNavigator,
    })
    boilerplate({
      required ValueGetter<Route<dynamic>> initialRoute,
    }) {
      final navigatorKey = GlobalKey<NavigatorState>();
      final testWidget = Directionality(
        textDirection: TextDirection.ltr,
        child: SheetViewport(
          child: PagedSheet(
            key: Key('sheet'),
            navigator: Navigator(
              key: navigatorKey,
              onGenerateRoute: (_) => initialRoute(),
            ),
          ),
        ),
      );

      return (
        testWidget: testWidget,
        getNavigator: () => navigatorKey.currentState!,
      );
    }

    PagedSheetRoute<dynamic> createRoute({
      Key? contentKey,
      SheetOffset? initialOffset,
      SheetSnapGrid? snapGrid,
      SheetScrollConfiguration? scrollConfiguration,
      SheetDragConfiguration? dragConfiguration,
      Duration? transitionDuration,
      RouteTransitionsBuilder? transitionsBuilder,
      double height = 300,
      bool isScrollable = false,
    }) {
      return PagedSheetRoute(
        initialOffset: initialOffset,
        snapGrid: snapGrid,
        scrollConfiguration: scrollConfiguration,
        dragConfiguration: dragConfiguration,
        transitionDuration: transitionDuration,
        transitionsBuilder: transitionsBuilder,
        builder: (_) => _TestPage(
          key: contentKey,
          height: height,
          isScrollable: isScrollable,
        ),
      );
    }

    testWidgets(
      'Route inherits dragConfiguration from theme',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(100), SheetOffset(1)],
            ),
            dragConfiguration: null,
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              dragConfiguration: SheetDragConfiguration.disabled,
            ),
            child: env.testWidget,
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.fling(find.byId('sheet'), Offset(0, 50), 1000);
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byId('sheet')).top, 300);
      },
    );

    testWidgets(
      'Per-route dragConfiguration overrides theme',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(100), SheetOffset(1)],
            ),
            dragConfiguration: SheetDragConfiguration(),
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              dragConfiguration: SheetDragConfiguration.disabled,
            ),
            child: env.testWidget,
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.fling(find.byId('sheet'), Offset(0, 50), 1000);
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byId('sheet')).top, 500);
      },
    );

    testWidgets(
      'Route inherits scrollConfiguration from theme when not specified',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            contentKey: Key('page'),
            isScrollable: true,
            height: 300,
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(100), SheetOffset(1)],
            ),
            scrollConfiguration: null,
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              scrollConfiguration: SheetScrollConfiguration.disabled,
            ),
            child: env.testWidget,
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.fling(find.byId('page'), Offset(0, 200), 1000);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          300,
          reason: 'Scroll-sheet integration should be disabled (from theme)',
        );
      },
    );

    testWidgets(
      'Route that explicitly disables scroll overrides inherited config',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            contentKey: Key('page'),
            isScrollable: true,
            height: 300,
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(100), SheetOffset(1)],
            ),
            scrollConfiguration: SheetScrollConfiguration(),
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              scrollConfiguration: SheetScrollConfiguration.disabled,
            ),
            child: env.testWidget,
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.fling(find.byId('page'), Offset(0, 200), 1000);
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byId('sheet')).top, 500);
      },
    );

    testWidgets(
      'Route inherits snapGrid from theme when not specified',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            height: 300,
            snapGrid: null,
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              snapGrid: SheetSnapGrid(
                snaps: [SheetOffset.absolute(100), SheetOffset(1)],
              ),
            ),
            child: env.testWidget,
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.fling(find.byId('sheet'), Offset(0, 50), 500);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          500,
          reason: 'Should snap to the lower snap point from theme',
        );
      },
    );

    testWidgets(
      'Route overrides snapGrid from theme',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            height: 300,
            snapGrid: SheetSnapGrid(
              snaps: [SheetOffset.absolute(200), SheetOffset(1)],
            ),
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              snapGrid: SheetSnapGrid(
                snaps: [SheetOffset.absolute(100), SheetOffset(1)],
              ),
            ),
            child: env.testWidget,
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 300);

        await tester.fling(find.byId('sheet'), Offset(0, 50), 500);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byId('sheet')).top,
          400,
          reason: 'Route override snap (absolute 200) should be used',
        );
      },
    );

    testWidgets(
      'Route inherits initialOffset from theme when not specified',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            height: 300,
            initialOffset: null,
            snapGrid: SheetSnapGrid.stepless(),
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              initialOffset: SheetOffset(0.5),
              snapGrid: SheetSnapGrid.stepless(),
            ),
            child: env.testWidget,
          ),
        );
        expect(
          tester.getRect(find.byId('sheet')).top,
          450,
          reason: 'Should be half-expanded (600 - 300*0.5 = 450)',
        );
      },
    );

    testWidgets(
      'Route overrides initialOffset from theme',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            height: 300,
            initialOffset: SheetOffset(0.8),
            snapGrid: SheetSnapGrid.stepless(),
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              initialOffset: SheetOffset(0.5),
              snapGrid: SheetSnapGrid.stepless(),
            ),
            child: env.testWidget,
          ),
        );
        expect(tester.getRect(find.byId('sheet')).top, 360);
      },
    );

    testWidgets(
      'Route inherits transitionDuration from theme when not specified',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(contentKey: Key('a'), height: 300),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              transitionDuration: Duration(seconds: 1),
            ),
            child: env.testWidget,
          ),
        );

        final routeB = createRoute(
          contentKey: Key('b'),
          height: 400,
          transitionDuration: null,
        );
        env.getNavigator().push(routeB);
        await tester.pump();
        await tester.pump(Duration(milliseconds: 800));
        expect(routeB.animation!.isCompleted, isFalse);

        await tester.pump(Duration(milliseconds: 201));
        expect(routeB.animation!.isCompleted, isTrue);
      },
    );

    testWidgets(
      'Route overrides transitionDuration from theme',
      (tester) async {
        final env = boilerplate(
          initialRoute: () => createRoute(
            contentKey: Key('a'),
            height: 300,
          ),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              transitionDuration: Duration(seconds: 1),
            ),
            child: env.testWidget,
          ),
        );

        final routeB = createRoute(
          contentKey: Key('b'),
          height: 400,
          initialOffset: null,
          snapGrid: null,
          scrollConfiguration: null,
          dragConfiguration: null,
          transitionDuration: Duration(milliseconds: 100),
          transitionsBuilder: null,
        );
        env.getNavigator().push(routeB);
        await tester.pump();

        await tester.pump(Duration(milliseconds: 110));
        expect(routeB.animation!.isCompleted, isTrue);
      },
    );

    testWidgets(
      'Route inherits transitionsBuilder from theme when not specified',
      (tester) async {
        const themeTransitionKey = Key('theme-transition');
        final env = boilerplate(
          initialRoute: () => createRoute(contentKey: Key('a'), height: 300),
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              transitionsBuilder: (context, animation, _, child) {
                final route = ModalRoute.of(context)!;
                return Opacity(
                  key: route.isFirst ? null : themeTransitionKey,
                  opacity: animation.value,
                  child: child,
                );
              },
            ),
            child: env.testWidget,
          ),
        );

        env.getNavigator().push(
          createRoute(
            contentKey: Key('b'),
            height: 400,
            transitionDuration: Duration(milliseconds: 300),
            transitionsBuilder: null,
          ),
        );
        await tester.pump();
        await tester.pump(Duration(milliseconds: 150));
        expect(find.byKey(themeTransitionKey), findsWidgets);
      },
    );

    testWidgets(
      'Route overrides transitionsBuilder from theme',
      (tester) async {
        const themeTransitionKey = Key('theme-transition');
        const routeTransitionKey = Key('route-transition');
        final env = boilerplate(
          initialRoute: () => createRoute(contentKey: Key('a'), height: 300),
        );

        final routeB = createRoute(
          contentKey: Key('b'),
          height: 400,
          transitionDuration: Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, _, child) {
            final route = ModalRoute.of(context)!;
            return RotationTransition(
              key: route.isFirst ? null : routeTransitionKey,
              turns: animation,
              child: child,
            );
          },
        );

        await tester.pumpWidget(
          PagedSheetRouteTheme(
            data: PagedSheetRouteThemeData(
              transitionsBuilder: (context, animation, _, child) {
                final route = ModalRoute.of(context)!;
                return Opacity(
                  key: route.isFirst ? null : themeTransitionKey,
                  opacity: animation.value,
                  child: child,
                );
              },
            ),
            child: env.testWidget,
          ),
        );
        env.getNavigator().push(routeB);

        await tester.pump();
        await tester.pump(Duration(milliseconds: 150));
        expect(find.byKey(routeTransitionKey), findsWidgets);
        expect(find.byKey(themeTransitionKey), findsNothing);
      },
    );
  });

  group('PagedSheet default transition background', () {
    ({
      Widget testWidget,
      ValueGetter<NavigatorState> getNavigator,
    })
    boilerplate({RouteTransitionsBuilder? transitionsBuilder}) {
      final navigatorKey = GlobalKey<NavigatorState>();
      final testWidget = PagedSheetRouteTheme(
        data: PagedSheetRouteThemeData(transitionsBuilder: transitionsBuilder),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SheetViewport(
            child: PagedSheet(
              navigator: Navigator(
                key: navigatorKey,
                onGenerateRoute: (_) {
                  return PagedSheetRoute(
                    builder: (_) => _TestPage(key: Key('a'), height: 300),
                  );
                },
              ),
            ),
          ),
        ),
      );

      return (
        testWidget: testWidget,
        getNavigator: () => navigatorKey.currentState!,
      );
    }

    List<Color> backgroundColorsOf(WidgetTester tester, String pageId) {
      return tester
          .widgetList<ColoredBox>(
            find.ancestor(
              of: find.byId(pageId),
              matching: find.byType(ColoredBox),
            ),
          )
          .map((box) => box.color)
          .toList();
    }

    testWidgets(
      'Android transition does not fade through the surface color',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        final env = boilerplate();
        await tester.pumpWidget(env.testWidget);

        env.getNavigator().push(
          PagedSheetRoute<void>(
            transitionDuration: Duration(milliseconds: 300),
            builder: (_) => _TestPage(key: Key('b'), height: 500),
          ),
        );
        await tester.pump();
        await tester.pump(Duration(milliseconds: 150));
        expect(backgroundColorsOf(tester, 'a'), isNotEmpty);
        expect(
          backgroundColorsOf(tester, 'a'),
          everyElement(Colors.transparent),
        );

        await tester.pumpAndSettle();
        env.getNavigator().pop();
        await tester.pump();
        await tester.pump(Duration(milliseconds: 150));
        expect(backgroundColorsOf(tester, 'b'), isNotEmpty);
        expect(
          backgroundColorsOf(tester, 'b'),
          everyElement(Colors.transparent),
        );
      },
    );

    testWidgets(
      'Custom transitionsBuilder still controls the background color',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        final env = boilerplate(
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return const FadeForwardsPageTransitionsBuilder(
              backgroundColor: Colors.red,
            ).buildTransitions(
              ModalRoute.of(context)! as PageRoute<dynamic>,
              context,
              animation,
              secondaryAnimation,
              child,
            );
          },
        );
        await tester.pumpWidget(env.testWidget);

        env.getNavigator().push(
          PagedSheetRoute<void>(
            transitionDuration: Duration(milliseconds: 300),
            builder: (_) => _TestPage(key: Key('b'), height: 500),
          ),
        );
        await tester.pump();
        await tester.pump(Duration(milliseconds: 150));
        expect(backgroundColorsOf(tester, 'a'), contains(Colors.red));
      },
    );
  });

  group('Regression test', () {
    // https://github.com/fujidaiti/smooth_sheets/issues/309
    testWidgets(
      'Unstable route transition when pop a route during snapping animation',
      (tester) async {
        final controller = SheetController();
        final navigatorKey = GlobalKey<NavigatorState>();
        const sheetKey = Key('sheet');
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SheetViewport(
              child: PagedSheet(
                key: sheetKey,
                controller: controller,
                navigator: Navigator(
                  key: navigatorKey,
                  onGenerateRoute: (_) {
                    return PagedSheetRoute(
                      builder: (_) => _TestPage(key: Key('a'), height: 300),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        navigatorKey.currentState!.push(
          PagedSheetRoute<void>(
            snapGrid: SheetSnapGrid(
              minFlingSpeed: 50,
              snaps: [SheetOffset(0.5), SheetOffset(1)],
            ),
            builder: (_) => _TestPage(key: Key('b'), height: 600),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.byId('b'), findsOneWidget);
        expect(tester.getRect(find.byId('b')).top, 0);

        final offsetHistory = <double>[];
        controller.addListener(() {
          offsetHistory.add(controller.value!);
        });

        await tester.fling(find.byId('b'), Offset(0, 100), 200);
        await tester.pump(Duration(milliseconds: 500));
        final sheetTopBeforePop = tester.getRect(find.byId('b')).top;
        expect(
          sheetTopBeforePop,
          allOf(greaterThan(0), lessThan(300)),
          reason: 'The sheet is in the middle of the snapping animation',
        );

        navigatorKey.currentState!.pop();
        await tester.pump();
        expect(
          tester.getRect(find.byId('b')).top,
          sheetTopBeforePop,
          reason: 'The sheet position should be preserved',
        );

        await tester.pumpAndSettle();
        expect(offsetHistory, isMonotonicallyDecreasing);
      },
    );

    // https://github.com/fujidaiti/smooth_sheets/issues/305
    testWidgets(
      'Sheet cannot be dragged when the drag starts at shared top/bottom bar '
      'built in PagedSheet.builder',
      (tester) async {
        final controller = SheetController();
        final navigatorKey = GlobalKey<NavigatorState>();
        const topBarKey = Key('topBar');
        const bottomBarKey = Key('bottomBar');
        const pageKey = Key('page');

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SheetViewport(
              child: PagedSheet(
                controller: controller,
                builder: (context, child) {
                  return SheetContentScaffold(
                    extendBodyBehindTopBar: true,
                    extendBodyBehindBottomBar: true,
                    topBar: Container(
                      key: topBarKey,
                      height: 50,
                      color: Colors.blue,
                    ),
                    body: child,
                    bottomBar: Container(
                      key: bottomBarKey,
                      height: 50,
                      color: Colors.green,
                    ),
                  );
                },
                navigator: Navigator(
                  key: navigatorKey,
                  onGenerateRoute: (_) {
                    return PagedSheetRoute(
                      snapGrid: SheetSnapGrid.stepless(),
                      builder: (_) => _TestPage(key: pageKey, height: 300),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(controller.value, 300);

        // Drag from top bar
        final initialOffsetBeforeTopDrag = controller.value!;
        await tester.drag(find.byKey(topBarKey), const Offset(0, 50));
        await tester.pumpAndSettle();
        expect(controller.value, lessThan(initialOffsetBeforeTopDrag));

        // Reset to full offset
        unawaited(controller.animateTo(SheetOffset.absolute(300)));
        await tester.pumpAndSettle();
        expect(controller.value, 300);

        // Drag from bottom bar
        final initialOffsetBeforeBottomDrag = controller.value!;
        await tester.drag(find.byKey(bottomBarKey), const Offset(0, 50));
        await tester.pumpAndSettle();
        expect(controller.value, lessThan(initialOffsetBeforeBottomDrag));
      },
    );

    // https://github.com/fujidaiti/smooth_sheets/issues/665
    testWidgets(
      'Sheet offset lags behind the sheet height for one frame '
      'when iOS swipe back gesture starts',
      (tester) async {
        final navigatorKey = GlobalKey<NavigatorState>();
        const sheetKey = Key('sheet');

        await tester.pumpWidget(
          Theme(
            data: ThemeData(platform: TargetPlatform.iOS),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SheetViewport(
                child: PagedSheet(
                  key: sheetKey,
                  navigator: Navigator(
                    key: navigatorKey,
                    onGenerateRoute: (_) {
                      return PagedSheetRoute(
                        builder: (_) => _TestPage(key: Key('a'), height: 300),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        navigatorKey.currentState!.push(
          PagedSheetRoute<void>(
            builder: (_) => _TestPage(key: Key('b'), height: 500),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byKey(sheetKey)).bottom,
          testScreenSize.height,
        );

        // Move the finger by a large distance on each frame, as in a fast
        // swipe, so that the first frame of the transition already makes
        // noticeable progress. If the offset and the height are in sync,
        // the bottom of the sheet stays at the bottom of the screen.
        final sheetBottomHistory = <double>[];
        final gesture = await tester.startGesture(
          Offset(5, testScreenSize.height - 250),
        );
        for (var i = 0; i < 4; i++) {
          await gesture.moveBy(const Offset(40, 0));
          await tester.pump();
          sheetBottomHistory.add(tester.getRect(find.byKey(sheetKey)).bottom);
        }
        expect(navigatorKey.currentState!.userGestureInProgress, isTrue);
        expect(sheetBottomHistory, everyElement(testScreenSize.height));
      },
    );

    // https://github.com/fujidaiti/smooth_sheets/issues/678
    group('Sheet stops responding when the route changes without animation '
        'to one of the same height', () {
      const snapGrid = SheetSnapGrid(
        snaps: [SheetOffset.absolute(200), SheetOffset(1)],
      );

      double getSheetTop(WidgetTester tester) =>
          tester.getRect(find.byType(PagedSheet)).top;

      Widget buildPage(String name, {VoidCallback? onTap}) {
        return GestureDetector(
          onTap: onTap,
          child: _TestPage(key: Key(name), height: 500),
        );
      }

      Future<NavigatorState> pumpImperativeSheet(
        WidgetTester tester, {
        SheetOffset initialOffset = const SheetOffset.absolute(200),
      }) async {
        final navigatorKey = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SheetViewport(
              child: PagedSheet(
                navigator: Navigator(
                  key: navigatorKey,
                  onGenerateRoute: (_) => PagedSheetRoute<void>(
                    initialOffset: initialOffset,
                    snapGrid: snapGrid,
                    builder: (_) => buildPage('a'),
                  ),
                ),
              ),
            ),
          ),
        );
        return navigatorKey.currentState!;
      }

      Future<void> expectResponsive(
        WidgetTester tester, {
        required ValueGetter<int> getTapCount,
      }) async {
        await tester.tapAt(Offset(400, 500));
        await tester.pumpAndSettle();
        expect(getTapCount(), 1);

        await tester.flingFrom(
          Offset(400, 450),
          const Offset(0, 100),
          1000,
        );
        await tester.pumpAndSettle();
        expect(getSheetTop(tester), 400);
      }

      testWidgets('When pushing a route', (tester) async {
        var tapCount = 0;
        final navigator = await pumpImperativeSheet(tester);
        expect(getSheetTop(tester), 400);

        navigator.push(
          PagedSheetRoute<void>(
            transitionDuration: Duration.zero,
            snapGrid: snapGrid,
            builder: (_) => buildPage('b', onTap: () => tapCount++),
          ),
        );
        // The new offset must be applied in the first frame.
        await tester.pump();
        expect(getSheetTop(tester), 100);
        await tester.pumpAndSettle();
        expect(getSheetTop(tester), 100);
        await expectResponsive(tester, getTapCount: () => tapCount);
      });

      testWidgets('When pushing a route with the same initialOffset', (
        tester,
      ) async {
        var tapCount = 0;
        final navigator = await pumpImperativeSheet(
          tester,
          initialOffset: const SheetOffset(1),
        );
        expect(getSheetTop(tester), 100);

        navigator.push(
          PagedSheetRoute<void>(
            transitionDuration: Duration.zero,
            snapGrid: snapGrid,
            builder: (_) => buildPage('b', onTap: () => tapCount++),
          ),
        );
        await tester.pumpAndSettle();
        expect(getSheetTop(tester), 100);
        await expectResponsive(tester, getTapCount: () => tapCount);
      });

      testWidgets('When replacing a route via Navigator.replace', (
        tester,
      ) async {
        var tapCount = 0;
        final navigator = await pumpImperativeSheet(tester);
        final oldRoute = ModalRoute.of(tester.element(find.byKey(Key('a'))))!;

        navigator.replace(
          oldRoute: oldRoute,
          newRoute: PagedSheetRoute<void>(
            snapGrid: snapGrid,
            builder: (_) => buildPage('b', onTap: () => tapCount++),
          ),
        );
        await tester.pumpAndSettle();
        expect(getSheetTop(tester), 100);
        await expectResponsive(tester, getTapCount: () => tapCount);
      });

      testWidgets('When pushing a page with Pages API', (tester) async {
        var tapCount = 0;
        final pages = ValueNotifier<List<Page<void>>>([
          PagedSheetPage(
            key: const ValueKey('a'),
            initialOffset: const SheetOffset.absolute(200),
            snapGrid: snapGrid,
            child: buildPage('a'),
          ),
        ]);
        addTearDown(pages.dispose);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: SheetViewport(
              child: PagedSheet(
                navigator: ValueListenableBuilder(
                  valueListenable: pages,
                  builder: (_, value, _) =>
                      Navigator(pages: value, onDidRemovePage: (_) {}),
                ),
              ),
            ),
          ),
        );
        expect(getSheetTop(tester), 400);

        pages.value = [
          ...pages.value,
          PagedSheetPage(
            key: const ValueKey('b'),
            transitionDuration: Duration.zero,
            snapGrid: snapGrid,
            child: buildPage('b', onTap: () => tapCount++),
          ),
        ];
        await tester.pumpAndSettle();
        expect(getSheetTop(tester), 100);
        await expectResponsive(tester, getTapCount: () => tapCount);
      });
    });
  });
}

class _TestPage extends StatelessWidget {
  const _TestPage({required this.height, super.key, this.isScrollable = false});

  final double height;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SizedBox.fromSize(
        size: Size.fromHeight(height),
        child: switch (isScrollable) {
          false => null,
          true => ListView.builder(
            itemCount: 50,
            itemBuilder: (context, index) {
              return ListTile(title: Text('Item $index'));
            },
          ),
        },
      ),
    );
  }
}
