import 'dart:async';

import 'support/sample_product_service.dart';
import 'package:onepress/services/product_service.dart';
import 'package:onepress/ui/model/fashion_model.dart';

/// Runs before every test file: the app reads the built-in sample
/// catalogue instead of Firestore, so tests need no Firebase.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // ignore: invalid_use_of_visible_for_testing_member
  debugProductServiceOverride = SampleProductService();
  // The model's breathing and blinking never settle; tests don't need them.
  FashionModel.idleMotion = false;
  await testMain();
}
