import 'dart:convert';
import 'package:sand_valley/services/api_errors.dart';
import 'package:sand_valley/utils/route_args.dart';
import 'package:sand_valley/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:sand_valley/services/api_http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sand_valley/providers/app_state.dart';
import 'package:sand_valley/widgets/background_container.dart';
import 'package:sand_valley/widgets/customButton.dart';
import 'package:sand_valley/widgets/customWidget2.dart';
import 'package:sand_valley/widgets/customWidget2Reversed.dart';
import 'package:sand_valley/widgets/roundedContainer.dart';

class CommunicationPage extends StatefulWidget {
  const CommunicationPage({super.key});

  @override
  State<CommunicationPage> createState() => _CommunicationPageState();
}

class _CommunicationPageState extends State<CommunicationPage> {
  List<dynamic> communicationData = [];
  bool isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchCommunicationData();
  }

  Future<void> _fetchCommunicationData() async {
    setState(() {
      isLoading = true;
      _error = null;
    });
    try {
      final baseUrl = Provider.of<AppState>(context, listen: false).baseUrl;
      final response = await http.get(
        Uri.parse('$baseUrl/get-communication-data'),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        setState(() {
          communicationData = jsonData['data']['data'];
          isLoading = false;
        });
      } else {
        setState(() {
          _error = messageForResponse(response.statusCode, response.body, arabic: true);
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = friendlyError(e, arabic: true);
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff006F54),
        toolbarHeight: 5,
      ),
      body: BackgroundContainer(
        child: SafeArea(
          child: isLoading
              ? const AppLoading()
              : _error != null
                  ? AppErrorView(
                      message: _error!,
                      arabic: true,
                      onRetry: _fetchCommunicationData,
                    )
              : communicationData.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.phone, size: 40, color: Colors.grey),
                          SizedBox(height: 10),
                          Text(
                            'لا توجد بيانات حالياً',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 20),
                      children: [
                        // 🟩 Header scrolls with the list
                        Stack(
                          children: [
                            Container(
                              height: 300,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xff00793F).withOpacity(0.69),
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(30),
                                  bottomRight: Radius.circular(30),
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    child: CustomButton(
                                      buttonColor: const Color(0xff006F54),
                                      routeName: '/home',
                                      icon: Image.asset(
                                        'assets/images/arrow.png',
                                        width: 24,
                                        height: 24,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 70),
                                      child: FittedBox(
fit: BoxFit.scaleDown,
child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: const [
                                          Text(
                                            "تواصل معنا",
                                            style: TextStyle(
                                              fontSize: 38,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(width: 5),
                                          ImageIcon(
                                            AssetImage(
                                                'assets/images/page_icon.png'),
                                            size: 100,
                                            color: Colors.white,
                                          ),
                                        ],
                                      ),
),
                                    ),
                                  ),
                                  const Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: RoundedContainer(
                                      image: 'assets/images/handShake.jpg',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // 🧩 Communication Data List
                        ...communicationData.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final isEven = index % 2 == 0;

                          final widget = isEven
                              ? CustomWidget2(
animationIndex: index,
                                  customBorderColor: const Color(0xff006F54),
                                  customColor: const Color(0xff006F54),
                                  text: item['name'] ?? 'بدون اسم',
                                  image: 'assets/images/location.png',
                                  routeName: '/communicate-eng',
                                  arguments: {'id': item['_id']},
                                )
                              : CustomWidget2Reversed(
animationIndex: index,
                                  customBorderColor: const Color(0xff006F54),
                                  customColor: const Color(0xff006F54),
                                  text: item['name'] ?? 'بدون اسم',
                                  image: 'assets/images/location.png',
                                  routeName: '/communicate-eng',
                                  arguments: {'id': item['_id']},
                                );

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: widget,
                          );
                        }).toList(),
                      ],
                    ),
        ),
      ),
    );
  }
}
