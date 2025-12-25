import 'package:hive/hive.dart';

part 'freezer_entry.g.dart';

@HiveType(typeId: 0)
class FreezerEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String clientName; // Hamza, Ishaga, etc.

  @HiveField(2)
  final double weightInKg;

  @HiveField(3)
  final double totalPrice; // Calculated as weight * 50

  @HiveField(4)
  final DateTime depositDate;

  @HiveField(5)
  bool isRetrieved;

  @HiveField(6)
  bool isPaid;

  FreezerEntry({
    required this.id,
    required this.clientName,
    required this.weightInKg,
    required this.totalPrice,
    required this.depositDate,
    this.isRetrieved = false,
    this.isPaid = false,
  });
}
