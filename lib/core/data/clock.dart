/// Returns the current time in UTC.
///
/// Repositories take a clock instead of calling `DateTime.now()` so tests can
/// fix the time.
typedef Clock = DateTime Function();

/// The real clock: now, in UTC.
DateTime systemClock() => DateTime.now().toUtc();
