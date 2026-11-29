import 'package:flutter/material.dart';
import 'package:sand_valley/services/api_http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sand_valley/providers/app_state.dart';
import 'dart:convert';
import 'package:sand_valley/services/api_errors.dart';
import 'package:sand_valley/widgets/state_views.dart';

import 'package:sand_valley/widgets/background_container.dart';
import 'package:sand_valley/widgets/customButton.dart';
import 'package:sand_valley/widgets/customWidget2.dart';
import 'package:sand_valley/widgets/customWidget2Reversed.dart';
import 'package:sand_valley/widgets/roundedContainer.dart';

class FertilizerMainPage extends StatefulWidget {
  const FertilizerMainPage({super.key});

  @override
  State<FertilizerMainPage> createState() => _FertilizerMainPageState();
}

class _FertilizerMainPageState extends State<FertilizerMainPage> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _fertilizers = [];

  @override
  void initState() {
    super.initState();
    _fetchFertilizerData();
  }

  Future<void> _fetchFertilizerData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final baseUrl = Provider.of<AppState>(context, listen: false).baseUrl;
      final response = await http.get(Uri.parse("$baseUrl/get-fertilizer-data"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List fetched = data['data'] ?? [];

        _fertilizers = fetched.map<Map<String, dynamic>>((item) {
          return {
            'id': item['_id'],
            'name': item['name'],
            'image': item['img']?['url'] ?? '',
          };
        }).toList();
      } else {
        _error = messageForResponse(response.statusCode, response.body, arabic: true);
      }
    } catch (e) {
      _error = friendlyError(e, arabic: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const mainColor = Color(0xff7B970C);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: mainColor,
        toolbarHeight: 5,
      ),
      body: BackgroundContainer(
        child: SafeArea(
          child: _isLoading
              ? const AppLoading()
              : _error != null
                  ? AppErrorView(
                      message: _error!,
                      arabic: true,
                      onRetry: _fetchFertilizerData,
                    )
                  : _fertilizers.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.grass_sharp,
                                color: Colors.grey,
                                size: 40,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'لا توجد أسمدة حالياً',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              // Top section (scrolls normally)
                              Container(
                                height: 300,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: mainColor.withOpacity(0.69),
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
                                        buttonColor: mainColor,
                                        routeName: '/home',
                                        icon: Image.asset(
                                          'assets/images/arrow.png',
                                          width: 24,
                                          height: 24,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const Center(
                                      child: Padding(
                                        padding: EdgeInsets.only(bottom: 70),
                                        child: FittedBox(
fit: BoxFit.scaleDown,
child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "اسمدة",
                                              style: TextStyle(
                                                fontSize: 55,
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
                                        image: 'assets/images/fertilizer.png',
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Fertilizer List
                              Column(
                                children: _fertilizers
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  final index = entry.key;
                                  final item = entry.value;
                                  final isEven = index % 2 == 0;

                                  return Column(
                                    children: [
                                      isEven
                                          ? CustomWidget2(
animationIndex: index,
                                              customBorderColor: mainColor,
                                              customColor: mainColor,
                                              text: item['name'],
                                              image: item['image'],
                                              routeName: '/fertilizer-type-one',
                                              arguments: {
                                                'id': item['id'],
                                                'name': item['name'],
                                              },
                                            )
                                          : CustomWidget2Reversed(
animationIndex: index,
                                              customBorderColor: mainColor,
                                              customColor: mainColor,
                                              text: item['name'],
                                              image: item['image'],
                                              routeName: '/fertilizer-type-one',
                                              arguments: {
                                                'id': item['id'],
                                                'name': item['name'],
                                              },
                                            ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
        ),
      ),
    );
  }
}
