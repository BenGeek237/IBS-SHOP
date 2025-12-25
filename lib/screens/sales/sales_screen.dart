import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../models/sale_entry.dart';
import '../../providers/sales_provider.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  // Quick actions configuration
  final List<Map<String, dynamic>> _quickProducts = [
    {
      "name": "Condiment Vert",
      "prices": [50, 100, 150],
    },
    {
      "name": "Tomate",
      "prices": [50, 100],
    },
    {
      "name": "Oignon",
      "prices": [50, 100],
    },
    {
      "name": "Épice",
      "prices": [50, 100, 150],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text("Ventes du Jour"),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          // Quick Add Section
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Consumer<SalesProvider>(
                  builder: (context, provider, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Ajout Rapide",
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textSecondary,
                              ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "Total: ${provider.dailyTotal.toStringAsFixed(0)} F",
                            style: const TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _quickProducts.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      if (index == _quickProducts.length) {
                        return _buildCustomAddCard(context);
                      }
                      return _buildProductCard(context, _quickProducts[index]);
                    },
                  ),
                ),
              ],
            ),
          ),

          // Sales List Section
          Expanded(
            child: Consumer<SalesProvider>(
              builder: (context, provider, _) {
                final now = DateTime.now();
                final todaySales = provider.entries
                    .where(
                      (e) =>
                          e.date.year == now.year &&
                          e.date.month == now.month &&
                          e.date.day == now.day,
                    )
                    .toList();

                if (todaySales.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 64,
                          color: AppTheme.textSecondary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Aucune vente aujourd'hui",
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
                  itemCount: todaySales.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      final total = provider.dailyTotal;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.primaryColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total Aujourd'hui",
                              style: TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "${total.toStringAsFixed(0)} FCFA",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final entry = todaySales[index - 1];
                    return _buildSaleItem(context, entry, provider);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Map<String, dynamic> product) {
    final String name = product['name'];
    final List<int> prices = product['prices'];

    return Container(
      width: 150,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.darkSurface, AppTheme.darkBackground],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ...prices.map((price) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: InkWell(
                onTap: () =>
                    _showQuantityDialog(context, name, price.toDouble()),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    "${price.toStringAsFixed(0)} F",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildCustomAddCard(BuildContext context) {
    return InkWell(
      onTap: () => _showEditDialog(context, null),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          color: AppTheme.darkBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.05),
            style: BorderStyle.solid,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_circle_outline,
              color: AppTheme.primaryColor,
              size: 32,
            ),
            SizedBox(height: 8),
            Text("Autre", style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleItem(
    BuildContext context,
    SaleEntry entry,
    SalesProvider provider,
  ) {
    final total = entry.price * entry.quantity;

    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppTheme.errorColor,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => provider.deleteSale(entry),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        color: AppTheme.darkSurface,
        child: ListTile(
          onTap: () => _showEditDialog(context, entry),
          dense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 0,
          ),
          title: Text(
            entry.productName,
            style: const TextStyle(color: Colors.white),
          ),
          subtitle: Text(
            "${entry.quantity} x ${entry.price.toStringAsFixed(0)} FCFA   •   ${DateFormat('HH:mm').format(entry.date)}",
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${total.toStringAsFixed(0)} FCFA",
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.edit, size: 16, color: Colors.white24),
            ],
          ),
        ),
      ),
    );
  }

  void _addSale(BuildContext context, String name, double price, int quantity) {
    final entry = SaleEntry(
      id: const Uuid().v4(),
      productName: name,
      price: price,
      date: DateTime.now(),
      quantity: quantity,
    );
    Provider.of<SalesProvider>(context, listen: false).addSale(entry);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Ajouté: $quantity x $name"),
        duration: const Duration(seconds: 1),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showQuantityDialog(BuildContext context, String name, double price) {
    final qtyController = TextEditingController(text: "1");
    qtyController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: qtyController.text.length,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkSurface,
        title: Text(name, style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Prix Unitaire: ${price.toStringAsFixed(0)} FCFA",
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              decoration: const InputDecoration(
                labelText: "Quantité",
                filled: true,
              ),
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              autofocus: true,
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
              int qty = int.tryParse(qtyController.text) ?? 1;
              if (qty > 0) {
                _addSale(context, name, price, qty);
                Navigator.pop(context);
              }
            },
            child: const Text("Valider"),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, SaleEntry? existingEntry) {
    final isEditing = existingEntry != null;
    final nameController = TextEditingController(
      text: isEditing ? existingEntry.productName : "",
    );
    final priceController = TextEditingController(
      text: isEditing ? existingEntry.price.toStringAsFixed(0) : "",
    );
    final qtyController = TextEditingController(
      text: isEditing ? existingEntry.quantity.toString() : "1",
    );

    double currentTotal = 0;
    if (isEditing) {
      currentTotal = existingEntry.price * existingEntry.quantity;
    }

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
              isEditing ? "Détails de la Vente" : "Nouvelle Vente",
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 16),
            if (isEditing) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total Calculé:",
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      "${currentTotal.toStringAsFixed(0)} FCFA",
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Produit",
                hintText: "Ex: Maggi",
              ),
              style: const TextStyle(color: Colors.white),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: priceController,
                    decoration: const InputDecoration(
                      labelText: "Prix U. (FCFA)",
                      hintText: "50",
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: qtyController,
                    decoration: const InputDecoration(
                      labelText: "Quantité",
                      hintText: "1",
                    ),
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (isEditing)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.errorColor,
                        ),
                        icon: const Icon(Icons.delete),
                        label: const Text("Supprimer"),
                        onPressed: () {
                          Provider.of<SalesProvider>(
                            context,
                            listen: false,
                          ).deleteSale(existingEntry);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isNotEmpty &&
                          priceController.text.isNotEmpty) {
                        final name = nameController.text;
                        final price =
                            double.tryParse(priceController.text) ?? 0;
                        final qty = int.tryParse(qtyController.text) ?? 1;

                        if (isEditing) {
                          final provider = Provider.of<SalesProvider>(
                            context,
                            listen: false,
                          );
                          provider.deleteSale(existingEntry);

                          final newEntry = SaleEntry(
                            id: existingEntry.id,
                            productName: name,
                            price: price,
                            date: existingEntry.date,
                            quantity: qty,
                          );
                          provider.addSale(newEntry);
                        } else {
                          _addSale(context, name, price, qty);
                        }
                        Navigator.pop(context);
                      }
                    },
                    child: Text(isEditing ? "Enregistrer" : "Ajouter"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
