import 'package:hive/hive.dart';

part 'parcel_entry.g.dart';

@HiveType(typeId: 2)
class ParcelEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String sender;

  @HiveField(2)
  final String receiver;

  @HiveField(3)
  final double amountToReimburse;

  @HiveField(4)
  final DateTime dateReceived;

  @HiveField(5)
  bool isDelivered;

  @HiveField(6)
  bool isPaid; // Reimbursement received from client

  @HiveField(7)
  final String description;

  ParcelEntry({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.amountToReimburse,
    required this.dateReceived,
    this.isDelivered = false,
    this.isPaid = false,
    this.description = '',
  });
}
