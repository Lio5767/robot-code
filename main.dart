import 'package:flutter/material.dart';

void main() => runApp(const RobotCodeApp());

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

final Set<int> completed = {};

// ---------- Application ----------

class RobotCodeApp extends StatelessWidget {
  const RobotCodeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Robot Code',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const HomeScreen(),
      );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🤖 Robot Code')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: levels.length,
        itemBuilder: (_, i) {
          final unlocked = i == 0 || completed.contains(i - 1);
          return Card(
            child: ListTile(
              enabled: unlocked,
              leading: Icon(
                  completed.contains(i)
                      ? Icons.star
                      : (unlocked ? Icons.play_circle : Icons.lock),
                  color: completed.contains(i) ? Colors.amber : null,
                  size: 36),
              title: Text('Niveau ${i + 1} : ${levels[i].title}',
                  style: const TextStyle(fontSize: 18)),
              onTap: () async {
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => GameScreen(index: i)));
                setState(() {});
              },
            ),
          );
        },
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final int index;
  const GameScreen({super.key, required this.index});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int x, y, dir;
  List<Cmd> program = [];
  bool running = false;
  String message = '';
  Level get lv => levels[widget.index];

  @override
  void initState() {
    super.initState();
    resetRobot();
  }

  void resetRobot() {
    x = lv.startX;
    y = lv.startY;
    dir = lv.startDir;
  }

  // Un bloc « répéter » répète le bloc qui le suit.
  List<Cmd> expand(List<Cmd> p) {
    final out = <Cmd>[];
    for (var i = 0; i < p.length; i++) {
      final n = repeatCount[p[i]];
      if (n != null) {
        if (i + 1 < p.length && !repeatCount.containsKey(p[i + 1])) {
          for (var k = 0; k < n; k++) {
            out.add(p[i + 1]);
          }
          i++;
        }
      } else {
        out.add(p[i]);
      }
    }
    return out;
  }

  void apply(Cmd c) {
    const dx = [0, 1, 0, -1];
    const dy = [-1, 0, 1, 0];
    if (c == Cmd.left) dir = (dir + 3) % 4;
    if (c == Cmd.right) dir = (dir + 1) % 4;
    if (c == Cmd.forward) {
      final nx = x + dx[dir], ny = y + dy[dir];
      if (nx >= 0 && nx < 5 && ny >= 0 && ny < 5 &&
          !lv.walls.contains(ny * 5 + nx)) {
        x = nx;
        y = ny;
      }
    }
  }

  Future<void> run() async {
    if (running || program.isEmpty) return;
    setState(() {
      running = true;
      message = '';
      resetRobot();
    });
    for (final c in expand(program)) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() => apply(c));
    }
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    final win = x == lv.goalX && y == lv.goalY;
    setState(() {
      running = false;
      message = win ? '' : 'Oups, essaie encore ! 💪';
      if (win) completed.add(widget.index);
    });
    if (win) showWin();
  }

  void showWin() {
    final hasNext = widget.index + 1 < levels.length;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('⭐ Bravo !'),
        content: Text(hasNext
            ? 'Tu as réussi le niveau ${widget.index + 1} !'
            : 'Tu as terminé tous les niveaux, champion ! 🏆'),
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
      setState(() => message = 'Trop de blocs ! Maximum : ${lv.maxBlocks}');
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
        Cmd.forward => Colors.blue.shade300,
        Cmd.left || Cmd.right => Colors.orange.shade300,
        _ => Colors.purple.shade300,
      };

  Widget cell(int cx, int cy) {
    final isWall = lv.walls.contains(cy * 5 + cx);
    Widget? child;
    if (cx == lv.goalX && cy == lv.goalY) {
      child = const Icon(Icons.star, color: Colors.amber, size: 40);
    }
    if (cx == x && cy == y) {
      child = Transform.rotate(
          angle: dir * 3.14159265 / 2,
          child: const Icon(Icons.navigation, color: Colors.indigo, size: 40));
    }
    return Expanded(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          margin: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
              color: isWall ? Colors.brown : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(6)),
          child: Center(child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cmds = [
      Cmd.forward,
      Cmd.left,
      Cmd.right,
      if (lv.loops) ...[Cmd.rep2, Cmd.rep3, Cmd.rep4],
    ];
    return Scaffold(
      appBar: AppBar(title: Text('Niveau ${widget.index + 1} : ${lv.title}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Text(lv.hint,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(children: [
                for (var r = 0; r < 5; r++)
                  Row(children: [for (var c = 0; c < 5; c++) cell(c, r)]),
              ]),
            ),
            const SizedBox(height: 12),
            Text('Mon programme (${program.length}/${lv.maxBlocks})',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.indigo.shade200),
                  borderRadius: BorderRadius.circular(8)),
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                for (var i = 0; i < program.length; i++)
                  GestureDetector(
                    onTap: running
                        ? null
                        : () => setState(() => program.removeAt(i)),
                    child: Chip(
                        label: Text(label(program[i])),
                        backgroundColor: color(program[i])),
                  ),
              ]),
            ),
            const Text('Touche un bloc du programme pour l\'enlever',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in cmds)
                ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: color(c)),
                    onPressed: () => add(c),
                    child: Text(label(c))),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              FilledButton.icon(
                  onPressed: running ? null : run,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Lancer')),
              const SizedBox(width: 12),
              OutlinedButton.icon(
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
            const SizedBox(height: 8),
            Text(message, style: const TextStyle(fontSize: 16)),
          ]),
        ),
      ),
    );
  }
}
