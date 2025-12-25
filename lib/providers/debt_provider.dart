import 'package:flutter/foundation.dart';
import '../models/debt_entry.dart';
import '../services/storage_service.dart';

class DebtProvider extends ChangeNotifier {
  final StorageService _storageService;

  DebtProvider(this._storageService);

  List<DebtEntry> get entries {
    final list = _storageService.debtsBox.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  // Group by neighbor for summary.
  // Positive amount: Neighbor owes me. Negative: I owe neighbor.
  Map<String, double> get debtsByNeighbor {
    final map = <String, double>{};
    for (var entry in entries) {
      if (!entry.isSettled) {
        map[entry.neighborName] = (map[entry.neighborName] ?? 0) + entry.amount;
      }
    }
    return map;
  }

  Future<void> addDebt(DebtEntry entry) async {
    await _storageService.debtsBox.add(entry);
    notifyListeners();
  }

  Future<void> updateDebt(DebtEntry entry) async {
    await entry.save();
    notifyListeners();
  }

  Future<void> deleteDebt(DebtEntry entry) async {
    await entry.delete();
    notifyListeners();
  }
}
