import 'package:flutter/foundation.dart';
import '../models/freezer_entry.dart';
import '../services/storage_service.dart';

class FreezerProvider extends ChangeNotifier {
  final StorageService _storageService;

  FreezerProvider(this._storageService);

  List<FreezerEntry> get entries {
    final list = _storageService.freezerBox.values.toList();
    list.sort((a, b) => b.depositDate.compareTo(a.depositDate)); // Newest first
    return list;
  }

  Future<void> addEntry(FreezerEntry entry) async {
    await _storageService.freezerBox.add(entry);
    notifyListeners();
  }

  Future<void> updateEntry(FreezerEntry entry) async {
    await entry.save();
    notifyListeners();
  }

  Future<void> deleteEntry(FreezerEntry entry) async {
    await entry.delete();
    notifyListeners();
  }
}
