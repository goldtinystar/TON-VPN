import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';

class Editprofile extends StatefulWidget {
  const Editprofile({super.key});

  @override
  State<Editprofile> createState() => _EditprofileState();
}

class _EditprofileState extends State<Editprofile> {
  // Initialize with 4 switches instead of 2
  List<bool> switchStates = List.generate(4, (_) => false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF3F444B),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF23272C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Image.asset("assets/arrowleft.png"),
                    ),
                  ),
                ),
                Text(
                  'Profile',
                  style: TextStyle(
                    color: const Color(0xFFE8E8E8),
                    fontSize: 24,
                    fontFamily: 'Gilroy-Bold',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF23272C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 21),
          Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: ShapeDecoration(
              color: const Color(0xFF23272C),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
            ),
            child: Column(
              children: [
                SizedBox(height: 21),
                ProfileSwitchTile(
                  value: switchStates[0], // Use boolean directly
                  onChanged: (value) {
                    setState(() {
                      switchStates[0] = value;
                    });
                  },
                  title: 'OpenVPN Profile',
                  subtitle: 'tonnl-2.tonworldnews.com\n[nl91_8127315]',
                  onEditTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) => EditProfileDialog(),
                    );
                  },
                ),
                SizedBox(height: 14),
                ProfileSwitchTile(
                  value: switchStates[1], // Use boolean directly
                  onChanged: (value) {
                    setState(() {
                      switchStates[1] = value;
                    });
                  },
                  title: 'OpenVPN Profile',
                  subtitle: 'tonnl-2.tonworldnews.com\n[nl91_8127315]',
                  onEditTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) => EditProfileDialog(),
                    );
                  },
                ),
                SizedBox(height: 14),
                ProfileSwitchTile(
                  value: switchStates[2], // Use boolean directly
                  onChanged: (value) {
                    setState(() {
                      switchStates[2] = value;
                    });
                  },
                  title: 'OpenVPN Profile',
                  subtitle: 'tonnl-2.tonworldnews.com\n[nl91_8127315]',
                  onEditTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) => EditProfileDialog(),
                    );
                  },
                ),
                SizedBox(height: 14),
                ProfileSwitchTile(
                  value: switchStates[3], // Use boolean directly
                  onChanged: (value) {
                    setState(() {
                      switchStates[3] = value;
                    });
                  },
                  title: 'OpenVPN Profile',
                  subtitle: 'tonnl-2.tonworldnews.com\n[nl91_8127315]',
                  onEditTap: () {
                    showDialog(
                      context: context,
                      builder: (BuildContext context) => EditProfileDialog(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileSwitchTile extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String title;
  final String subtitle;
  final VoidCallback onEditTap;

  const ProfileSwitchTile({
    Key? key,
    required this.value,
    required this.onChanged,
    required this.title,
    required this.subtitle,
    required this.onEditTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: ShapeDecoration(
          color: const Color(0xFF23272C),
          shape: RoundedRectangleBorder(
            side: BorderSide(width: 1, color: const Color(0xFF3B424A)),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Column(
                  children: [
                    CupertinoSwitch(
                      value: value,
                      onChanged: onChanged,
                      activeColor: CupertinoColors.activeGreen,
                      trackColor: Color(0xFF41474E),
                      inactiveThumbColor: Colors.white,
                    ),
                  ],
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: const Color(0xFF68727E),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: onEditTap,
                child: Image.asset(
                  "assets/ri-pencil-line.png",
                  width: 32,
                  height: 32,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EditProfileDialog extends StatelessWidget {
  const EditProfileDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        width: double.infinity,
        height: 210,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 23.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Connection Timout',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20,

                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 9),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text:
                          'Cannot connect becaouse of the following error(s):\n\n',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,

                        fontWeight: FontWeight.w400,
                        height: 1.29,
                      ),
                    ),
                    TextSpan(
                      text: 'Last connection to server:',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,

                        fontWeight: FontWeight.w600,
                        height: 1.29,
                      ),
                    ),
                    TextSpan(
                      text: ' 1 times',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,

                        fontWeight: FontWeight.w400,
                        height: 1.29,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),
              // Add your edit form widgets here
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(
                        MediaQuery.sizeOf(context).width * 0.3,
                        50,
                      ),
                      backgroundColor: Color(0xFF825FFE),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'RETRY',
                      style: TextStyle(fontSize: 15, color: Colors.white),
                    ),
                  ),
                  SizedBox(width: 15),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(
                        MediaQuery.sizeOf(context).width * 0.3,
                        50,
                      ),
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: Color(0xFFDDDDDD), width: 1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'CANCEL',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF8F8F8F),
                        fontSize: 15,

                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
