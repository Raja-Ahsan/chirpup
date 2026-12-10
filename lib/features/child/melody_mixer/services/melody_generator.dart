import 'melody_recorder.dart';

/// Quest-solve pe 3 selected instruments ka ek combination celebration
/// melody banata hai. Ye sirf TIMING decide karta hai (konsa instrument kab
/// baje) — notes / pentatonic tuning / beat-sync / tail sab InstrumentPlayer
/// (melody_recorder.dart) pehle se handle karta hai. Isliye koi existing
/// sound logic nahi badalti.
class MelodyGenerator {
  // Tunable feel (chaho to adjust karna):
  static const double _entryGapBeats = 1.5; // har pitched instrument ke beech
  static const int _finaleCascadeMs = 220; // finale mein cascade gap
  static const int _tailMs = 2200; // aakhri note ke baad kitna ring

  // Percussion instruments — ye steady pulse dete hain (melody nahi)
  static const Set<String> percussion = {
    'bongo',
    'bongos',
    'bass_drum',
    'drum',
    'maracas',
  };

  /// [instrumentIds] = exactly 3 selected instruments (kisi bhi order mein).
  /// [beatMs] = BeatClock.beatMs (default 600 @ 100 bpm).
  static List<RecordedEvent> generateQuestMelody(
    List<String> instrumentIds, {
    int beatMs = 600,
  }) {
    final ids = instrumentIds
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (ids.isEmpty) return const [];

    final pitched = ids.where((e) => !percussion.contains(e)).toList();
    final perc = ids.where((e) => percussion.contains(e)).toList();

    // agar saare percussion ho to sabko lead bana do
    final lead = pitched.isNotEmpty ? pitched : ids;
    final usePercPulse = pitched.isNotEmpty && perc.isNotEmpty;

    final events = <RecordedEvent>[];

    // 1) Intro — lead instruments ek ke baad ek enter
    final entryGap = (beatMs * _entryGapBeats).round();
    var t = 0;
    for (final id in lead) {
      events.add(RecordedEvent(t, id));
      t += entryGap;
    }

    // 2) Finale — sab ka quick cascade (sparkle ending)
    var ft = t + (beatMs ~/ 2);
    for (final id in lead) {
      events.add(RecordedEvent(ft, id));
      ft += _finaleCascadeMs;
    }

    // 3) Percussion — poore melody ke doran har beat pe steady pulse
    if (usePercPulse) {
      final endMs = ft + beatMs;
      for (var pt = 0; pt < endMs; pt += beatMs) {
        for (final id in perc) {
          events.add(RecordedEvent(pt, id));
        }
      }
    }

    events.sort((a, b) => a.timeMs.compareTo(b.timeMs));
    return events;
  }

  /// Sequencer ke onComplete ke liye total length.
  static int durationFor(List<RecordedEvent> events) {
    if (events.isEmpty) return 0;
    final last = events
        .map((e) => e.timeMs)
        .reduce((a, b) => a > b ? a : b);
    return last + _tailMs;
  }
}