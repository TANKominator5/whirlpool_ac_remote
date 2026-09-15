import 'package:flutter/foundation.dart';
import 'ir_service.dart';
import 'whirlpool_ir.dart';

class AcState extends ChangeNotifier {
  int _temp = 24;
  int _mode = 1; // 1 = Cool
  int _fanSpeed = 0; // 0 = Auto
  bool _swing = false;
  bool _turbo = false;

  int get temp => _temp;
  int get mode => _mode;
  int get fanSpeed => _fanSpeed;
  bool get swing => _swing;
  bool get turbo => _turbo;

  void togglePower() {
    _turbo = false;
    _sendUpdates(WHIRLPOOL_CMD_POWER);
  }

  void setTemp(int value) {
    if (value >= 18 && value <= 30) {
      _temp = value;
      _turbo = false;
      _sendUpdates(WHIRLPOOL_CMD_TEMP);
    }
  }

  void setMode(int value) {
    _mode = value;
    _turbo = false;
    _sendUpdates(WHIRLPOOL_CMD_MODE);
  }

  void setFanSpeed(int value) {
    _fanSpeed = value;
    _turbo = false;
    _sendUpdates(WHIRLPOOL_CMD_FAN_SPEED);
  }

  void setSwing(bool value) {
    _swing = value;
    _sendUpdates(WHIRLPOOL_CMD_SWING);
  }

  void setTurbo(bool value) {
    _turbo = value;
    _sendUpdates(WHIRLPOOL_CMD_SUPER);
  }

  Future<void> _sendUpdates(int cmd) async {
    notifyListeners();
    await IrService.sendCommand(
      temp: _temp,
      mode: _mode,
      fanSpeed: _fanSpeed,
      swing: _swing,
      turbo: _turbo,
      cmd: cmd,
    );
  }
}
