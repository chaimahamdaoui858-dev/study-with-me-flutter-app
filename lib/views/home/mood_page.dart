import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/translations.dart';

class MoodPage extends StatefulWidget {
  const MoodPage({super.key});

  @override
  State<MoodPage> createState() => _MoodPageState();
}

class _MoodPageState extends State<MoodPage> with SingleTickerProviderStateMixin {
  static const Color primaryColor = Color(0xFF7777EE);
  static const Color primaryLight = Color(0xFF9999FF);
  
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  
  String? _selectedMood;
  String? _todayMood;
  late AnimationController _animationController;

  // Méthode pour obtenir les données des humeurs avec traductions complètes
  Map<String, Map<String, dynamic>> _getMoods(BuildContext context) {
    return {
      'happy': {
        'emoji': '😊',
        'label': tr(context, 'happy'),
        'color': Colors.green,
        'gradient': [Colors.green[300]!, Colors.teal[300]!],
        'suggestion': tr(context, 'suggestion_happy'),
        'action': tr(context, 'action_happy'),
        'actionIcon': Icons.play_circle_filled,
      },
      'tired': {
        'emoji': '😴',
        'label': tr(context, 'tired'),
        'color': Colors.blue,
        'gradient': [Colors.blue[300]!, Colors.indigo[300]!],
        'suggestion': tr(context, 'suggestion_tired'),
        'action': tr(context, 'action_tired'),
        'actionIcon': Icons.hotel,
      },
      'stressed': {
        'emoji': '😰',
        'label': tr(context, 'stressed'),
        'color': Colors.orange,
        'gradient': [Colors.orange[300]!, Colors.deepOrange[300]!],
        'suggestion': tr(context, 'suggestion_stressed'),
        'action': tr(context, 'action_stressed'),
        'actionIcon': Icons.self_improvement,
      },
      'sad': {
        'emoji': '😢',
        'label': tr(context, 'sad'),
        'color': Colors.indigo,
        'gradient': [Colors.indigo[300]!, Colors.purple[300]!],
        'suggestion': tr(context, 'suggestion_sad'),
        'action': tr(context, 'action_sad'),
        'actionIcon': Icons.movie,
      },
      'motivated': {
        'emoji': '🔥',
        'label': tr(context, 'motivated'),
        'color': primaryColor,
        'gradient': [primaryColor, primaryLight],
        'suggestion': tr(context, 'suggestion_motivated'),
        'action': tr(context, 'action_motivated'),
        'actionIcon': Icons.rocket_launch,
      },
    };
  }

  @override
  // 
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _loadTodayMood();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
   // firestore
  Future<void> _loadTodayMood() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('moods')
          .doc(todayStr)
          .get();

      if (doc.exists && mounted) {
        setState(() {
          _todayMood = doc.data()?['mood'];
          _selectedMood = _todayMood;
        });
      }
    } catch (e) {
      debugPrint('Error loading mood: $e');
    }
  }

  Future<void> _selectMood(String mood) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    setState(() {
      _selectedMood = mood;
    });

    _animationController.forward(from: 0);

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
// n3mlha bech nsavei l mood
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('moods')
          .doc(todayStr)
          .set({
        'mood': mood,//mood eli 5titha
        'date': todayStr,
        //
        'timestamp': FieldValue.serverTimestamp(),
      });

      setState(() {
        _todayMood = mood;
      });
//bech nthabet ken widget acitf
      if (mounted) {
        final moods = _getMoods(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Text(moods[mood]!['emoji'], style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Text(tr(context, 'mood_saved', listen: false)),
              ],
            ),
            backgroundColor: moods[mood]!['color'],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error saving mood: $e');
    }
  }

  @override
  //hethi hiya l build mta3 l page
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: Text(
          tr(context, 'mood_tracker'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: _showMoodAnalytics,
            tooltip: tr(context, 'statistics'),
          ),
        ],
      ),
      // 3mlna body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 30),
              _buildMoodSelector(),
              const SizedBox(height: 30),
              if (_selectedMood != null) ...[
                _buildMoodFeedback(),
                const SizedBox(height: 30),
              ],
              _buildMoodHistory(),
              const SizedBox(height: 20),
              _buildMoodTips(),
            ],
          ),
        ),
      ),
    );
  }
