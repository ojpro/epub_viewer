/// Direct access to the flutter_inappwebview controller behind an
/// [EpubViewer], for apps that run their own scripts in the viewer page.
///
/// Android, iOS and macOS only: this library doesn't compile for the web.
/// The page's globals (`book`, `rendition`) belong to the package and can
/// change between versions; prefer [EpubController]'s methods where they
/// cover the need.
library;

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'flutter_epub_viewer.dart';
import 'src/platform/epub_web_view_io.dart';

extension EpubControllerInAppWebView on EpubController {
  /// The controller of the attached viewer's WebView, or null before the
  /// viewer has created it.
  InAppWebViewController? get inAppWebViewController =>
      switch (webViewController) {
        IoEpubWebViewController(:final inAppWebViewController) =>
          inAppWebViewController,
        _ => null,
      };
}
