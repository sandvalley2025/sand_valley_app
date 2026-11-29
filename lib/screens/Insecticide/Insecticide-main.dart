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

class InsecticideMainPage extends StatefulWidget {
  const InsecticideMainPage({super.key});

  @override
  State<StatefulWidget> createState() => _InsecticideMainPageState();
}

class _InsecticideMainPageState extends State<InsecticideMainPage> {
  List<dynamic> _insecticideList = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchInsecticideData();
  }

  Future<void> _fetchInsecticideData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final baseUrl = Provider.of<AppState>(context, listen: false).baseUrl;
      final res = await http.get(Uri.parse("$baseUrl/get-insecticide-data"));

      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        final data = body['data']['data'];
        setState(() => _insecticideList = data);
      } else {
        setState(() => _error = messageForResponse(res.statusCode, res.body, arabic: true));
      }
    } catch (e) {
      setState(() => _error = friendlyError(e, arabic: true));
    } finally {
      setState(() => _isLoading = false);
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
          child: _isLoading
              ? const AppLoading()
              : _error != null
                  ? AppErrorView(
                      message: _error!,
                      arabic: true,
                      onRetry: _fetchInsecticideData,
                    )
                  : _insecticideList.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.grass, size: 40, color: Colors.grey),
                              SizedBox(height: 10),
                              Text(
                                'لا يوجد مبيدات حالياً',
                                style:
                                    TextStyle(fontSize: 14, color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 🌿 Top scrollable header
                              Container(
                                height: 300,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xff006F54).withOpacity(0.69),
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
                                              "مبيدات",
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
                                        image: 'assets/images/insecticide.png',
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 20),

                              // 🌾 Insecticide list
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Column(
                                  children: List.generate(
                                      _insecticideList.length, (index) {
                                    final item = _insecticideList[index];
                                    final name = item['name'];
                                    final imageUrl = item['img']['url'];
                                    final categoryId = item['_id'];
                                    final isEven = index % 2 == 0;

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16.0),
                                      child: isEven
                                          ? CustomWidget2(
animationIndex: index,
                                              customBorderColor:
                                                  const Color(0xff006F54),
                                              customColor:
                                                  const Color(0xff006F54),
                                              text: name,
                                              image: imageUrl,
                                              routeName: '/insecticide-type',
                                              arguments: {
                                                'categoryId': categoryId,
                                                'categoryName': name,
                                              },
                                            )
                                          : CustomWidget2Reversed(
animationIndex: index,
                                              customBorderColor:
                                                  const Color(0xff006F54),
                                              customColor:
                                                  const Color(0xff006F54),
                                              text: name,
                                              image: imageUrl,
                                              routeName: '/insecticide-type',
                                              arguments: {
                                                'categoryId': categoryId,
                                                'categoryName': name,
                                              },
                                            ),
                                    );
                                  }),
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
