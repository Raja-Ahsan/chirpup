import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class MagicColoringMusic with WidgetsBindingObserver {
  MagicColoringMusic._();
  static final MagicColoringMusic instance = MagicColoringMusic._();

  static const String _asset = 'audio/background_music/magic_coloring_bg_sound.mp3';
  static const double _volume = 0.15;
  static const Duration _stopDelay = Duration(milliseconds: 600);

  final AudioPlayer _player = AudioPlayer();
  int _users = 0;
  bool _playing = false;
  bool _observing = false;
  Timer? _stopTimer;

  void acquire() {
    _users++;
    _stopTimer?.cancel();
    _stopTimer = null;

    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    _start();
  }

  void release() {
    if (_users > 0) _users--;
    if (_users == 0) {
      _stopTimer?.cancel();
      _stopTimer = Timer(_stopDelay, _stop);
    }
  }

  Future<void> _start() async {
    if (_playing) return;
    _playing = true;
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_volume);
      await _player.play(AssetSource(_asset));
    } catch (e) {
      // music na chale to bhi game chalta rahe
      _playing = false;
      debugPrint('Background music error: $e');
    }
  }

  Future<void> _stop() async {
    _stopTimer = null;
    if (_users > 0 || !_playing) return;
    _playing = false;
    try {
      await _player.stop();
    } catch (_) {}
  }

  // app background mein jaye to pause, wapas aaye to resume
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_playing) return;
    if (state == AppLifecycleState.paused) {
      _player.pause();
    } else if (state == AppLifecycleState.resumed && _users > 0) {
      _player.resume();
    }
  }
}

/// Game ki kisi bhi screen ke sabse bahar wale widget ko isme wrap karo.
/// Jab tak ye screen khuli hai music chalta rahega.
class MagicColoringMusicScope extends StatefulWidget {
  final Widget child;
  const MagicColoringMusicScope({super.key, required this.child});

  @override
  State<MagicColoringMusicScope> createState() =>
      _MagicColoringMusicScopeState();
}

class _MagicColoringMusicScopeState extends State<MagicColoringMusicScope> {
  @override
  void initState() {
    super.initState();
    MagicColoringMusic.instance.acquire();
  }

  @override
  void dispose() {
    MagicColoringMusic.instance.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}