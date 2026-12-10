import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'auju_nantu.dart';
import 'jempe_yakakau.dart';

class StorySpeakingPortrait extends StatelessWidget {
  const StorySpeakingPortrait({
    super.key,
    required this.speaker,
    required this.reducedMotion,
  });

  final String speaker;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Retrato de $speaker',
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD8A654), width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 2.6),
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 2600),
          builder: (context, seconds, _) {
            final blink = seconds >= 1.22 && seconds < 1.35;
            final speaking = seconds < 2.18 && (seconds * 7).floor().isOdd;
            return _StoryAtlasFrame(
              assetDirectory: speaker == 'Etsa'
                  ? jempeSceneAssets
                  : storySceneAssets,
              file: speaker == 'Etsa'
                  ? 'R02_ETSA_ATLAS_GESTOS.png'
                  : 'R01_AUJU_NANTU_ATLAS_RETRATOS.png',
              rows: speaker == 'Etsa' ? 1 : 2,
              row: speaker == 'Nantu' ? 1 : 0,
              column: blink
                  ? 2
                  : speaking
                  ? 1
                  : 0,
            );
          },
        ),
      ),
    ),
  );
}

class StoryBirdFlight extends StatelessWidget {
  const StoryBirdFlight({super.key, required this.reducedMotion});

  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, viewport) {
      final size = math.min(viewport.maxWidth * .40, viewport.maxHeight * .45);
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 3400),
        builder: (context, progress, _) {
          if (!reducedMotion && progress == 1) return const SizedBox.shrink();
          final position = reducedMotion ? .3 : progress;
          final frame = const [0, 1, 2, 1][(progress * 37).floor() % 4];
          final bob = reducedMotion
              ? 0.0
              : math.sin(progress * math.pi * 18) * .009;
          return Stack(
            children: [
              Positioned(
                left: viewport.maxWidth * (.74 - .63 * position) - size / 2,
                top:
                    viewport.maxHeight * (.39 - .26 * position + bob) -
                    size / 2,
                width: size,
                height: size,
                child: Opacity(
                  opacity: reducedMotion
                      ? 1
                      : ((1 - progress) * 5).clamp(0.0, 1.0),
                  child: _StoryAtlasFrame(
                    file: 'R01_AUJU_AVE_ATLAS_ALAS.png',
                    rows: 1,
                    row: 0,
                    column: reducedMotion ? 1 : frame,
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

enum JempeMotion { stone, yakakau, hummingbird }

class JempeSceneMotion extends StatelessWidget {
  const JempeSceneMotion({
    super.key,
    required this.motion,
    required this.reducedMotion,
  });

  final JempeMotion motion;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 2800),
    builder: (context, time, _) => LayoutBuilder(
      builder: (context, bounds) {
        final stone = motion == JempeMotion.stone;
        final hummingbird = motion == JempeMotion.hummingbird;
        final p = reducedMotion ? .54 : Curves.easeInOut.transform(time);
        final (x, y) = stone
            ? (.76 - .22 * p, .44 + .17 * p)
            : hummingbird
            ? (.25 - .10 * p, .46 - .20 * math.sin(math.pi * p) + .14 * p)
            : (.27 + .55 * p, .43 - .23 * p);
        final size =
            math.min(bounds.maxWidth, bounds.maxHeight) * (stone ? .12 : .36);
        final frame = reducedMotion
            ? 1
            : const [0, 1, 2, 1][(time * (hummingbird ? 70 : 38)).floor() % 4];
        return Stack(
          children: [
            Positioned(
              left: x * bounds.maxWidth - size / 2,
              top: y * bounds.maxHeight - size / 2,
              width: size,
              height: size,
              child: stone
                  ? Transform.rotate(
                      angle: reducedMotion ? 0 : -p * math.pi * 4,
                      child: Image.asset(
                        '$jempeSceneAssets/R02_KAYA_SPRITE.png',
                        excludeFromSemantics: true,
                      ),
                    )
                  : Transform.flip(
                      flipX: !hummingbird,
                      child: _StoryAtlasFrame(
                        assetDirectory: jempeSceneAssets,
                        file: 'R02_AVES_ATLAS_ALAS.png',
                        rows: 2,
                        row: hummingbird ? 0 : 1,
                        column: frame,
                      ),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _StoryAtlasFrame extends StatelessWidget {
  const _StoryAtlasFrame({
    required this.file,
    required this.rows,
    required this.row,
    required this.column,
    this.assetDirectory = storySceneAssets,
  });

  final String file, assetDirectory;
  final int rows, row, column;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final width = bounds.maxWidth;
      final height = bounds.maxHeight;
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: width * 3,
          maxWidth: width * 3,
          minHeight: height * rows,
          maxHeight: height * rows,
          child: Transform.translate(
            offset: Offset(-column * width, -row * height),
            child: Image.asset(
              '$assetDirectory/$file',
              fit: BoxFit.fill,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
        ),
      );
    },
  );
}
