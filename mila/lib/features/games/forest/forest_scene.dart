import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../dialogue_catalog.dart';
import 'forest_mission.dart';

const forestSceneAsset = '$mj01Assets/mj01_m01_bosque.png';
const forestSceneAspectRatio = 1672 / 941;
const showForestHotspots = bool.fromEnvironment('MILA_MJ01_HOTSPOTS');

class ForestHotspots {
  ForestHotspots._(this._regions);

  final Map<ForestObject, (String, Path)> _regions;

  static Future<ForestHotspots> load(
    AssetBundle bundle, {
    ForestMission mission = exploringForest,
  }) => bundle.loadStructuredData('$mj01Assets/${mission.hotspotsFile}', (
    source,
  ) async {
    final data = jsonDecode(source) as Map<String, dynamic>;
    final hotspots = (data['hotspots'] as List).cast<Map<String, dynamic>>();
    return ForestHotspots._({
      for (final challenge in mission.challenges)
        challenge.target: _region(
          hotspots.singleWhere(
            (row) => row['id'] == challenge.target.hotspotId,
          ),
        ),
    });
  });

  static (String, Path) _region(Map<String, dynamic> row) {
    final path = Path();
    for (final polygon in row['polygons'] as List) {
      path.addPolygon([
        for (final point in polygon as List)
          Offset((point[0] as num).toDouble(), (point[1] as num).toDouble()),
      ], true);
    }
    return (row['label_es'] as String, path);
  }

  static Rect fittedRect(Size viewport) => Alignment.center.inscribe(
    applyBoxFit(BoxFit.contain, const Size(1672, 941), viewport).destination,
    Offset.zero & viewport,
  );

  /// Path.contains uses the path winding rule to test each polygon interior.
  ForestObject? hitTest(Offset position, Size viewport) {
    final rect = fittedRect(viewport);
    if (!rect.contains(position)) return null;
    final normalized = Offset(
      (position.dx - rect.left) / rect.width,
      (position.dy - rect.top) / rect.height,
    );
    for (final MapEntry(key: object, value: (_, path)) in _regions.entries) {
      if (path.contains(normalized)) return object;
    }
    return null;
  }
}

class ForestScene extends StatelessWidget {
  const ForestScene({
    super.key,
    required this.hotspots,
    required this.onObject,
    required this.canAnswer,
    required this.highlighted,
    required this.highlightRevision,
    required this.correct,
    this.sceneAsset = forestSceneAsset,
  });

  final ForestHotspots hotspots;
  final String sceneAsset;
  final ValueChanged<ForestObject?> onObject;
  final bool canAnswer;
  final ForestObject? highlighted;
  final int highlightRevision;
  final bool correct;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: forestSceneAspectRatio,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final viewport = constraints.biggest;
          final rect = ForestHotspots.fittedRect(viewport);
          final reducedMotion = MediaQuery.disableAnimationsOf(context);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapUp: canAnswer
                ? (details) {
                    if (rect.contains(details.localPosition)) {
                      onObject(
                        hotspots.hitTest(details.localPosition, viewport),
                      );
                    }
                  }
                : null,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  sceneAsset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
                if (canAnswer)
                  for (final MapEntry(key: object, value: (label, path))
                      in hotspots._regions.entries)
                    Positioned.fromRect(
                      rect: _inScene(path.getBounds(), rect),
                      child: Semantics(
                        label: label,
                        button: true,
                        onTap: () => onObject(object),
                        child: const SizedBox.expand(),
                      ),
                    ),
                IgnorePointer(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey((highlighted, highlightRevision)),
                    tween: Tween(begin: highlighted == null ? 0 : 1, end: 0),
                    duration: const Duration(milliseconds: 950),
                    builder: (context, value, _) => CustomPaint(
                      painter: _RegionPaint(
                        hotspots,
                        rect,
                        highlighted,
                        reducedMotion && value > 0 ? .75 : value,
                        correct,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

Rect _inScene(Rect region, Rect scene) => Rect.fromLTRB(
  scene.left + region.left * scene.width,
  scene.top + region.top * scene.height,
  scene.left + region.right * scene.width,
  scene.top + region.bottom * scene.height,
);

class _RegionPaint extends CustomPainter {
  const _RegionPaint(
    this.hotspots,
    this.rect,
    this.target,
    this.opacity,
    this.correct,
  );

  final ForestHotspots hotspots;
  final Rect rect;
  final ForestObject? target;
  final double opacity;
  final bool correct;

  @override
  void paint(Canvas canvas, Size size) {
    if (rect.isEmpty || (!showForestHotspots && opacity == 0)) return;
    final transform = Matrix4.identity()
      ..setEntry(0, 0, rect.width)
      ..setEntry(1, 1, rect.height)
      ..setEntry(0, 3, rect.left)
      ..setEntry(1, 3, rect.top);
    for (final MapEntry(key: object, value: (_, region))
        in hotspots._regions.entries) {
      final active = object == target && opacity > 0;
      if (!active && !showForestHotspots) continue;
      final path = region.transform(transform.storage);
      final color = active
          ? (correct ? const Color(0xFFE6FF94) : const Color(0xFFFFDE71))
          : const Color(0xFF81F2FF);
      final strength = active ? opacity : .65;
      canvas.drawPath(
        path,
        Paint()..color = color.withValues(alpha: strength * .18),
      );
      if (active) {
        canvas.drawPath(
          path,
          Paint()
            ..color = color.withValues(alpha: strength)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: strength)
          ..style = PaintingStyle.stroke
          ..strokeWidth = active ? 2.5 : 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_RegionPaint old) =>
      old.rect != rect ||
      old.target != target ||
      old.opacity != opacity ||
      old.correct != correct ||
      old.hotspots != hotspots;
}
