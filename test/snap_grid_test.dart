import 'package:flutter/rendering.dart';
import 'package:smooth_sheets/src/model.dart';
import 'package:smooth_sheets/src/snap_grid.dart';

import 'flutter_test_config.dart';
import 'src/flutter_test_x.dart';

void main() {
  final testLayout = ImmutableViewportLayout(
    viewportSize: testScreenSize,
    viewportPadding: EdgeInsets.zero,
    contentSize: const Size(800, 500),
    contentMargin: EdgeInsets.zero,
    contentBaseline: 0,
  );

  group('SingleSnapGrid', () {
    test('getSnapOffset: the offset does not affect the result', () {
      var result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getSnapOffset(testLayout, 400, 0);
      expect(result, SheetOffset.absolute(500));

      result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getSnapOffset(testLayout, 600, 0);
      expect(result, SheetOffset.absolute(500));

      result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getSnapOffset(testLayout, 500, 0);
      expect(result, SheetOffset.absolute(500));
    });

    test('getSnapOffset: the velocity does not affect the result', () {
      var result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getSnapOffset(testLayout, 400, 0);
      expect(result, SheetOffset.absolute(500));

      result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getSnapOffset(testLayout, 600, 100);
      expect(result, SheetOffset.absolute(500));

      result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getSnapOffset(testLayout, 500, -100);
      expect(result, SheetOffset.absolute(500));
    });

    test('getSnapOffsetV2: always returns its snap', () {
      final result =
          const SingleSnapGrid(
            snap: SheetOffset(1),
          ).getSnapOffsetV2(
            testLayout,
            500,
            0,
            tieBreakers: [SheetOffset.absolute(500)],
          );
      expect(result, SheetOffset(1));
    });

    test('getBoundaries: min and max offsets are always the same', () {
      var result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getBoundaries(testLayout);
      expect(result, (SheetOffset.absolute(500), SheetOffset.absolute(500)));

      result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 600)));
      expect(result, (SheetOffset.absolute(500), SheetOffset.absolute(500)));

      result = const SingleSnapGrid(
        snap: SheetOffset.absolute(500),
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 500)));
      expect(result, (SheetOffset.absolute(500), SheetOffset.absolute(500)));
    });
  });

  group('SteplessSnapGrid', () {
    const snap = SteplessSnapGrid(
      minOffset: SheetOffset(0),
      maxOffset: SheetOffset(1),
    );

    test('getSnapOffset: returns minOffset when '
        'the current offset is less than minOffset', () {
      final result = snap.getSnapOffset(testLayout, -100, 0);
      expect(result, SheetOffset(0));
    });

    test('getSnapOffset: returns maxOffset '
        'when metrics.offset is greater than maxOffset', () {
      final result = snap.getSnapOffset(testLayout, 600, 0);
      expect(result, SheetOffset(1));
    });

    test('getSnapOffset: returns minOffset when offset is at minOffset', () {
      final result = snap.getSnapOffset(testLayout, 0, 0);
      expect(result, SheetOffset(0));
    });

    test('getSnapOffset: returns maxOffset when offset is at maxOffset', () {
      final result = snap.getSnapOffset(testLayout, 500, 0);
      expect(result, SheetOffset(1));
    });

    test('getSnapOffset: returns an absolute offset relative to baseline '
        'when the current offset is within bounds', () {
      final result = snap.getSnapOffset(testLayout, 250, 0);
      expect(result.resolve(testLayout), 250);
      expect(
        result,
        isA<AbsoluteSheetOffset>().having(
          (it) => it.relativeToBaseline,
          'relativeToBaseline',
          true,
        ),
      );
    });

    test('getSnapOffset: returned offset adapts to layout changes', () {
      final result = snap.getSnapOffset(testLayout, 250, 0);
      // With keyboard (baseline increases by 200), the resolved offset should
      // shift up to maintain the same visible extent: 250 + 200 = 450
      final layoutWithKeyboard = testLayout.copyWith(contentBaseline: 200);
      expect(result.resolve(layoutWithKeyboard), 450);
    });

    test('getSnapOffsetV2: returns the tie-breaker among '
        'overlapping boundaries', () {
      const minOffset = SheetOffset.absolute(500);
      const maxOffset = SheetOffset(1);
      for (final tieBreaker in [minOffset, maxOffset]) {
        final result = const SteplessSnapGrid(
          minOffset: minOffset,
          maxOffset: maxOffset,
        ).getSnapOffsetV2(testLayout, 500, 0, tieBreakers: [tieBreaker]);
        expect(result, tieBreaker);
      }
    });

    test('getSnapOffsetV2: ignores a tie-breaker that is not '
        'a boundary', () {
      final result = const SteplessSnapGrid().getSnapOffsetV2(
        testLayout,
        500,
        0,
        tieBreakers: [SheetOffset.absolute(500)],
      );
      expect(result, SheetOffset(1));
    });

    test('getBoundaries: always returns min and max offsets', () {
      var result = snap.getBoundaries(testLayout);
      expect(result, (SheetOffset(0), SheetOffset(1)));

      result = snap.getBoundaries(
        testLayout.copyWith(contentSize: Size(800, 400)),
      );
      expect(result, (SheetOffset(0), SheetOffset(1)));

      result = snap.getBoundaries(
        testLayout.copyWith(contentSize: Size(800, 600)),
      );
      expect(result, (SheetOffset(0), SheetOffset(1)));
      result = snap.getBoundaries(
        testLayout.copyWith(contentSize: Size(800, 300)),
      );
      expect(result, (SheetOffset(0), SheetOffset(1)));
    });
  });
  group('MultiSnapGrid with single snap offset', () {
    test('getSnapOffset', () {
      var result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getSnapOffset(testLayout, 400, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getSnapOffset(testLayout, 600, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getSnapOffset(testLayout, 400, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getSnapOffset(testLayout, 600, -100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getSnapOffset(testLayout, 500, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getSnapOffset(testLayout, 500, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getSnapOffset(testLayout, 500, -100);
      expect(result, SheetOffset.absolute(500));
    });

    test('getBoundaries', () {
      var result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 400)));
      expect(result, (SheetOffset.absolute(500), SheetOffset.absolute(500)));

      result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 600)));
      expect(result, (SheetOffset.absolute(500), SheetOffset.absolute(500)));

      result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500)],
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 500)));
      expect(result, (SheetOffset.absolute(500), SheetOffset.absolute(500)));
    });
  });

  group('MultiSnapGrid with two snap offsets', () {
    const snaps = [SheetOffset.absolute(0), SheetOffset.absolute(500)];

    test('getSnapOffset: |velocity| < kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, 0);
      expect(result, SheetOffset.absolute(500));
    });

    test('getSnapOffset: velocity > kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, 100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, 100);
      expect(result, SheetOffset.absolute(500));
    });

    test('getSnapOffset: velocity < -kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, -100);
      expect(result, SheetOffset.absolute(500));
    });

    test('getSnapOffset: the order of "snaps" list does not matter', () {
      final result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500), SheetOffset.absolute(0)],
      ).getSnapOffset(testLayout, 100, 0);
      expect(result, SheetOffset.absolute(0));
    });

    test('getSnapOffsetV2: ignores a tie-breaker that is not a snap', () {
      final result =
          const MultiSnapGrid(
            snaps: [SheetOffset.absolute(200), SheetOffset(1)],
          ).getSnapOffsetV2(
            testLayout,
            500,
            0,
            tieBreakers: [SheetOffset.absolute(500)],
          );
      expect(result, SheetOffset(1));
    });

    test('getBoundaries', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 400)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(500)));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 600)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(500)));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 500)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(500)));
    });

    test('getBoundaries: the order of "snaps" list does not matter', () {
      final result = const MultiSnapGrid(
        snaps: [SheetOffset.absolute(500), SheetOffset.absolute(0)],
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 400)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(500)));
    });
  });
  group('MultiSnapGrid with three snap offsets', () {
    const snaps = [
      SheetOffset.absolute(0),
      SheetOffset.absolute(250),
      SheetOffset.absolute(500),
    ];

    test('getSnapOffset: |velocity| < kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 200, 0);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 250, 0);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 300, 0);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, 0);
      expect(result, SheetOffset.absolute(500));
    });

    test('getSnapOffset: velocity > kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, 100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, 100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, 100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 200, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 250, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 300, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, 100);
      expect(result, SheetOffset.absolute(500));
    });

    test('getSnapOffset: velocity < -kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 200, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 250, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 300, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, -100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, -100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, -100);
      expect(result, SheetOffset.absolute(500));
    });

    test('getSnapOffset: the order of "snaps" list does not matter', () {
      final result = const MultiSnapGrid(
        snaps: [
          SheetOffset.absolute(250),
          SheetOffset.absolute(500),
          SheetOffset.absolute(0),
        ],
      ).getSnapOffset(testLayout, 200, 0);
      expect(result, SheetOffset.absolute(250));
    });

    // SheetOffset(1) and SheetOffset.absolute(500) overlap in the testLayout.
    const overlappingSnapGrid = MultiSnapGrid(
      snaps: [
        SheetOffset.absolute(200),
        SheetOffset(1),
        SheetOffset.absolute(500),
      ],
    );

    test(
      'getSnapOffsetV2: returns the tie-breaker among overlapping snaps',
      () {
        for (final tieBreaker in [SheetOffset(1), SheetOffset.absolute(500)]) {
          final result = overlappingSnapGrid.getSnapOffsetV2(
            testLayout,
            500,
            0,
            tieBreakers: [tieBreaker],
          );
          expect(result, tieBreaker);
        }
      },
    );

    test('getSnapOffsetV2: returns the first applicable tie-breaker', () {
      final result = overlappingSnapGrid.getSnapOffsetV2(
        testLayout,
        500,
        0,
        tieBreakers: [
          // Not a snap.
          SheetOffset.proportionalToViewport(500 / testScreenSize.height),
          // Does not overlap the resulting snap.
          SheetOffset.absolute(200),
          SheetOffset(1),
          SheetOffset.absolute(500),
        ],
      );
      expect(result, SheetOffset(1));
    });

    test('getSnapOffsetV2: tolerates rounding errors when comparing snaps', () {
      // 0.55 * 700 is 385.00000000000006 due to a rounding error.
      const snaps = [
        SheetOffset.absolute(50),
        SheetOffset.absolute(385),
        SheetOffset(0.55),
      ];
      for (final tieBreaker in snaps.skip(1)) {
        final result = const MultiSnapGrid(snaps: snaps).getSnapOffsetV2(
          testLayout.copyWith(contentSize: Size(800, 700)),
          385,
          0,
          tieBreakers: [tieBreaker],
        );
        expect(result, tieBreaker);
      }
    });

    test('getSnapOffsetV2: ignores a tie-breaker that does not overlap '
        'the resulting one', () {
      final result = overlappingSnapGrid.getSnapOffsetV2(
        testLayout,
        200,
        0,
        tieBreakers: [SheetOffset(1)],
      );
      expect(result, SheetOffset.absolute(200));
    });

    test('getBoundaries', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 400)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(500)));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 600)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(500)));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 500)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(500)));
    });

    test('getBoundaries: the order of "snaps" list does not matter', () {
      final result = const MultiSnapGrid(
        snaps: [
          SheetOffset.absolute(250),
          SheetOffset.absolute(500),
          SheetOffset.absolute(0),
        ],
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 400)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(500)));
    });
  });

  group('MultiSnapGrid with four snap offsets', () {
    const snaps = [
      SheetOffset.absolute(0),
      SheetOffset.absolute(250),
      SheetOffset.absolute(500),
      SheetOffset.absolute(750),
    ];

    test('getSnapOffset: |velocity| < kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, 0);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 200, 0);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 250, 0);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 300, 0);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, 0);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 700, 0);
      expect(result, SheetOffset.absolute(750));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 750, 0);
      expect(result, SheetOffset.absolute(750));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 800, 0);
      expect(result, SheetOffset.absolute(750));
    });

    test('getSnapOffset: velocity > kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, 100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, 100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, 100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 200, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 250, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 300, 100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, 100);
      expect(result, SheetOffset.absolute(750));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, 100);
      expect(result, SheetOffset.absolute(750));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, 100);
      expect(result, SheetOffset.absolute(750));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 700, 100);
      expect(result, SheetOffset.absolute(750));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 750, 100);
      expect(result, SheetOffset.absolute(750));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 800, 100);
      expect(result, SheetOffset.absolute(750));
    });

    test('getSnapOffset: velocity < -kMinFlingVelocity', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, -100, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 0, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 100, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 200, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 250, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 300, -100);
      expect(result, SheetOffset.absolute(0));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 400, -100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 500, -100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 600, -100);
      expect(result, SheetOffset.absolute(250));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 700, -100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 750, -100);
      expect(result, SheetOffset.absolute(500));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getSnapOffset(testLayout, 800, -100);
      expect(result, SheetOffset.absolute(750));
    });

    test('getBoundaries', () {
      var result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 400)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(750)));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 600)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(750)));

      result = const MultiSnapGrid(
        snaps: snaps,
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 500)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(750)));
    });

    test('getBoundaries: the order of "snaps" list does not matter', () {
      final result = const MultiSnapGrid(
        snaps: [
          SheetOffset.absolute(750),
          SheetOffset.absolute(500),
          SheetOffset.absolute(250),
          SheetOffset.absolute(0),
        ],
      ).getBoundaries(testLayout.copyWith(contentSize: Size(800, 400)));
      expect(result, (SheetOffset.absolute(0), SheetOffset.absolute(750)));
    });
  });
}
