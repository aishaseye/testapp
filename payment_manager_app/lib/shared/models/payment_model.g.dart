// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Payment _$PaymentFromJson(Map<String, dynamic> json) => Payment(
  id: (json['id'] as num).toInt(),
  description: json['description'] as String,
  amount: json['amount'] as String,
  status: json['status'] as String,
  reference: json['reference'] as String?,
  attachmentPath: json['attachment_path'] as String?,
  paymentDate: json['payment_date'] as String?,
  metadata: json['metadata'] as Map<String, dynamic>?,
  paymentTypeId: (json['payment_type_id'] as num?)?.toInt(),
  paymentType: json['payment_type'] == null
      ? null
      : PaymentType.fromJson(json['payment_type'] as Map<String, dynamic>),
  userId: (json['user_id'] as num?)?.toInt(),
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$PaymentToJson(Payment instance) => <String, dynamic>{
  'id': instance.id,
  'description': instance.description,
  'amount': instance.amount,
  'status': instance.status,
  'reference': instance.reference,
  'attachment_path': instance.attachmentPath,
  'payment_date': instance.paymentDate,
  'metadata': instance.metadata,
  'payment_type_id': instance.paymentTypeId,
  'payment_type': instance.paymentType,
  'user_id': instance.userId,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};

PaymentType _$PaymentTypeFromJson(Map<String, dynamic> json) => PaymentType(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String?,
  slug: json['slug'] as String?,
  icon: json['icon'] as String?,
  color: json['color'] as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$PaymentTypeToJson(PaymentType instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'slug': instance.slug,
      'icon': instance.icon,
      'color': instance.color,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
