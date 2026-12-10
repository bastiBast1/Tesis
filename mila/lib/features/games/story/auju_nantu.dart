const storySceneAssets =
    'assets/mila/minijuegos/mj03/relatos/r01_auju_nantu/escenas_4x3';

typedef StoryLine = ({String speaker, String spanish, String? awajun});
typedef StoryChoice = ({String label, String detail});

const aujuNantu = [
  (
    title: 'La chacra de los zapallos',
    image: 'R01_E01_CHACRA_Auju_Nantu.png',
    lines: <StoryLine>[
      (
        speaker: 'Mila',
        spanish: 'Hoy conoceremos la historia de Auju y Nantu. Hace mucho tiempo, ambos vivían cerca de una chacra donde crecían zapallos.',
        awajun: null,
      ),
      (
        speaker: 'Mila',
        spanish: 'La bebida favorita de Nantu era el zapallo.',
        awajun: 'Nantu wakesa umutaijik yuwí ajakui.',
      ),
      (
        speaker: 'Nantu',
        spanish: 'Auju, ¿ya están maduros los zapallos?',
        awajun: null,
      ),
      (
        speaker: 'Auju',
        spanish: 'Todavía no están maduros.',
        awajun: 'Eke tsamatsui.',
      ),
    ],
    prompt: '¿Qué exploramos primero?',
    choices: <StoryChoice>[
      (label: 'Yuwí', detail: 'Yuwí es el zapallo que crecía en la chacra.'),
      (label: 'Auju', detail: 'Auju cuidaba los zapallos de la chacra.'),
      (label: 'Nantu', detail: 'A Nantu le gustaba la bebida de zapallo.'),
    ],
  ),
  (
    title: 'El secreto de Auju',
    image: 'R01_E02_TINAJA_EXPRESIONES.png',
    lines: <StoryLine>[
      (
        speaker: 'Mila',
        spanish: 'Los días pasaron. Auju continuaba diciendo que los zapallos estaban verdes. Sin embargo, Nantu empezó a sospechar que algo sucedía.',
        awajun: null,
      ),
      (
        speaker: 'Nantu',
        spanish: 'Cada vez que pregunto, recibo la misma respuesta. Quiero comprobar qué está pasando.',
        awajun: null,
      ),
      (
        speaker: 'Mila',
        spanish: 'Nantu descubrió a Auju bebiendo de una tinaja que había mantenido escondida.',
        awajun:
            'Aujuk ichinkan ukbaun juki, yuwí tuwimá umu pujuttaman wainkau.',
      ),
      (
        speaker: 'Nantu',
        spanish: 'Ahora comprendo lo que estaba ocurriendo.',
        awajun: null,
      ),
    ],
    prompt: '¿Qué queremos observar?',
    choices: <StoryChoice>[
      (label: 'Yuwí', detail: 'Observa los zapallos maduros.'),
      (label: 'Jéga', detail: 'Observa el interior de la vivienda.'),
      (label: 'Auju', detail: 'Observa a Auju junto a la tinaja.'),
    ],
  ),
  (
    title: 'El viaje de Nantu',
    image: 'R01_E03_ASCENSO_EXPRESIONES.png',
    lines: <StoryLine>[
      (
        speaker: 'Mila',
        spanish: 'Nantu, disgustado por lo sucedido, decidió marcharse al cielo. Antes de partir, habló con su hijo.',
        awajun: null,
      ),
      (
        speaker: 'Nantu',
        spanish: 'Cuando llegue tu madre, dile que me voy al cielo.',
        awajun: 'Duku tamtaig ujaktá nayaim wegajai.',
      ),
      (
        speaker: 'Mila',
        spanish: 'Nantu comenzó a subir por una larga cuerda. Cuando Auju volvió, su hijo le comunicó que su padre se había marchado.',
        awajun: null,
      ),
      (
        speaker: 'Auju',
        spanish: '¡Mi esposo me deja!',
        awajun: '¡Wau! Aishua ukujua.',
      ),
      (
        speaker: 'Mila',
        spanish: 'Auju corrió hacia la cuerda e intentó alcanzar a Nantu. Pero él ya estaba mucho más arriba.',
        awajun: null,
      ),
    ],
    prompt: 'Sigue el ascenso de Nantu.',
    choices: <StoryChoice>[
      (label: 'Nantu', detail: 'Nantu siguió subiendo hacia las nubes.'),
    ],
  ),
  (
    title: 'La transformación de Auju',
    image: 'R01_E04_TRANSFORMACION_EXPRESIONES.png',
    lines: <StoryLine>[
      (
        speaker: 'Mila',
        spanish: 'Auju siguió subiendo, pero la cuerda se rompió y ella cayó a la tierra. Entonces apareció Etsa.',
        awajun: null,
      ),
      (
        speaker: 'Mila',
        spanish: 'El zapallo que Auju había bebido se convirtió en arcilla. Etsa pronunció sus palabras y Auju se transformó en un ave.',
        awajun: null,
      ),
      (
        speaker: 'Mila',
        spanish: 'Entonces se transformó en pájaro y se fue volando.',
        awajun: 'Tima pishak najanea nanak weu.',
      ),
    ],
    prompt: '¿A quién observamos?',
    choices: <StoryChoice>[
      (label: 'Auju', detail: 'Auju se transformó en un ave.'),
      (label: 'Nantu', detail: 'Nantu ya estaba en el cielo.'),
      (label: 'Etsa', detail: 'Etsa apareció durante la transformación.'),
    ],
  ),
  (
    title: 'La voz nocturna',
    image: 'R01_E05_BOSQUE_LUNAR_VUELO.png',
    lines: <StoryLine>[
      (
        speaker: 'Mila',
        spanish: 'Auju ya no tenía su antigua forma. Ahora era un ave que habitaba el bosque.',
        awajun: null,
      ),
      (
        speaker: 'Mila',
        spanish:
            'Por eso, cuando aparece la luna, se escucha el lamento de Auju.',
        awajun: 'Nantu tatai Auju buuta nunak aniau tuajame.',
      ),
      (
        speaker: 'Mila',
        spanish: 'Así termina Auju nantujai. Este relato explica, desde la tradición oral awajún, por qué se relaciona el canto de la ayaymama con la aparición de la luna.',
        awajun: null,
      ),
    ],
    prompt: '',
    choices: <StoryChoice>[],
  ),
];

const aujuQuestions = [
  (
    prompt: '¿Quién ascendió al cielo?',
    choices: ['Auju', 'Nantu', 'Etsa'],
    answer: 'Nantu',
  ),
  (
    prompt: '¿Quién se transformó en ave?',
    choices: ['Nantu', 'Auju', 'Etsa'],
    answer: 'Auju',
  ),
];
