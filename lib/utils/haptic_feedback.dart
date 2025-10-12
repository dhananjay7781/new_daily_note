import 'package:vibration/vibration.dart';

class HapticFeedback {
  // Light tap feedback (50ms)
  static Future<void> lightImpact() async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 50);
    }
  }

  // Medium tap feedback (100ms)
  static Future<void> mediumImpact() async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 100);
    }
  }

  // Heavy tap feedback (150ms)
  static Future<void> heavyImpact() async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 150);
    }
  }

  // Success feedback (double vibration)
  static Future<void> success() async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 100);
      await Future.delayed(const Duration(milliseconds: 50));
      Vibration.vibrate(duration: 100);
    }
  }

  // Warning feedback (long single vibration)
  static Future<void> warning() async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 200);
    }
  }

  // Error feedback (three short vibrations)
  static Future<void> error() async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      for (int i = 0; i < 3; i++) {
        Vibration.vibrate(duration: 50);
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }
  }

  // Selection changed feedback (very light)
  static Future<void> selectionClick() async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 30);
    }
  }
}
