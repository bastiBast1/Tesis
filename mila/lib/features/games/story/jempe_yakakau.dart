import 'auju_nantu.dart';

const jempeSceneAssets =
    "assets/mila/minijuegos/mj03/relatos/r02_jempe_yakakau/escenas_prototipo";

const jempeYakakau = [
  (
    title: "La propuesta de Etsa",
    image: "R02_E01_ARTE_RELATO.png",
    lines: <StoryLine>[
      (
        speaker: "Mila",
        spanish: "Querían casarse con la hija de Etsa.",
        awajun: "Etsa nawanjin jukitatus sumainau.",
      ),
      (
        speaker: "Mila",
        spanish: "Etsa decidió que el más trabajador se casaría con su hija y repartió el terreno entre ambos para que trabajaran.",
        awajun: "Etsa, yaki takatjinnaita nunú jukiti mina nawanjun tusa nugkan mai akantuku takastinme tusa.",
      ),
      (
        speaker: "Mila",
        spanish: "Picaflor · Tatatao · Sol · Chacra",
        awajun: "Jempe · Yakakau · Etsa · Aja",
      ),
    ],
    prompt: "¿A quién quieres acompañar primero?",
    choices: <StoryChoice>[
      (label: "Jempe", detail: "Jempe observa la parcela que deberá preparar."),
      (
        label: "Yakakau",
        detail: "Yakakau examina su terreno junto a una loma.",
      ),
      (
        label: "Etsa",
        detail: "Etsa señala el terreno que repartió entre los dos.",
      ),
    ],
  ),
  (
    title: "La prueba de trabajo",
    image: "R02_E02_ARTE_RELATO.png",
    lines: <StoryLine>[
      (
        speaker: "Mila",
        spanish: "Yakakau hacía rodar piedras desde una loma para aparentar que trabajaba mucho.",
        awajun: "Yakakau takawapi tujutti tusa kayan tampetnum iwajá akagkeak tutugmitkau.",
      ),
      (
        speaker: "Mila",
        spanish: "Jempe, en cambio, sí estaba realizando su trabajo.",
        awajun: "Tujash Jempek takamtak beekmak takau.",
      ),
      (
        speaker: "Mila",
        spanish: "Todos los días Yakakau continuaba produciendo ruido con las piedras.",
        awajun: "Kashi kashinig Yakakauk tutug tutugmitkakua kintamu.",
      ),
      (
        speaker: "Mila",
        spanish: "Jempe seguía limpiando el monte y trabajando en su parcela.",
        awajun: "Jempek, beekmak, numi ajag emau.",
      ),
      (speaker: "Mila", spanish: "Piedra", awajun: "Kaya"),
    ],
    prompt: "Explora lo que pasó en la prueba.",
    choices: <StoryChoice>[
      (label: "Kaya", detail: "Mira cómo baja la piedra por la loma."),
      (label: "Aja", detail: "Los surcos muestran cómo se preparó la tierra."),
      (label: "Jempe", detail: "Jempe despeja y prepara su terreno."),
    ],
  ),
  (
    title: "Etsa juzga por las apariencias",
    image: "R02_E03_ARTE_RELATO.png",
    lines: <StoryLine>[
      (
        speaker: "Etsa",
        spanish: "Yakakau trabaja mucho; sírvele bastante masato, pero a Jempe sírvele poco.",
        awajun: "Yakakau senchi takawai, nijamanch bete ajamsata, jempek pipish ajamsata.",
      ),
      (
        speaker: "Mila",
        spanish: "La hija hizo lo que Etsa le había indicado.",
        awajun: "Etsa tibaunak imatiksag umiau nawanjig.",
      ),
      (
        speaker: "Mila",
        spanish:
            "El estómago de Jempe se hizo pequeño porque recibía poco masato.",
        awajun: "Jempe tantanen chuwijú nijamanch uchuchiji suwa suwam.",
      ),
      (speaker: "Mila", spanish: "Masato", awajun: "Nijamanch"),
    ],
    prompt: "¿Qué recipiente contiene más nijamanch?",
    choices: <StoryChoice>[
      (
        label: "El recipiente pequeño",
        detail:
            "Aquí hay menos nijamanch. Vuelve a comparar las dos porciones.",
      ),
      (
        label: "El recipiente grande",
        detail:
            "Aquí hay más nijamanch. Etsa mandó servir esta porción a Yakakau.",
      ),
    ],
  ),
  (
    title: "Etsa descubre la verdad",
    image: "R02_E04_ARTE_RELATO.png",
    lines: <StoryLine>[
      (
        speaker: "Mila",
        spanish:
            "Etsa fue a comprobar si los dos realmente estaban trabajando.",
        awajun: "Etsa dekas takainawash tusa diyak weu.",
      ),
      (
        speaker: "Mila",
        spanish: "Etsa encontró a Yakakau haciendo rodar piedras.",
        awajun: "Nunikmá wainkau Yakakaun kaya akagke pujuttaman.",
      ),
      (
        speaker: "Mila",
        spanish: "Cuando observó a Jempe, encontró una chacra que había sido preparada y cultivada.",
        awajun: "Jempé diikmá wainkau aja ajamí ajakma pujuttaman.",
      ),
      (
        speaker: "Mila",
        spanish: "Etsa regresó y contó a su hija lo que había descubierto.",
        awajun: "Waketki nawanjin ujakú.",
      ),
    ],
    prompt: "¿Qué prueba quieres examinar?",
    choices: <StoryChoice>[
      (
        label: "Kaya",
        detail: "El ruido venía de las piedras que hacía rodar Yakakau.",
      ),
      (
        label: "Aja",
        detail: "La chacra cultivada muestra el trabajo de Jempe.",
      ),
      (
        label: "Etsa",
        detail: "Etsa comprobó qué ocurría al observar ambos terrenos.",
      ),
    ],
  ),
  (
    title: "La transformación de Jempe y Yakakau",
    image: "R02_E05_ARTE_RELATO.png",
    lines: <StoryLine>[
      (
        speaker: "Mila",
        spanish: "A Yakakau le sirvieron masato mezclado con ají y sugkip.",
        awajun: "Dutikam, Yakakaun nijamchin sugkip, jimajai pachimag susau.",
      ),
      (
        speaker: "Mila",
        spanish: "A Jempe le dieron un recipiente lleno.",
        awajun: "Jempenak bete aimak susau.",
      ),
      (
        speaker: "Mila",
        spanish: "A Yakakau le ardió la garganta, su cuello se volvió rojo y terminó transformándose en ave.",
        awajun: "Yakakau uwan suwen tejeká bebeshmakua kapa awasau nunik untsumkatakamá pishak najanea weu.",
      ),
      (
        speaker: "Mila",
        spanish: "Jempe intentó terminar su bebida y después se transformó en picaflor y salió volando.",
        awajun: "Nunitai jempek nijamchin amuktakamá jempe najanea nanak weu.",
      ),
      (
        speaker: "Mila",
        spanish: "Por eso, según el relato, Yakakau tiene el cuello rojo.",
        awajun: "Nunikaju asa, Yakakauk suwe kapantua nunak nuninai.",
      ),
      (
        speaker: "Mila",
        spanish: "Por eso Jempe frecuenta las flores y se alimenta de su néctar, relacionado en el relato con el tamaño pequeño de su estómago.",
        awajun: "Tujash Jempek senchi yagkujan bukunnai tantané uchuchiji wajasú asamtai.",
      ),
    ],
    prompt: "",
    choices: <StoryChoice>[],
  ),
];

const jempeQuestions = [
  (
    prompt: "Tujash Jempek takamtak beekmak takau.",
    choices: ["Jempe", "Yakakau", "Etsa"],
    answer: "Jempe",
  ),
  (
    prompt: "Yakakau takawapi tujutti tusa kayan tampetnum iwajá akagkeak tutugmitkau.",
    choices: ["Kaya", "Aja", "Nijamanch"],
    answer: "Kaya",
  ),
  (
    prompt: "Etsa dekas takainawash tusa diyak weu.",
    choices: ["Jempe", "Etsa", "Yakakau"],
    answer: "Etsa",
  ),
];
