import 'dart:math';

/// Six characters a student can read out loud: no 0/O and no 1/I.
const String _joinCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

String generateJoinCode([int length = 6]) {
  final random = Random.secure();
  return List.generate(
    length,
        (_) => _joinCodeAlphabet[random.nextInt(_joinCodeAlphabet.length)],
  ).join();
}