import 'package:material_ui/material_ui.dart';

enum MathDiagram {
  baskets,
  addition,
  repetition,
  position,
  pictogram,
  tens,
  difference,
  sequence,
  length,
  votes,
}

const _green = Color(0xFF2F6550);
const _orange = Color(0xFFAA5525);
const _ink = Color(0xFF32271B);
const _mathArt = 'assets/mila/matematica';

class MathLessonDiagram extends StatelessWidget {
  const MathLessonDiagram({
    super.key,
    required this.diagram,
    this.onSelectBasket,
    this.selectedBasket,
  });

  final MathDiagram diagram;
  final ValueChanged<String>? onSelectBasket;
  final String? selectedBasket;

  @override
  Widget build(BuildContext context) => switch (diagram) {
    MathDiagram.baskets => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _basket('Canasta A', 6)),
            const SizedBox(width: 8),
            Expanded(child: _basket('Canasta B', 4)),
          ],
        ),
      ),
    ),
    MathDiagram.addition => _groups(const [
      ('Al inicio', 7, _green),
      ('Agregamos', 4, _orange),
    ], caption: 'Cada ficha representa una yuca.'),
    MathDiagram.repetition => Semantics(
      label: 'Grande, pequeña, pequeña. Grande, pequeña, pequeña.',
      excludeSemantics: true,
      child: _sequence([
        for (final big in [true, false, false, true, false, false])
          _token(big ? _green : _orange, big ? 35 : 21),
        _number('?'),
      ]),
    ),
    MathDiagram.position => Semantics(
      label: 'Dibujo de una caja con semillas encima de una mesa.',
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            width: 130,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDD5),
              border: Border.all(color: _orange, width: 3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _sequence([for (var i = 0; i < 3; i++) _token(_green, 20)]),
          ),
          Container(width: 195, height: 11, color: _ink),
          SizedBox(
            width: 155,
            height: 28,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 2; i++) Container(width: 10, color: _ink),
              ],
            ),
          ),
        ],
      ),
    ),
    MathDiagram.pictogram => _chart(const [
      ('Plátano', 4, _green),
      ('Papaya', 2, _orange),
    ], caption: 'Cada ficha vale un voto.'),
    MathDiagram.tens => _groups(const [
      ('Primer grupo', 10, _green),
      ('Segundo grupo', 10, _green),
      ('Yucas sueltas', 4, _orange),
    ]),
    MathDiagram.difference => _sequence([
      _number('18'),
      _number('…'),
      _number('26'),
    ]),
    MathDiagram.sequence => _sequence([
      for (final number in ['4', '7', '10', '13', '?', '?']) _number(number),
    ]),
    MathDiagram.length => _chart(
      const [('Tira A', 8, _green), ('Tira B', 5, _orange)],
      rectangular: true,
      caption: 'Los palitos miden lo mismo.',
    ),
    MathDiagram.votes => _chart(const [
      ('Plátano', 9, _green),
      ('Papaya', 6, _orange),
      ('Piña', 4, _ink),
    ], caption: 'Cada ficha vale un voto.'),
  };

  Widget _caption(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(color: _ink, fontSize: 17),
  );

  Widget _basket(String label, int count) {
    final selected = selectedBasket == label;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        key: ValueKey(label),
        onPressed: onSelectBasket == null ? null : () => onSelectBasket!(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: _ink,
          backgroundColor: selected ? const Color(0xFFFFE9A9) : Colors.white,
          side: BorderSide(
            color: selected ? _orange : _green,
            width: selected ? 3 : 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        ),
        child: SizedBox(
          width: 151,
          child: Column(
            children: [
              Image.asset(
                '$_mathArt/math_canasta.png',
                height: 64,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Semantics(
                label: '$count yucas',
                excludeSemantics: true,
                child: _sequence([
                  for (var i = 0; i < count; i++)
                    Image.asset(
                      '$_mathArt/math_yuca.png',
                      width: 38,
                      height: 28,
                    ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groups(List<(String, int, Color)> groups, {String? caption}) =>
      Column(
        children: [
          if (caption != null) _caption(caption),
          const SizedBox(height: 8),
          _sequence([
            for (final (label, count, color) in groups)
              Semantics(
                label: '$label: $count fichas',
                excludeSemantics: true,
                child: Container(
                  width: 190,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: color, width: 2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      _caption(label),
                      const SizedBox(height: 10),
                      _sequence([
                        for (var i = 0; i < count; i++) _token(color, 24),
                      ]),
                    ],
                  ),
                ),
              ),
          ]),
        ],
      );

  Widget _chart(
    List<(String, int, Color)> groups, {
    required String caption,
    bool rectangular = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _caption(caption),
      const SizedBox(height: 8),
      for (final (label, count, color) in groups)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Semantics(
            label: '$label: $count ${rectangular ? 'palitos' : 'votos'}',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 78,
                  child: Text(label, style: const TextStyle(fontSize: 17)),
                ),
                Expanded(
                  child: Wrap(
                    spacing: rectangular ? 2 : 6,
                    runSpacing: 5,
                    children: [
                      for (var i = 0; i < count; i++)
                        if (rectangular)
                          Container(width: 21, height: 18, color: color)
                        else
                          _token(color, 19),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget _sequence(List<Widget> children) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 6,
    runSpacing: 6,
    children: children,
  );

  Widget _token(Color color, double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  Widget _number(String value) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _green, width: 2),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      value,
      style: const TextStyle(
        color: _ink,
        fontSize: 26,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
