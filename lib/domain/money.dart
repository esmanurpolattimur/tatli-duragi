/// Money helpers. Every amount in the game is an integer number of cents
/// (kuruş). Never use `double` for money.
library;

/// Basis points: 10000 bp = 100 %.
const int bpWhole = 10000;

/// [cents] x [basisPoints] / 10000, rounded half away from zero to the
/// nearest cent. Each line item is rounded on its own before summing.
int percentOf(int cents, int basisPoints) {
  final v = cents * basisPoints;
  if (v >= 0) return (v + bpWhole ~/ 2) ~/ bpWhole;
  return -((-v + bpWhole ~/ 2) ~/ bpWhole);
}

/// Formats cents as `12,34` (Turkish decimal comma). UI may localise further.
String formatCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final a = cents.abs();
  return '$sign${a ~/ 100},${(a % 100).toString().padLeft(2, '0')}';
}
