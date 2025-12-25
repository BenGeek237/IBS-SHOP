import 'package:flutter/foundation.dart';
import '../models/sale_entry.dart';
import '../services/storage_service.dart';

class SalesProvider extends ChangeNotifier {
  final StorageService _storageService;

  SalesProvider(this._storageService);

  List<SaleEntry> get entries {
    final list = _storageService.salesBox.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get dailyTotal {
    final now = DateTime.now();
    return entries
        .where(
          (e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.date.day == now.day,
        )
        .fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  Future<void> addSale(SaleEntry entry) async {
    await _storageService.salesBox.add(entry);
    notifyListeners();
  }

  Future<void> deleteSale(SaleEntry entry) async {
    await entry.delete();
    notifyListeners();
  }
}
