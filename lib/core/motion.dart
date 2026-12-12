import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

bool reduceMotionOf(BuildContext context) {
  try {
    final state = context.watch<AppState>();
    return state.reduceMotion || MediaQuery.of(context).disableAnimations;
  } on ProviderNotFoundException {
    return MediaQuery.of(context).disableAnimations;
  }
}

Duration d(BuildContext context, Duration normal) =>
    reduceMotionOf(context) ? Duration.zero : normal;

class Motion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 450);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve pop = Curves.easeOutBack;
}

extension MotionEntrance on Widget {
  Widget entrance(BuildContext context, {int index = 0}) {
    if (reduceMotionOf(context)) return this;

    return animate()
        .fadeIn(
          duration: Motion.medium,
          delay: Duration(milliseconds: index * 60),
          curve: Motion.enter,
        )
        .slideY(
          begin: 0.06,
          duration: Motion.medium,
          delay: Duration(milliseconds: index * 60),
          curve: Motion.enter,
        );
  }
}
