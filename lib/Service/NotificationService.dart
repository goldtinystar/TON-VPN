import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ton/Service/utils.dart';
import 'package:http/http.dart' as http;
import 'package:ton/Service/MultiLanaugeService.dart'; 

class Notification {
  int id;
  String title;
  String message;
  DateTime createdAt; 
  bool read;
  String buttonText;
  String buttonUrl;

  Notification({required this.id, required this.title, required this.message, required this.createdAt, this.read = false, this.buttonText = '', this.buttonUrl = ''}); 
} 
class NotificationService {
  static RxList<Notification> notifications = <Notification>[].obs;
  static RxInt unreadNotificationsCount = 0.obs;
  static RxMap<String, Map<int, bool>> readNotificationData = <String, Map<int, bool>>{}.obs;

  static void addNotification(Notification notification) {
    if (!notification.read) {
      unreadNotificationsCount.value++;
    }
    notifications.add(notification);
  }

  static void removeNotification(Notification notification) {
    if (!notification.read) {
      unreadNotificationsCount.value--;
    }
    notifications.remove(notification);
  }

  static void clearNotifications() {
    notifications.clear();
    unreadNotificationsCount.value = 0;
  }

  static void markAsRead(Notification notification) {
    if (!notification.read) {
      notification.read = true;
      unreadNotificationsCount.value--;
    }
  }

  static void markAsReadAll() {
    notifications.forEach((notification) {
      notification.read = true;
    });
    unreadNotificationsCount.value = 0;
  } 

  static Future<void> getNotifications() async {   
    String currentLanguage = MultiLanguage.getCurrentLanguageSlug();
    var headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-API-SECRET-TOKEN': API_SECRET_TOKEN.value,
      'Language': currentLanguage,
    }; 
    final response = await http.post(
      Uri.parse(BASE_URL + '/api/notifications'),
      headers: headers,
      body: jsonEncode({"language": currentLanguage}),
    ); 
    var data = jsonDecode(response.body); 
    if (data["status"] == true) {  
      notifications.clear(); 
      unreadNotificationsCount.value = 0;
      print("Notifications: ${data['notifications']}");
      for (int i = 0; i < data['notifications'].length; i++) {
        bool read = readNotificationData[currentLanguage]?[data['notifications'][i]['id']] ?? false;
        if (!read) {
          unreadNotificationsCount.value++;
        }
        print("Read: $read");
        notifications.add(Notification(
          id: i,
          title: data['notifications'][i]['title'] ?? '',
          message: data['notifications'][i]['body'] ?? '',
          createdAt: DateTime.parse(data['notifications'][i]['date'].toString()), 
          read: read,
          buttonText: data['notifications'][i]['button']?['name'] ?? '',
          buttonUrl: data['notifications'][i]['button']?['url'] ?? '',
        ));
      }
    } else {
      print("Error: ${data['message']}");
    }
  } 
  static int getUnreadNotificationsCount() { 
    return unreadNotificationsCount.value;
  }  
}