import 'package:flutter_test/flutter_test.dart';

import 'browser_storage_checks.dart';

void main() {
  test('Chrome SQLite model persistence and rollover', verifyBrowserStorage);
}
