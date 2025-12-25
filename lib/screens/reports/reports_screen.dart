import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/sales_provider.dart';
import '../../providers/freezer_provider.dart';
import '../../providers/debt_provider.dart';
import '../../providers/parcel_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'today';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text("Rapports & Statistiques"),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            _buildPeriodSelector(),
            const SizedBox(height: 24),

            // Sales Summary
            _buildSalesSummary(),
            const SizedBox(height: 16),

            // Freezer Summary
            _buildFreezerSummary(),
            const SizedBox(height: 16),

            // Debts Summary
            _buildDebtsSummary(),
            const SizedBox(height: 16),

            // Parcels Summary
            _buildParcelsSummary(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildPeriodButton('Aujourd\'hui', 'today'),
          _buildPeriodButton('Semaine', 'week'),
          _buildPeriodButton('Mois', 'month'),
        ],
      ),
    );
  }

  Widget _buildPeriodButton(String label, String value) {
    final isSelected = _selectedPeriod == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedPeriod = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSalesSummary() {
    return Consumer<SalesProvider>(
      builder: (context, provider, _) {
        final entries = _filterByPeriod(
          provider.entries.map((e) => e.date).toList(),
        );
        final sales = provider.entries
            .where((e) => entries.contains(e.date))
            .toList();

        double total = 0;
        int count = 0;
        for (var sale in sales) {
          total += sale.price * sale.quantity;
          count += sale.quantity;
        }

        return _buildSummaryCard(
          title: "Ventes",
          icon: Icons.shopping_cart,
          color: AppTheme.primaryColor,
          items: [
            _buildStatItem("Total", "${total.toStringAsFixed(0)} FCFA"),
            _buildStatItem("Articles vendus", "$count"),
            _buildStatItem("Transactions", "${sales.length}"),
          ],
        );
      },
    );
  }

  Widget _buildFreezerSummary() {
    return Consumer<FreezerProvider>(
      builder: (context, provider, _) {
        final entries = provider.entries;

        double totalWeight = 0;
        int activeCount = 0;
        double unpaidAmount = 0;

        for (var entry in entries) {
          if (!entry.isRetrieved) {
            totalWeight += entry.weightInKg;
            activeCount++;
          }
          if (!entry.isPaid) {
            unpaidAmount += entry.totalPrice;
          }
        }

        return _buildSummaryCard(
          title: "Congélateur",
          icon: Icons.ac_unit,
          color: Colors.blueAccent,
          items: [
            _buildStatItem("Articles en stock", "$activeCount"),
            _buildStatItem(
              "Poids total",
              "${totalWeight.toStringAsFixed(1)} Kg",
            ),
            _buildStatItem(
              "Impayés",
              "${unpaidAmount.toStringAsFixed(0)} FCFA",
              color: unpaidAmount > 0 ? AppTheme.warningColor : null,
            ),
          ],
        );
      },
    );
  }

  Widget _buildDebtsSummary() {
    return Consumer<DebtProvider>(
      builder: (context, provider, _) {
        final debts = provider.debtsByNeighbor;

        double totalOwed = 0;
        double totalIOwe = 0;

        for (var amount in debts.values) {
          if (amount > 0) {
            totalOwed += amount;
          } else {
            totalIOwe += amount.abs();
          }
        }

        return _buildSummaryCard(
          title: "Dettes",
          icon: Icons.handshake,
          color: Colors.purpleAccent,
          items: [
            _buildStatItem(
              "On me doit",
              "${totalOwed.toStringAsFixed(0)} FCFA",
              color: totalOwed > 0 ? AppTheme.primaryColor : null,
            ),
            _buildStatItem(
              "Je dois",
              "${totalIOwe.toStringAsFixed(0)} FCFA",
              color: totalIOwe > 0 ? AppTheme.errorColor : null,
            ),
            _buildStatItem("Voisins actifs", "${debts.length}"),
          ],
        );
      },
    );
  }

  Widget _buildParcelsSummary() {
    return Consumer<ParcelProvider>(
      builder: (context, provider, _) {
        final parcels = provider.entries;

        int pending = 0;
        int delivered = 0;
        double unpaid = 0;

        for (var parcel in parcels) {
          if (!parcel.isDelivered) {
            pending++;
          } else {
            delivered++;
          }
          if (!parcel.isPaid) {
            unpaid += parcel.amountToReimburse;
          }
        }

        return _buildSummaryCard(
          title: "Colis",
          icon: Icons.local_shipping,
          color: Colors.orangeAccent,
          items: [
            _buildStatItem(
              "En attente",
              "$pending",
              color: pending > 0 ? AppTheme.warningColor : null,
            ),
            _buildStatItem("Livrés", "$delivered"),
            _buildStatItem(
              "Impayés",
              "${unpaid.toStringAsFixed(0)} FCFA",
              color: unpaid > 0 ? AppTheme.errorColor : null,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...items,
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(
            value,
            style: TextStyle(
              color: color ?? Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  List<DateTime> _filterByPeriod(List<DateTime> dates) {
    final now = DateTime.now();

    return dates.where((date) {
      switch (_selectedPeriod) {
        case 'today':
          return date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;
        case 'week':
          final weekAgo = now.subtract(const Duration(days: 7));
          return date.isAfter(weekAgo);
        case 'month':
          return date.year == now.year && date.month == now.month;
        default:
          return true;
      }
    }).toList();
  }
}
