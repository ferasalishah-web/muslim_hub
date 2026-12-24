import 'package:flutter/widgets.dart';

/// True while a Flutter test binding is driving the app.
///
/// Unbounded ambient animations (`AnimationController.repeat()`) never reach
/// an idle state, so `pumpAndSettle` spins until it times out. Ambient loops
/// must therefore stay parked under test. Release and profile builds report
/// `WidgetsFlutterBinding` and animate normally.
bool get isTestBinding =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');