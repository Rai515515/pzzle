import 'dart:convert';
import 'dart:io';

import 'package:pzzle/core/level.dart';

GamePack readPack(String id) => GamePack.fromJson(
  jsonDecode(File('assets/levels/$id.json').readAsStringSync())
      as Map<String, dynamic>,
);
