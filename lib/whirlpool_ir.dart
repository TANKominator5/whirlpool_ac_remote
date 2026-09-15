const int WHIRLPOOL_FREQUENCY = 38000;

const int WHIRLPOOL_HDR_MARK = 9000;
const int WHIRLPOOL_HDR_SPACE = 4500;
const int WHIRLPOOL_BIT_MARK = 560;
const int WHIRLPOOL_ONE_SPACE = 1690;
const int WHIRLPOOL_ZERO_SPACE = 560;
const int WHIRLPOOL_GAP = 7920;

const int WHIRLPOOL_MODE_AUTO = 0;
const int WHIRLPOOL_MODE_COOL = 1;
const int WHIRLPOOL_MODE_HEAT = 2;
const int WHIRLPOOL_MODE_DRY = 3;
const int WHIRLPOOL_MODE_FAN = 4;

const int WHIRLPOOL_FAN_AUTO = 0;
const int WHIRLPOOL_FAN_HIGH = 1;
const int WHIRLPOOL_FAN_MED = 2;
const int WHIRLPOOL_FAN_LOW = 3;

const int WHIRLPOOL_CMD_POWER = 0x01;
const int WHIRLPOOL_CMD_TEMP = 0x02;
const int WHIRLPOOL_CMD_SUPER = 0x04;
const int WHIRLPOOL_CMD_MODE = 0x06;
const int WHIRLPOOL_CMD_SWING = 0x07;
const int WHIRLPOOL_CMD_FAN_SPEED = 0x11;

List<int> buildWhirlpoolState({
  required int temp,
  required int mode,
  required int fanSpeed,
  required bool turbo,
  required int cmd,
}) {
  final List<int> state = List<int>.filled(21, 0);
  state[0] = 0x83;
  state[1] = 0x06;
  state[6] = 0x80; // Required default for DG11J1 variants.

  int protocolMode;
  switch (mode) {
    case WHIRLPOOL_MODE_AUTO:
      protocolMode = 1;
      break;
    case WHIRLPOOL_MODE_COOL:
      protocolMode = 2;
      break;
    case WHIRLPOOL_MODE_HEAT:
      protocolMode = 0;
      break;
    case WHIRLPOOL_MODE_DRY:
      protocolMode = 3;
      break;
    case WHIRLPOOL_MODE_FAN:
      protocolMode = 4;
      break;
    default:
      protocolMode = 2;
  }

  // Byte 2: bit0-1 fan, bit2 power-toggle pulse, bit7 swing1.
  final int fan = fanSpeed & 0x03;
  final bool powerToggle = cmd == WHIRLPOOL_CMD_POWER;
  // Swing bits request a toggle, not a persistent on/off state.
  final bool swingToggle = cmd == WHIRLPOOL_CMD_SWING;
  state[2] = fan | (powerToggle ? 0x04 : 0x00) | (swingToggle ? 0x80 : 0x00);

  // Byte 3
  // bit 0-2: mode, bit 4-7: temp
  final int t = (temp.clamp(18, 30) - 18) & 0x0F;
  state[3] = (protocolMode & 0x07) | (t << 4);

  // Byte 5
  // bit 4 & 7 turbo
  if (turbo) {
    state[5] = 0x90; // bit 4 and 7
  }

  // Byte 8: bit6 swing2 mirrors swing1.
  if (swingToggle) {
    state[8] |= 0x40;
  }

  // Byte 15
  state[15] = cmd; // Specific Command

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
