import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/sales_provider.dart';
import '../../providers/debt_provider.dart';
import '../../providers/freezer_provider.dart';
import '../../providers/parcel_provider.dart';
import '../freezer/freezer_screen.dart';
import '../sales/sales_screen.dart';
import '../shipping/shipping_screen.dart';
import '../debts/debts_screen.dart';
import '../reports/reports_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text("IBS SHOP"),
        backgroundColor: Colors.transparent,
        actions: [
          // Notification Bell with Badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => _showNotifications(context),
              ),
              Positioned(
                right: 8,
                top: 8,
                child:
                    Consumer4<
                      FreezerProvider,
                      ParcelProvider,
                      DebtProvider,
                      SalesProvider
                    >(
                      builder: (context, freezer, parcel, debt, sales, _) {
                        int alertCount = 0;

                        // Count unpaid freezer entries
                        alertCount += freezer.entries
                            .where((e) => !e.isPaid && e.isRetrieved)
                            .length;

                        // Count pending parcels
                        alertCount += parcel.entries
                            .where((e) => !e.isDelivered)
                            .length;

                        // Count unpaid parcels
                        alertCount += parcel.entries
                            .where((e) => e.isDelivered && !e.isPaid)
                            .length;

                        if (alertCount == 0) return const SizedBox.shrink();

                        return Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.errorColor,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '$alertCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    ),
              ),
            ],
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Row
              Row(
                children: [
                  Expanded(
                    child: Consumer<SalesProvider>(
                      builder: (context, provider, _) {
                        return _buildStatCard(
                          "Ventes",
                          "${provider.dailyTotal.toStringAsFixed(0)} F",
                          Icons.trending_up,
                          AppTheme.primaryColor,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Consumer<ParcelProvider>(
                      builder: (context, provider, _) {
                        final pending = provider.entries
                            .where((e) => !e.isDelivered)
                            .length;
                        return _buildStatCard(
                          "Colis",
                          "$pending",
                          Icons.inventory_2,
                          Colors.orangeAccent,
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Actions Title
              Text(
                "Accès Rapide",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              // Module List
              _buildModuleListTile(
                context,
                title: "Ventes du Jour",
                subtitle: "Enregistrer les ventes rapides",
                icon: Icons.point_of_sale,
                color: AppTheme.primaryColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SalesScreen()),
                ),
              ),
              _buildModuleListTile(
                context,
                title: "Congélateur",
                subtitle: "Gérer le stock viande",
                icon: Icons.ac_unit,
                color: Colors.blueAccent,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FreezerScreen()),
                ),
              ),
              _buildModuleListTile(
                context,
                title: "Colis",
                subtitle: "Suivi des livraisons",
                icon: Icons.local_shipping,
                color: Colors.orangeAccent,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ShippingScreen()),
                ),
              ),
              _buildModuleListTile(
                context,
                title: "Dettes",
                subtitle: "Suivi créances voisins",
                icon: Icons.account_balance_wallet,
                color: Colors.purpleAccent,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DebtsScreen()),
                ),
              ),
              _buildModuleListTile(
                context,
                title: "Rapports",
                subtitle: "Statistiques détaillées",
                icon: Icons.bar_chart,
                color: AppTheme.secondaryColor,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleListTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.darkSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: color.withOpacity(0.5),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.show_chart_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Aujourd'hui",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Consumer<SalesProvider>(
                builder: (context, provider, _) {
                  return _buildSummaryItem(
                    "Ventes",
                    "${provider.dailyTotal.toStringAsFixed(0)} FCFA",
                  );
                },
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.2),
              ),
              Consumer<DebtProvider>(
                builder: (context, provider, _) {
                  // Calculate total owed to me (sum of all positive debts)
                  double total = 0;
                  for (var amount in provider.debtsByNeighbor.values) {
                    total += amount;
                  }
                  return _buildSummaryItem(
                    "Dettes",
                    "${total.toStringAsFixed(0)} FCFA",
                  );
                },
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.2),
              ),
              Consumer<ParcelProvider>(
                builder: (context, provider, _) {
                  final pending = provider.entries
                      .where((e) => !e.isDelivered)
                      .length;
                  return _buildSummaryItem("Colis", "$pending en attente");
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildModuleCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.darkSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.darkSurface,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.store,
                    size: 32,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "IBS SHOP",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Gestion Boutique",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.dashboard,
            title: "Tableau de Bord",
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.assessment,
            title: "Rapports & Stats",
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportsScreen()),
              );
            },
          ),
          const Divider(color: Colors.white12),
          _buildDrawerItem(
            context,
            icon: Icons.ac_unit,
            title: "Congélateur",
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FreezerScreen()),
              );
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.storefront,
            title: "Ventes",
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SalesScreen()),
              );
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.local_shipping,
            title: "Colis",
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShippingScreen()),
              );
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.handshake,
            title: "Dettes",
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DebtsScreen()),
              );
            },
          ),
          const Divider(color: Colors.white12),
          _buildDrawerItem(
            context,
            icon: Icons.settings,
            title: "Paramètres",
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Paramètres - Bientôt disponible"),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: onTap,
      hoverColor: AppTheme.primaryColor.withOpacity(0.1),
    );
  }

  void _showNotifications(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkSurface,
        title: const Row(
          children: [
            Icon(Icons.notifications, color: AppTheme.primaryColor),
            SizedBox(width: 12),
            Text("Alertes", style: TextStyle(color: Colors.white)),
          ],
        ),
        content:
            Consumer4<
              FreezerProvider,
              ParcelProvider,
              DebtProvider,
              SalesProvider
            >(
              builder: (context, freezer, parcel, debt, sales, _) {
                List<Widget> alerts = [];

                // Freezer unpaid
                final unpaidFreezer = freezer.entries
                    .where((e) => !e.isPaid && e.isRetrieved)
                    .toList();
                if (unpaidFreezer.isNotEmpty) {
                  alerts.add(
                    _buildAlertItem(
                      Icons.ac_unit,
                      "Congélateur: ${unpaidFreezer.length} paiement(s) en attente",
                      Colors.blueAccent,
                    ),
                  );
                }

                // Pending parcels
                final pendingParcels = parcel.entries
                    .where((e) => !e.isDelivered)
                    .toList();
                if (pendingParcels.isNotEmpty) {
                  alerts.add(
                    _buildAlertItem(
                      Icons.local_shipping,
                      "Colis: ${pendingParcels.length} en attente de livraison",
                      Colors.orangeAccent,
                    ),
                  );
                }

                // Unpaid parcels
                final unpaidParcels = parcel.entries
                    .where((e) => e.isDelivered && !e.isPaid)
                    .toList();
                if (unpaidParcels.isNotEmpty) {
                  alerts.add(
                    _buildAlertItem(
                      Icons.attach_money,
                      "Colis: ${unpaidParcels.length} paiement(s) en attente",
                      AppTheme.warningColor,
                    ),
                  );
                }

                if (alerts.isEmpty) {
                  return const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.primaryColor,
                        size: 48,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "Aucune alerte",
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ],
                  );
                }

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: alerts,
                );
              },
            ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertItem(IconData icon, String message, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
