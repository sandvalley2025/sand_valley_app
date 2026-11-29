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

class FertilizerTypeOnePage extends StatefulWidget {
  const FertilizerTypeOnePage({super.key});

  @override
  State<FertilizerTypeOnePage> createState() => _FertilizerTypeOnePageState();
}

class _FertilizerTypeOnePageState extends State<FertilizerTypeOnePage> {
  late String fertilizerId;
  late String fertilizerName;
  List<dynamic> types = [];
  bool _isLoading = true;
  String? _error;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final args = routeArgs(context);
    fertilizerId = '${args['id'] ?? ''}';
    fertilizerName = '${args['name'] ?? ''}';
    if (fertilizerId.isEmpty) {
      // Opened without arguments (reload / deep link): go back to a safe page
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pushReplacementNamed(context, '/fertilizer-main');
      });
      return;
    }
    _fetchFertilizerTypes();
  }

  Future<void> _fetchFertilizerTypes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final baseUrl = Provider.of<AppState>(context, listen: false).baseUrl;

      final response = await http.get(
        Uri.parse('$baseUrl/get-fertilizer-type/$fertilizerId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        types = data['data']['Type'] ?? [];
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
                      onRetry: _fetchFertilizerTypes,
                    )
              : types.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.grass, color: Colors.grey, size: 40),
                          SizedBox(height: 10),
                          Text(
                            'لا توجد أنواع متاحة لهذا السماد',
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
                          // Header (scrolls too)
                          Container(
                            height: 300,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color:
                                  const Color(0xff7B970C).withOpacity(0.69),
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
                                    buttonColor: const Color(0xff7B970C),
                                    routeName: '/fertilizer-main',
                                    icon: Image.asset(
                                      'assets/images/arrow.png',
                                      width: 24,
                                      height: 24,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 70),
                                        child: SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.85,
                                          child: Text(
                                            fertilizerName,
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
                                    ],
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

                          // Types list
                          Column(
                            children: types.asMap().entries.map((entry) {
                              final index = entry.key;
                              final type = entry.value;
                              final isEven = index % 2 == 0;

                              final hasDescription =
                                  type['description']
                                          ?.toString()
                                          .trim()
                                          .isNotEmpty ==
                                      true;
                              final hasCompany =
                                  type['company']
                                          ?.toString()
                                          .trim()
                                          .isNotEmpty ==
                                      true;
                              final hasNestedType =
                                  type['Type'] != null &&
                                  type['Type'] is List &&
                                  type['Type'].isNotEmpty;

                              final routeName = hasDescription && hasCompany
                                  ? '/fertilizer-description'
                                  : hasNestedType
                                      ? '/fertilizer-type-two'
                                      : null;

                              final arguments = hasDescription && hasCompany
                                  ? {
                                      'name': type['name'],
                                      'description': type['description'],
                                      'company': type['company'],
                                      'image': type['img']['url'],
                                    }
                                  : hasNestedType
                                      ? {
                                          'categoryId': fertilizerId,
                                          'typeId': type['_id'],
                                          'name': type['name'],
                                        }
                                      : null;

                              return Column(
                                children: [
                                  isEven
                                      ? CustomWidget2(
animationIndex: index,
                                          customBorderColor:
                                              const Color(0xff7B970C),
                                          customColor:
                                              const Color(0xff7B970C),
                                          text: type['name'],
                                          image: type['img']['url'],
                                          routeName: routeName ?? '',
                                          arguments: arguments ?? {},
                                        )
                                      : CustomWidget2Reversed(
animationIndex: index,
                                          customBorderColor:
                                              const Color(0xff7B970C),
                                          customColor:
                                              const Color(0xff7B970C),
                                          text: type['name'],
                                          image: type['img']['url'],
                                          routeName: routeName ?? '',
                                          arguments: arguments ?? {},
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
