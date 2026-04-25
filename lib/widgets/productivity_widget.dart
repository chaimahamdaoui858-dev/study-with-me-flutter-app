// lib/widgets/productivity_widget.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ProductivityWidget extends StatelessWidget {
  final Map<String, int> weeklyData;
  final int totalMinutesToday;
  final int averageSessionTime;
  final double productivityScore;

  const ProductivityWidget({
    super.key,
    required this.weeklyData,
    required this.totalMinutesToday,
    required this.averageSessionTime,
    required this.productivityScore,
  });

  static const Color primaryColor = Color(0xFF7777EE);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '📊 Analyse de Productivité',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getScoreColor(productivityScore),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${productivityScore.toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Stats rapides
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildQuickStat(
                  '⏱️',
                  '$totalMinutesToday min',
                  'Aujourd\'hui',
                ),
                Container(width: 1, height: 40, color: Colors.grey[300]),
                _buildQuickStat(
                  '📈',
                  '$averageSessionTime min',
                  'Moy. session',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Graphique hebdomadaire
            const Text(
              'Activité hebdomadaire',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _buildWeeklyChart(),
            ),
            const SizedBox(height: 16),

            // Insights
            _buildInsights(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStat(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart() {
    final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    final data = weeklyData.entries.toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: data.isEmpty
            ? 100
            : data.map((e) => e.value.toDouble()).reduce((a, b) => a > b ? a : b) * 1.2,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toInt()} min',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < days.length) {
                  return Text(
                    days[value.toInt()],
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 30,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.withOpacity(0.2),
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(
          data.length > 7 ? 7 : data.length,
          (index) => BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data[index].value.toDouble(),
                color: primaryColor,
                width: 20,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsights() {
    final insights = _generateInsights();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: primaryColor),
              SizedBox(width: 8),
              Text(
                'Insights',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...insights.map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(insight['emoji']!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        insight['text']!,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  List<Map<String, String>> _generateInsights() {
    final insights = <Map<String, String>>[];

    // Meilleur jour
    if (weeklyData.isNotEmpty) {
      final bestDay = weeklyData.entries.reduce((a, b) => a.value > b.value ? a : b);
      insights.add({
        'emoji': '🏆',
        'text': 'Meilleur jour: ${bestDay.key} avec ${bestDay.value} minutes',
      });
    }

    // Régularité
    if (weeklyData.length >= 5) {
      insights.add({
        'emoji': '⭐',
        'text': 'Excellente régularité cette semaine !',
      });
    } else {
      insights.add({
        'emoji': '💪',
        'text': 'Essaie d\'étudier au moins 5 jours par semaine',
      });
    }

    // Score de productivité
    if (productivityScore >= 80) {
      insights.add({
        'emoji': '🔥',
        'text': 'Tu es très productif ! Continue comme ça !',
      });
    } else if (productivityScore >= 60) {
      insights.add({
        'emoji': '👍',
        'text': 'Bonne productivité, tu peux encore t\'améliorer',
      });
    } else {
      insights.add({
        'emoji': '💡',
        'text': 'Fixe-toi des objectifs quotidiens pour progresser',
      });
    }

    return insights;
  }
}
