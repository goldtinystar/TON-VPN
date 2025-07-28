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
  static RxList<int> readNotificationData = <int>[].obs;  


  static Future<void> getReadNotificationData() async {
    var prefs = await SharedPreferences.getInstance();  
    readNotificationData.value = List<int>.from(jsonDecode(prefs.getString('readAllNotifications') ?? '[]'));
    print("Read Notification Data: ${readNotificationData.value}");
  }

  static Future<void> clearNotifications() async {
    notifications.clear();
    unreadNotificationsCount.value = 0;
  }

  static Future<void> markAsRead(Notification notification) async {
    if (!notification.read) {
      notification.read = true;
      unreadNotificationsCount.value--;
      readNotificationData.add(notification.id);
      var prefs = await SharedPreferences.getInstance();
      prefs.setString('readAllNotifications', readNotificationData.toJson().toString());
    }
  }

  static Future<void> markAsReadAll() async {
    for (int i = 0; i < notifications.length; i++) {
      if (!notifications[i].read) { 
        readNotificationData.add(notifications[i].id);
        notifications[i].read = true;
      }
    } 
    unreadNotificationsCount.value = 0; 
    var prefs = await SharedPreferences.getInstance();
    prefs.setString('readAllNotifications', readNotificationData.toJson().toString());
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
      Uri.parse('${BASE_URL.value}/api/notifications'),
      headers: headers
    ); 
    var data = jsonDecode(response.body); 
    if (data["status"] == true) {  
      notifications.clear(); 
      unreadNotificationsCount.value = 0;
      for (int i = 0; i < data['notifications'].length; i++) {
        bool read = readNotificationData.value.contains(data['notifications'][i]['id']);
        if (!read) {
          unreadNotificationsCount.value++;
        } 
        notifications.add(Notification(
          id: data['notifications'][i]['id'],
          title: data['notifications'][i]['title'] ?? '',
          message: data['notifications'][i]['body'] ?? '',
          createdAt: DateTime.fromMillisecondsSinceEpoch(data['notifications'][i]['date']), 
          read: read,
          buttonText: data['notifications'][i]['button']?['name'] ?? '',
          buttonUrl: data['notifications'][i]['button']?['url'] ?? '',
        ));
      }
    } else {
      print("Error: ${data['message']}");
    }
  }
}