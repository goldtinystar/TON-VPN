import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:ton/Service/utils.dart';
import 'package:ton/Service/NotificationService.dart';
import 'package:flutter/material.dart';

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
  String Translate(String key, {String defaultText = '', Map<String, String> replace = const {}, Map<String, Widget> widgetReplace = const {}}) {
    if (this.languageData != null) {
      var text = this.languageData[key] ?? defaultText;
      
      // Handle text replacements
      for(var key in replace.keys) {
        text = text.replaceAll(key, replace[key] ?? '');
      }
      
      // Handle widget placeholders (like __text__, __button__, etc.)
      for(var placeholder in widgetReplace.keys) {
        if(text.contains(placeholder)) {
          // For now, we'll return the text with a special marker that can be processed later
          // This allows the calling code to handle widget replacement
          text = text.replaceAll(placeholder, '{{WIDGET:$placeholder}}');
        }
      }
      
      return text;
    }
    return defaultText.isEmpty ? key : defaultText;
  }
}
class MultiLanguage {
  static Rx<Language?> currentLanguage = Rx<Language?>(null);
  static RxList<Language> languages = <Language>[].obs; 

  static Future<void> setCurrentLanguage(Language language) async {
    print("setCurrentLanguage: ${language.slug}");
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

  static String Translate(String key, {String defaultText = '', Map<String, String> replace = const {}, Map<String, Widget> widgetReplace = const {}}) {
    if (currentLanguage.value != null && currentLanguage.value!.languageData != null) {
      return currentLanguage.value!.Translate(key, defaultText: defaultText, replace: replace, widgetReplace: widgetReplace);
    } else {
      String text = defaultText.isEmpty ? key : defaultText;
      for(var key in replace.keys) {
        text = text.replaceAll(key, replace[key] ?? '');
      }
      for(var placeholder in widgetReplace.keys) {
        if(text.contains(placeholder)) {
          text = text.replaceAll(placeholder, '{{WIDGET:$placeholder}}');
        }
      }
      return text;
    }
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

  // New method to create rich text with widget placeholders
  static Widget TranslateWithWidgets(String key, {
    String defaultText = '', 
    Map<String, String> replace = const {}, 
    Map<String, Widget> widgetReplace = const {},
    TextStyle? style,
    TextAlign? textAlign,
  }) {
    String translatedText = Translate(key, defaultText: defaultText, replace: replace, widgetReplace: widgetReplace);
    
    // Check if there are any widget placeholders
    if (translatedText.contains('{{WIDGET:')) {
      return _buildRichTextWithWidgets(translatedText, widgetReplace, style, textAlign);
    } else {
      // Return simple text if no widgets
      return Text(
        translatedText,
        style: style,
        textAlign: textAlign,
      );
    }
  }

  // Helper method to build rich text with embedded widgets
  static Widget _buildRichTextWithWidgets(String text, Map<String, Widget> widgetReplace, TextStyle? style, TextAlign? textAlign) {
    List<Widget> children = [];
    String currentText = '';
    
    // Simple regex to find widget placeholders
    RegExp widgetRegex = RegExp(r'\{\{WIDGET:([^}]+)\}\}');
    int lastIndex = 0;
    
    for (Match match in widgetRegex.allMatches(text)) {
      // Add text before the widget
      if (match.start > lastIndex) {
        String textBefore = text.substring(lastIndex, match.start);
        if (textBefore.isNotEmpty) {
          children.add(Text(textBefore, style: style));
        }
      }
      
      // Extract the placeholder key
      String placeholderKey = match.group(1) ?? '';
      
      // Add the widget if it exists in the replacement map
      if (widgetReplace.containsKey(placeholderKey)) {
        children.add(widgetReplace[placeholderKey]!);
      } else {
        // If widget not found, add the placeholder text
        children.add(Text(placeholderKey, style: style));
      }
      
      lastIndex = match.end;
    }
    
    // Add remaining text after the last widget
    if (lastIndex < text.length) {
      String remainingText = text.substring(lastIndex);
      if (remainingText.isNotEmpty) {
        children.add(Text(remainingText, style: style));
      }
    }
    
    // If no widgets were found, return simple text
    if (children.isEmpty) {
      return Text(text, style: style, textAlign: textAlign);
    }
    
    // Return rich text with widgets
    return RichText(
      textAlign: textAlign ?? TextAlign.start,
      text: TextSpan(
        children: children.map((widget) {
          if (widget is Text) {
            return TextSpan(
              text: widget.data,
              style: widget.style ?? style,
            );
          } else {
            // For non-text widgets, we need to wrap them in WidgetSpan
            return WidgetSpan(child: widget);
          }
        }).toList(),
      ),
    );
  }
}