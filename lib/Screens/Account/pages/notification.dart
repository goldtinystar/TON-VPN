import 'package:get/get.dart';
import 'package:ton/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/Service/MultiLanaugeService.dart';

class NotificationScr extends StatefulWidget {
  const NotificationScr({super.key});

  @override
  State<NotificationScr> createState() => _NotificationScrState();
}

class _NotificationScrState extends State<NotificationScr> {
  var controller = Get.put(HomeController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Scroll to bottom after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 50),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: true,
        top: false,
        left: false,
        right: false,
        child: Column(
          children: [
            SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: ShapeDecoration(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          shadows: [
                            BoxShadow(
                              color: Color(0x0C000000),
                              blurRadius: 12,
                              offset: Offset(0, 8),
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Image.asset(
                            "assets/nrk_back.png",
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          MultiLanguage.Translate('Notification' , defaultText: 'Notification'),
                          style: TextStyle(
                            fontFamily: 'InterBold',
                            color: AppColors.secondary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (controller.unreadNotifications.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          controller.readAllNotifications();
                        },
                        child: Container(
                          height: 45,
                          width: 70,
                          decoration: ShapeDecoration(
                            color: const Color(0xFF0098EA),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            shadows: [
                              BoxShadow(
                                color: Color(0x300098EA),
                                blurRadius: 12,
                                offset: Offset(0, 6),
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              MultiLanguage.Translate('Read All' , defaultText: 'Read All'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'InterBold',
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      SizedBox(width: 70, height: 45),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            // First notification
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics:
                    const AlwaysScrollableScrollPhysics(), // Enable scrolling
                itemCount: controller.notifications.length,
                itemBuilder: (context, index) {
                  var notification = controller.notifications[index];
                  return NotificationItem(
                    date:
                        (() {
                          var dateValue = notification['date'];
                          DateTime? dateTime;
                          if (dateValue is String &&
                              DateTime.tryParse(dateValue) != null) {
                            dateTime = DateTime.parse(dateValue);
                          } else if (dateValue is int) {
                            dateTime = DateTime.fromMillisecondsSinceEpoch(
                              dateValue * 1000,
                            ); // Multiply by 1000 if timestamp is in seconds
                          } else if (dateValue is DateTime) {
                            dateTime = dateValue;
                          }
                          if (dateTime != null) {
                            return "${dateTime.day.toString().padLeft(2, '0')}.${dateTime.month.toString().padLeft(2, '0')}.${dateTime.year}";
                          }
                          return dateValue?.toString() ?? '';
                        })(),
                    title: notification['title'] ?? '',
                    message: notification['body'] ?? '',
                    button:
                        notification['button'], // Pass button data if available
                    isGray: index % 2 == 0,
                  );
                },
              ),
            ),
            // Repeat similar pattern for other notifications
          ],
        ),
      ),
    );
  }
}

// Helper widget to reduce code duplication
class NotificationItem extends StatelessWidget {
  final String date;
  final String title;
  final String message;
  final bool isGray;
  final bool showExtraPadding;
  final Map<String, dynamic>? button; // Add button parameter

  const NotificationItem({
    required this.date,
    required this.title,
    required this.message,
    this.isGray = false,
    this.showExtraPadding = false,
    this.button, // Optional button parameter
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isGray ? const Color(0xFFF5F5F5) : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: TextStyle(
                    color: const Color(0xFF777777),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'InterBold',
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  message,
                  style: TextStyle(
                    color: const Color(0xFF777777),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.start,
                ),

                // Only show button if available in the API response
                if (button != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: GestureDetector(
                      onTap: () {
                        // Open URL when tapped
                        String? url = button!['url'];
                        if (url != null && url.isNotEmpty) {
                          // Launch URL (need to import url_launcher package)
                          launchUrl(Uri.parse(url));
                          print("Opening URL: $url");
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0098EA),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x300098EA),
                              blurRadius: 12,
                              offset: Offset(0, 8),
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            button!['name'] ?? 'More Info',
                            style: TextStyle(
                              fontFamily: 'InterBold',
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFE0E0E0), thickness: 1, height: 1),
        ],
      ),
    );
  }
}
