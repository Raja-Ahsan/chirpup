import 'package:chirp_up_app/core/constants/age_group.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/hum_card_model.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/instrument_placement_model.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/melody_mixer_config_model.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/melody_mixer_enums.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/mood_config_model.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/quest_config_model.dart';
import 'package:chirp_up_app/features/child/melody_mixer/data/models/quiz_instrument_model.dart';
import 'package:flutter/material.dart';

const age7to8HubCards = [
  HubCard(
    flow: MixerFlowId.createSong,
    title: 'Create Your\nOwn Song',
    iconAsset: 'assets/png/melody_mixer/ui/create_music_button_2.png',
  ),
  HubCard(
    flow: MixerFlowId.quest,
    title: 'Advanced Music Quest',
    iconAsset: 'assets/png/melody_mixer/ui/music_quest_2_button.png',
  ),
  HubCard(
    flow: MixerFlowId.playlist,
    title: 'My Music Library',
    iconAsset: 'assets/png/melody_mixer/ui/playlist_button_2.png',
  ),
];

const dummyBraveQuest = QuestConfig(
  id: 'quest_dragon_happy',
  characterName: 'Baby Dragon',
  resultTitle: 'YOUR MUSIC HELPED\nPRINCE FEEL BRAVE!',
  questIntroBackground: 'assets/png/melody_mixer/backgrounds/quest_intro_bg.png',
  questResultBackground: 'assets/png/melody_mixer/backgrounds/quest_complete_bg.png',
  backgroundAsset: 'assets/png/melody_mixer/backgrounds/quest_room_bg.png',
  targetMoodId: 'happy',
  energyLabel: 'JOY ENERGY',
  maxInstruments: 3,
  instruments: [
  QuestInstrument(
    id: 'drum', isMain: true,
    trayAsset: 'assets/png/melody_mixer/quest/quest_drum.png',
    roomAsset: 'assets/png/melody_mixer/instruments/bass_drum.png',
    left: 0.12, top: 0.63, widthFactor: 0.35,
  ),
  QuestInstrument(
    id: 'trumpet', isMain: true,
    trayAsset: 'assets/png/melody_mixer/quest/quest_trumpet.png',
    roomAsset: 'assets/png/melody_mixer/instruments/trumpet.png',
    left: 0.48, top: 0.62, widthFactor: 0.35,
  ),
  QuestInstrument(
    id: 'xylophone',
    trayAsset: 'assets/png/melody_mixer/quest/quest_chime_bars.png',
    roomAsset: 'assets/png/melody_mixer/instruments/chime_bars.png',
    left: 0.44, top: 0.42, widthFactor: 0.30,
  ),
  QuestInstrument(
    id: 'flute',
    trayAsset: 'assets/png/melody_mixer/quest/quest_flute.png',
    roomAsset: 'assets/png/melody_mixer/instruments/flute.png',
    left: 0.46, top: 0.68, widthFactor: 0.26,
  ),
  QuestInstrument(
    id: 'hand_bells',
    trayAsset: 'assets/png/melody_mixer/quest/quest_hand_bells.png',
    roomAsset: 'assets/png/melody_mixer/instruments/hand_bells.png',
    left: 0.64, top: 0.56, widthFactor: 0.24,
  ),
  QuestInstrument(
    id: 'keyboard',
    trayAsset: 'assets/png/melody_mixer/quest/quest_keyboard.png',
    roomAsset: 'assets/png/melody_mixer/instruments/keyboard.png',
    left: 0.13, top: 0.49, widthFactor: 0.35,
  ),
],
);


// ── Har mood ke instruments (positions/assets tum tweak karna) ──

// Happy → maracas, xylophone (rainbow), trumpet
const _happyInstruments = [
  InstrumentPlacement(
    id: 'maracas',
    assetPath: 'assets/png/melody_mixer/instruments/maracas.png',
    left: 0.04, top: 0.40, widthFactor: 0.50,
  ),
  InstrumentPlacement(
    id: 'xylophone',
    assetPath: 'assets/png/melody_mixer/instruments/xylophone_2.png',
    left: 0.35, top: 0.55, widthFactor: 0.58,
  ),
  InstrumentPlacement(
    id: 'trumpet',
    assetPath: 'assets/png/melody_mixer/instruments/trumpet.png',
    left: 0.08, top: 0.70, widthFactor: 0.68,
  ),
];

// Magical → Crystal Bell Xylophone (chimebars), Golden Bell (hand_bells), Piano
const _magicalInstruments = [
  InstrumentPlacement(
    id: 'chimebars',
    assetPath: 'assets/png/melody_mixer/instruments/chime_bars.png',
    right: 0.05, top: 0.48, widthFactor: 0.37, 
  ),
  InstrumentPlacement(
    id: 'hand_bells',
    assetPath: 'assets/png/melody_mixer/instruments/hand_bells.png',
    left: 0.45, top: 0.68, widthFactor: 0.34,
  ),
  InstrumentPlacement(
    id: 'piano',
    assetPath: 'assets/png/melody_mixer/instruments/keyboard.png',
    left: 0.08, top: 0.55, widthFactor: 0.42,
  ),
];

