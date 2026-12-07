import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Pilihan audio ambient Soundscape untuk sesi fokus.
enum SoundscapeTrack { off, rain, forest, whiteNoise, ocean }

extension SoundscapeTrackX on SoundscapeTrack {
  String? get dbValue => switch (this) {
        SoundscapeTrack.off => null,
        SoundscapeTrack.rain => 'rain',
        SoundscapeTrack.forest => 'forest',
        SoundscapeTrack.whiteNoise => 'white_noise',
        SoundscapeTrack.ocean => 'ocean',
      };

  String get label => switch (this) {
        SoundscapeTrack.off => 'Mati',
        SoundscapeTrack.rain => 'Hujan',
        SoundscapeTrack.forest => 'Hutan',
        SoundscapeTrack.whiteNoise => 'White Noise',
        SoundscapeTrack.ocean => 'Ombak',
      };

  String? get assetPath => switch (this) {
        SoundscapeTrack.off => null,
        SoundscapeTrack.rain => 'sounds/rain.wav',
        SoundscapeTrack.forest => 'sounds/forest.wav',
        SoundscapeTrack.whiteNoise => 'sounds/white_noise.wav',
        SoundscapeTrack.ocean => 'sounds/ocean.wav',
      };
}

SoundscapeTrack soundscapeTrackFromDb(String? value) => switch (value) {
      'rain' => SoundscapeTrack.rain,
      'forest' => SoundscapeTrack.forest,
      'white_noise' => SoundscapeTrack.whiteNoise,
      'ocean' => SoundscapeTrack.ocean,
      _ => SoundscapeTrack.off,
    };

/// Layanan pemutar audio ambient loop (`audioplayers`).
/// Semua panggilan platform dibungkus `try/catch` agar aman di unit/widget test.
class SoundscapeService {
  AudioPlayer? _player;
  double _volume = 0.6;
  SoundscapeTrack _current = SoundscapeTrack.off;

  SoundscapeTrack get currentTrack => _current;
  double get volume => _volume;

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    _player = p;
    return p;
  }

  Future<void> play(SoundscapeTrack track) async {
    _current = track;
    final asset = track.assetPath;
    if (asset == null) {
      await stop();
      return;
    }
    try {
      final p = _ensurePlayer();
      await p.setReleaseMode(ReleaseMode.loop);
      await p.setVolume(_volume);
      await p.play(AssetSource(asset));
    } on Object catch (e) {
      debugPrint('SoundscapeService.play ignored: $e');
    }
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    try {
      await _player?.setVolume(_volume);
    } on Object catch (e) {
      debugPrint('SoundscapeService.setVolume ignored: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _player?.pause();
    } on Object catch (e) {
      debugPrint('SoundscapeService.pause ignored: $e');
    }
  }

  Future<void> resume() async {
    if (_current == SoundscapeTrack.off) return;
    try {
      await _player?.resume();
    } on Object catch (e) {
      debugPrint('SoundscapeService.resume ignored: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _player?.stop();
    } on Object catch (e) {
      debugPrint('SoundscapeService.stop ignored: $e');
    }
  }

  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } on Object catch (_) {}
    _player = null;
  }
}
