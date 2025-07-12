import 'package:bitsdojo_window/bitsdojo_window.dart';
import 'package:flutter/material.dart';

class CustomTitleBar extends StatefulWidget {
  const CustomTitleBar({Key? key}) : super(key: key);

  @override
  State<CustomTitleBar> createState() => _CustomTitleBarState();
}

class _CustomTitleBarState extends State<CustomTitleBar> {
  @override
  Widget build(BuildContext context) {
    return WindowTitleBarBox(
      child: Container(
        decoration: BoxDecoration(
          color: Color(0xFFF5F5F5),
          border: Border(
            bottom: BorderSide(color: Color(0xFFD7D7D7), width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: MoveWindow(
                child: Container(
                  padding: EdgeInsets.only(left: 10),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Ton Ocean VPN',
                    style: TextStyle(color: Colors.black, fontSize: 20),
                  ),
                ),
              ),
            ),
            IconButton(
              hoverColor: Color(0xFFF5F5F5),
              style: IconButton.styleFrom(
                backgroundColor: Color(0xFFF5F5F5),
                hoverColor: Color(0xFFF5F5F5),
                foregroundColor: const Color(0xFFAAAAAA),
                alignment: Alignment.center,
                iconSize: 24,
              ),
              padding: EdgeInsets.zero,
              onPressed: () {
                appWindow.hide();
              },
              icon: Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
