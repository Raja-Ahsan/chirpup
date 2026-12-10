import 'package:chirp_up_app/features/child/melody_mixer/data/models/instrument_placement_model.dart';
import 'package:flutter/material.dart';
import 'package:chirp_up_app/core/constants/age_group.dart';
import '../models/melody_mixer_config_model.dart';
import '../models/melody_mixer_enums.dart';
import '../models/mood_config_model.dart';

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

// Sad → piano, violin, hand_bells (Golden Bell)
const _sadInstruments = [
  InstrumentPlacement(
    id: 'piano',
    assetPath: 'assets/png/melody_mixer/instruments/keyboard.png',
    left: 0.04, top: 0.50, widthFactor: 0.50,
  ),
  InstrumentPlacement(
    id: 'violin',
    assetPath: 'assets/png/melody_mixer/instruments/violin.png',
    right: 0.05, top: 0.3, widthFactor: 0.32,
  ),
  InstrumentPlacement(
    id: 'hand_bells',
    assetPath: 'assets/png/melody_mixer/instruments/hand_bells.png',
    left: 0.5, top: 0.62, widthFactor: 0.4,
  ),
];

// Excited → drum, maracas, xylophone (rainbow)
const _excitedInstruments = [
  InstrumentPlacement(
    id: 'drum',
    assetPath: 'assets/png/melody_mixer/instruments/bass_drum.png',
    left: 0.00, top: 0.50, widthFactor: 0.5,
  ),
  InstrumentPlacement(
    id: 'maracas',
    assetPath: 'assets/png/melody_mixer/instruments/maracas.png',
    left: 0.55, top: 0.5, widthFactor: 0.4,
  ),
  InstrumentPlacement(
    id: 'xylophone',
    assetPath: 'assets/png/melody_mixer/instruments/xylophone_2.png',
    left: 0.08, top: 0.68, widthFactor: 0.64,
  ),
];

const _age3to4Moods = [
  MoodConfig(
    id: 'happy',
    label: 'Happy',
    iconAsset: 'assets/png/melody_mixer/ui/happy.png',
    cardColor: Color(0xFFF6EBCB),
    badgeColor: Color(0xFFF9C846),
    moodchipAsset: 'assets/png/melody_mixer/ui/happy_mood_chip.png',
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/happy_room.png',
    instruments: _happyInstruments,
  ),
  MoodConfig(
    id: 'calm',
    label: 'Calm',
    iconAsset: 'assets/png/melody_mixer/ui/calm.png',
    cardColor: Color(0xFFDDE7F1),
    badgeColor: Color(0xFF66A5FF),
    moodchipAsset: 'assets/png/melody_mixer/ui/calm_mood_chip.png',
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/calm_room.png',
    instruments: _calmInstruments,
  ),
  MoodConfig(
    id: 'sad',
    label: 'Sad',
    iconAsset: 'assets/png/melody_mixer/ui/sad.png',
    cardColor: Color(0xFFDEE1E7),
    badgeColor: Color(0xFFC9CFD9),
    moodchipAsset: 'assets/png/melody_mixer/ui/sad_mood_chip.png',
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/sad_room.png',
    instruments: _sadInstruments,
  ),
  MoodConfig(
    id: 'excited',
    label: 'Excited',
    iconAsset: 'assets/png/melody_mixer/ui/excited.png',
    cardColor: Color(0xFFEADFE8),
    badgeColor: Color(0xFFE3C7E0),
    moodchipAsset: 'assets/png/melody_mixer/ui/excited_mood_chip.png',
    roomBackgroundAsset: 'assets/png/melody_mixer/backgrounds/excited_room.png',
    instruments: _excitedInstruments,
  ),
];

const age3to4Config = MelodyMixerConfig(
  ageGroup: AgeGroup.age3to4,
  entry: MixerEntry.direct,
  flow: [MixerStage.moodSelect, MixerStage.intro, MixerStage.play, MixerStage.celebration],
  interaction: InteractionMode.freePlay,
  moodSelectionEnabled: true,
  recordingEnabled: false,
  persistence: false,
  questsEnabled: false,
  reflectionEnabled: false,
  defaultBackgroundAsset: 'assets/png/melody_mixer/backgrounds/mood_select_bg.png',
  moods: _age3to4Moods,
);
