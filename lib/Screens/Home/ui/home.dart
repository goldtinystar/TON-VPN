import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:ton/Screens/Account/pages/Account.dart';
import 'package:ton/Screens/Account/pages/notification.dart';
import 'package:ton/Screens/Models/servers_model.dart';
import 'package:ton/Screens/controller/homecontroller.dart';
import 'package:ton/Service/MultiLanaugeService.dart';
import 'package:ton/Service/NotificationService.dart';
import 'package:ton/Service/VPNService.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  var controller = Get.put(HomeController());
  String selectedServer = "Germany";
  bool isConnected = false; // Track connection status
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    controller.retrieveServerIPAddresses();
    controller.getBalance();
    controller.balanceHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        bottom: true,
        top: false,
        left: false,
        right: false,
        child: Obx(() {
          return Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.22),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.4,
                    width: double.infinity,
                    child: Image.asset(
                      "assets/worldmap.png",
                      width: double.infinity,
                      fit: BoxFit.fill,
                    ),
                  ),
                ],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      SizedBox(height: 55),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Get.to(() => NotificationScr());
                              },
                              child: Obx(() {
                                return Stack(
                                  children: [
                                    SizedBox(
                                      height: 58,
                                      width: 58,
                                      child: Center(
                                        child: Container(
                                          width: 48,
                                          height: 48,
                                          decoration: ShapeDecoration(
                                            color: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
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
                                          child: Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: Image.asset(
                                              "assets/not.png",
                                              width: 24,
                                              height: 24,
                                              color:
                                                  NotificationService
                                                              .unreadNotificationsCount
                                                              .value >
                                                          0
                                                      ? Color(0xFF0098EA)
                                                      : Colors.grey,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (NotificationService
                                            .unreadNotificationsCount
                                            .value >
                                        0)
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            color: Color(0xFF0098EA),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              NotificationService
                                                  .unreadNotificationsCount
                                                  .value
                                                  .toString(),
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              }),
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.to(() => Account());
                              },
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: ShapeDecoration(
                                  color: const Color(0xFF0098EA),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  shadows: [
                                    BoxShadow(
                                      color: Color(0x470098EA),
                                      blurRadius: 12,
                                      offset: Offset(0, 8),
                                      spreadRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Image.asset(
                                    "assets/person.png",
                                    width: 24,
                                    height: 24,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 35),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.43,
                            height: 104,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(20),
                                bottomLeft: Radius.circular(20),
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Text(
                                    MultiLanguage.Translate(
                                      "Price",
                                      defaultText: "Price",
                                    ),
                                    style: TextStyle(
                                      color: const Color(0xFF0098EA),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Obx(
                                    () => Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text:
                                                VPNConnectionService
                                                            .status
                                                            .value ==
                                                        VPNStatus.connected
                                                    ? VPNConnectionService
                                                        .price
                                                        .value
                                                    : '--.--',
                                            style: TextStyle(
                                              fontFamily: 'InterBold',
                                              color: const Color(0xFF5E5E5A),
                                              fontSize: 24,
                                              fontWeight: FontWeight.w600,
                                              height: 0.83,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' \n',
                                            style: TextStyle(
                                              color: const Color(0xFF5E5E5A),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          TextSpan(
                                            text: MultiLanguage.Translate(
                                              "GB",
                                              defaultText: "GB",
                                            ),
                                            style: TextStyle(
                                              fontFamily: 'InterBold',
                                              color: const Color(0xFFAAAAAA),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 2),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.43,
                            height: 104,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                topRight: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Text(
                                    MultiLanguage.Translate(
                                      "Remaining Traffic",
                                      defaultText: "Remaining Traffic",
                                    ),
                                    style: TextStyle(
                                      color: const Color(0xFF0098EA),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Obx(
                                    () => Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text:
                                                VPNConnectionService
                                                            .status
                                                            .value ==
                                                        VPNStatus.connected
                                                    ? VPNConnectionService
                                                        .estimated_remaining_traffic
                                                        .value
                                                    : '--.--',
                                            style: TextStyle(
                                              color: const Color(0xFF5E5E5A),
                                              fontSize: 24,
                                              fontFamily: 'InterBold',
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          TextSpan(
                                            text: ' \n',
                                            style: TextStyle(
                                              color: const Color(0xFF5E5E5A),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          TextSpan(
                                            text: 'GB',
                                            style: TextStyle(
                                              fontFamily: 'InterBold',
                                              color: const Color(0xFFAAAAAA),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.08,
                      ),
                      GestureDetector(
                        onTap: () {
                          if (VPNConnectionService.status.value ==
                              VPNStatus.disconnected) {
                            VPNConnectionService.connectVPN();
                          } else {
                            VPNConnectionService.disconnectVPN();
                          }
                        },
                        child: Container(
                          width: MediaQuery.of(context).size.width * 0.52,
                          height: MediaQuery.of(context).size.width * 0.52,
                          decoration: ShapeDecoration(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(160),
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
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.4,
                              height: MediaQuery.of(context).size.width * 0.4,
                              decoration: ShapeDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment(0.50, -0.00),
                                  end: Alignment(0.50, 1.00),
                                  colors: [
                                    const Color(0xFF0098EA),
                                    const Color(0xFF0075B4),
                                  ],
                                ),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 1,
                                    color: const Color(0xFFEEEEEE),
                                  ),
                                  borderRadius: BorderRadius.circular(160),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "assets/power.png",
                                    width: 50,
                                    height: 49,
                                  ),
                                  SizedBox(height: 9),
                                  Obx(
                                    () => Text(
                                      MultiLanguage.Translate(
                                        VPNConnectionService.status.value ==
                                                VPNStatus.connected
                                            ? "Disconnect"
                                            : VPNConnectionService
                                                    .status
                                                    .value ==
                                                VPNStatus.connecting
                                            ? "Connecting"
                                            : VPNConnectionService
                                                    .status
                                                    .value ==
                                                VPNStatus.error
                                            ? "Error"
                                            : "Connect",
                                        defaultText:
                                            VPNConnectionService.status.value ==
                                                    VPNStatus.connected
                                                ? "Disconnect"
                                                : VPNConnectionService
                                                        .status
                                                        .value ==
                                                    VPNStatus.connecting
                                                ? "Connecting"
                                                : VPNConnectionService
                                                        .status
                                                        .value ==
                                                    VPNStatus.error
                                                ? "Error"
                                                : "Connect",
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: 'InterBold',
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  Obx(
                    () => Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Container(
                            width: double.infinity,
                            height: 53,
                            decoration: ShapeDecoration(
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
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
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      if (VPNConnectionService.status.value ==
                                          VPNStatus.disconnected) {
                                        if (VPNConnectionService.type.value !=
                                            VPNType.warp) {
                                          VPNConnectionService.type.value =
                                              VPNType.warp;
                                        } else {
                                          VPNConnectionService.type.value =
                                              VPNType.shadowsocks;
                                        }
                                      }
                                    },
                                    child: Container(
                                      color: Colors.transparent,
                                      width:
                                          MediaQuery.of(context).size.width *
                                          0.2,
                                      height: 29,
                                      child: Center(
                                        child: Text(
                                          'Warp+',
                                          style: TextStyle(
                                            fontFamily: 'InterBold',
                                            color:
                                                VPNConnectionService
                                                            .type
                                                            .value ==
                                                        VPNType.warp
                                                    ? Color(0xFF0098EA)
                                                    : VPNConnectionService
                                                            .status
                                                            .value ==
                                                        VPNStatus.disconnected
                                                    ? Colors.black
                                                    : Color(0xFFAAAAAA),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 29,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEDEDED),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      if (VPNConnectionService.status.value ==
                                          VPNStatus.disconnected) {
                                        if (VPNConnectionService.type.value !=
                                            VPNType.websocket) {
                                          VPNConnectionService.type.value =
                                              VPNType.websocket;
                                        } else {
                                          VPNConnectionService.type.value =
                                              VPNType.shadowsocks;
                                        }
                                      }
                                    },
                                    child: Container(
                                      width:
                                          MediaQuery.of(context).size.width *
                                          0.2,
                                      height: 29,
                                      color: Colors.transparent,
                                      child: Center(
                                        child: Text(
                                          'WebSocket',
                                          style: TextStyle(
                                            fontFamily: 'InterBold',
                                            color:
                                                VPNConnectionService
                                                            .type
                                                            .value ==
                                                        VPNType.websocket
                                                    ? Color(0xFF0098EA)
                                                    : VPNConnectionService
                                                            .status
                                                            .value ==
                                                        VPNStatus.disconnected
                                                    ? Colors.black
                                                    : Color(0xFFAAAAAA),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 29,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEDEDED),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      if (VPNConnectionService.status.value ==
                                          VPNStatus.disconnected) {
                                        VPNConnectionService.adblock.value =
                                            !VPNConnectionService.adblock.value;
                                      }
                                    },
                                    child: Container(
                                      color: Colors.transparent,
                                      width:
                                          MediaQuery.of(context).size.width *
                                          0.2,
                                      height: 29,
                                      child: Center(
                                        child: Text(
                                          'AdBlock',
                                          style: TextStyle(
                                            fontFamily: 'InterBold',
                                            color:
                                                VPNConnectionService
                                                        .adblock
                                                        .value
                                                    ? Color(0xFF0098EA)
                                                    : VPNConnectionService
                                                            .status
                                                            .value ==
                                                        VPNStatus.disconnected
                                                    ? Colors.black
                                                    : Color(0xFFAAAAAA),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 15),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: ListTile(
                            onTap: () {
                              if (VPNConnectionService.status.value ==
                                  VPNStatus.disconnected) {
                                _showServerSelector();
                              }
                            },
                            leading: Container(
                              width: 38,
                              height: 38,
                              decoration: ShapeDecoration(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                shadows: [
                                  BoxShadow(
                                    color: Color(0x0C000000),
                                    blurRadius: 15,
                                    offset: Offset(0, 0),
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(7),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child:
                                      controller.servers.isEmpty
                                          ? Image.asset(
                                            "assets/flags/us.png",
                                            fit: BoxFit.cover,
                                          )
                                          : SvgPicture.network(
                                            'https://naeconot.com/${controller.servers[0].countries![controller.selectedServerIndex.value].countryFlag}',
                                            fit: BoxFit.cover,
                                          ),
                                ),
                              ),
                            ),
                            title: Text(
                              controller.servers.isEmpty
                                  ? MultiLanguage.Translate(
                                    "Select Server",
                                    defaultText: "Select Server",
                                  )
                                  : MultiLanguage.Translate(
                                    controller
                                        .servers[0]
                                        .countries![controller
                                            .selectedServerIndex
                                            .value]
                                        .countrySlug!,
                                    defaultText:
                                        controller
                                            .servers[0]
                                            .countries![controller
                                                .selectedServerIndex
                                                .value]
                                            .countryName!,
                                  ),
                              style: TextStyle(
                                fontFamily: 'InterBold',
                                color:
                                    VPNConnectionService.status.value ==
                                            VPNStatus.disconnected
                                        ? Colors.black
                                        : Color(0xFFAAAAAA),
                                fontSize: 16,
                              ),
                            ),

                            trailing: Image.asset(
                              'assets/arrowup.png',
                              width: 16,
                              height: 16,
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }

  void _showServerSelector() {
    TextEditingController searchController = TextEditingController();
    List<Country> filteredServers = List.from(controller.servers[0].countries!);
    FocusNode focusNode = FocusNode();
    String search = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return Container(
                decoration: const BoxDecoration(color: Color(0xFFF5F5F5)),
                height: MediaQuery.of(context).size.height * 0.95,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        MultiLanguage.Translate(
                          "choose_server",
                          defaultText: "Choose server location",
                        ),
                        style: TextStyle(
                          fontFamily: 'InterBold',
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width - 32,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: ShapeDecoration(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            shadows: const [
                              BoxShadow(
                                color: Color(0x0C000000),
                                blurRadius: 12,
                                offset: Offset(0, 8),
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: searchController,
                            focusNode: focusNode,
                            onChanged: (value) {
                              if (value.isEmpty) {
                                setModalState(() {
                                  search = '';
                                  log("Search cleared");
                                });
                              } else {
                                setModalState(() {
                                  search = value.toLowerCase();
                                  log("Search updated: $search");
                                });
                              }
                            },
                            onSubmitted: (value) {
                              setModalState(() {
                                search = value.toLowerCase();
                                log("Search submitted: $search");
                              });
                              focusNode.unfocus();
                            },
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.only(top: 12),
                              hintText: MultiLanguage.Translate(
                                "search_location",
                                defaultText: "Search location",
                              ),
                              hintStyle: TextStyle(
                                color: Color(0xFFAAAAAA),
                                fontSize: 18,
                                fontWeight: FontWeight.w400,
                              ),
                              border: InputBorder.none,
                              suffixIcon: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0,
                                  vertical: 8.0,
                                ),
                                child: SizedBox(
                                  width: 12, // Adjusted size
                                  height: 12, // Adjusted size
                                  child: Image.asset(
                                    "assets/search.png",
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        MultiLanguage.Translate(
                          "locations",
                          defaultText: "LOCATIONS",
                        ),
                        style: TextStyle(
                          fontFamily: 'InterBold',
                          color: Color(0xFF777777),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Expanded(
                      child: Obx(() {
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: ClampingScrollPhysics(),
                          itemCount: controller.servers[0].countries!.length,
                          itemBuilder: (context, index) {
                            final server =
                                controller.servers[0].countries![index];
                            final isSelected =
                                controller
                                    .servers[0]
                                    .countries![controller
                                        .selectedServerIndex
                                        .value]
                                    .countrySlug ==
                                controller
                                    .servers[0]
                                    .countries![index]
                                    .countrySlug;
                            return search.isNotEmpty
                                ? !(MultiLanguage.Translate(
                                      server.countrySlug!,
                                      defaultText: server.countryName!,
                                    )).toLowerCase().startsWith(
                                      search.toLowerCase(),
                                    )
                                    ? Container()
                                    : GestureDetector(
                                      onTap: () {
                                        controller.selectCurrentIndex(index);
                                        Navigator.pop(context);
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              isSelected
                                                  ? const Color(0xFF0098EA)
                                                  : Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x0C000000),
                                              blurRadius: 12,
                                              offset: Offset(0, 8),
                                              spreadRadius: 0,
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  width: 32,
                                                  height: 32,
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          50,
                                                        ),
                                                    child: SvgPicture.network(
                                                      'https://naeconot.com/flags/${server.countrySlug}',
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 14),
                                                Text(
                                                  MultiLanguage.Translate(
                                                    server.countrySlug!,
                                                    defaultText:
                                                        server.countryName!,
                                                  ),
                                                  style: TextStyle(
                                                    fontFamily: 'InterBold',
                                                    color:
                                                        isSelected
                                                            ? Colors.white
                                                            : Colors.black,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                : GestureDetector(
                                  onTap: () {
                                    controller.selectCurrentIndex(index);
                                    Navigator.pop(context);
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected
                                              ? const Color(0xFF0098EA)
                                              : Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x0C000000),
                                          blurRadius: 12,
                                          offset: Offset(0, 8),
                                          spreadRadius: 0,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 32,
                                              height: 32,
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(50),
                                                child: SvgPicture.network(
                                                  'https://naeconot.com/flags/${server.countrySlug}',
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Text(
                                              MultiLanguage.Translate(
                                                server.countrySlug!,
                                                defaultText:
                                                    server.countryName!,
                                              ),
                                              style: TextStyle(
                                                fontFamily: 'InterBold',
                                                color:
                                                    isSelected
                                                        ? Colors.white
                                                        : Colors.black,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                          },
                        );
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
