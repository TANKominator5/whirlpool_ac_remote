import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:whirlpool_ac_remote/ac_state.dart';
import 'package:whirlpool_ac_remote/remote_screen.dart';
import 'package:whirlpool_ac_remote/whirlpool_ir.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('ir_channel');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return true;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  List<int> decode(MethodCall call) {
    expect(call.method, 'sendIR');
    expect(call.arguments['frequency'], 38000);
    final pulses = List<int>.from(call.arguments['pattern']);
    expect(pulses, hasLength(344));
    var cursor = 2;
    return List<int>.generate(21, (byte) {
      if (byte == 6 || byte == 14) cursor += 2;
      var value = 0;
      for (var bit = 0; bit < 8; bit++) {
        expect(pulses[cursor++], WHIRLPOOL_BIT_MARK);
        if (pulses[cursor++] == WHIRLPOOL_ONE_SPACE) value |= 1 << bit;
      }
      return value;
    });
  }

  test('each press sends only its command; power always toggles', () async {
    final remote = AcState();
    addTearDown(remote.dispose);
    remote.togglePower();
    remote.setTemp(25);
    remote.toggleSwing();
    remote.setTemp(26);
    remote.togglePower();
    await Future<void>.delayed(Duration.zero);

    expect(calls, hasLength(5));
    final frames = calls.map(decode).toList();
    expect(frames.map((frame) => frame[15]), [1, 2, 7, 2, 1]);
    expect(frames.map((frame) => frame[2] & 4), [4, 0, 0, 0, 4]);
    expect(frames.map((frame) => frame[2] & 0x80), [0, 0, 0x80, 0, 0]);
    expect(frames.map((frame) => frame[8] & 0x40), [0, 0, 0x40, 0, 0]);
    for (final frame in frames) {
      expect(frame[13], frame.sublist(2, 12).fold<int>(0, (a, b) => a ^ b));
      expect(frame[20], frame.sublist(14, 20).fold<int>(0, (a, b) => a ^ b));
    }
  });

  testWidgets('every Swing tap sends the same toggle', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RemoteScreen()));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Toggle swing'));
      await tester.pump();
    }
    expect(calls, hasLength(3));
    final frames = calls.map(decode).toList();
    for (final frame in frames) {
      expect(frame[15], WHIRLPOOL_CMD_SWING);
      expect(frame[2] & 0x80, 0x80);
      expect(frame[8] & 0x40, 0x40);
      expect(frame[2] & 4, 0);
      expect(frame, frames.first);
    }
  });

  test('temperature, power, mode and fan cancel Turbo', () async {
    final remote = AcState();
    addTearDown(remote.dispose);
    for (final action in <void Function()>[
      () => remote.setTemp(25),
      remote.togglePower,
      () => remote.setMode(1),
      () => remote.setFanSpeed(2),
    ]) {
      remote.setTurbo(true);
      action();
      expect(remote.turbo, isFalse);
    }
    await Future<void>.delayed(Duration.zero);
    expect(calls, hasLength(8));
    for (var i = 0; i < calls.length; i += 2) {
      expect(decode(calls[i])[5] & 0x90, 0x90);
      expect(decode(calls[i + 1])[5] & 0x90, 0);
    }
  });

  testWidgets('controls work without first pressing power', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RemoteScreen()));
    for (final button in tester.widgetList<ElevatedButton>(
      find.byType(ElevatedButton),
    )) {
      expect(button.onPressed, isNotNull);
    }
    expect(find.text('Power toggle (AC status unknown)'), findsOneWidget);
    await tester.tap(find.byTooltip('Toggle power'));
    await tester.pump();
    await tester.tap(find.byTooltip('Toggle power'));
    await tester.pump();
    expect(calls, hasLength(2));
    expect(calls.map((call) => decode(call)[2] & 4), [4, 4]);
    for (final button in tester.widgetList<ElevatedButton>(
      find.byType(ElevatedButton),
    )) {
      expect(button.onPressed, isNotNull);
    }
  });
}
