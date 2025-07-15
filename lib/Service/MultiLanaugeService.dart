import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:ton/Service/utils.dart';
import 'package:ton/Service/NotificationService.dart';

class Language {
  final String name;
  final String filePath;
  final String slug;
  final String flag;
  bool isDownloaded;  
  dynamic languageData;


  Language({required this.name, required this.filePath, required this.slug, required this.flag, this.isDownloaded = false, this.languageData}) {
    verifyLanguageData();
  }
   Future<void> downloadLanguage() async {
    try { 
      final response = await http.get(Uri.parse(BASE_URL + this.filePath));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await saveLanguage(data); 
        this.languageData ??= {}; 
        for(var key in data.keys) {
          if(data[key] is String) {
            this.languageData[key] = utf8.decode(data[key].codeUnits);
          }
        }
        this.isDownloaded = true; 
      } else {
        print("Failed to download language: ${response.statusCode}");
      }
    } catch (error) {
      print("Error downloading language: $error");
    }
  }

  Future<void> saveLanguage(dynamic data) async {
    final rootDir = await getApplicationDocumentsDirectory(); 
    await File('${rootDir.path}${this.filePath}').create(recursive: true);
    await File('${rootDir.path}${this.filePath}').writeAsString(jsonEncode(data)); 
  }

  // Check if a specific language file exists in SharedPreferences and set current language
  Future<bool> isExistLanguage() async {
    final rootDir = await getApplicationDocumentsDirectory();
    return await File('${rootDir.path}${this.filePath}').exists(); 
  }

  // Get the language data from SharedPreferences
  Future<dynamic> getLanguageData() async {
    final rootDir = await getApplicationDocumentsDirectory();
    this.languageData = await File('${rootDir.path}${this.filePath}').readAsString().then((value) {
      return jsonDecode(value);
    });
    for(var key in this.languageData.keys) {
      if(this.languageData[key] is String) {
        this.languageData[key] = utf8.decode(this.languageData[key].codeUnits);
      }
    }
    return this.languageData;
  }
  Future<void> verifyLanguageData() async {
    this.isDownloaded = await isExistLanguage();
    if(this.isDownloaded) {
      await getLanguageData();
    }
  }
  String Translate(String key, {String defaultText = ''}) {
    if (this.languageData != null) {
      return this.languageData[key] ?? defaultText;
    }
    return defaultText.isEmpty ? key : defaultText;
  }
}
class MultiLanguage {
  static Rx<Language?> currentLanguage = Rx<Language?>(null);
  static RxList<Language> languages = <Language>[].obs; 

  static Future<void> setCurrentLanguage(Language language) async {
    var perfs = await SharedPreferences.getInstance();
    await perfs.setString('language', language.slug);
    if(!language.isDownloaded) {
      await language.downloadLanguage();
    }
    if (language.languageData == null) {
      await language.getLanguageData();
    }
    currentLanguage.value = language;
    await NotificationService.getNotifications();
  }

  static String Translate(String key, {String defaultText = ''}) {
    if (currentLanguage.value != null && currentLanguage.value!.languageData != null) {
      return currentLanguage.value!.Translate(key, defaultText: defaultText);
    }
    return defaultText.isEmpty ? key : defaultText; 
  } 
  static String getCurrentLanguageSlug() {
    return currentLanguage.value?.slug ?? 'en';
  }
  static String getCurrentLanguageName() {
    return currentLanguage.value?.name ?? 'English';
  }
  static String getCurrentLanguageFlag() {
    return currentLanguage.value?.flag ?? 'en';
  }
  static String getCurrentLanguageFilePath() {
    return currentLanguage.value?.filePath ?? 'en';
  }
}