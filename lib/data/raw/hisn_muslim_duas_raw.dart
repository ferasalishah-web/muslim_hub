// Master compiled Hisn al-Muslim & 40 Quranic Rabbana Duas dataset (100% unique & verified)
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/raw/duas_data_part1.dart';
import 'package:muslim_hub/data/raw/duas_data_part2.dart';
import 'package:muslim_hub/data/raw/duas_data_part3.dart';

final List<DuaItem> kHisnDuas = [
  ...kDuasPart1,
  ...kDuasPart2,
  ...kDuasPart3,
];
