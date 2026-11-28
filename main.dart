import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------- Sauvegarde ----------

late SharedPreferences prefs;
final Set<int> completed = {};

void saveProgress() =>
    prefs.setStringList('completed', completed.map((e) => '$e').toList());

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();
  completed.addAll((prefs.getStringList('completed') ?? []).map(int.parse));
  runApp(const RobotCodeApp());
}

// ---------- Données du jeu ----------

enum Cmd { forward, left, right, rep2, rep3, rep4 }

const repeatCount = {Cmd.rep2: 2, Cmd.rep3: 3, Cmd.rep4: 4};

class Level {
  final String title, hint;
  final int startX, startY, startDir; // dir: 0=haut 1=droite 2=bas 3=gauche
  final int goalX, goalY, maxBlocks;
  final Set<int> walls; // position = y * 5 + x
  final bool loops;
  const Level(this.title, this.hint, this.startX, this.startY, this.startDir,
      this.goalX, this.goalY, this.maxBlocks,
      {this.walls = const {}, this.loops = false});
}

const levels = [
  Level("Premiers pas", "Fais avancer le robot jusqu'à l'étoile !", 0, 2, 1, 4, 2, 6),
  Level("Premier virage", "Avance, tourne, puis avance encore.", 0, 4, 0, 3, 1, 9),
  Level("Les boucles", "Les blocs « répéter » économisent des blocs !", 0, 4, 0, 4, 0, 7, loops: true),
  Level("Le mur", "Contourne le mur marron.", 0, 0, 1, 4, 4, 12, walls: {2, 7, 12}),
  Level("L'escargot", "Utilise les boucles pour atteindre le centre.", 0, 0, 1, 2, 2, 7, loops: true),
  Level("L'escalier", "Tourne à gauche, puis à droite, comme un escalier.", 0, 4, 1, 2, 2, 7),
  Level("Demi-tour", "Pour faire demi-tour, tourne deux fois !", 4, 0, 1, 0, 0, 6, loops: true),
  Level("Boucle de virages", "Une boucle peut aussi répéter un virage.", 2, 0, 0, 2, 4, 6, loops: true),
  Level("Trois fois droite", "Tourner 3 fois à droite, c'est comme tourner une fois à gauche !", 4, 4, 0, 0, 0, 7, loops: true),
  Level("Autour du mur", "Un mur te barre la route : fais le tour !", 1, 1, 1, 1, 3, 10, walls: {11, 12, 13}, loops: true),
  Level("Le grand mur", "Un long mur bloque la route : passe par le bas.", 0, 0, 2, 4, 2, 10, walls: {1, 6, 11, 16}, loops: true),
  Level("Les piliers", "Évite les piliers marron.", 0, 0, 2, 4, 4, 7, walls: {6, 8, 16, 18}, loops: true),
  Level("Du centre", "Pars du milieu et rejoins le coin !", 2, 2, 0, 0, 4, 8, loops: true),
  Level("Le coffre", "L'étoile est dans un coffre : trouve la seule entrée.", 0, 4, 1, 2, 2, 7, walls: {7, 11, 13}, loops: true),
  Level("Au-dessus du mur", "Passe par le haut pour contourner le mur.", 0, 2, 1, 4, 2, 11, walls: {7, 12, 17}, loops: true),
  Level("Le U", "Suis le couloir en forme de U.", 0, 0, 2, 4, 0, 10, walls: {1, 2, 3, 6, 7, 8}, loops: true),
  Level("Le détour", "Le chemin direct est bloqué, trouve un détour.", 0, 4, 0, 4, 4, 8, walls: {21, 22, 23}, loops: true),
  Level("Le serpent", "Longe le mur comme un serpent.", 0, 0, 1, 0, 2, 10, walls: {5, 6, 7, 8}, loops: true),
  Level("Le slalom", "Zigzague entre les murs.", 0, 0, 1, 4, 0, 14, walls: {1, 6, 11, 13, 18, 23}, loops: true),
  Level("Dents de scie", "Monte, descend... trouve le bon rythme.", 0, 0, 1, 4, 0, 13, walls: {3, 6, 8, 11, 13, 16, 18, 21}, loops: true),
  Level("Le labyrinthe", "Un vrai labyrinthe ! Réfléchis avant de lancer.", 0, 0, 1, 4, 0, 13, walls: {3, 5, 6, 8, 16, 17, 18}, loops: true),
  Level("Pas de boucle", "Ici, pas de boucle : compte bien tes blocs !", 0, 4, 1, 4, 0, 11, walls: {15, 16, 17, 18}),
  Level("Le grand tour", "Un long mur ! Fais le tour pour atteindre l'étoile.", 0, 0, 1, 0, 2, 10, walls: {5, 6, 7, 8}, loops: true),
  Level("Vers le centre", "Rejoins l'étoile au centre.", 4, 0, 3, 2, 2, 7, loops: true),
  Level("Le serpent géant", "Dernier défi ! Suis le chemin en zigzag.", 0, 4, 0, 0, 0, 13, walls: {5, 6, 7, 8, 16, 17, 18, 19}, loops: true),
];

