/// Injectable time source so domain logic stays testable.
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
  FixedClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
  void advance(Duration d) => value = value.add(d);
}
