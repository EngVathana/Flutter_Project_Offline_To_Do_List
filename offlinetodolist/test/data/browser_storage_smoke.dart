import 'package:flutter/foundation.dart' show debugPrint;

import 'browser_storage_checks.dart';

// Browser entry point for Flutter SDKs with Windows Chrome test-runner path bugs.
Future<void> main() async {
  await verifyBrowserStorage();
  debugPrint('BROWSER_STORAGE_SMOKE_PASSED');
}
