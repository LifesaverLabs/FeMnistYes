// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Injectable time source so cubits and services never call [DateTime.now]
/// directly — tests substitute a [FixedClock].
abstract class Clock {
  const Clock();

  DateTime now();
}

class SystemClock extends Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

class FixedClock extends Clock {
  FixedClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  // ignore: use_setters_to_change_properties — a `now=` setter would clash with `now()`.
  void setNow(final DateTime value) => _now = value;

  void advance(final Duration d) => _now = _now.add(d);
}
