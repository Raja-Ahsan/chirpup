import 'package:chirp_up_app/features/child/melody_mixer/data/config/instrument_patterns.dart';
import 'audio_engine.dart';
import 'beat_clock.dart';
import 'melody_generator.dart';
import 'melody_recorder.dart';
import 'melody_sequencer.dart';

/// 3 selected instruments ka combination celebration melody bajata hai.
/// Tumhare existing stack (BeatClock + InstrumentPlayer + MelodySequencer)
/// ko hi reuse karta hai. Engine BAHAR se diya jata hai — ye engine ko
/// kabhi dispose nahi karta (taake play-room ka audio na toote).
class QuestMelodyPlayer {
  final AudioEngine engine;

  final BeatClock _clock = BeatClock(bpm: 100);
  late final InstrumentPlayer _player = InstrumentPlayer(engine, _clock);
  late final MelodySequencer _sequencer = MelodySequencer(_player);
  bool _preloaded = false;

  QuestMelodyPlayer(this.engine);

  Future<void> _ensurePreload() async {
    if (_preloaded) return;
    await engine.preload(allSoundAssets);
    _preloaded = true;
  }

  /// [instrumentIds] = 3 selected instruments. [onComplete] = melody khatam.
  Future<void> play(
    List<String> instrumentIds, {
    void Function()? onComplete,
  }) async {
    await _ensurePreload();
    _clock.start();
    final events = MelodyGenerator.generateQuestMelody(
      instrumentIds,
      beatMs: _clock.beatMs,
    );
    final dur = MelodyGenerator.durationFor(events);
    _sequencer.play(
      events,
      durationMs: dur,
      onComplete: () {
        _clock.stop();
        onComplete?.call();
      },
    );
  }

  /// Melody rokna (screen chhodne pe). Engine ko dispose NAHI karta.
  void stop() {
    _sequencer.stop();
    _clock.stop();
  }
}