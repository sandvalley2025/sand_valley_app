import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:sand_valley/services/api_errors.dart';
import 'package:sand_valley/utils/route_args.dart';
import 'package:sand_valley/widgets/state_views.dart';
import 'package:sand_valley/services/api_http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sand_valley/providers/app_state.dart';
import 'package:sand_valley/widgets/background_container.dart';
import 'package:sand_valley/widgets/customButton.dart';
import 'package:sand_valley/widgets/customWidget2.dart';
import 'package:sand_valley/widgets/customWidget2Reversed.dart';
import 'package:sand_valley/widgets/roundedContainer.dart';

class SeedMainPage extends StatefulWidget {
  const SeedMainPage({super.key});

  @override
  State<SeedMainPage> createState() => _SeedMainPageState();
}

class _SeedMainPageState extends State<SeedMainPage> {
  List<Map<String, dynamic>> seedList = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchSeeds();
  }

  Future<void> _fetchSeeds() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final baseUrl = Provider.of<AppState>(context, listen: false).baseUrl;

      final res = await http.get(
        Uri.parse('$baseUrl/get-seeds-data'),
        headers: {'Content-Type': 'application/json'},
      );

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        final List<dynamic> data = json['data']['data'];

        seedList = data.map<Map<String, dynamic>>((e) {
          return {
            'id': e['_id'] ?? '',
            'name': e['name'] ?? '',
            'imageUrl': e['img']['url'] ?? '',
          };
        }).toList();
      } else {
        _error = messageForResponse(res.statusCode, res.body, arabic: true);
      }
    } catch (e) {
      _error = friendlyError(e, arabic: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7941D),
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
                      onRetry: _fetchSeeds,
                    )
                  : seedList.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.grass,
                                color: Colors.grey,
                                size: 40,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'لا توجد بذور متاحة حالياً',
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
                              // Top section (now scrolls too)
                              Container(
                                height: 300,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xffFFA927).withOpacity(0.69),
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
                                        buttonColor: const Color(0xFFF7941D),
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
                                              "بذور",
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
                                        image:
                                            'assets/images/seeds-main-img.png',
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Seed List Section
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 20,
                                ),
                                child: Column(
                                  children: seedList.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final item = entry.value;
                                    final isEven = index % 2 == 0;

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 20.0),
                                      child: isEven
                                          ? CustomWidget2(
animationIndex: index,
                                              customColor:
                                                  const Color(0xFFF7941D),
                                              customBorderColor:
                                                  const Color(0xff00793F),
                                              text: item['name'],
                                              image: item['imageUrl'],
                                              routeName: '/seed-type',
                                              arguments: {
                                                'id': item['id'],
                                                'name': item['name'],
                                                'image': item['imageUrl'],
                                              },
                                            )
                                          : CustomWidget2Reversed(
animationIndex: index,
                                              customColor:
                                                  const Color(0xFFF7941D),
                                              customBorderColor:
                                                  const Color(0xff00793F),
                                              text: item['name'],
                                              image: item['imageUrl'],
                                              routeName: '/seed-type',
                                              arguments: {
                                                'id': item['id'],
                                                'name': item['name'],
                                                'image': item['imageUrl'],
                                              },
                                            ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
        ),
      ),
    );
  }
}
