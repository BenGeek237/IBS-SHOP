import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../models/parcel_entry.dart';
import '../../providers/parcel_provider.dart';

class ShippingScreen extends StatelessWidget {
  const ShippingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text("Colis du Nigéria"),
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orangeAccent,
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add_location_alt_outlined, color: Colors.white),
      ),
      body: Consumer<ParcelProvider>(
        builder: (context, provider, _) {
          final entries = provider.entries;

          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: AppTheme.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Aucun colis enregistré",
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              return _buildParcelCard(context, entries[index], provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildParcelCard(
    BuildContext context,
    ParcelEntry entry,
    ParcelProvider provider,
  ) {
    final dateStr = DateFormat('dd/MM/yyyy').format(entry.dateReceived);
    final bool isCompleted = entry.isDelivered && entry.isPaid;

    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppTheme.errorColor,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Supprimer ?"),
            content: const Text("Voulez-vous supprimer ce colis ?"),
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
      onDismissed: (_) => provider.deleteParcel(entry),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: AppTheme.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isCompleted
              ? BorderSide(
                  color: AppTheme.primaryColor.withOpacity(0.5),
                  width: 1,
                )
              : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.orangeAccent.withOpacity(0.2),
                        child: const Icon(
                          Icons.person,
                          color: Colors.orangeAccent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.receiver,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            "De: ${entry.sender}",
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    "${entry.amountToReimburse.toStringAsFixed(0)} FCFA",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orangeAccent,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              if (entry.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  entry.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const Divider(color: Colors.white10),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dateStr,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  Row(
                    children: [
                      // Status Chips
                      InkWell(
                        onTap: () {
                          entry.isDelivered = !entry.isDelivered;
                          provider.updateParcel(entry);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: entry.isDelivered
                                ? AppTheme.primaryColor
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                entry.isDelivered
                                    ? Icons.check
                                    : Icons.local_shipping,
                                size: 14,
                                color: entry.isDelivered
                                    ? Colors.white
                                    : Colors.white60,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "Livré",
                                style: TextStyle(
                                  color: entry.isDelivered
                                      ? Colors.white
                                      : Colors.white60,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          entry.isPaid = !entry.isPaid;
                          provider.updateParcel(entry);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: entry.isPaid
                                ? AppTheme.primaryColor
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                entry.isPaid ? Icons.check : Icons.attach_money,
                                size: 14,
                                color: entry.isPaid
                                    ? Colors.white
                                    : Colors.white60,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "Payé",
                                style: TextStyle(
                                  color: entry.isPaid
                                      ? Colors.white
                                      : Colors.white60,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final senderController = TextEditingController();
    final receiverController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();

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
              "Nouveau Colis",
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: senderController,
              decoration: const InputDecoration(
                labelText: "Expéditeur (Nigéria)",
                hintText: "Ex: Ami Nigéria",
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: receiverController,
              decoration: const InputDecoration(
                labelText: "Destinataire (Ici)",
                hintText: "Ex: Mme B",
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: "Montant à Rembourser",
                hintText: "Ex: 5000",
              ),
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: "Description (Optionnel)",
                hintText: "Ex: Sac de Riz",
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
              ),
              onPressed: () {
                if (senderController.text.isNotEmpty &&
                    receiverController.text.isNotEmpty &&
                    amountController.text.isNotEmpty) {
                  final entry = ParcelEntry(
                    id: const Uuid().v4(),
                    sender: senderController.text,
                    receiver: receiverController.text,
                    amountToReimburse:
                        double.tryParse(amountController.text) ?? 0,
                    dateReceived: DateTime.now(),
                    description: descController.text,
                  );
                  Provider.of<ParcelProvider>(
                    context,
                    listen: false,
                  ).addParcel(entry);
                  Navigator.pop(context);
                }
              },
              child: const Text("Enregistrer Colis"),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