class RunStep {
  final Cmd cmd;
  final List<int> idx;
  RunStep(this.cmd, this.idx);
}

// ---------- Style ----------

const appBackground = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFD6E4FF), Color(0xFFFFF4E0)],
  ),
);

class RobotCodeApp extends StatelessWidget {
  const RobotCodeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Robot Code',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const HomeScreen(),
      );
}

// ---------- Tutoriel ----------

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});
  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final controller = PageController();
  int page = 0;

  static const pages = [
    [
      '🤖',
      'Bienvenue !',
      'Aide le robot à attraper l\'étoile ⭐.\n\nPour cela, tu vas lui donner des ordres, comme un vrai programmeur !'
    ],
    [
      '🧩',
      'Choisis tes blocs',
      'Touche les blocs colorés pour construire ton programme :\n\n⬆️ Avancer : le robot avance d\'une case\n↰ Gauche et ↱ Droite : il tourne sur place\n\nTouche un bloc de ton programme pour l\'enlever.'
    ],
    [
      '▶️',
      'Appuie sur Lancer',
      'Le robot fait tes blocs un par un, dans l\'ordre.\n\nLa flèche sur le robot montre où il regarde. Gauche et Droite sont toujours vus par le robot, pas par toi !'
    ],
    [
      '🔁',
      'Les boucles',
      'Un bloc 🔁 ×3 répète le bloc qui vient juste après, 3 fois.\n\n🔁 ×3 puis ⬆️ Avancer = avancer 3 fois. Pratique pour gagner des blocs !'
    ],
    [
      '🧱',
      'Bon à savoir',
      'Le robot ne peut pas traverser les murs.\n\nTu as un nombre de blocs limité à chaque niveau.\n\nSi tu rates, ce n\'est pas grave : change ton programme et relance !'
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final last = page == pages.length - 1;
    return Scaffold(
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          child: Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Passer')),
            ),
            Expanded(
              child: PageView(
                controller: controller,
                onPageChanged: (i) => setState(() => page = i),
                children: [
                  for (final p in pages)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(p[0], style: const TextStyle(fontSize: 90)),
                            const SizedBox(height: 16),
                            Text(p[1],
                                style: const TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            Text(p[2],
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 18)),
                          ]),
                    ),
                ],
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < pages.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.all(4),
                  width: i == page ? 22 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                      color: i == page ? Colors.indigo : Colors.indigo.shade100,
                      borderRadius: BorderRadius.circular(5)),
                ),
            ]),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    if (last) {
                      Navigator.pop(context);
                    } else {
                      controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut);
                    }
                  },
                  child: Text(last ? 'C\'est parti !' : 'Suivant',
                      style: const TextStyle(fontSize: 18)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

void openTutorial(BuildContext context) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => const TutorialScreen()));

