import 'package:hive/hive.dart';

part 'sale_entry.g.dart';

@HiveType(typeId: 1)
class SaleEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String productName;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final int quantity;

  SaleEntry({
    required this.id,
    required this.productName,
    required this.price,
    required this.date,
    this.quantity = 1,
  });
}
