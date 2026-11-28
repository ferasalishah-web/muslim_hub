// Master compiled Hisn al-Muslim dataset (325 authentic Duas)
import 'package:muslim_hub/data/models/dua_item.dart';
import 'package:muslim_hub/data/raw/duas_data_part1.dart';
import 'package:muslim_hub/data/raw/duas_data_part2.dart';
import 'package:muslim_hub/data/raw/duas_data_part3.dart';

final List<DuaItem> kHisnDuas = [
  ...kDuasPart1,
  ...kDuasPart2,
  ...kDuasPart3,
];
