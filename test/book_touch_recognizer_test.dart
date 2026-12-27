import 'package:flutter/material.dart';
import 'package:flutter_epub_viewer/src/platform/book_touch_recognizer.dart';
import 'package:flutter_test/flutter_test.dart';

/// A page whose whole body claims touches the way the viewer's web view does,
/// opened over another one. The test screen is 800 wide.
void main() {
  Future<void> openBook(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) =>
            Directionality(textDirection: direction, child: child!),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Builder(
                  builder: (context) => RawGestureDetector(
                    behavior: HitTestBehavior.opaque,
                    gestures: {
                      BookTouchRecognizer:
                          GestureRecognizerFactoryWithHandlers<
                            BookTouchRecognizer
                          >(
                            () => BookTouchRecognizer(
                              isPlatformBackSwipe: (position) =>
                                  startsBackSwipe(context, position),
                            ),
                            (recognizer) => recognizer.onLongPress = () {},
                          ),
                    },
                    child: const Text('book'),
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// A finger that rests for 100 ms, then drags [by] sideways.
  Future<void> restThenDrag(WidgetTester tester, double from, double by) async {
    final touch = await tester.startGesture(Offset(from, 300));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await touch.moveBy(Offset(by / 10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await touch.up();
    await tester.pumpAndSettle();
  }

  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets('a slow swipe from the left edge goes back', (tester) async {
    await openBook(tester);
    await restThenDrag(tester, 5, 600);
    expect(find.text('book'), findsNothing);
  }, variant: ios);

  testWidgets('the same swipe further in stays the book\'s', (tester) async {
    await openBook(tester);
    await restThenDrag(tester, 40, 600);
    expect(find.text('book'), findsOneWidget);
  }, variant: ios);

  testWidgets('right to left, back starts at the right edge', (tester) async {
    await openBook(tester, direction: TextDirection.rtl);
    await restThenDrag(tester, 5, 600);
    expect(find.text('book'), findsOneWidget);
    await restThenDrag(tester, 795, -600);
    expect(find.text('book'), findsNothing);
  }, variant: ios);

  testWidgets(
    'Android has no such strip: the book takes the touch',
    (tester) async {
      await openBook(tester);
      late BuildContext context;
      context = tester.element(find.text('book'));
      expect(startsBackSwipe(context, const Offset(5, 300)), isFalse);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