// ---------- Menu des niveaux ----------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    if (!(prefs.getBool('seen_tutorial') ?? false)) {
      prefs.setBool('seen_tutorial', true);
      WidgetsBinding.instance
          .addPostFrameCallback((_) => openTutorial(context));
    }
  }

  Future<void> confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tout recommencer ?'),
        content: const Text('Ta progression sera effacée.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Non')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Oui, effacer')),
        ],
      ),
    );
    if (ok == true) {
      completed.clear();
      saveProgress();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = completed.length;
    return Scaffold(
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                    tooltip: 'Effacer ma progression',
                    onPressed: confirmReset,
                    icon: const Icon(Icons.restart_alt)),
              ),
              const Text('🤖 Robot Code',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
              const Text('Apprends à coder en t\'amusant !',
                  style: TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: done / levels.length,
                    minHeight: 14,
                    color: Colors.amber,
                    backgroundColor: Colors.white),
              ),
              const SizedBox(height: 4),
              Text('$done / ${levels.length} ⭐',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                  onPressed: () => openTutorial(context),
                  icon: const Icon(Icons.help_outline),
                  label: const Text('Comment jouer ?')),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10),
                  itemCount: levels.length,
                  itemBuilder: (_, i) {
                    final isDone = completed.contains(i);
                    final unlocked = i == 0 || completed.contains(i - 1);
                    return Material(
                      color: isDone
                          ? Colors.amber.shade400
                          : (unlocked ? Colors.indigo : Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(16),
                      elevation: unlocked ? 3 : 0,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          if (!unlocked) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Réussis d\'abord le niveau $i !')));
                            return;
                          }
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => GameScreen(index: i)));
                          setState(() {});
                        },
                        child: Center(
                          child: unlocked
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                      if (isDone)
                                        const Icon(Icons.star,
                                            size: 16, color: Colors.white),
                                      Text('${i + 1}',
                                          style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white)),
                                    ])
                              : const Icon(Icons.lock, color: Colors.white),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------- Écran de jeu ----------

class GameScreen extends StatefulWidget {
  final int index;
  const GameScreen({super.key, required this.index});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int x, y, quarters;
  List<Cmd> program = [];
  Set<int> active = {};
  bool running = false;
  int bumps = 0;
  String message = '';
  Level get lv => levels[widget.index];
  int get dir => quarters % 4;

  @override
  void initState() {
    super.initState();
    resetRobot();
  }

  void resetRobot() {
    x = lv.startX;
    y = lv.startY;
    quarters = lv.startDir;
  }

  // Un bloc « répéter » répète le bloc qui le suit.
  List<RunStep> expand(List<Cmd> p) {
    final out = <RunStep>[];
    for (var i = 0; i < p.length; i++) {
      final n = repeatCount[p[i]];
      if (n != null) {
        if (i + 1 < p.length && !repeatCount.containsKey(p[i + 1])) {
          for (var k = 0; k < n; k++) {
            out.add(RunStep(p[i + 1], [i, i + 1]));
          }
          i++;
        }
      } else {
        out.add(RunStep(p[i], [i]));
      }
    }
    return out;
  }

  void apply(Cmd c) {
    const dx = [0, 1, 0, -1];
    const dy = [-1, 0, 1, 0];
    if (c == Cmd.left) quarters--;
    if (c == Cmd.right) quarters++;
    if (c == Cmd.forward) {
      final nx = x + dx[dir], ny = y + dy[dir];
      if (nx >= 0 &&
          nx < 5 &&
          ny >= 0 &&
          ny < 5 &&
          !lv.walls.contains(ny * 5 + nx)) {
        x = nx;
        y = ny;
      } else {
        bumps++;
      }
    }
  }

  Future<void> run() async {
    if (running || program.isEmpty) return;
    setState(() {
      running = true;
      message = '';
      bumps = 0;
      resetRobot();
    });
    await Future.delayed(const Duration(milliseconds: 400));
    for (final s in expand(program)) {
      if (!mounted) return;
      setState(() {
        active = s.idx.toSet();
        apply(s.cmd);
      });
      await Future.delayed(const Duration(milliseconds: 600));
    }
    if (!mounted) return;
    final win = x == lv.goalX && y == lv.goalY;
    setState(() {
      running = false;
      active = {};
      message = win
          ? ''
          : (bumps > 0
              ? 'Aïe, le robot a heurté un mur ! 🧱'
              : 'Il n\'est pas arrivé à l\'étoile. Essaie encore ! 💪');
      if (win) {
        completed.add(widget.index);
        saveProgress();
      }
    });
    if (win) showWin();
  }

