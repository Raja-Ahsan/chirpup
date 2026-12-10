import 'package:chirp_up_app/core/constants/app_colors.dart';
import 'package:chirp_up_app/core/widgets/common_button.dart';
import 'package:chirp_up_app/core/widgets/custom_text.dart';
import 'package:chirp_up_app/core/widgets/glow_lottie.dart';
import 'package:chirp_up_app/core/widgets/heading_text.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/config/instrument_patterns.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/quest_config_model.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/quest/melody_quest_room_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/services/beat_clock.dart';
import 'package:chirp_up_app/features/child/melody_mixer/services/melody_recorder.dart';
import 'package:chirp_up_app/features/child/melody_mixer/services/melody_sequencer.dart';
import 'package:chirp_up_app/features/child/melody_mixer/services/soloud_audio_engine.dart';
import 'package:flutter/material.dart';

class MelodyQuestRewardView extends StatelessWidget {
  final QuestConfig quest;
  final String backgroundAsset;
  final String dragonLottieAsset;
  final int stars;
  final int coins;
  final double energy;
  final String songDuration;
  final VoidCallback onSaveToPlaylist;
  final VoidCallback onReturnToMusicHall;

  final List<RecordedEvent> melodyEvents;
  final int melodyDurationMs;

  const MelodyQuestRewardView({
    super.key,
    required this.quest,
    required this.backgroundAsset,
    required this.dragonLottieAsset,
    required this.stars,
    required this.coins,
    required this.energy,
    required this.songDuration,
    required this.onSaveToPlaylist,
    required this.onReturnToMusicHall,
    this.melodyEvents = const [],
    this.melodyDurationMs = 0,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) onReturnToMusicHall();
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Background
            Image.asset(backgroundAsset, fit: BoxFit.cover),

            SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  const SizedBox(height: 8),

                  // 2. Stars + coins pill — top center
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/png/star.png',
                          height: 18,
                          width: 18,
                        ),
                        const SizedBox(width: 4),
                        Column(
                          children: [
                            SizedBox(height: 5),
                            HeadingText(
                              text: '$stars',
                              fontSize: 12,
                              color: AppColors.dialogHeadingColor,
                              shadowColor: Colors.transparent,
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Image.asset(
                          'assets/png/coin.png',
                          height: 18,
                          width: 18,
                        ),
                        const SizedBox(width: 4),
                        Column(
                          children: [
                            SizedBox(height: 5),
                            HeadingText(
                              text: '$coins',
                              fontSize: 12,
                              color: AppColors.dialogHeadingColor,
                              shadowColor: Colors.transparent,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 3. Result title
                  HeadingText(
                    text: quest.resultTitle,
                    fontSize: 28,
                    color: AppColors.textYellow,
                    shadowColor: Colors.black,
                    textAlign: TextAlign.center,
                    lineSpacing: 0,
                  ),

                  const SizedBox(height: 14),

                  // 4. Energy label + bar
                  HeadingText(
                    text: quest.energyLabel,
                    fontSize: 14,
                    fontFamily: 'LuckiestGuy',
                    color: Colors.white,
                    shadowColor: Colors.transparent,
                  ),
                  const SizedBox(height: 6),
                  HorizontalLevelBar(percent: energy),

                  // 5. Glowing lottie + glowing lottie (bada)
                  dragonLottieAsset ==
                          'assets/lotties/dragon_winning_lottie.json'
                      ? SizedBox()
                      : Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Image.asset(
                                      'assets/gifs/star_animation.gif',
                                      width: size.width * 0.75,
                                      fit: BoxFit.contain,
                                    ),
                                    Transform.scale(
                                      scale: 1.45,
                                      child: GlowLottie(
                                        assetPath: dragonLottieAsset,
                                        size: size.width * 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                                dragonLottieAsset ==
                                        'assets/lotties/dragon_winning_lottie.json'
                                    ? SizedBox()
                                    : SongContainer(
                                        events: melodyEvents,
                                        durationMs: melodyDurationMs,
                                      ),
                              ],
                            ),
                          ),
                        ),

                  dragonLottieAsset ==
                          'assets/lotties/dragon_winning_lottie.json'
                      ? Expanded(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(
                                'assets/gifs/star_animation.gif',
                                width: size.width * 0.75,
                                fit: BoxFit.contain,
                              ),
                              Transform.scale(
                                scale: 1.75,
                                child: GlowLottie(
                                  assetPath:
                                      'assets/lotties/dragon_winning_lottie.json',
                                  size: size.width * 1.0,
                                ),
                              ),
                            ],
                          ),
                        )
                      : SizedBox(),

                  dragonLottieAsset ==
                          'assets/lotties/dragon_winning_lottie.json'
                      ? SongContainer(
                          events: melodyEvents,
                          durationMs: melodyDurationMs,
                        )
                      : SizedBox(),

                  const SizedBox(height: 14),

                  // 7. Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: CommonButton(
                      title: 'Save to Playlist',
                      bgColor: AppColors.purple,
                      shadowColor: AppColors.textShadowPurple,
                      onPressed: onSaveToPlaylist,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: CommonButton(
                      title: 'return to music hall',
                      bgColor: AppColors.greenColor,
                      onPressed: onReturnToMusicHall,
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reward screen ka song player — built melody ko play/pause/resume karta hai,
/// live progress + time dikhata hai. Apna engine khud banata & dispose karta
/// hai (is screen tak scoped), to play-room ke audio pe asar nahi.
class SongContainer extends StatefulWidget {
  final List<RecordedEvent> events;
  final int durationMs;
  const SongContainer({
    super.key,
    required this.events,
    required this.durationMs,
  });

  @override
  State<SongContainer> createState() => _SongContainerState();
}

class _SongContainerState extends State<SongContainer>
    with SingleTickerProviderStateMixin {
  late final SoLoudAudioEngine _engine;
  late final BeatClock _clock;
  late final InstrumentPlayer _player;
  late final MelodySequencer _sequencer;
  late final AnimationController _progress;

  bool _ready = false;
  bool _playing = false;

  // melody ke instruments (band karne ke liye)
  Set<String> get _instrumentIds =>
      widget.events.map((e) => e.instrumentId).toSet();

  @override
  void initState() {
    super.initState();
    _engine = SoLoudAudioEngine();
    _clock = BeatClock(bpm: 100);
    _player = InstrumentPlayer(_engine, _clock);
    _sequencer = MelodySequencer(_player);

    _progress =
        AnimationController(
            vsync: this,
            duration: Duration(
              milliseconds: widget.durationMs <= 0 ? 1 : widget.durationMs,
            ),
          )
          ..addListener(() => setState(() {}))
          ..addStatusListener((s) {
            if (s == AnimationStatus.completed) _onEnded();
          });

    _preload();
  }

  Future<void> _preload() async {
    // sirf melody wale instruments ke assets load karo (fast)
    final assets = <String>{};
    for (final id in _instrumentIds) {
      final pats = instrumentPatterns[id];
      if (pats != null) {
        for (final p in pats) {
          assets.addAll(p);
        }
      }
    }
    if (assets.isNotEmpty) await _engine.preload(assets.toList());
    if (mounted) setState(() => _ready = true);
  }

  void _toggle() {
    if (!_ready || widget.events.isEmpty) return;
    _playing ? _pause() : _play();
  }

  void _play() {
    // end pe ho to shuru se
    final atEnd = _progress.value >= 1.0;
    final startMs = atEnd ? 0 : (_progress.value * widget.durationMs).round();
    if (atEnd) _progress.value = 0;

    _clock.start();
    // sirf bache hue events, offset adjust karke
    final remaining = widget.events
        .where((e) => e.timeMs >= startMs)
        .map((e) => RecordedEvent(e.timeMs - startMs, e.instrumentId))
        .toList();
    _sequencer.play(remaining);
    _progress.forward(from: _progress.value);
    setState(() => _playing = true);
  }

  void _pause() {
    _sequencer.stop();
    _clock.stop();
    for (final id in _instrumentIds) {
      _engine.stopInstrument(id); // bajti awaaz band (sources NAHI unload)
    }
    _progress.stop();
    setState(() => _playing = false);
  }

  void _onEnded() {
    _sequencer.stop();
    _clock.stop();
    _progress.value = 0;
    if (mounted) setState(() => _playing = false);
  }

  String _fmt(int ms) {
    final total = (ms / 1000).round();
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _sequencer.stop();
    _clock.stop();
    _progress.dispose();
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // idle pe total length, warna elapsed
    final shownMs = (_playing || _progress.value > 0)
        ? (_progress.value * widget.durationMs).round()
        : widget.durationMs;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      margin: EdgeInsets.only(bottom: 10, left: 15, right: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFF6EDEC),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: _toggle,
            child: _playing
                // pause state — agar tumhare paas pause_button.png hai to
                // isko Image.asset se swap kar lena
                ? Image.asset('assets/png/melody_mixer/ui/pause_button.png', 
                    width: 53,
                    height: 53,)
                : Opacity(
                    opacity: _ready ? 1 : 0.5, // load hone tak halka
                    child: Image.asset(
                      'assets/png/melody_mixer/ui/play_button.png',
                      width: 53,
                      height: 53,
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _progress.value,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFCCC8D0),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF645973)),
                  ),
                ),
                const SizedBox(height: 8),
                CustomText(
                  text: _fmt(shownMs),
                  fontSize: 16,
                  fontFamily: 'LuckiestGuy',
                  weight: FontWeight.w400,
                  color: const Color(0xFF645973),
                ),
              ],
            ),
          ),
          SizedBox(width: 20),
        ],
      ),
    );
  }
}
