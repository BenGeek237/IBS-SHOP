import 'package:flutter/foundation.dart';
import '../models/parcel_entry.dart';
import '../services/storage_service.dart';

class ParcelProvider extends ChangeNotifier {
  final StorageService _storageService;

  ParcelProvider(this._storageService);

  List<ParcelEntry> get entries {
    final list = _storageService.parcelsBox.values.toList();
    list.sort((a, b) => b.dateReceived.compareTo(a.dateReceived));
    return list;
  }

  Future<void> addParcel(ParcelEntry entry) async {
    await _storageService.parcelsBox.add(entry);
    notifyListeners();
  }

  Future<void> updateParcel(ParcelEntry entry) async {
    await entry.save();
    notifyListeners();
  }

  Future<void> deleteParcel(ParcelEntry entry) async {
    await entry.delete();
    notifyListeners();
  }
}
