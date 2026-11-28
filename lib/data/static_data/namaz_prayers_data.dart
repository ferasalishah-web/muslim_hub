import 'dart:convert';
import 'package:muslim_hub/data/models/namaz_prayer.dart';
import 'package:muslim_hub/data/raw/namaz_prayers_raw.dart';
import 'package:muslim_hub/data/raw/wudu_steps_raw.dart';

List<NamazPrayer> _prayers = [];
List<WuduStep> _steps = [];

/// Lazily-loaded list of Namaz prayers. Decodes JSON on first access to keep app startup instant.
List<NamazPrayer> get kNamazPrayers {
  if (_prayers.isEmpty) {
    initializeNamazPrayers(namazPrayersJson);
  }
  return _prayers;
}

set kNamazPrayers(List<NamazPrayer> value) {
  _prayers = value;
}

/// Lazily-loaded list of Wudu steps. Decodes JSON on first access.
List<WuduStep> get kWuduSteps {
  if (_steps.isEmpty) {
    initializeWuduSteps(wuduStepsJson);
  }
  return _steps;
}

set kWuduSteps(List<WuduStep> value) {
  _steps = value;
}

void initializeNamazPrayers(String jsonString) {
  final decoded = jsonDecode(jsonString) as List<dynamic>;
  _prayers = decoded
      .map((e) => NamazPrayer.fromJson(e as Map<String, dynamic>))
      .toList();
}

void initializeWuduSteps(String jsonString) {
  final decoded = jsonDecode(jsonString) as List<dynamic>;
  _steps = decoded
      .map((e) => WuduStep.fromJson(e as Map<String, dynamic>))
      .toList();
}

NamazPrayer? getNamazById(String id) {
  try {
    return kNamazPrayers.firstWhere((p) => p.id == id);
  } catch (e) {
    return null;
  }
}
