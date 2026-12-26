import 'package:app_medicament/core/firebase/firebase_bootstrap_gate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProviderScope(child: FirebaseBootstrapGate()));
}
