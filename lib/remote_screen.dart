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
    return Scaffold(
      appBar: AppBar(title: const Text('Whirlpool AC Remote')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${_acState.temp}°C',
              style: const TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 50,
                  tooltip: 'Toggle power',
                  icon: const Icon(
                    Icons.power_settings_new,
                    color: Colors.blue,
                  ),
                  onPressed: _acState.togglePower,
                ),
              ],
            ),
            const Text('Power toggle (AC status unknown)'),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed:
                      _acState.temp < 30
                          ? () => _acState.setTemp(_acState.temp + 1)
                          : null,
                  child: const Text('Temp ▲'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed:
                      _acState.temp > 18
                          ? () => _acState.setTemp(_acState.temp - 1)
                          : null,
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
                    backgroundColor:
                        _acState.swing ? Colors.blue.shade100 : null,
                  ),
                  onPressed: () => _acState.setSwing(!_acState.swing),
                  child: const Text('Swing'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _acState.turbo ? Colors.blue.shade100 : null,
                  ),
                  onPressed: () => _acState.setTurbo(!_acState.turbo),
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