  void showWin() {
    final hasNext = widget.index + 1 < levels.length;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('⭐ Bravo !', textAlign: TextAlign.center),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(hasNext ? '🎉' : '🏆', style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 8),
          Text(
              hasNext
                  ? 'Tu as réussi le niveau ${widget.index + 1} !'
                  : 'Tu as terminé tous les niveaux, champion !',
              textAlign: TextAlign.center),
        ]),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Menu')),
          if (hasNext)
            FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              GameScreen(index: widget.index + 1)));
                },
                child: const Text('Niveau suivant')),
        ],
      ),
    );
  }

  void add(Cmd c) {
    if (running) return;
    if (program.length >= lv.maxBlocks) {
      setState(
          () => message = 'Trop de blocs ! Maximum : ${lv.maxBlocks} 🧱');
      return;
    }
    setState(() {
      program.add(c);
      message = '';
    });
  }

  String label(Cmd c) => switch (c) {
        Cmd.forward => '⬆️ Avancer',
        Cmd.left => '↰ Gauche',
        Cmd.right => '↱ Droite',
        Cmd.rep2 => '🔁 ×2',
        Cmd.rep3 => '🔁 ×3',
        Cmd.rep4 => '🔁 ×4',
      };

  Color color(Cmd c) => switch (c) {
        Cmd.forward => Colors.blue.shade600,
        Cmd.left || Cmd.right => Colors.orange.shade700,
        _ => Colors.purple.shade500,
      };

  Widget board() {
    return LayoutBuilder(builder: (context, c) {
      final side = c.maxWidth < 340 ? c.maxWidth : 340.0;
      final cs = side / 5;
      return Center(
        child: Container(
          width: side,
          height: side,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))
              ]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(children: [
              for (var yy = 0; yy < 5; yy++)
                for (var xx = 0; xx < 5; xx++)
                  Positioned(
                    left: xx * cs,
                    top: yy * cs,
                    width: cs,
                    height: cs,
                    child: Container(
                      color: lv.walls.contains(yy * 5 + xx)
                          ? Colors.brown.shade400
                          : ((xx + yy) % 2 == 0
                              ? Colors.green.shade300
                              : Colors.green.shade200),
                      child: Center(
                        child: lv.walls.contains(yy * 5 + xx)
                            ? Text('🧱', style: TextStyle(fontSize: cs * 0.55))
                            : (xx == lv.goalX && yy == lv.goalY
                                ? Text('⭐',
                                    style: TextStyle(fontSize: cs * 0.6))
                                : null),
                      ),
                    ),
                  ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
                left: x * cs,
                top: y * cs,
                width: cs,
                height: cs,
                child: AnimatedRotation(
                  turns: quarters / 4,
                  duration: const Duration(milliseconds: 350),
                  child: Padding(
                    padding: EdgeInsets.all(cs * 0.1),
                    child: Container(
                      decoration: const BoxDecoration(
                          color: Colors.deepOrange,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black38, blurRadius: 4)
                          ]),
                      child: Icon(Icons.navigation,
                          color: Colors.white, size: cs * 0.5),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
    });
  }

  Widget blockButton(Cmd c) => Material(
        color: color(c),
        borderRadius: BorderRadius.circular(14),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => add(c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(label(c),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cmds = [
      Cmd.forward,
      Cmd.left,
      Cmd.right,
      if (lv.loops) ...[Cmd.rep2, Cmd.rep3, Cmd.rep4],
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Niveau ${widget.index + 1} : ${lv.title}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
              tooltip: 'Comment jouer ?',
              onPressed: () => openTutorial(context),
              icon: const Icon(Icons.help_outline)),
        ],
      ),
      extendBodyBehindAppBar: false,
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.white70,
                    borderRadius: BorderRadius.circular(12)),
                child: Text('💡 ${lv.hint}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 12),
              board(),
              const SizedBox(height: 14),
              Text('Mon programme  (${program.length} / ${lv.maxBlocks} blocs)',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.indigo.shade200, width: 2),
                    borderRadius: BorderRadius.circular(14)),
                child: program.isEmpty
                    ? const Center(
                        child: Text('Touche des blocs ci-dessous 👇',
                            style: TextStyle(color: Colors.grey)))
                    : Wrap(spacing: 6, runSpacing: 6, children: [
                        for (var i = 0; i < program.length; i++)
                          GestureDetector(
                            onTap: running
                                ? null
                                : () => setState(() => program.removeAt(i)),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                  color: color(program[i]),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: active.contains(i)
                                          ? Colors.yellow
                                          : Colors.transparent,
                                      width: 4)),
                              child: Text(label(program[i]),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                      ]),
              ),
              const SizedBox(height: 4),
              const Text('Touche un bloc du programme pour l\'enlever',
                  style: TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 10),
              Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [for (final c in cmds) blockButton(c)]),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 14)),
                    onPressed: running ? null : run,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Lancer',
                        style: TextStyle(fontSize: 18))),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 14)),
                    onPressed: running
                        ? null
                        : () => setState(() {
                              program.clear();
                              resetRobot();
                              message = '';
                            }),
                    icon: const Icon(Icons.delete),
                    label: const Text('Effacer')),
              ]),
              const SizedBox(height: 10),
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ),
    );
  }
}
