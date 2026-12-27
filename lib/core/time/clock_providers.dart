import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Injectable clock so date-dependent screens can be tested deterministically.
final currentInstantProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);
