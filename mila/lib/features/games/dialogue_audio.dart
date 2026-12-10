import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum DialoguePlayback { idle, loading, playing, completed, failed }

/// Owns a player for one dialogue panel. Construct the native player only
/// after finding a bundled recording.
class DialogueAudio {
  DialogueAudio({AudioPlayer Function()? createPlayer})
    : _createPlayer = createPlayer ?? AudioPlayer.new;

  final AudioPlayer Function() _createPlayer;
  final _state = ValueNotifier(DialoguePlayback.idle);
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _states;
  StreamSubscription<AudioEvent>? _events;
  Future<void> _pending = Future.value();
  Future<void>? _closing;
  int _revision = 0;
  int? _active;
  bool _closed = false;

  ValueListenable<DialoguePlayback> get playback => _state;

  static Future<bool> hasRecording(String asset, AssetBundle bundle) async {
    if (!asset.startsWith('assets/mila/audio/') ||
        asset.split('/').any((part) => part == '..' || part.isEmpty)) {
      return false;
    }
    try {
      return (await bundle.load(asset)).lengthInBytes > 0;
    } catch (_) {
      return false;
    }
  }

  Future<void> play(String asset, AssetBundle bundle) {
    if (_closed) return Future.value();
    final revision = ++_revision;
    _active = null;
    _state.value = DialoguePlayback.loading;
    return _enqueue(() async {
      if (revision != _revision) return;
      try {
        await _player?.stop();
        final available = await hasRecording(asset, bundle);
        if (revision != _revision) return;
        if (!available) {
          _state.value = DialoguePlayback.failed;
          return;
        }
        final player = _player ??= _openPlayer();
        _active = revision;
        await player.play(AssetSource(asset.substring('assets/'.length)));
      } catch (_) {
        if (revision == _revision) _fail();
      }
    });
  }

  Future<void> stop() {
    if (_closed) return Future.value();
    final revision = ++_revision;
    _active = null;
    _state.value = DialoguePlayback.idle;
    return _enqueue(() async {
      try {
        await _player?.stop();
      } catch (_) {
        if (revision == _revision) _fail();
      }
    });
  }

  AudioPlayer _openPlayer() {
    final player = _createPlayer();
    _states = player.onPlayerStateChanged.listen((state) {
      if (_active == null || _closed) return;
      switch (state) {
        case PlayerState.playing:
          _state.value = DialoguePlayback.playing;
        case PlayerState.completed:
          _active = null;
          _state.value = DialoguePlayback.completed;
        case PlayerState.paused:
        case PlayerState.stopped:
        case PlayerState.disposed:
          _active = null;
          _state.value = DialoguePlayback.idle;
      }
    });
    _events = player.eventStream.listen(
      (_) {},
      onError: (Object error, StackTrace stack) {
        if (_active != null && !_closed) _fail();
      },
    );
    return player;
  }

  void _fail() {
    _active = null;
    _state.value = DialoguePlayback.failed;
    // A backend error can arrive asynchronously while the source is playing.
    unawaited(
      _enqueue(() async {
        try {
          await _player?.stop();
        } catch (_) {
          // The failed player is still disposed when the panel closes.
        }
      }),
    );
  }

  Future<void> _enqueue(Future<void> Function() action) =>
      _pending = _pending.then((_) => action());

  Future<void> close() {
    if (_closing case final Future<void> closing) return closing;
    _closed = true;
    _revision++;
    _active = null;
    _state.dispose();
    return _closing = _enqueue(() async {
      try {
        await Future.wait([
          if (_states case final states?) states.cancel(),
          if (_events case final events?) events.cancel(),
          if (_player case final player?) player.dispose(),
        ]);
      } catch (error) {
        debugPrint('Mila: error al liberar el audio: $error');
      }
    });
  }
}
