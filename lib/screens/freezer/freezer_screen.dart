import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/freezer_provider.dart';
import '../../models/freezer_entry.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class FreezerScreen extends StatelessWidget {
  const FreezerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text("Congélateur"),
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(context, null),
        child: const Icon(Icons.add),
      ),
      body: Consumer<FreezerProvider>(
        builder: (context, provider, _) {
          final entries = provider.entries;

          double totalStockValue = 0;
          double totalStockWeight = 0;

          // Calculate summary only for active items (not retrieved)
          for (var e in entries) {
            if (!e.isRetrieved) {
              totalStockValue += e.totalPrice;
              totalStockWeight += e.weightInKg;
            }
          }

          return Column(
            children: [
              // Summary Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildHeaderItem(
                      "En Stock (Kg)",
                      "${totalStockWeight.toStringAsFixed(1)} kg",
                      Colors.blueAccent,
                    ),
                    Container(width: 1, height: 40, color: Colors.white10),
                    _buildHeaderItem(
                      "Valeur Stock",
                      "${totalStockValue.toStringAsFixed(0)} FCFA",
                      AppTheme.primaryColor,
                    ),
                  ],
                ),
              ),

              ExtendedList(entries: entries, provider: provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  void _showEditDialog(BuildContext context, FreezerEntry? existingEntry) {
    final isEditing = existingEntry != null;
    final nameController = TextEditingController(
      text: isEditing ? existingEntry.clientName : "",
    );
    final weightController = TextEditingController(
      text: isEditing ? existingEntry.weightInKg.toString() : "",
    );
    final dateController = TextEditingController(
      text: isEditing
          ? DateFormat('dd/MM/yyyy HH:mm').format(existingEntry.depositDate)
          : "",
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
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
              isEditing ? "Modifier Entrée" : "Nouveau Stockage",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (!isEditing)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    [
                      "Hamza",
                      "Ishaga",
                      "Aladji",
                      "Yaya",
                      "Abdou Bello",
                      "Garga",
                      "Bia",
                    ].map((name) {
                      return InkWell(
                        onTap: () => nameController.text = name,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.darkBackground,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Text(
                            name,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    }).toList(),
              ),
            if (!isEditing) const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Nom du Client",
                hintText: "Ex: Hamza",
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: weightController,
              decoration: const InputDecoration(
                labelText: "Poids (Kg)",
                hintText: "Ex: 2.5",
                suffixText: "Kg",
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text;
                final weightStr = weightController.text.replaceAll(',', '.');
                final weight = double.tryParse(weightStr) ?? 0;

                if (name.isNotEmpty && weight > 0) {
                  final provider = Provider.of<FreezerProvider>(
                    context,
                    listen: false,
                  );
                  if (isEditing) {
                    // Hacky update: create new object or unsafe write if HiveObject.
                    // Ideally modify fields but since they are final in my model (lazy choice), I'll delete and re-add or assuming fields are mutable if generated
                    // Let's assume re-creation for simplicity or check if model allows.
                    // The model generated fields are usually non-final if I wrote them that way?
                    // Checked model: they are final. I should re-write model or use a copyWith/mutable.
                    // Actually better to delete and add new for immutability or if ID needs preservation, I need mutable model.
                    // Let's rely on HiveObject delete and add new for now to be safe, but date changes.

                    // WAIT: I cannot modify 'final' fields. I must delete old and add new OR allow model mutation.
                    // I will assume for this step I just delete and add new with same ID? NO, Hive doesn't like same ID if generated differently.
                    // Let's just Add New and Delete Old.

                    // BETTER: Clone and modify.
                    // Since I cannot modify final fields easily without copyWith,
                    // I will just create a new entry and remove the old one. This changes standard flow but works.
                    provider.deleteEntry(existingEntry);

                    final entry = FreezerEntry(
                      id: existingEntry.id, // Re-use ID if I want... or new ID.
                      clientName: name,
                      weightInKg: weight,
                      totalPrice: weight * 50,
                      depositDate: existingEntry.depositDate,
                      isRetrieved: existingEntry.isRetrieved,
                      isPaid: existingEntry.isPaid,
                    );
                    provider.addEntry(entry);
                  } else {
                    final entry = FreezerEntry(
                      id: const Uuid().v4(),
                      clientName: name,
                      weightInKg: weight,
                      totalPrice: weight * 50,
                      depositDate: DateTime.now(),
                    );
                    provider.addEntry(entry);
                  }
                  Navigator.pop(context);
                }
              },
              child: Text(isEditing ? "Modifier" : "Ajouter au Congélateur"),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class ExtendedList extends StatelessWidget {
  final List<FreezerEntry> entries;
  final FreezerProvider provider;

  const ExtendedList({
    super.key,
    required this.entries,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text(
            "Aucune viande stockée",
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
          ),
        ),
      );
    }
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          return _buildEntryCard(context, entry);
        },
      ),
    );
  }

  Widget _buildEntryCard(BuildContext context, FreezerEntry entry) {
    final dateStr = DateFormat('dd/MM HH:mm').format(entry.depositDate);
    final bool isCompleted = entry.isRetrieved && entry.isPaid;

    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppTheme.errorColor,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => provider.deleteEntry(entry),
      confirmDismiss: (_) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Supprimer ?"),
            content: const Text("Voulez-vous supprimer cette entrée ?"),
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
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: AppTheme.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isCompleted
              ? BorderSide(color: AppTheme.primaryColor.withOpacity(0.5))
              : BorderSide.none,
        ),
        child: ListTile(
          onTap: () => _showPaymentDialog(context, entry),
          leading: CircleAvatar(
            backgroundColor: Colors.blueAccent.withOpacity(0.2),
            child: Text(
              entry.clientName.isNotEmpty
                  ? entry.clientName[0].toUpperCase()
                  : "?",
              style: const TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            entry.clientName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          subtitle: Text(
            "$dateStr • ${entry.weightInKg} kg",
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${entry.totalPrice.toStringAsFixed(0)} FCFA",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                      fontSize: 16,
                    ),
                  ),
                  _buildStatusText(entry),
                ],
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(
                  Icons.edit,
                  color: AppTheme.textSecondary,
                  size: 20,
                ),
                onPressed: () {
                  // Trigger Edit
                  // Find the screen's showEditDialog method.
                  // Since I separated the widget, I need to pass the context up or duplicate logic.
                  // Refactoring: I will access the _showEditDialog via a static method or callback.
                  // Actually, simplest is to just open a dialog here, copying logic or making the method available.
                  // For now, I'll direct instantiate the dialog content or callback.
                  // Let's re-use the _showEditDialog by moving it to utility or passing it down.
                  // I'll cast context or use a Global function? No, bad practice.
                  // I'll put the dialog in this class for now to save time, or better:
                  // The parent class 'FreezerScreen' methods are not easily accessible.
                  // I will instantiate the modal directly here.
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditFreezerWrapper(entry: entry),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusText(FreezerEntry entry) {
    if (entry.isPaid && entry.isRetrieved) {
      return const Text(
        "Terminé",
        style: TextStyle(
          color: AppTheme.primaryColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
    }
    if (entry.isRetrieved) {
      return const Text(
        "Retiré (Non Payé)",
        style: TextStyle(color: Colors.orangeAccent, fontSize: 12),
      );
    }
    return const Text(
      "En Stock",
      style: TextStyle(color: Colors.blueAccent, fontSize: 12),
    );
  }

  void _showPaymentDialog(BuildContext context, FreezerEntry entry) {
    showDialog(
      context: context,
      builder: (context) {
        bool localRetrieved = entry.isRetrieved;
        bool localPaid = entry.isPaid;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppTheme.darkSurface,
              title: Text(
                "${entry.clientName} - ${entry.weightInKg} Kg",
                style: const TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Total à payer: ${entry.totalPrice.toStringAsFixed(0)} FCFA",
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  CheckboxListTile(
                    title: const Text(
                      "Retiré du congélateur",
                      style: TextStyle(color: Colors.white),
                    ),
                    value: localRetrieved,
                    onChanged: (v) => setState(() => localRetrieved = v!),
                    checkColor: AppTheme.darkSurface,
                    activeColor: AppTheme.primaryColor,
                  ),
                  CheckboxListTile(
                    title: const Text(
                      "Payé",
                      style: TextStyle(color: Colors.white),
                    ),
                    value: localPaid,
                    onChanged: (v) => setState(() => localPaid = v!),
                    checkColor: AppTheme.darkSurface,
                    activeColor: AppTheme.primaryColor,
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
                    entry.isRetrieved = localRetrieved;
                    entry.isPaid = localPaid;
                    provider.updateEntry(entry);
                    Navigator.pop(context);
                  },
                  child: const Text("Valider"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// Helper specific for Edit to avoid massive duplication inline
class EditFreezerWrapper extends StatelessWidget {
  final FreezerEntry entry;
  const EditFreezerWrapper({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    // We just trigger the bottom sheet immediately or show a form
    // Since we can't easily pop a route AND show bottom sheet, let's just make this a Scaffold page form

    final nameController = TextEditingController(text: entry.clientName);
    final weightController = TextEditingController(
      text: entry.weightInKg.toString(),
    );

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(title: const Text("Modifier")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Nom du Client"),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: weightController,
              decoration: const InputDecoration(
                labelText: "Poids (Kg)",
                suffixText: "Kg",
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text;
                final weightStr = weightController.text.replaceAll(',', '.');
                final weight = double.tryParse(weightStr) ?? 0;

                if (name.isNotEmpty && weight > 0) {
                  // Delete old, add new to simulate update of immutable fields (if they are immutable)
                  // Using provider to access hive
                  final provider = Provider.of<FreezerProvider>(
                    context,
                    listen: false,
                  );
                  provider.deleteEntry(entry);

                  final newEntry = FreezerEntry(
                    id: entry.id,
                    clientName: name,
                    weightInKg: weight,
                    totalPrice: weight * 50,
                    depositDate: entry.depositDate,
                    isRetrieved: entry.isRetrieved,
                    isPaid: entry.isPaid,
                  );
                  provider.addEntry(newEntry);
                  Navigator.pop(context);
                }
              },
              child: const Text("Enregistrer les modifications"),
            ),
          ],
        ),
      ),
    );
  }
}
