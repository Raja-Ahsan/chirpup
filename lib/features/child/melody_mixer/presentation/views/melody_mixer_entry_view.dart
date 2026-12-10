import 'package:flutter/material.dart';

// data / config
import 'package:chirp_up_app/features/child/melody_mixer/data/config/age_1to2_config.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/config/age_3to4_config.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/config/age_5to6_config.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/config/age_7to8_config.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/config/age_9plus_config.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/playlist_song_model.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/melody_mixer_enums.dart'; // MixerFlowId
import 'package:chirp_up_app/features/child/melody_mixer/services/melody_recorder.dart'; // RecordedEvent

// views
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/shared/melody_intro_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/shared/melody_mood_select_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/shared/melody_celebration_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/shared/melody_create_intro_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/shared/hub_view.dart'; // MelodyHubView
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/create/melody_play_room_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/create/mood_select_grid_view.dart'; // MelodyMoodSelectGridView
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/create/melody_create_generate_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/playlist/melody_playlist_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/quest/quest_intro_view.dart'; // MelodyQuestIntroView
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/quest/melody_quest_room_view.dart';
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/quest/quest_result_view.dart'; // MelodyQuestResultView
import 'package:chirp_up_app/features/child/melody_mixer/presentation/views/quest/quest_reward_view.dart'; // MelodyQuestRewardView

class MelodyMixerEntryView extends StatefulWidget {
  /// API se aaya year id: 1=1-2, 2=3-4, 3=5-6, 4=7-8, 5=9+
  final int yearId;
  final String characterId;
  final String childId;
  final String? childName;

  /// Game se bahar nikal ke dashboard pe jaana (dashboard deta hai).
  final VoidCallback onExitToDashboard;

  const MelodyMixerEntryView({
    super.key,
    required this.yearId,
    required this.characterId,
    required this.childId,
    required this.onExitToDashboard,
    this.childName,
  });

  @override
  State<MelodyMixerEntryView> createState() => _MelodyMixerEntryViewState();
}

class _MelodyMixerEntryViewState extends State<MelodyMixerEntryView> {
  @override
  void initState() {
    super.initState();
    // 👇 abhi sirf chhoti loading. Baad mein yahan proper "enter" animation
    //    aayegi, uske khatam hone pe _routeByYear() call hoga.
    Future.delayed(const Duration(milliseconds: 900), _routeByYear);
  }

  void _routeByYear() {
    if (!mounted) return;
    switch (widget.yearId) {
      case 1:
        _openAge1to2();
        break;
      case 2:
        _openAge3to4();
        break;
      case 3:
        _openAge5to6();
        break;
      case 4:
        _openAge7to8();
        break;
      case 5:
      default:
        _openAge9plus();
        break;
    }
  }

