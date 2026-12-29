import 'package:flutter/material.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.relatedBookingId,
    this.relatedMachineryId,
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final String? relatedBookingId;
  final String? relatedMachineryId;

  bool get isBookingRelated => type.startsWith('booking_');
  bool get isMachineryRelated => type.startsWith('machinery_');

  IconData get icon {
    switch (type) {
      case 'booking_created':
        return Icons.send_outlined;
      case 'booking_request':
        return Icons.assignment_late_outlined;
      case 'booking_confirmed':
        return Icons.check_circle_outline;
      case 'booking_rejected':
        return Icons.cancel_outlined;
      case 'booking_cancelled':
        return Icons.event_busy_outlined;
      case 'booking_completed':
        return Icons.task_alt;
      case 'machinery_availability':
        return Icons.agriculture;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color get color {
    switch (type) {
      case 'booking_confirmed':
        return const Color(0xFF245C3A);
      case 'booking_completed':
        return const Color(0xFF1F6E8C);
      case 'booking_rejected':
      case 'booking_cancelled':
        return Colors.red.shade700;
      case 'booking_request':
      case 'booking_created':
        return Colors.orange.shade800;
      case 'machinery_availability':
        return const Color(0xFF183D2A);
      default:
        return const Color(0xFF245C3A);
    }
  }

  String get formattedTimestamp {
    final local = createdAt.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24 && local.day == now.day) return '${diff.inHours}h ago';
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        title: title,
        message: message,
        type: type,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt,
        relatedBookingId: relatedBookingId,
        relatedMachineryId: relatedMachineryId,
      );

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: (json['id'] ?? json['_id'] ?? '').toString(),
        title: (json['title'] ?? 'Notification').toString(),
        message: (json['message'] ?? '').toString(),
        type: (json['type'] ?? 'general').toString(),
        isRead: json['isRead'] == true,
        createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
            DateTime.now(),
        relatedBookingId: json['relatedBookingId']?.toString(),
        relatedMachineryId: json['relatedMachineryId']?.toString(),
      );
}
