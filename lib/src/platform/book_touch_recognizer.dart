import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Hands a touch that rests on the page to the web view, so text can be
/// selected before Flutter's own gestures take it.
///
/// Except where [isPlatformBackSwipe] says the platform's back gesture
/// starts: a finger rests there for a moment before it moves, and taking it
/// then left the page impossible to swipe away. Taps and scrolling from that
/// strip still reach the web view, which gets every touch nobody else claims.
class BookTouchRecognizer extends LongPressGestureRecognizer {
  BookTouchRecognizer({required this.isPlatformBackSwipe})
    : super(duration: const Duration(milliseconds: 30));

  final bool Function(Offset position) isPlatformBackSwipe;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      !isPlatformBackSwipe(event.position) && super.isPointerAllowed(event);
}

/// Whether a touch at [position] (global) can start iOS's swipe back: the
/// strip Flutter's Cupertino page route listens to, at the side the page
/// came from less any notch.
bool startsBackSwipe(BuildContext context, Offset position) {
  if (defaultTargetPlatform != TargetPlatform.iOS) return false;
  if (!(ModalRoute.of(context)?.popGestureEnabled ?? false)) return false;
  const stripWidth = 20.0;
  final screen = MediaQuery.sizeOf(context).width;
  final padding = MediaQuery.paddingOf(context);
  return switch (Directionality.of(context)) {
    TextDirection.ltr => position.dx < math.max(stripWidth, padding.left),
    TextDirection.rtl =>
      position.dx > screen - math.max(stripWidth, padding.right),
  };
}
