// pomodoro_page_improved.dart — Avec intégration XP, animations, et optimisations
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../services/user_service.dart'; // Décommenter dans votre projet

class PomodoroPage extends StatefulWidget {
  const PomodoroPage({super.key});

  @override
  State<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends State<PomodoroPage>
    with TickerProviderStateMixin {
  // Services
  final UserService _userService =
      UserService(); // Décommenter dans votre projet
  // Settings
  int shortBreakMinutes = 5;
  int longBreakMinutes = 15;
  int sessionsBeforeLongBreak = 4;
  int completedSessions = 0;
  // Runtime state
  late int plannedMinutes;
  late int secondsLeft;
  bool isRunning = false;
  bool isWork = true;
  Timer? _ticker;
  // late hia bech
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;
  late final AnimationController _xpAnimController;
  late final Animation<double> _xpScaleAnim;
  bool _showXpGain = false;
  int _lastXpGained = 0;
  double progress = 1.0;
  // Subjects (considérer de les stocker dans Firestore aussi)
  final List<Map<String, dynamic>> subjects = [
    {"id": "s0", "name": "Défaut", "minutes": 25, "color": 0xFF5B6CFF},
  ];
  int selectedSubjectIndex = 0;

  // Motivational quotes
  final List<String> quotes = [
    "Tu peux le faire 💪",
    "Focus… ta future version te remercie 🔥",
    "Chaque minute compte ⏳",
    "Petit pas, grand progrès ✨",
    "Reste concentré, t'es proche du but 🎯",
    "La constance bat le talent 🌟",
    "Une session à la fois 🎓",
  ];
  int quoteIndex = 0;
  Timer? _quoteTimer;

  // Thresholds
  final double yellowThreshold = 0.5;
  final double redThreshold = 0.2;

  // Session tracking pour éviter les doublons
  String? _currentSessionId;
  DateTime? _sessionStartTime;

  @override
  void initState() {
    super.initState();

    plannedMinutes = subjects[selectedSubjectIndex]['minutes'];
    secondsLeft = plannedMinutes * 60;
    _updateProgress();

    // Pulse animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // XP gain animation
    _xpAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _xpScaleAnim =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2), weight: 30),
          TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 20),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 50),
        ]).animate(
          CurvedAnimation(parent: _xpAnimController, curve: Curves.easeOut),
        );

    _xpAnimController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            setState(() => _showXpGain = false);
          }
        });
      }
    });

    // Quote rotation
    _quoteTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      setState(() => quoteIndex = (quoteIndex + 1) % quotes.length);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pulseController.dispose();
    _xpAnimController.dispose();
    _quoteTimer?.cancel();
    super.dispose();
  }

  // ============ TIMER CONTROL ============

  void _start() {
    if (isRunning) return;

    // Générer un ID de session unique au démarrage
    if (_currentSessionId == null) {
      _currentSessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
      _sessionStartTime = DateTime.now();
    }

    setState(() => isRunning = true);
    _maybeStartPulse();

    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (secondsLeft <= 0) {
        t.cancel();
        _onTimerComplete();
        return;
      }
      setState(() {
        secondsLeft--;
        _updateProgress();
      });
      _maybeStartPulse();
    });
  }

  void _pause() {
    if (!isRunning) return;
    _ticker?.cancel();
    _stopPulse();
    setState(() => isRunning = false);
  }

  void _reset({bool saveIfWorked = true}) async {
    final workedMinutes = _computeWorkedMinutes();
    _ticker?.cancel();
    _stopPulse();

    if (saveIfWorked && workedMinutes > 0 && isWork) {
      await _savePartialSession(workedMinutes);
    }

    setState(() {
      isRunning = false;
      isWork = true;
      _currentSessionId = null;
      _sessionStartTime = null;
      plannedMinutes = subjects[selectedSubjectIndex]['minutes'];
      secondsLeft = plannedMinutes * 60;
      _updateProgress();
    });
  }

  void _onTimerComplete() async {
    _stopPulse();
    final workedMinutes = subjects[selectedSubjectIndex]['minutes'];

    if (isWork) {
      // Session de travail complétée
      completedSessions++;
      await _saveCompletedSession(workedMinutes);

      // Gagner XP
      await _awardXP();

      // Déterminer le type de pause
      final nextIsLongBreak = completedSessions % sessionsBeforeLongBreak == 0;

      setState(() {
        isWork = false;
        plannedMinutes = nextIsLongBreak ? longBreakMinutes : shortBreakMinutes;
        secondsLeft = plannedMinutes * 60;
        isRunning = false;
        _currentSessionId = null;
        _updateProgress();
      });

      _showCompletionDialog(nextIsLongBreak);
    } else {
      // Pause terminée
      setState(() {
        isWork = true;
        plannedMinutes = subjects[selectedSubjectIndex]['minutes'];
        secondsLeft = plannedMinutes * 60;
        isRunning = false;
        _currentSessionId = null;
        _updateProgress();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Pause terminée — au travail ! 🎯"),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // ============ XP SYSTEM ============

  Future<void> _awardXP() async {
    try {
      // usere:
      // final result = await _userService.completePomodoro();

      // Simulation pour la démo
      final result = {
        'xpGained': 10,
        'newXp': 150,
        'newLevel': 2,
        'leveledUp': false,
      };

      setState(() {
        _lastXpGained = result['xpGained'] as int;
        _showXpGain = true;
      });

      _xpAnimController.forward(from: 0);

      // Si level up
      if (result['leveledUp'] == true) {
        _showLevelUpDialog(result['newLevel'] as int);
      }
    } catch (e) {
      debugPrint('Erreur XP: $e');
    }
  }

  void _showLevelUpDialog(int newLevel) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(children: [Text('🎉 Level Up! 🎉')]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Félicitations !',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Tu as atteint le niveau $newLevel',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF5B6CFF).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Niveau $newLevel',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5B6CFF),
                ),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5B6CFF),
            ),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog(bool isLongBreak) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Session complétée !'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Bravo ! Tu as gagné $_lastXpGained XP',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              isLongBreak
                  ? 'Prends une longue pause bien méritée ! ☕'
                  : 'Prends une courte pause ☕',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Text(
              'Sessions complétées: $completedSessions',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ============ FIRESTORE SAVE ============

  Future<void> _saveCompletedSession(int workedMinutes) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _currentSessionId == null) return;

    try {
      final sessionsRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('sessions');

      final subject = subjects[selectedSubjectIndex];

      await sessionsRef.doc(_currentSessionId).set({
        'subjectId': subject['id'],
        'subjectName': subject['name'],
        'planned': subject['minutes'],
        'worked': workedMinutes,
        'completed': true,
        'startTime': _sessionStartTime != null
            ? Timestamp.fromDate(_sessionStartTime!)
            : FieldValue.serverTimestamp(),
        'endTime': FieldValue.serverTimestamp(),
        'date': Timestamp.now(),
      });
    } catch (e) {
      debugPrint('Erreur sauvegarde session: $e');
    }
  }

  Future<void> _savePartialSession(int workedMinutes) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _currentSessionId == null) return;

    try {
      final sessionsRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('sessions');

      final subject = subjects[selectedSubjectIndex];

      await sessionsRef.doc(_currentSessionId).set({
        'subjectId': subject['id'],
        'subjectName': subject['name'],
        'planned': subject['minutes'],
        'worked': workedMinutes,
        'completed': false,
        'startTime': _sessionStartTime != null
            ? Timestamp.fromDate(_sessionStartTime!)
            : FieldValue.serverTimestamp(),
        'endTime': FieldValue.serverTimestamp(),
        'date': Timestamp.now(),
      });
    } catch (e) {
      debugPrint('Erreur sauvegarde session partielle: $e');
    }
  }

  // ============ SUBJECTS ============

  void _addSubjectDialog() {
    final nameCtrl = TextEditingController();
    final minCtrl = TextEditingController(text: "25");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Ajouter une matière"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Nom",
                prefixIcon: Icon(Icons.bookmark),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: minCtrl,
              decoration: const InputDecoration(
                labelText: "Durée (minutes)",
                prefixIcon: Icon(Icons.timer),
                suffixText: 'min',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final minutes = int.tryParse(minCtrl.text.trim()) ?? 25;
              if (name.isEmpty || minutes < 1 || minutes > 120) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Valeurs invalides'),
                    duration: Duration(seconds: 2),
                  ),
                );
                return;
              }
              final id = "s${DateTime.now().millisecondsSinceEpoch}";
              setState(() {
                subjects.add({
                  "id": id,
                  "name": name,
                  "minutes": minutes,
                  "color": 0xFF5B6CFF, // Pourrait être personnalisé
                });
              });
              Navigator.pop(context);
            },
            child: const Text("Ajouter"),
          ),
        ],
      ),
    );
  }

  void _selectSubject(int index) {
    if (isRunning) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Arrête le timer avant de changer de matière'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      selectedSubjectIndex = index;
      plannedMinutes = subjects[index]['minutes'];
      isWork = true;
      secondsLeft = plannedMinutes * 60;
      _currentSessionId = null;
      _updateProgress();
      _stopPulse();
    });
  }

  // ============ HELPERS ============

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  void _updateProgress() {
    final total = plannedMinutes * 60;
    progress = total > 0 ? (secondsLeft / total) : 0.0;
  }

  void _maybeStartPulse() {
    if (!isRunning) return;
    if (progress <= redThreshold) {
      _pulseController.duration = const Duration(milliseconds: 500);
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (progress <= yellowThreshold) {
      _pulseController.duration = const Duration(milliseconds: 900);
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _stopPulse();
    }
  }

  void _stopPulse() {
    if (_pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  Color _colorForProgress(Brightness brightness) {
    if (progress <= redThreshold) return const Color(0xFFFF6B6B);
    if (progress <= yellowThreshold) return const Color(0xFFFFD166);
    return brightness == Brightness.dark
        ? const Color(0xFF8AB4FF)
        : const Color(0xFF5B6CFF);
  }

  int _computeWorkedMinutes() {
    final total = subjects[selectedSubjectIndex]['minutes'] as int;
    final elapsedSeconds = (total * 60) - secondsLeft;
    final minutes = (elapsedSeconds / 60.0).round();
    return minutes.clamp(0, total);
  }

  // ============ UI BUILD ============

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = _colorForProgress(brightness);
    final size = MediaQuery.of(context).size.width * 0.70;
    final display = isWork ? "Travail" : "Pause";
    final emoji = isWork ? "🧠" : "☕";
    final quote = quotes[quoteIndex];

    final bg = brightness == Brightness.dark
        ? const Color(0xFF0F1724)
        : const Color(0xFFFFF7F7);
    final cardColor = brightness == Brightness.dark
        ? const Color(0xFF0B1220)
        : Colors.white;
    final textColor = brightness == Brightness.dark
        ? Colors.white
        : Colors.black87;
    final secondaryText = brightness == Brightness.dark
        ? Colors.white70
        : Colors.grey[700];

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Top bar
                  _buildTopBar(textColor),
                  const SizedBox(height: 18),

                  // Subjects chips
                  _buildSubjectsChips(
                    brightness,
                    color,
                    cardColor,
                    textColor,
                    secondaryText,
                  ),
                  const SizedBox(height: 28),

                  // Circular progress
                  _buildCircularTimer(
                    size,
                    brightness,
                    color,
                    cardColor,
                    textColor,
                    secondaryText,
                    display,
                    emoji,
                  ),
                  const SizedBox(height: 24),

                  // Motivational card
                  _buildMotivationalCard(
                    brightness,
                    cardColor,
                    color,
                    textColor,
                    quote,
                  ),
                  const SizedBox(height: 22),

                  // Controls
                  _buildControls(brightness, color, secondaryText),
                  const SizedBox(height: 22),

                  // Sliders
                  _buildSliders(brightness, color, secondaryText),
                  const SizedBox(height: 16),

                  // Footer
                  _buildFooter(textColor, secondaryText),
                  const SizedBox(height: 40),
                ],
              ),
            ),

            // XP gain overlay
            if (_showXpGain)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: ScaleTransition(
                    scale: _xpScaleAnim,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF5B6CFF), Color(0xFF8AB4FF)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF5B6CFF,
                            ).withValues(alpha: 0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('⭐', style: TextStyle(fontSize: 32)),
                          const SizedBox(width: 12),
                          Text(
                            '+$_lastXpGained XP',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: Icon(Icons.menu, color: textColor),
        ),
        Row(
          children: [
            Text(
              "Pomodoro",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            if (completedSessions > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF5B6CFF).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$completedSessions 🍅',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5B6CFF),
                  ),
                ),
              ),
            ],
          ],
        ),
        IconButton(
          onPressed: _addSubjectDialog,
          icon: Icon(Icons.add_box_outlined, color: textColor),
        ),
      ],
    );
  }

  Widget _buildSubjectsChips(
    Brightness brightness,
    Color color,
    Color cardColor,
    Color textColor,
    Color? secondaryText,
  ) {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: subjects.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final s = subjects[i];
          final selected = i == selectedSubjectIndex;
          return GestureDetector(
            onTap: () => _selectSubject(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.9),
                          color.withValues(alpha: 0.6),
                        ],
                      )
                    : null,
                color: selected ? null : cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.16),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: brightness == Brightness.dark
                              ? Colors.black45
                              : Colors.black12,
                          blurRadius: 6,
                          offset: const Offset(0, 4),
                        ),
                      ],
                border: Border.all(
                  color: brightness == Brightness.dark
                      ? Colors.white10
                      : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    selected ? Icons.bookmark : Icons.bookmark_outline,
                    color: selected ? Colors.white : secondaryText,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "${s['name']} • ${s['minutes']}m",
                    style: TextStyle(
                      color: selected ? Colors.white : textColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCircularTimer(
    double size,
    Brightness brightness,
    Color color,
    Color cardColor,
    Color textColor,
    Color? secondaryText,
    String display,
    String emoji,
  ) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isRunning && progress <= redThreshold)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 700),
              builder: (_, t, __) {
                return Container(
                  width: size + 34 * (1 + t),
                  height: size + 34 * (1 + t),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.12 + 0.12 * t),
                        blurRadius: 40 * (1 + t),
                        spreadRadius: 4 * (1 + t),
                      ),
                    ],
                  ),
                );
              },
            ),
          SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: 18,
                  valueColor: AlwaysStoppedAnimation(
                    brightness == Brightness.dark
                        ? Colors.white12
                        : Colors.grey[200]!,
                  ),
                ),
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 18,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ],
            ),
          ),
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              width: size * 0.66,
              height: size * 0.66,
              decoration: BoxDecoration(
                color: cardColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: brightness == Brightness.dark
                        ? Colors.black54
                        : Colors.black12,
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "$display $emoji",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatTime(secondsLeft),
                      style: TextStyle(
                        fontSize: 44,
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${(progress * 100).toStringAsFixed(0)}% restant",
                      style: TextStyle(color: secondaryText, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalCard(
    Brightness brightness,
    Color cardColor,
    Color color,
    Color textColor,
    String quote,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: brightness == Brightness.dark
                ? Colors.black54
                : Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
            ),
            child: Text(
              isWork ? "🔥" : "☕",
              style: const TextStyle(fontSize: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quote,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: 1 - progress,
                  color: color,
                  backgroundColor: brightness == Brightness.dark
                      ? Colors.white12
                      : Colors.grey[200],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(
    Brightness brightness,
    Color color,
    Color? secondaryText,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: isRunning ? _pause : _start,
          icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
          label: Text(isRunning ? "Pause" : "Start"),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () => _reset(saveIfWorked: true),
          icon: Icon(
            Icons.restart_alt,
            color: brightness == Brightness.dark ? Colors.white70 : null,
          ),
          label: Text(
            "Reset",
            style: TextStyle(
              color: brightness == Brightness.dark ? Colors.white70 : null,
            ),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        TextButton(
          onPressed: () {
            setState(() {
              isWork = false;
              plannedMinutes = shortBreakMinutes;
              secondsLeft = plannedMinutes * 60;
              _updateProgress();
              _ticker?.cancel();
              isRunning = false;
              _stopPulse();
            });
          },
          child: Text("Pause Rapide", style: TextStyle(color: secondaryText)),
        ),
      ],
    );
  }

  Widget _buildSliders(
    Brightness brightness,
    Color color,
    Color? secondaryText,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Durée session (min)",
                style: TextStyle(color: secondaryText),
              ),
              Slider(
                value: (subjects[selectedSubjectIndex]['minutes'] as int)
                    .toDouble(),
                min: 5,
                max: 90,
                divisions: 17,
                label: "${subjects[selectedSubjectIndex]['minutes']}",
                activeColor: color,
                inactiveColor: brightness == Brightness.dark
                    ? Colors.white10
                    : Colors.grey[300],
                onChanged: (v) {
                  setState(() {
                    subjects[selectedSubjectIndex]['minutes'] = v.toInt();
                    if (isWork) {
                      plannedMinutes = v.toInt();
                      secondsLeft = plannedMinutes * 60;
                      _updateProgress();
                      _ticker?.cancel();
                      isRunning = false;
                      _stopPulse();
                    }
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Pause (min)", style: TextStyle(color: secondaryText)),
              Slider(
                value: shortBreakMinutes.toDouble(),
                min: 1,
                max: 30,
                divisions: 29,
                label: "$shortBreakMinutes",
                activeColor: brightness == Brightness.dark
                    ? Colors.grey[400]
                    : Colors.grey[800],
                onChanged: (v) {
                  setState(() => shortBreakMinutes = v.toInt());
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(Color textColor, Color? secondaryText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Matière: ${subjects[selectedSubjectIndex]['name']}",
          style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
        ),
        Text(
          "État: ${isWork ? 'Travail' : 'Pause'}",
          style: TextStyle(color: secondaryText),
        ),
      ],
    );
  }
}
