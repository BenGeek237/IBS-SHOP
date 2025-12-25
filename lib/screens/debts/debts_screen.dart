import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_theme.dart';
import '../../models/debt_entry.dart';
import '../../providers/debt_provider.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  final List<String> _neighbors = const [
    "Hamza",
    "Restaurant",
    "Abdou",
    "Abakar",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text("Dettes Voisins"),
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purpleAccent,
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add_card, color: Colors.white),
      ),
      body: Consumer<DebtProvider>(
        builder: (context, provider, _) {
          final entries = provider.entries;
          final summary = provider.debtsByNeighbor;

          return CustomScrollView(
            slivers: [
              // Summary Section
              SliverToBoxAdapter(
                child: Container(
                  height: 140, // Height for horizontal cards
                  margin: const EdgeInsets.only(bottom: 16, top: 16),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: summary.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final name = summary.keys.elementAt(index);
                      final amount = summary[name]!;
                      return _buildSummaryCard(name, amount);
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    "Historique Récent",
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // Transaction List
              if (entries.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Text(
                      "Aucune dette enregistrée",
                      style: TextStyle(
                        color: AppTheme.textSecondary.withOpacity(0.5),
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return _buildDebtItem(context, entries[index], provider);
                  }, childCount: entries.length),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(String name, double amount) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const Spacer(),
          const Text(
            "Total Dû:",
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          Text(
            "${amount.toStringAsFixed(0)} FCFA",
            style: const TextStyle(
              color: Colors.purpleAccent,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtItem(
    BuildContext context,
    DebtEntry entry,
    DebtProvider provider,
  ) {
    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppTheme.errorColor,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Supprimer ?"),
            content: const Text("Supprimer cette entrée ?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Annuler"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  "Supprimer",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => provider.deleteDebt(entry),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        color: AppTheme.darkSurface,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.purpleAccent.withOpacity(0.2),
            child: Text(
              entry.neighborName[0],
              style: const TextStyle(
                color: Colors.purpleAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            entry.neighborName,
            style: const TextStyle(color: Colors.white),
          ),
          subtitle: Text(
            entry.description,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${entry.amount.toStringAsFixed(0)} FCFA",
                style: const TextStyle(
                  color: Colors.purpleAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              if (entry.isSettled)
                const Icon(
                  Icons.check_circle,
                  size: 14,
                  color: AppTheme.primaryColor,
                ),
            ],
          ),
          onLongPress: () {
            // Quick Settle Logic
            entry.isSettled = !entry.isSettled;
            provider.updateDebt(entry);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Statut mis à jour")));
          },
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final amountController = TextEditingController();
    final descController = TextEditingController();
    String selectedNeighbor = _neighbors[0];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Nouvelle Dette",
                    style: Theme.of(
                      context,
                    ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 16),

                  // Neighbor Selector
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _neighbors.map((name) {
                        final isSelected = selectedNeighbor == name;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(name),
                            selected: isSelected,
                            selectedColor: Colors.purpleAccent,
                            backgroundColor: AppTheme.darkBackground,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : Colors.white70,
                            ),
                            onSelected: (selected) {
                              if (selected)
                                setState(() => selectedNeighbor = name);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: "Montant",
                      hintText: "Ex: 1500",
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    autofocus: true,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: "Description",
                      hintText: "Ex: Plat de riz",
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purpleAccent,
                    ),
                    onPressed: () {
                      if (amountController.text.isNotEmpty) {
                        final entry = DebtEntry(
                          id: const Uuid().v4(),
                          neighborName: selectedNeighbor,
                          amount: double.tryParse(amountController.text) ?? 0,
                          date: DateTime.now(),
                          description: descController.text,
                        );
                        Provider.of<DebtProvider>(
                          context,
                          listen: false,
                        ).addDebt(entry);
                        Navigator.pop(context);
                      }
                    },
                    child: const Text("Ajouter"),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