  // ── AGE 1–2: intro → play room → celebration ──
  void _openAge1to2() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (ctx) => MelodyIntroView(
          backgroundAsset:
              'assets/png/melody_mixer/backgrounds/music_hall.png',
          characterId: widget.characterId,
          onReturnToKingdom: () => Navigator.pop(ctx),
          onTapAnywhere: () {
            Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (_) => MelodyPlayRoomView(
                  backgroundAsset:
                      'assets/png/melody_mixer/backgrounds/music_hall.png',
                  instruments: age1to2MusicHallInstruments,
                  onBack: () {
                    Navigator.pushReplacement(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => MelodyCelebrationView(
                          backgroundAsset:
                              'assets/png/melody_mixer/backgrounds/winning_background.png',
                          podiumAsset:
                              'assets/png/melody_mixer/ui/winning_stage.png',
                          headingText: 'Yay!',
                          headingSubText: 'Beautiful\nsounds!',
                          characterId: widget.characterId,
                          onExit: widget.onExitToDashboard,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── AGE 3–4: mood → intro → play room (guide) → celebration ──
  void _openAge3to4() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (ctx) => MelodyMoodSelectView(
          backgroundAsset:
              'assets/png/melody_mixer/backgrounds/mood_select_bg.png',
          characterId: widget.characterId,
          moods: age3to4Config.moods,
          onMoodSelected: (mood) {
            Navigator.push(
              ctx,
              MaterialPageRoute(
                builder: (introCtx) => MelodyIntroView(
                  backgroundAsset: mood.roomBackgroundAsset,
                  characterId: widget.characterId,
                  onReturnToKingdom: () => Navigator.pop(introCtx),
                  onBack: () => Navigator.pop(introCtx),
                  onTapAnywhere: () {
                    Navigator.push(
                      introCtx,
                      MaterialPageRoute(
                        builder: (_) => MelodyPlayRoomView(
                          instruments: mood.instruments,
                          badgeColor: mood.badgeColor,
                          backgroundAsset: mood.roomBackgroundAsset,
                          showGuide: true,
                          moodBadgeLabel: mood.label,
                          moodBadgeIcon: mood.iconAsset,
                          moodChipAsset: mood.moodchipAsset,
                          onBack: () {
                            Navigator.pushReplacement(
                              introCtx,
                              MaterialPageRoute(
                                builder: (_) => MelodyCelebrationView(
                                  backgroundAsset:
                                      'assets/png/melody_mixer/backgrounds/winning_background.png',
                                  podiumAsset:
                                      'assets/png/melody_mixer/ui/winning_stage.png',
                                  headingText: 'Hooray!',
                                  headingSubText: 'You created\njoyful sounds!',
                                  characterId: widget.characterId,
                                  onExit: widget.onExitToDashboard,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── AGE 5–6: hub (create + quest + playlist) ──
  void _openAge5to6() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (hubCtx) => MelodyHubView(
          showPlaylistButton: true,
          backgroundAsset: 'assets/png/melody_mixer/backgrounds/hub_room.png',
          characterId: widget.characterId,
          cards: age5to6HubCards,
          onReturnToKingdom: () => Navigator.pop(hubCtx),
          onPlaylistIconTap: () {
            Navigator.push(
              hubCtx,
              MaterialPageRoute(
                builder: (_) => MelodyPlaylistView(
                  moods: age5to6Config.moods,
                  initialMoodId: 'calm',
                  songs: const [
                    PlaylistSong(id: '1', title: 'Calm Song 3', duration: '00:10', group: 'today', progress: 0.5),
                    PlaylistSong(id: '2', title: 'Calm Song 2', duration: '00:09', group: 'today', progress: 0.25),
                    PlaylistSong(id: '3', title: 'Calm Song 1', duration: '00:16', group: 'yesterday', progress: 0.5),
                  ],
                  onBack: () => Navigator.pop(hubCtx),
                  onSearch: () {},
                  onStartNewSong: () {},
                  onMoodChanged: (mood) {},
                ),
              ),
            );
          },
          onCardTap: (card) {
            switch (card.flow) {
              case MixerFlowId.createSong:
                Navigator.push(
                  hubCtx,
                  MaterialPageRoute(
                    builder: (moodCtx) => MelodyMoodSelectView(
                      backgroundAsset:
                          'assets/png/melody_mixer/backgrounds/mood_select_bg.png',
                      characterId: widget.characterId,
                      moods: age5to6Config.moods,
                      onBack: () => Navigator.pop(moodCtx),
                      onMoodSelected: (mood) {
                        Navigator.push(
                          moodCtx,
                          MaterialPageRoute(
                            builder: (_) => MelodyPlayRoomView(
                              backgroundAsset: mood.roomBackgroundAsset,
                              showSongsOnExit: true,
                              instruments: mood.instruments,
                              moodBadgeLabel: mood.label,
                              moodChipAsset: mood.moodchipAsset,
                              moodBadgeIcon: mood.iconAsset,
                              badgeColor: mood.badgeColor,
                              showGuide: false,
                              showRecordButton: true,
                              onRecordTap: () {},
                              onBack: () =>
                                  Navigator.of(moodCtx)..pop()..pop(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
                break;

              case MixerFlowId.quest:
                Navigator.push(
                  hubCtx,
                  MaterialPageRoute(
                    builder: (questCtx) => MelodyQuestIntroView(
                      quest: dummyDragonQuest,
                      onBack: () => Navigator.pop(questCtx),
                      continueQuiz: () {
                        // quest room mein bani melody yahan capture hoti hai
                        List<RecordedEvent> questMelody = const [];
                        int questMelodyMs = 0;
                        Navigator.push(
                          questCtx,
                          MaterialPageRoute(
                            builder: (roomCtx) => MelodyQuestRoomView(
                              quest: dummyDragonQuest,
                              onBack: () => Navigator.pop(roomCtx),
                              onMelodyReady: (events, durationMs) {
                                questMelody = events;
                                questMelodyMs = durationMs;
                              },
                              onReadyToCreate: () {
                                Navigator.pushReplacement(
                                  roomCtx,
                                  MaterialPageRoute(
                                    builder: (resultCtx) =>
                                        MelodyQuestResultView(
                                          quest: dummyDragonQuest,
                                          backgroundAsset: dummyDragonQuest
                                              .questResultBackground,
                                          onContinue: () {
                                            Navigator.pushReplacement(
                                              resultCtx,
                                              MaterialPageRoute(
                                                builder: (rewardCtx) =>
                                                    MelodyQuestRewardView(
                                                      quest: dummyDragonQuest,
                                                      backgroundAsset:
                                                          'assets/png/melody_mixer/backgrounds/winning_background.png',
                                                      dragonLottieAsset:
                                                          'assets/lotties/dragon_winning_lottie.json',
                                                      stars: 3,
                                                      coins: 15,
                                                      energy: 0.9,
                                                      songDuration: '00:10',
                                                      melodyEvents: questMelody,
                                                      melodyDurationMs:
                                                          questMelodyMs,
                                                      onSaveToPlaylist: () {},
                                                      onReturnToMusicHall: () {
                                                        Navigator.of(rewardCtx)
                                                          ..pop()
                                                          ..pop();
                                                      },
                                                    ),
                                              ),
                                            );
                                          },
                                        ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
                break;

              default:
                break;
            }
          },
        ),
      ),
    );
  }

  // ── AGE 7–8: hub (create + quest + playlist) ──
  void _openAge7to8() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (hubCtx) => MelodyHubView(
          backgroundAsset: 'assets/png/melody_mixer/backgrounds/hub_room.png',
          characterId: widget.characterId,
          cards: age7to8HubCards,
          onReturnToKingdom: () => Navigator.pop(hubCtx),
          onPlaylistIconTap: () {},
          onCardTap: (card) {
            switch (card.flow) {
              case MixerFlowId.createSong:
                Navigator.push(
                  hubCtx,
                  MaterialPageRoute(
                    builder: (introCtx) => MelodyCreateIntroView(
                      backgroundAsset:
                          'assets/png/melody_mixer/backgrounds/melody_create_bg.png',
                      characterId: widget.characterId,
                      onBack: () => Navigator.pop(introCtx),
                      onStartCreating: () {
                        Navigator.push(
                          introCtx,
                          MaterialPageRoute(
                            builder: (gridCtx) => MelodyMoodSelectGridView(
                              backgroundAsset:
                                  'assets/png/melody_mixer/backgrounds/mood_select_bg.png',
                              moods: age7to8Config.moods,
                              onBack: () => Navigator.pop(gridCtx),
                              onContinue: (mood) {
                                Navigator.push(
                                  gridCtx,
                                  MaterialPageRoute(
                                    builder: (_) => MelodyPlayRoomView(
                                      backgroundAsset: mood.roomBackgroundAsset,
                                      instruments: mood.instruments,
                                      moodBadgeLabel: mood.label,
                                      moodBadgeIcon: mood.iconAsset,
                                      moodChipAsset: mood.moodchipAsset,
                                      badgeColor: mood.badgeColor,
                                      showRecordButton: true,
                                      showSongsOnExit: true,
                                      onBack: () =>
                                          Navigator.of(gridCtx)..pop()..pop(),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
                break;

              case MixerFlowId.quest:
                Navigator.push(
                  hubCtx,
                  MaterialPageRoute(
                    builder: (questCtx) => MelodyQuestIntroView(
                      quest: dummyBraveQuest,
                      onBack: () => Navigator.pop(questCtx),
                      continueQuiz: () {
                        // quest room mein bani melody yahan capture hoti hai
                        List<RecordedEvent> questMelody = const [];
                        int questMelodyMs = 0;
                        Navigator.push(
                          questCtx,
                          MaterialPageRoute(
                            builder: (roomCtx) => MelodyQuestRoomView(
                              quest: dummyBraveQuest,
                              tapBeforeRender: true,
                              onBack: () => Navigator.pop(roomCtx),
                              onMelodyReady: (events, durationMs) {
                                questMelody = events;
                                questMelodyMs = durationMs;
                              },
                              onReadyToCreate: () {
                                Navigator.pushReplacement(
                                  roomCtx,
                                  MaterialPageRoute(
                                    builder: (resultCtx) =>
                                        MelodyQuestResultView(
                                          quest: dummyBraveQuest,
                                          backgroundAsset: dummyBraveQuest
                                              .questResultBackground,
                                          onContinue: () {
                                            Navigator.pushReplacement(
                                              resultCtx,
                                              MaterialPageRoute(
                                                builder: (rewardCtx) =>
                                                    MelodyQuestRewardView(
                                                      quest: dummyBraveQuest,
                                                      backgroundAsset:
                                                          'assets/png/melody_mixer/backgrounds/winning_background.png',
                                                      dragonLottieAsset:
                                                          'assets/lotties/dragon_winning_lottie.json',
                                                      stars: 3,
                                                      coins: 15,
                                                      energy: 0.8,
                                                      songDuration: '00:10',
                                                      melodyEvents: questMelody,
                                                      melodyDurationMs:
                                                          questMelodyMs,
                                                      onSaveToPlaylist: () {},
                                                      onReturnToMusicHall: () {
                                                        Navigator.of(rewardCtx)
                                                          ..pop()
                                                          ..pop();
                                                      },
                                                    ),
                                              ),
                                            );
                                          },
                                        ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
                break;

              case MixerFlowId.playlist:
                Navigator.push(
                  hubCtx,
                  MaterialPageRoute(
                    builder: (_) => MelodyPlaylistView(
                      moods: age7to8Config.moods,
                      initialMoodId: 'magical',
                      songs: const [
                        PlaylistSong(id: '1', title: 'Magical Song 2', duration: '00:10', group: 'today', progress: 0.9),
                        PlaylistSong(id: '2', title: 'My Magical Song', duration: '00:09', group: 'today', progress: 0.3),
                        PlaylistSong(id: '3', title: 'Magical Song 1', duration: '00:16', group: 'yesterday', progress: 0.9),
                      ],
                      onBack: () => Navigator.pop(hubCtx),
                      onSearch: () {},
                      onStartNewSong: () {},
                      onMoodChanged: (mood) {},
                    ),
                  ),
                );
                break;

              default:
                break;
            }
          },
        ),
      ),
    );
  }

  // ── AGE 9+: hub (create → grid → generate, playlist, reflect) ──
  void _openAge9plus() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: 'melody_hub'),
        builder: (hubCtx) => MelodyHubView(
          backgroundAsset:
              'assets/png/melody_mixer/backgrounds/9plus_hub_room.png',
          characterId: widget.characterId,
          cards: age9plusHubCards,
          showBlackLayout: true,
          welcomeName: widget.childName,
          onReturnToKingdom: () => Navigator.pop(hubCtx),
          onPlaylistIconTap: () {},
          onCardTap: (card) {
            switch (card.flow) {
              case MixerFlowId.createSong:
                Navigator.push(
                  hubCtx,
                  MaterialPageRoute(
                    builder: (gridCtx) => MelodyMoodSelectGridView(
                      backgroundAsset:
                          'assets/png/melody_mixer/backgrounds/mood_select_bg.png',
                      moods: age9plusConfig.moods,
                      onBack: () => Navigator.pop(gridCtx),
                      onContinue: (mood) {
                        Navigator.push(
                          gridCtx,
                          MaterialPageRoute(
                            builder: (_) => MelodyCreateGenerateView(
                              backgroundAsset: mood.roomBackgroundAsset,
                              instruments: mood.instruments,
                              moodBadgeLabel: mood.label,
                              moodChipAsset: mood.moodchipAsset,
                              moodBadgeIcon: mood.iconAsset,
                              badgeColor: mood.badgeColor,
                              onBack: () => Navigator.pop(gridCtx),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
                break;

              case MixerFlowId.reflect:
                // reflect/journal (9+) — abhi khaali
                break;

              default:
                break;
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Abhi simple loading. Baad mein yahan proper enter-animation aayegi.
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: CircularProgressIndicator()),
    );
  }
}