//hethia l header mta3 l page
  Widget _buildHeader() {
    final moods = _getMoods(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryColor, primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.psychology, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 15),
              // expanded bech ya5ou l espace kol
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                    
                      tr(context, 'how_do_you_feel'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      tr(context, 'track_daily_wellbeing'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // n3mlou condition itha fama mood lyom
          if (_todayMood != null) ...[
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    moods[_todayMood]!['emoji'],
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${tr(context, 'today')} : ${moods[_todayMood]!['label']}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
//3mlna l selector mta3 l mood
  Widget _buildMoodSelector() {
    
    final moods = _getMoods(context);
    // container li fih les moods
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tr(context, 'select_your_mood'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_todayMood != null)
                Container(
                  //ken null maytharchi
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 16),
                      const SizedBox(width: 5),
                      Text(
                        tr(context, 'recorded'),
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(//warp bech ykhalik t3ayet l widgets bch ybadelou makanhom ken ma ykafich l makan
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: moods.entries.map((entry) {
              final moodKey = entry.key;
              final mood = entry.value;
              final isSelected = _selectedMood == moodKey;

              return GestureDetector(
                onTap: () => _selectMood(moodKey),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 105,
                  height: 115,
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(
                            colors: mood['gradient'],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: isSelected ? null : Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? mood['color'] : Colors.grey[300]!,
                      width: isSelected ? 3 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: mood['color'].withValues(alpha: 0.4),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ScaleTransition(
                        scale: isSelected
                            ? Tween<double>(begin: 1.0, end: 1.2).animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Curves.elasticOut,
                                ),
                              )
                            : const AlwaysStoppedAnimation(1.0),
                        child: Text(
                          mood['emoji'],
                          style: TextStyle(fontSize: isSelected ? 50 : 42),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        mood['label'],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.white : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
  // lena 3mlna l feedback mta3 l mood
  Widget _buildMoodFeedback() {
    final moods = _getMoods(context);
    final mood = moods[_selectedMood]!;
//ki y5tar l user mood 
    return FadeTransition(
      opacity: _animationController,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: mood['gradient'],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: mood['color'].withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(mood['emoji'], style: const TextStyle(fontSize: 30)),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${tr(context, 'you_feel')} ${mood['label'].toLowerCase()}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        mood['suggestion'],
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${tr(context, 'action_prefix', listen: false)} ${mood['action']}'),
                      backgroundColor: mood['color'],
                    ),
                  );
                },
                icon: Icon(mood['actionIcon'], color: mood['color']),
                label: Text(
                  mood['action'],
                  style: TextStyle(color: mood['color']),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodHistory() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const SizedBox();

    final moods = _getMoods(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history, color: primaryColor, size: 24),
              const SizedBox(width: 10),
              Text(
                tr(context, 'history_last_7_days'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('users')
                .doc(userId)
                .collection('moods')
                .orderBy('timestamp', descending: true)
                .limit(7)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(Icons.mood, size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 10),
                        Text(
                          tr(context, 'no_history_yet'),
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ),
                );
              }// affichage mta3 l history

              return Column( // n3mlou column bch naffichiw les moods
                children: snapshot.data!.docs.map((doc) {
                  final moodKey = doc['mood'];
                  final moodData = moods[moodKey]!;
                  final dateStr = doc['date'];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          moodData['color'].withValues(alpha: 0.1),
                          moodData['color'].withValues(alpha: 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: moodData['color'].withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: moodData['color'].withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            moodData['emoji'],
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                moodData['label'],
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: moodData['color'],
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                dateStr,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMoodTips() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[100]!, primaryLight.withValues(alpha: 0.3)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tips_and_updates, color: Colors.blue[700], size: 24),
              const SizedBox(width: 10),
              Text(
                tr(context, 'wellbeing_tips'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _buildTip('💧', tr(context, 'tip_water')),
          _buildTip('🧘', tr(context, 'tip_breaks')),
          _buildTip('😴', tr(context, 'tip_sleep')),
          _buildTip('🏃', tr(context, 'tip_exercise')),
        ],
      ),
    );
  }

  Widget _buildTip(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.grey[700], fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _showMoodAnalytics() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final moods = _getMoods(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.analytics, color: primaryColor),
            const SizedBox(width: 10),
            Text(tr(context, 'mood_analysis')),
          ],
        ),
        content: StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('users')
              .doc(userId)
              .collection('moods')
              .orderBy('timestamp', descending: true)
              .limit(30)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final moodDocs = snapshot.data!.docs;
            final moodCounts = <String, int>{};
            for (var doc in moodDocs) {
              final mood = doc['mood'];
              moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr(context, 'stats_days_recorded').replaceAll('{count}', '${moodDocs.length}'),
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(height: 20),
                ...moodCounts.entries.map((entry) {
                  final moodData = moods[entry.key]!;
                  final percentage = (entry.value / moodDocs.length * 100).round();
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(moodData['emoji'], style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 10),
                            Text(
                              moodData['label'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const Spacer(),
                            Text(
                              '$percentage%',
                              style: TextStyle(
                                color: moodData['color'],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        LinearProgressIndicator(
                          value: entry.value / moodDocs.length,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation(moodData['color']),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              tr(context, 'action_close', listen: false),
              style: const TextStyle(color: primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}