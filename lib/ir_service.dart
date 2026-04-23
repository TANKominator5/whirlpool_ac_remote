import 'package:flutter/services.dart';
import 'whirlpool_ir.dart';

class IrService {
  static const MethodChannel _channel = MethodChannel('ir_channel');

  static Future<bool> sendCommand({
    required bool power,
    required int temp,
    required int mode,
    required int fanSpeed,
    required bool swing,
    required bool turbo,
  }) async {
    try {
      final state = buildWhirlpoolState(
        power: power,
        temp: temp,
        mode: mode,
        fanSpeed: fanSpeed,
        swing: swing,
        turbo: turbo,
      );

      final pulses = encodeToRawPulses(state);

      final result = await _channel.invokeMethod<bool>('sendIR', {
        'frequency': 38000,
        'pattern': pulses,
      });

      return result ?? false;
    } on PlatformException catch (e) {
      print("Failed to send IR command: '${e.message}'.");
      return false;
    }
  }
}
