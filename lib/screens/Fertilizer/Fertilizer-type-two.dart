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

class FertilizerTypeTwoPage extends StatefulWidget {
  const FertilizerTypeTwoPage({super.key});

  @override
  State<FertilizerTypeTwoPage> createState() => _FertilizerTypeTwoPageState();
}

class _FertilizerTypeTwoPageState extends State<FertilizerTypeTwoPage> {
  List<dynamic> types = [];
  bool _isLoading = true;

  late String categoryId;
  late String typeId;
  late String name;
  String? _error;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final args = routeArgs(context);
    categoryId = '${args['categoryId'] ?? ''}';
    typeId = '${args['typeId'] ?? ''}';
    name = '${args['name'] ?? ''}';
    if (categoryId.isEmpty || typeId.isEmpty) {
      // Opened without arguments (reload / deep link): go back to a safe page
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pushReplacementNamed(context, '/fertilizer-main');
      });
      return;
    }
    _fetchNestedTypes();
  }

  Future<void> _fetchNestedTypes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final baseUrl = Provider.of<AppState>(context, listen: false).baseUrl;
      final response = await http.get(
        Uri.parse('$baseUrl/get-fertilizer-nested-type/$categoryId/$typeId'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        types = data['data'] ?? [];
      } else {
        _error = messageForResponse(response.statusCode, response.body, arabic: true);
      }
    } catch (e) {
      _error = friendlyError(e, arabic: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff7B970C),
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
                      onRetry: _fetchNestedTypes,
                    )
              : types.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.grass, color: Colors.grey, size: 40),
                          SizedBox(height: 10),
                          Text(
                            'لا توجد أنواع فرعية متاحة',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 🌿 Top scrollable container
                          Container(
                            height: 300,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xff7B970C).withOpacity(0.69),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  child: CustomButton(
                                    buttonColor: const Color(0xff7B970C),
                                    routeName: '/fertilizer-type-one',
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
                                        const EdgeInsets.only(bottom: 70.0),
                                    child: SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.85,
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                          fontSize: 28,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        softWrap: true,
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

                          const SizedBox(height: 20),

                          // 🌾 Scrollable list content
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: List.generate(types.length, (index) {
                                final item = types[index];
                                final isEven = index % 2 == 0;

                                return Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 16.0),
                                  child: isEven
                                      ? CustomWidget2(
animationIndex: index,
                                          customBorderColor:
                                              const Color(0xff7B970C),
                                          customColor:
                                              const Color(0xff7B970C),
                                          text: item['name'],
                                          image: item['img']['url'],
                                          routeName:
                                              '/fertilizer-description',
                                          arguments: {
                                            'name': item['name'],
                                            'company': item['company'],
                                            'description':
                                                item['description'],
                                            'image': item['img']['url'],
                                          },
                                        )
                                      : CustomWidget2Reversed(
animationIndex: index,
                                          customBorderColor:
                                              const Color(0xff7B970C),
                                          customColor:
                                              const Color(0xff7B970C),
                                          text: item['name'],
                                          image: item['img']['url'],
                                          routeName:
                                              '/fertilizer-description',
                                          arguments: {
                                            'name': item['name'],
                                            'company': item['company'],
                                            'description':
                                                item['description'],
                                            'image': item['img']['url'],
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
