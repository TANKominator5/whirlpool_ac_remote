import 'package:flutter/material.dart';
import 'ac_state.dart';

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({super.key});

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  final AcState _acState = AcState();

  @override
  void initState() {
    super.initState();
    _acState.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _acState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isOn = _acState.power;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Whirlpool AC Remote'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${_acState.temp}°C',
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: isOn ? Colors.blue : Colors.grey,
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 50,
                  icon: Icon(
                    isOn ? Icons.power_settings_new : Icons.power_settings_new_outlined,
                    color: isOn ? Colors.green : Colors.red,
                  ),
                  onPressed: () {
                    _acState.setPower(!isOn);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: isOn ? () => _acState.setTemp(_acState.temp + 1) : null,
                  child: const Text('Temp ▲'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: isOn ? () => _acState.setTemp(_acState.temp - 1) : null,
                  child: const Text('Temp ▼'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isOn && _acState.swing ? Colors.blue.shade100 : null,
                  ),
                  onPressed: isOn ? () => _acState.setSwing(!_acState.swing) : null,
                  child: const Text('Swing'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isOn && _acState.turbo ? Colors.blue.shade100 : null,
                  ),
                  onPressed: isOn ? () => _acState.setTurbo(!_acState.turbo) : null,
                  child: const Text('Turbo'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
