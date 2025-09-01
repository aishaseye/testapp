import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../shared/models/payment_model.dart';

class PaymentTypePieChart extends StatelessWidget {
  final List<Payment> payments;

  const PaymentTypePieChart({
    super.key,
    required this.payments,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, int> typeCount = {};
    final Map<String, Color> typeColors = {
      'Électricité': Colors.orange,
      'Internet': Colors.purple,
      'Eau': Colors.blue,
      'Loyer': Colors.green,
      'Téléphone': Colors.teal,
      'Gaz': Colors.brown,
      'Assurance': Colors.pink,
      'Autre': Colors.grey,
    };

    // Compter les paiements par type
    for (var payment in payments) {
      final typeName = payment.paymentType?.name ?? 'Autre';
      typeCount[typeName] = (typeCount[typeName] ?? 0) + 1;
    }

    if (typeCount.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 48,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune donnée disponible',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    final sections = typeCount.entries.map((entry) {
      final color = typeColors[entry.key] ?? Colors.grey;
      final percentage = (entry.value / payments.length * 100).toInt();
      
      return PieChartSectionData(
        color: color,
        value: entry.value.toDouble(),
        title: '$percentage%',
        radius: 100,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Column(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              startDegreeOffset: -90,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Légende
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: typeCount.entries.map((entry) {
            final color = typeColors[entry.key] ?? Colors.grey;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${entry.key} (${entry.value})',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

class MonthlyPaymentChart extends StatelessWidget {
  final List<Payment> payments;

  const MonthlyPaymentChart({
    super.key,
    required this.payments,
  });

  @override
  Widget build(BuildContext context) {
    final Map<int, double> monthlyAmounts = {};
    
    // Initialiser les 6 derniers mois
    for (int i = 5; i >= 0; i--) {
      final month = DateTime.now().subtract(Duration(days: 30 * i)).month;
      monthlyAmounts[month] = 0;
    }

    // Calculer les montants par mois
    for (var payment in payments) {
      if (payment.createdAt != null) {
        try {
          final date = DateTime.parse(payment.createdAt!);
          final month = date.month;
          final amount = double.tryParse(payment.amount) ?? 0;
          
          if (monthlyAmounts.containsKey(month)) {
            monthlyAmounts[month] = (monthlyAmounts[month] ?? 0) + amount;
          }
        } catch (e) {
          // Ignorer les dates mal formatées
        }
      }
    }

    if (monthlyAmounts.values.every((v) => v == 0)) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart,
              size: 48,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune donnée disponible',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      );
    }

    final barGroups = monthlyAmounts.entries.toList().asMap().entries.map((entry) {
      final index = entry.key;
      final monthData = entry.value;
      
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: monthData.value / 1000, // Diviser par 1000 pour une meilleure échelle
            color: Theme.of(context).colorScheme.primary,
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    }).toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: monthlyAmounts.values.reduce((a, b) => a > b ? a : b) / 1000 * 1.2,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final month = monthlyAmounts.keys.elementAt(groupIndex);
              final amount = monthlyAmounts[month]! * 1000; // Remettre l'échelle originale
              return BarTooltipItem(
                '${_getMonthName(month)}\n${amount.toStringAsFixed(0)} FCFA',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < monthlyAmounts.length) {
                  final month = monthlyAmounts.keys.elementAt(value.toInt());
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _getMonthName(month).substring(0, 3),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 50,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${(value * 1000).toInt()}',
                  style: Theme.of(context).textTheme.bodySmall,
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 50,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Theme.of(context).dividerColor,
              strokeWidth: 1,
            );
          },
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      '', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
    ];
    return months[month];
  }
}

class PaymentStatusChart extends StatelessWidget {
  final List<Payment> payments;

  const PaymentStatusChart({
    super.key,
    required this.payments,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, int> statusCount = {};
    final Map<String, Color> statusColors = {
      'completed': Colors.green,
      'pending': Colors.orange,
      'failed': Colors.red,
      'cancelled': Colors.grey,
    };

    // Compter les paiements par statut
    for (var payment in payments) {
      final status = payment.status.toLowerCase();
      statusCount[status] = (statusCount[status] ?? 0) + 1;
    }

    if (statusCount.isEmpty) {
      return Center(
        child: Text(
          'Aucune donnée disponible',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    final sections = statusCount.entries.map((entry) {
      final color = statusColors[entry.key] ?? Colors.grey;
      final percentage = (entry.value / payments.length * 100).toInt();
      
      return PieChartSectionData(
        color: color,
        value: entry.value.toDouble(),
        title: '$percentage%',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 2,
              centerSpaceRadius: 30,
              startDegreeOffset: -90,
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: statusCount.entries.map((entry) {
              final color = statusColors[entry.key] ?? Colors.grey;
              final label = _getStatusLabel(entry.key);
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$label (${entry.value})',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Réussis';
      case 'pending':
        return 'En attente';
      case 'failed':
        return 'Échoués';
      case 'cancelled':
        return 'Annulés';
      default:
        return status;
    }
  }
}