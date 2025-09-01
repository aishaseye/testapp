import 'package:json_annotation/json_annotation.dart';

part 'payment_model.g.dart';

@JsonSerializable()
class Payment {
  final int id;
  final String description;
  final String amount;
  final String status;
  final String? reference;
  @JsonKey(name: 'attachment_path')
  final String? attachmentPath;
  @JsonKey(name: 'payment_date')
  final String? paymentDate;
  final Map<String, dynamic>? metadata;
  @JsonKey(name: 'payment_type_id')
  final int? paymentTypeId;
  @JsonKey(name: 'payment_type')
  final PaymentType? paymentType;
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  const Payment({
    required this.id,
    required this.description,
    required this.amount,
    required this.status,
    this.reference,
    this.attachmentPath,
    this.paymentDate,
    this.metadata,
    this.paymentTypeId,
    this.paymentType,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => _$PaymentFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentToJson(this);

  double get amountAsDouble => double.tryParse(amount) ?? 0.0;
}

@JsonSerializable()
class PaymentType {
  final int id;
  final String name;
  final String? description;
  final String? slug;
  final String? icon;
  final String? color;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  const PaymentType({
    required this.id,
    required this.name,
    this.description,
    this.slug,
    this.icon,
    this.color,
    this.createdAt,
    this.updatedAt,
  });

  factory PaymentType.fromJson(Map<String, dynamic> json) => _$PaymentTypeFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentTypeToJson(this);
}

enum PaymentStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('completed')
  completed,
  @JsonValue('failed')
  failed,
  @JsonValue('cancelled')
  cancelled,
}

extension PaymentStatusExtension on PaymentStatus {
  String get displayName {
    switch (this) {
      case PaymentStatus.pending:
        return 'En attente';
      case PaymentStatus.completed:
        return 'Terminé';
      case PaymentStatus.failed:
        return 'Échoué';
      case PaymentStatus.cancelled:
        return 'Annulé';
    }
  }

  static PaymentStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return PaymentStatus.pending;
      case 'completed':
        return PaymentStatus.completed;
      case 'failed':
        return PaymentStatus.failed;
      case 'cancelled':
        return PaymentStatus.cancelled;
      default:
        return PaymentStatus.pending;
    }
  }
}