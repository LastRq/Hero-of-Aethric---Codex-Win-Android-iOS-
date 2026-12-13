import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class TimerState {
  const TimerState({
    required this.countdownStr,
    required this.remainingSeconds,
    required this.localResetTime,
    required this.isStale,
    required this.resetTick,
  });

  final String countdownStr;
  final int remainingSeconds;
  final String localResetTime;
  final bool isStale;
  final int resetTick;
}

class TimerEngine {
  /// Orna daily shop reset occurs globally at 05:00:00 UTC.
  static DateTime nextResetUtc(DateTime now) {
    final utc = now.toUtc();
    var target = DateTime.utc(utc.year, utc.month, utc.day, 5, 0, 0);
    if (!utc.isBefore(target)) {
      target = DateTime.utc(utc.year, utc.month, utc.day + 1, 5, 0, 0);
    }
    return target;
  }

  static bool isInStaleWindow(DateTime now) {
    final utc = now.toUtc();
    return utc.hour == 5 && utc.minute < 10;
  }

  static TimerState compute(DateTime now, {int resetTick = 0}) {
    final targetUtc = nextResetUtc(now);
    final diffSeconds = targetUtc.difference(now.toUtc()).inSeconds.clamp(0, 86400);

    final h = diffSeconds ~/ 3600;
    final m = (diffSeconds % 3600) ~/ 60;
    final s = diffSeconds % 60;

    final formatted =
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    final localTarget = targetUtc.toLocal();
    final localTimeStr = DateFormat('hh:mm a').format(localTarget).toLowerCase();

    return TimerState(
      countdownStr: formatted,
      remainingSeconds: diffSeconds,
      localResetTime: localTimeStr,
      isStale: isInStaleWindow(now),
      resetTick: resetTick,
    );
  }
}

class TimerNotifier extends Notifier<TimerState> {
  Timer? _timer;

  @override
  TimerState build() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final prevSeconds = state.remainingSeconds;
      final next = TimerEngine.compute(DateTime.now(), resetTick: state.resetTick);
      if (prevSeconds < 3 && next.remainingSeconds > 86000) {
        state = TimerEngine.compute(DateTime.now(), resetTick: state.resetTick + 1);
      } else {
        state = next;
      }
    });
    ref.onDispose(() => _timer?.cancel());
    return TimerEngine.compute(DateTime.now());
  }
}

final timerProvider = NotifierProvider<TimerNotifier, TimerState>(
  TimerNotifier.new,
);
