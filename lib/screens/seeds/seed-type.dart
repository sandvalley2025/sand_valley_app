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
import 'package:sand_valley/widgets/roundedImageContainer.dart';
import 'package:sand_valley/widgets/roundedtextContainer.dart';

class SeedType extends StatefulWidget {
  const SeedType({super.key});

  @override
  State<SeedType> createState() => _SeedTypeState();
}

class _SeedTypeState extends State<SeedType> {
  String? seedId;
  String? seedName;
  String? seedImage;

  List<dynamic> seedTypes = [];
  bool isLoading = true;
  String? error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = routeArgs(context);
    if (args.isNotEmpty && seedId == null) {
      seedId = args['id'];
      seedName = args['name'];
      seedImage = args['image'];
      _fetchSeedTypeData(seedId!);
    }
  }

  Future<void> _fetchSeedTypeData(String id) async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      final baseUrl = Provider.of<AppState>(context, listen: false).baseUrl;
      final uri = Uri.parse('$baseUrl/get-seeds-type/$id');
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          seedTypes = data['data']['Type'] ?? [];
        });
      } else {
        setState(() => error = messageForResponse(response.statusCode, response.body, arabic: true));
      }
    } catch (e) {
      setState(() => error = friendlyError(e, arabic: true));
    } finally {
      setState(() => isLoading = false);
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
          child: isLoading
              ? const AppLoading()
              : error != null
                  ? AppErrorView(
                      message: error!,
                      arabic: true,
                      onRetry: () => _fetchSeedTypeData(seedId!),
                    )
                  : seedTypes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.local_florist,
                                size: 40,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'لا توجد أنواع لهذا القسم',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        )
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              // Top container (scrolls with page)
                              Container(
                                height: 150,
                                width: double.infinity,
                                child: Stack(
                                  children: [
                                    Positioned(
                                      top: 40,
                                      left: -30,
                                      child: Roundedtextcontainer(
                                        text: seedName ?? 'اسم غير معروف',
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      child: CustomButton(
                                        buttonColor: const Color(0xFFF7941D),
                                        routeName: '/seed-main',
                                        icon: Image.asset(
                                          'assets/images/arrow.png',
                                          width: 24,
                                          height: 24,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 40,
                                      right: -30,
                                      child: roundedImageContainer(
                                        seedImage ??
                                            "assets/images/seeds-img.png",
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // List of seed types
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 20,
                                ),
                                child: Column(
                                  children: seedTypes.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final item = entry.value;
                                    final isEven = index % 2 == 0;

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 16.0),
                                      child: isEven
                                          ? CustomWidget2(
animationIndex: index,
                                              customColor:
                                                  const Color(0xFFF7941D),
                                              customBorderColor:
                                                  const Color(0xff00793F),
                                              text: item['name'] ?? 'بدون اسم',
                                              image: item['img']?['url'] ??
                                                  'assets/images/seeds-img.png',
                                              routeName: '/seed-description',
                                              arguments: {
                                                'typeName':
                                                    item['name'] ?? '',
                                                'company': item['description']
                                                        ?['company'] ??
                                                    '',
                                                'description': item[
                                                            'description']
                                                        ?['description'] ??
                                                    '',
                                                'parentImage':
                                                    item['img']?['url'],
                                              },
                                            )
                                          : CustomWidget2Reversed(
animationIndex: index,
                                              customColor:
                                                  const Color(0xFFF7941D),
                                              customBorderColor:
                                                  const Color(0xff00793F),
                                              text: item['name'] ?? 'بدون اسم',
                                              image: item['img']?['url'] ??
                                                  'assets/images/seeds-img.png',
                                              routeName: '/seed-description',
                                              arguments: {
                                                'typeName':
                                                    item['name'] ?? '',
                                                'company': item['description']
                                                        ?['company'] ??
                                                    '',
                                                'description': item[
                                                            'description']
                                                        ?['description'] ??
                                                    '',
                                                'parentImage':
                                                    item['img']?['url'],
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
