import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/level.dart';
import '../core/progress.dart';
import 'feedback.dart';

/// Shared app services, available to every screen.
class AppScope extends InheritedNotifier<Progress> {
  const AppScope({
    super.key,
    required Progress progress,
    required this.feedback,
    required this.gameIds,
    required super.child,
  }) : super(notifier: progress);
  final Feedbacker feedback;

  /// Registry order, which the daily pick indexes into.
  final List<String> gameIds;
  Progress get progress => notifier!;

  static AppScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!;
}

bool reducedMotionOf(BuildContext context) =>
    AppScope.of(context).progress.reducedMotion ||
    MediaQuery.of(context).disableAnimations;

Future<GamePack> loadPack(String id, [AssetBundle? bundle]) async =>
    GamePack.fromJson(
      jsonDecode(
        await (bundle ?? rootBundle).loadString('assets/levels/$id.json'),
      ) as Map<String, dynamic>,
    );
