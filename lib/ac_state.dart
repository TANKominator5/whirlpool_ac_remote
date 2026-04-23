import 'package:flutter/foundation.dart';
import 'ir_service.dart';

class AcState extends ChangeNotifier {
  bool _power = false;
  int _temp = 24;
  int _mode = 1; // 1 = Cool
  int _fanSpeed = 0; // 0 = Auto
  bool _swing = false;
  bool _turbo = false;

  bool get power => _power;
  int get temp => _temp;
  int get mode => _mode;
  int get fanSpeed => _fanSpeed;
  bool get swing => _swing;
  bool get turbo => _turbo;

  void setPower(bool value) {
    _power = value;
    _sendUpdates();
  }

  void setTemp(int value) {
    if (value >= 18 && value <= 30) {
      _temp = value;
      _sendUpdates();
    }
  }

  void setMode(int value) {
    _mode = value;
    _sendUpdates();
  }

  void setFanSpeed(int value) {
    _fanSpeed = value;
    _sendUpdates();
  }

  void setSwing(bool value) {
    _swing = value;
    _sendUpdates();
  }

  void setTurbo(bool value) {
    _turbo = value;
    _sendUpdates();
  }

  Future<void> _sendUpdates() async {
    notifyListeners();
    await IrService.sendCommand(
      power: _power,
      temp: _temp,
      mode: _mode,
      fanSpeed: _fanSpeed,
      swing: _swing,
      turbo: _turbo,
    );
  }
}
