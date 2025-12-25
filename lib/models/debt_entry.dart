import 'package:hive/hive.dart';

part 'debt_entry.g.dart';

@HiveType(typeId: 3)
class DebtEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String neighborName;

  @HiveField(2)
  final double amount; // Positive = They owe me, Negative = I owe them

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String description;

  @HiveField(5)
  bool isSettled;

  DebtEntry({
    required this.id,
    required this.neighborName,
    required this.amount,
    required this.date,
    required this.description,
    this.isSettled = false,
  });
}
