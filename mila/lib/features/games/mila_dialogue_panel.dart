import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/widgets/adventure_widgets.dart';
import '../animations/adventure_motion.dart';
import '../animations/mila_character.dart';
import 'dialogue_audio.dart';
import 'mila_dialogue.dart';

class MilaDialoguePanel extends StatefulWidget {
  const MilaDialoguePanel({
    super.key,
    required this.dialogue,
    this.showSpanishSupport = true,
    this.onContinue,
    this.onHelp,
    this.continueLabel = 'Continuar',
    this.helpLabel = 'Ayuda',
    this.animateExplanation = false,
    this.portraitBreakpoint = 680,
    this.continueStyle,
    this.createAudio,
  });

  final MilaDialogue dialogue;
  final bool showSpanishSupport;
  final VoidCallback? onContinue;
  final VoidCallback? onHelp;
  final String continueLabel;
  final String helpLabel;
  final bool animateExplanation;
  final double portraitBreakpoint;
  final ButtonStyle? continueStyle;
  final DialogueAudio Function()? createAudio;

  @override
  State<MilaDialoguePanel> createState() => _MilaDialoguePanelState();
}

class _MilaDialoguePanelState extends State<MilaDialoguePanel> {
  late final _audio = widget.createAudio?.call() ?? DialogueAudio();
  AssetBundle? _bundle;
  Future<bool>? _available;
  bool _requestedAudio = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    final routeIsCurrent = ModalRoute.isCurrentOf(context);
    if (_bundle != bundle) {
      if (_requestedAudio) unawaited(_audio.stop());
      _bundle = bundle;
      _checkRecording();
    }
    if (_requestedAudio && routeIsCurrent == false) {
      unawaited(_audio.stop());
    }
  }

  @override
  void didUpdateWidget(covariant MilaDialoguePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dialogue.dialogueId != widget.dialogue.dialogueId ||
        oldWidget.dialogue.playableAsset != widget.dialogue.playableAsset) {
      unawaited(_audio.stop());
      _requestedAudio = false;
      _checkRecording();
    }
  }

  void _checkRecording() {
    final asset = widget.dialogue.playableAsset;
    _available = asset == null
        ? null
        : DialogueAudio.hasRecording(asset, _bundle!);
  }

  @override
  void dispose() {
    unawaited(_audio.close());
    super.dispose();
  }

  void _toggleAudio(DialoguePlayback playback) {
    if (playback == DialoguePlayback.playing ||
        playback == DialoguePlayback.loading) {
      unawaited(_audio.stop());
      return;
    }
    if (widget.dialogue.playableAsset case final String asset) {
      setState(() => _requestedAudio = true);
      unawaited(_audio.play(asset, _bundle!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dialogue = widget.dialogue;
    final theme = Theme.of(context).textTheme;
    return ValueListenableBuilder<DialoguePlayback>(
      valueListenable: _audio.playback,
      builder: (context, playback, _) {
        final talking = playback == DialoguePlayback.playing;
        final state = switch (dialogue.animationState) {
          _ when talking => MilaState.talking,
          _ when _requestedAudio => MilaState.idle,
          MilaState.talking => MilaState.idle,
          MilaState.explaining when !widget.animateExplanation =>
            MilaState.idle,
          final state => state,
        };
        return AdventurePanel(
          child: MilaScene(
            key: ValueKey(dialogue.dialogueId),
            state: state,
            repeatSpeech: talking,
            portraitHeight: 128,
            portraitBreakpoint: widget.portraitBreakpoint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  dialogue.speakerId == 'mila' ? 'Mila' : dialogue.speakerId,
                  style: theme.titleMedium?.copyWith(
                    color: adventureWood,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(dialogue.primaryText, style: theme.titleLarge),
                if (dialogue.hasValidatedAwajun && widget.showSpanishSupport)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(dialogue.textEs, style: theme.bodyMedium),
                  ),
                if (dialogue.validationStatus == DialogueValidation.pendiente)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Contenido provisional',
                      style: theme.bodySmall,
                    ),
                  ),
                if (playback == DialoguePlayback.failed)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text('No se pudo reproducir la grabación.'),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (_available != null)
                      FutureBuilder<bool>(
                        key: ObjectKey(_available),
                        future: _available,
                        builder: (context, snapshot) {
                          if (snapshot.data != true) {
                            return const SizedBox.shrink();
                          }
                          final active =
                              talking || playback == DialoguePlayback.loading;
                          return ControlMotion(
                            child: TextButton.icon(
                              onPressed: () => _toggleAudio(playback),
                              icon: Icon(active ? Icons.stop : Icons.volume_up),
                              label: Text(switch (playback) {
                                DialoguePlayback.loading ||
                                DialoguePlayback.playing => 'Detener audio',
                                DialoguePlayback.completed => 'Repetir audio',
                                DialoguePlayback.failed => 'Reintentar audio',
                                DialoguePlayback.idle => 'Escuchar en awajún',
                              }),
                            ),
                          );
                        },
                      ),
                    if (widget.onHelp != null)
                      ControlMotion(
                        child: TextButton(
                          onPressed: widget.onHelp,
                          child: Text(widget.helpLabel),
                        ),
                      ),
                    if (widget.onContinue != null)
                      ControlMotion(
                        child: FilledButton(
                          onPressed: widget.onContinue,
                          style: widget.continueStyle ?? adventureButtonStyle,
                          child: Text(widget.continueLabel),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
