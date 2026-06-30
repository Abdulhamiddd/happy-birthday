import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/weight_entry.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final provider = context.watch<AppProvider>();
    final profile = provider.profile;
    final entries = provider.weightEntries;
    final adherence = provider.getWeeklyAdherence();

    if (profile == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.progress_title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final startWeight = entries.isNotEmpty ? entries.first.weight : profile.currentWeight;
    final currentWeight =
        entries.isNotEmpty ? entries.last.weight : profile.currentWeight;
    final lostKg = startWeight - currentWeight;
    final toGoKg = currentWeight - profile.targetWeight;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.progress_title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showLogWeightDialog(context, l, provider),
            tooltip: l.progress_logWeight,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Weight summary cards
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: l.progress_currentWeight(currentWeight),
                  icon: Icons.monitor_weight,
                  color: const Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryCard(
                  label: l.progress_targetWeight(profile.targetWeight),
                  icon: Icons.flag_outlined,
                  color: Colors.blue.shade400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: l.progress_lost(lostKg.abs()),
                  icon: Icons.trending_down,
                  color: lostKg > 0 ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryCard(
                  label: l.progress_toGo(toGoKg > 0 ? toGoKg : 0),
                  icon: Icons.directions_run,
                  color: Colors.orange,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Weight chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.progress_weight,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  if (entries.length < 2)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(l.progress_noData,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade500)),
                      ),
                    )
                  else
                    SizedBox(
                      height: 200,
                      child: _WeightChart(entries: entries),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Weekly adherence
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.progress_weeklyAdherence,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _AdherenceBar(
                    label: l.progress_mealsFollowed,
                    value: adherence['meals'] ?? 0,
                    color: const Color(0xFF4CAF50),
                  ),
                  const SizedBox(height: 12),
                  _AdherenceBar(
                    label: l.progress_exerciseDone,
                    value: adherence['exercise'] ?? 0,
                    color: Colors.orange.shade400,
                  ),
                  const SizedBox(height: 12),
                  _AdherenceBar(
                    label: l.progress_waterIntake,
                    value: adherence['water'] ?? 0,
                    color: Colors.blue.shade400,
                  ),
                  const SizedBox(height: 12),
                  _AdherenceBar(
                    label: l.progress_sleepConsistency,
                    value: adherence['sleep'] ?? 0,
                    color: Colors.purple.shade400,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Weight log history
          if (entries.isNotEmpty) ...[
            Text(l.progress_weight,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...entries.reversed.take(10).map((entry) => _WeightEntryRow(entry)),
          ],
        ],
      ),
    );
  }

  void _showLogWeightDialog(
      BuildContext context, AppLocalizations l, AppProvider provider) {
    final ctrl = TextEditingController(
      text: provider.profile?.currentWeight.toString() ?? '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.progress_logWeight),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l.progress_enterWeight),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          ElevatedButton(
            onPressed: () {
              final w = double.tryParse(ctrl.text);
              if (w != null) {
                provider.logWeight(w);
                Navigator.pop(ctx);
              }
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdherenceBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _AdherenceBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (value * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14)),
            Text('$pct%',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: value.clamp(0.0, 1.0),
          backgroundColor: color.withValues(alpha: 0.15),
          valueColor: AlwaysStoppedAnimation(color),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}

class _WeightChart extends StatelessWidget {
  final List<WeightEntry> entries;

  const _WeightChart({required this.entries});

  @override
  Widget build(BuildContext context) {
    final spots = entries.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.weight);
    }).toList();

    final minWeight = entries.map((e) => e.weight).reduce((a, b) => a < b ? a : b);
    final maxWeight = entries.map((e) => e.weight).reduce((a, b) => a > b ? a : b);
    final padding = (maxWeight - minWeight) < 1 ? 2.0 : 1.0;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (v) => FlLine(
            color: Colors.grey.shade200,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (v, _) => Text(
                '${v.toInt()}',
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx < 0 || idx >= entries.length) {
                  return const SizedBox();
                }
                final d = entries[idx].date;
                return Text(
                  '${d.day}/${d.month}',
                  style: const TextStyle(fontSize: 10),
                );
              },
              interval: (entries.length / 5).ceilToDouble().clamp(1, 100),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minY: minWeight - padding,
        maxY: maxWeight + padding,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF4CAF50),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                radius: 4,
                color: const Color(0xFF4CAF50),
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightEntryRow extends StatelessWidget {
  final WeightEntry entry;

  const _WeightEntryRow(this.entry);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.monitor_weight_outlined,
            color: Color(0xFF4CAF50), size: 20),
        title: Text('${entry.weight} kg',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(
          '${entry.date.day}.${entry.date.month}.${entry.date.year}',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        ),
      ),
    );
  }
}
