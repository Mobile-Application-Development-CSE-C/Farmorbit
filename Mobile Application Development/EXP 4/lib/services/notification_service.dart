import '../models/notification_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

class NotificationFeed {
  const NotificationFeed({
    required this.notifications,
    required this.unreadCount,
  });

  final List<NotificationModel> notifications;
  final int unreadCount;
}

class NotificationService {
  static String _requireToken() {
    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      throw const ApiException('Please log in again.');
    }
    return token;
  }

  static Future<NotificationFeed> getMine() async {
    final response = await ApiService.get(
      '/notifications',
      token: _requireToken(),
    );
    final data = response['data'] as Map<String, dynamic>;
    final list = (data['notifications'] as List)
        .map((item) => NotificationModel.fromJson(item as Map<String, dynamic>))
        .toList();
    final unreadCount = (data['unreadCount'] as num?)?.toInt() ??
        list.where((n) => !n.isRead).length;
    return NotificationFeed(notifications: list, unreadCount: unreadCount);
  }

  static Future<int> markAsRead(String id) async {
    final response = await ApiService.patch(
      '/notifications/$id/read',
      token: _requireToken(),
      body: {},
    );
    final data = response['data'] as Map<String, dynamic>;
    return (data['unreadCount'] as num?)?.toInt() ?? 0;
  }

  static Future<int> markAllAsRead() async {
    final response = await ApiService.patch(
      '/notifications/read-all',
      token: _requireToken(),
      body: {},
    );
    final data = response['data'] as Map<String, dynamic>;
    return (data['unreadCount'] as num?)?.toInt() ?? 0;
  }

  static Future<int> deleteOne(String id) async {
    final response = await ApiService.delete(
      '/notifications/$id',
      token: _requireToken(),
    );
    final data = response['data'] as Map<String, dynamic>;
    return (data['unreadCount'] as num?)?.toInt() ?? 0;
  }

  static Future<int> clear({bool all = false}) async {
    final path = all ? '/notifications?all=true' : '/notifications';
    final response = await ApiService.delete(
      path,
      token: _requireToken(),
    );
    final data = response['data'] as Map<String, dynamic>;
    return (data['unreadCount'] as num?)?.toInt() ?? 0;
  }
}
