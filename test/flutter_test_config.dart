import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Runs before every test file.
///
/// Tests normally draw each letter as a wide square, which makes text far wider
/// than it is on a phone. Loading the real fonts makes the overflow and
/// contrast tests meaningful.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  for (final family in ['Jost', 'PlusJakartaSans']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
  await testMain();
}
