import 'package:material_ui/material_ui.dart';

import '../../features/animations/adventure_motion.dart';
import '../../features/animations/mila_character.dart';

const adventureCream = Color(0xFFFFF2D2);
const adventureWood = Color(0xFF542A13);
const _assets = 'assets/mila';
const milaPortraitAsset = '$_assets/personajes/mila_guia.png';
const baguaLandscapeAsset = '$_assets/fondos/bagua_rio_estilizado.jpg';
const _woodBanner = '$_assets/ui_banner_madera.png';

class AdventureBackdrop extends StatelessWidget {
  const AdventureBackdrop({
    super.key,
    required this.child,
    this.animated = true,
    this.landscapeAsset = baguaLandscapeAsset,
  });

  final Widget child;
  final bool animated;
  final String landscapeAsset;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        landscapeAsset,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF28604C)),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00092E19), Color(0x55092E19)],
          ),
        ),
      ),
      if (animated) const ForestAmbience(),
      SafeArea(child: child),
    ],
  );
}

class WoodenSign extends StatelessWidget {
  const WoodenSign(this.title, {super.key, this.hero = false});

  final String title;
  final bool hero;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: hero ? 480 : 680),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Image.asset(
            _woodBanner,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 38,
            vertical: hero ? 22 : 19,
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: adventureCream,
              fontSize: hero ? 34 : 27,
              height: 1.08,
              fontWeight: FontWeight.w900,
              shadows: const [
                Shadow(
                  color: adventureWood,
                  offset: Offset(0, 2),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class MilaScene extends StatelessWidget {
  const MilaScene({
    super.key,
    required this.child,
    this.hero = false,
    this.state = MilaState.idle,
    this.fullBody = false,
    this.portraitVisible = true,
    this.preloadGreeting = false,
    this.repeatSpeech = false,
    this.portraitHeight,
    this.portraitBreakpoint = 680,
    this.softenPortraitBase = false,
  });

  final Widget child;
  final bool hero;
  final MilaState state;
  final bool fullBody;
  final bool portraitVisible;
  final bool preloadGreeting;
  final bool repeatSpeech;
  final double? portraitHeight;
  final double portraitBreakpoint;
  final bool softenPortraitBase;

  Widget _portrait(double width, double height) {
    Widget portrait = MilaCharacter(
      state: state,
      fullBody: fullBody,
      preloadGreeting: preloadGreeting,
      repeatSpeech: repeatSpeech,
      requirePreloaded: hero,
      fallback: Image.asset(
        milaPortraitAsset,
        fit: BoxFit.contain,
        alignment: softenPortraitBase
            ? Alignment.bottomCenter
            : Alignment.center,
        semanticLabel: 'Mila, guía de la aventura',
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
    if (softenPortraitBase) {
      portrait = ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.transparent],
          stops: [.85, .99],
        ).createShader(bounds),
        child: portrait,
      );
    }
    return SizedBox(
      width: width,
      height: height,
      child: Opacity(opacity: portraitVisible ? 1 : 0, child: portrait),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < portraitBreakpoint;
      final portrait = _portrait(
        compact
            ? (hero ? 240 : 130)
            : constraints.maxWidth * (hero ? .45 : .25),
        portraitHeight ?? (compact ? (hero ? 225 : 130) : (hero ? 450 : 330)),
      );
      Widget layout(Widget portrait) => compact
          ? Column(children: [portrait, const SizedBox(height: 16), child])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                portrait,
                const SizedBox(width: 22),
                Expanded(child: child),
              ],
            );
      return hero
          ? layout(portrait)
          : GuideMotion(portrait: portrait, builder: layout);
    },
  );
}

class AdventureScaffold extends StatelessWidget {
  const AdventureScaffold({
    super.key,
    required this.title,
    required this.children,
    this.landscapeAsset = baguaLandscapeAsset,
    this.centerContent = false,
  });

  final String title;
  final List<Widget> children;
  final String landscapeAsset;
  final bool centerContent;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AdventureBackdrop(
      landscapeAsset: landscapeAsset,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Row(
                  children: [
                    Material(
                      color: adventureCream,
                      shape: const CircleBorder(),
                      elevation: 3,
                      child: const ControlMotion(
                        child: BackButton(color: adventureWood),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Center(child: WoodenSign(title))),
                    const SizedBox(width: 56),
                  ],
                ),
              ),
              Expanded(
                child: centerContent
                    ? LayoutBuilder(
                        builder: (context, constraints) =>
                            SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                16,
                                28,
                              ),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: (constraints.maxHeight - 42)
                                      .clamp(0.0, double.infinity)
                                      .toDouble(),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: children,
                                ),
                              ),
                            ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                        children: children,
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class AdventureCard extends StatelessWidget {
  const AdventureCard({
    super.key,
    required this.title,
    required this.color,
    required this.onTap,
    this.icon,
    this.art,
    this.description,
  });

  final String title;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;
  final String? art;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final isModule = art == null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: const BorderSide(color: Color(0xFFFFDA79), width: 3),
    );
    return ControlMotion(
      child: Material(
        color: isModule ? color : adventureCream,
        shape: shape,
        elevation: 5,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
                child: switch (art) {
                  final String asset => Ink(
                    decoration: BoxDecoration(
                      color: Color.lerp(adventureCream, color, .15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Image.asset(
                      asset,
                      height: 108,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                  null => Center(
                    child: Ink(
                      decoration: const BoxDecoration(
                        color: adventureCream,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: Color(0xFFFFDA79), width: 3),
                        ),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Icon(icon, size: 38, color: color),
                    ),
                  ),
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    color: isModule ? Colors.white : adventureWood,
                  ),
                ),
              ),
              if (description case final String detail)
                Ink(
                  color: adventureCream,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                  child: Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: adventureWood,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdventurePanel extends StatelessWidget {
  const AdventurePanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    color: adventureCream,
    margin: EdgeInsets.zero,
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: const BorderSide(color: Color(0xFFFFDA79), width: 2),
    ),
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
}

final ButtonStyle adventureButtonStyle = FilledButton.styleFrom(
  backgroundColor: const Color(0xFFFFCF44),
  foregroundColor: adventureWood,
  minimumSize: const Size(0, 56),
  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
  textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
  side: const BorderSide(color: Color(0xFFFFEAA4), width: 2),
);