// Calm → piano, flute, violin
const _calmInstruments = [
  InstrumentPlacement(
    id: 'piano',
    assetPath: 'assets/png/melody_mixer/instruments/keyboard.png',
    left: 0.04, top: 0.50, widthFactor: 0.50,
  ),
  InstrumentPlacement(
    id: 'flute',
    assetPath: 'assets/png/melody_mixer/instruments/flute.png',
    left: 0.5, top: 0.68, widthFactor: 0.4,
  ),
  InstrumentPlacement(
    id: 'violin',
    assetPath: 'assets/png/melody_mixer/instruments/violin.png',
    right: 0.05, top: 0.3, widthFactor: 0.32,
  ),
];

// Brave → drum, trumpet, piano
const _braveInstruments = [
  InstrumentPlacement(
    id: 'drum',
    assetPath: 'assets/png/melody_mixer/instruments/bass_drum.png',
    left: 0.00, top: 0.55, widthFactor: 0.45,
  ),
  InstrumentPlacement(
    id: 'piano',
    assetPath: 'assets/png/melody_mixer/instruments/keyboard_2.png',
    left: 0.42, top: 0.55, widthFactor: 0.50,
  ),
  InstrumentPlacement(
    id: 'trumpet',
    assetPath: 'assets/png/melody_mixer/instruments/trumpet.png',
    left: 0.08, top: 0.70, widthFactor: 0.50,
  ),
];

// Dreamy → violin, Crystal Bell Xylophone (chimebars), flute
const _dreamyInstruments = [
  InstrumentPlacement(
    id: 'violin',
    assetPath: 'assets/png/melody_mixer/instruments/violin.png',
    right: 0.05, top: 0.3, widthFactor: 0.32,
  ),
  InstrumentPlacement(
    id: 'chimebars',
    assetPath: 'assets/png/melody_mixer/instruments/chime_bars_2.png',
    left: 0.10, top: 0.4, widthFactor: 0.46,
  ),
  InstrumentPlacement(
    id: 'flute',
    assetPath: 'assets/png/melody_mixer/instruments/flute.png',
    left: 0.10, top: 0.70, widthFactor: 0.50,
  ),
];

const _age7to8Moods = [
  MoodConfig(
    id: 'happy', label: 'Happy',
    iconAsset: 'assets/png/melody_mixer/ui/happy.png',
    cardBgAsset: 'assets/png/melody_mixer/ui/happy_card.png',
    labelColor: Color(0xFFB8860B),   // golden/brown
    moodchipAsset: 'assets/png/melody_mixer/ui/happy_mood_chip.png',
    cardColor: Color(0xFFF6EBCB), badgeColor: Color(0xFFF4C64A),
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/happy_room.png',
    instruments: _happyInstruments,
  ),
  MoodConfig(
    id: 'magical', label: 'Magical',
    iconAsset: 'assets/png/melody_mixer/ui/magical.png',
    cardBgAsset: 'assets/png/melody_mixer/ui/magical_card.png',
    labelColor: Color(0xFF4E944F),   // green
    cardColor: Color(0xFFD9F0DD), badgeColor: Color(0xFF7FD68A),
     moodchipAsset: 'assets/png/melody_mixer/ui/magical_mood_chip.png',
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/magical_room.png',
    instruments: _magicalInstruments,
  ),
  MoodConfig(
    id: 'calm', label: 'Calm',
    iconAsset: 'assets/png/melody_mixer/ui/calm.png',
    cardBgAsset: 'assets/png/melody_mixer/ui/calm_card.png',
    labelColor: Color(0xFF4A7FB5),   // blue
    cardColor: Color(0xFFDDE7F1), badgeColor: Color(0xFF75ADFF),
    moodchipAsset: 'assets/png/melody_mixer/ui/calm_mood_chip.png',
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/calm_room.png',
    instruments: _calmInstruments,
  ),
  MoodConfig(
    id: 'brave', label: 'Brave',
    iconAsset: 'assets/png/melody_mixer/ui/brave.png',
    cardBgAsset: 'assets/png/melody_mixer/ui/brave_card.png',
    labelColor: Color(0xFFD9684A),   // red/orange
    cardColor: Color(0xFFF6DEDA), badgeColor: Color(0xFFE88A6F),
    moodchipAsset: 'assets/png/melody_mixer/ui/brave_mood_chip.png',
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/brave_room.png',
    instruments: _braveInstruments,
  ),
  MoodConfig(
    id: 'dreamy', label: 'Dreamy',
    iconAsset: 'assets/png/melody_mixer/ui/dreamy.png',
    cardBgAsset: 'assets/png/melody_mixer/ui/dreamy_card.png',
    labelColor: Color(0xFF8E7CC3),   // purple
    cardColor: Color(0xFFE8E3F2), badgeColor: Color(0xFFB7A8E0),
    moodchipAsset: 'assets/png/melody_mixer/ui/dreamy_mood_chip.png',
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/dreamy_room.png',
    instruments: _dreamyInstruments,
  ),
];

// ── Config (7-8) ──
const age7to8Config = MelodyMixerConfig(
  ageGroup: AgeGroup.age7to8,
  entry: MixerEntry.hub,
  flow: [
    MixerStage.hub,
    MixerStage.moodSelect,
    MixerStage.play,
    MixerStage.review,
    MixerStage.celebration,
  ],
  interaction: InteractionMode.freePlay,
  moodSelectionEnabled: true,
  recordingEnabled: true,
  persistence: true,
  questsEnabled: true,
  reflectionEnabled: false,
  defaultBackgroundAsset: 'assets/png/melody_mixer/backgrounds/mood_select_bg.png',
  moods: _age7to8Moods,
);