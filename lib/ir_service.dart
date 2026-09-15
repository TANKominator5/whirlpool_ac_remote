import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'whirlpool_ir.dart';

class IrService {
  static const MethodChannel _channel = MethodChannel('ir_channel');

  static Future<bool> sendCommand({
    required int temp,
    required int mode,
    required int fanSpeed,
    required bool swing,
    required bool turbo,
    required int cmd,
  }) async {
    try {
      final state = buildWhirlpoolState(
        temp: temp,
        mode: mode,
        fanSpeed: fanSpeed,
        swing: swing,
        turbo: turbo,
        cmd: cmd,
      );

      final pulses = encodeToRawPulses(state);

      if (kDebugMode) {
        debugPrint(
          'IR cmd=0x${cmd.toRadixString(16)} b2=0x${state[2].toRadixString(16)} '
          'temp=$temp mode=$mode fan=$fanSpeed swing=$swing turbo=$turbo',
        );
      }

      final result = await _channel.invokeMethod<bool>('sendIR', {
        'frequency': WHIRLPOOL_FREQUENCY,
        'pattern': pulses,
      });

      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint("Failed to send IR command: '${e.message}'.");
      return false;
    }
  }
}
