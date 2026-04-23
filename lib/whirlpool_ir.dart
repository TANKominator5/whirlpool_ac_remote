const int WHIRLPOOL_HDR_MARK = 9000;
const int WHIRLPOOL_HDR_SPACE = 4500;
const int WHIRLPOOL_BIT_MARK = 560;
const int WHIRLPOOL_ONE_SPACE = 1690;
const int WHIRLPOOL_ZERO_SPACE = 560;
const int WHIRLPOOL_GAP = 7920;

List<int> buildWhirlpoolState({
  required bool power,
  required int temp,
  required int mode,
  required int fanSpeed,
  required bool swing,
  required bool turbo,
}) {
  List<int> state = List.filled(21, 0);
  state[0] = 0x83;
  state[1] = 0x06;

  int protocolMode;
  switch (mode) {
    case 0:
      protocolMode = 1;
      break; // Auto
    case 1:
      protocolMode = 2;
      break; // Cool
    case 2:
      protocolMode = 0;
      break; // Heat
    case 3:
      protocolMode = 3;
      break; // Dry
    case 4:
      protocolMode = 4;
      break; // Fan
    default:
      protocolMode = 2; // Cool
  }

  // Byte 2
  // bit 0-1: fan, bit 2: power, bit 7: swing
  int fan = fanSpeed & 0x03;
  state[2] = (fan) | (power ? 0x04 : 0x00) | (swing ? 0x80 : 0x00);

  // Byte 3
  // bit 0-2: mode, bit 4-7: temp
  int t = (temp.clamp(18, 30) - 18) & 0x0F;
  state[3] = (protocolMode & 0x07) | (t << 4);

  // Byte 5
  // bit 4 & 7 turbo
  if (turbo) {
    state[5] = 0x90; // bit 4 and 7
  }

  // Byte 15
  state[15] = 0x01; // Cmd Power / Default

  // Sum 1
  int sum1 = 0;
  for (int i = 2; i <= 11; i++) {
    sum1 ^= state[i];
  }
  state[13] = sum1;

  // Sum 2
  int sum2 = 0;
  for (int i = 14; i <= 19; i++) {
    sum2 ^= state[i];
  }
  state[20] = sum2;

  return state;
}

List<int> encodeToRawPulses(List<int> state) {
  List<int> pulses = [];

  void addBits(int byteCount, int startIndex) {
    for (int i = 0; i < byteCount; i++) {
      int b = state[startIndex + i];
      for (int bit = 0; bit < 8; bit++) {
        pulses.add(WHIRLPOOL_BIT_MARK);
        if ((b & (1 << bit)) != 0) {
          pulses.add(WHIRLPOOL_ONE_SPACE);
        } else {
          pulses.add(WHIRLPOOL_ZERO_SPACE);
        }
      }
    }
  }

  // Section 1
  pulses.add(WHIRLPOOL_HDR_MARK);
  pulses.add(WHIRLPOOL_HDR_SPACE);
  addBits(6, 0); // bytes 0..5
  pulses.add(WHIRLPOOL_BIT_MARK);
  pulses.add(WHIRLPOOL_GAP);

  // Section 2
  addBits(8, 6); // bytes 6..13
  pulses.add(WHIRLPOOL_BIT_MARK);
  pulses.add(WHIRLPOOL_GAP);

  // Section 3
  addBits(7, 14); // bytes 14..20
  pulses.add(WHIRLPOOL_BIT_MARK);

  if (pulses.length % 2 != 0) {
    pulses.add(WHIRLPOOL_ZERO_SPACE); // Make array length even
  }

  return pulses;
}
