import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sand_valley/providers/app_state.dart';
import 'package:sand_valley/widgets/background_container.dart';
import 'package:sand_valley/widgets/customButton.dart';
import 'package:sand_valley/widgets/customWidget2.dart';
import 'package:sand_valley/widgets/customWidget2Reversed.dart';
import 'package:sand_valley/widgets/roundedTopTextContainer.dart';

class InsecticideTypePage extends StatefulWidget {
  const InsecticideTypePage({super.key});

  @override
  State<StatefulWidget> createState() => _InsecticideTypePageState();
}

class _InsecticideTypePageState extends State<InsecticideTypePage> {
  List<dynamic> _typeList = [];
  bool _isLoading = true;
  String? _error;
  String categoryName = '';
  String categoryId = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    if (args != null && args.containsKey('categoryId')) {
      categoryId = args['categoryId'];
      categoryName = args['categoryName'] ?? '';
      _fetchTypes();
    }
  }

  Future<void> _fetchTypes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final baseUrl = Provider.of<AppState>(context, listen: false).baseUrl;
      final url = "$baseUrl/get-insecticide-type/$categoryId";
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonBody = json.decode(response.body);
        final data = jsonBody['data'];
        setState(() => _typeList = data);
      } else {
        setState(() => _error = '❌ فشل تحميل البيانات');
      }
    } catch (e) {
      setState(() => _error = '❌ حدث خطأ: $e');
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
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xff006F54),
                  ),
                )
              : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : _typeList.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.grass,
                                size: 40,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'لا يوجد مبيد حالياً',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.only(bottom: 20),
                          children: [
                            // 🟩 Top container scrolls with list
                            Stack(
                              children: [
                                Roundedtoptextcontainer(
                                  text: categoryName.isNotEmpty
                                      ? categoryName
                                      : "مبيدات",
                                  color: const Color(0xff006F54).withOpacity(0.69),
                                ),
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  child: CustomButton(
                                    buttonColor: const Color(0xff006F54),
                                    routeName: '/insecticide-main',
                                    icon: Image.asset(
                                      'assets/images/arrow.png',
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // 🧩 Insecticide type list
                            ..._typeList.asMap().entries.map((entry) {
                              final index = entry.key;
                              final item = entry.value;

                              final name = item['name'];
                              final image = item['img']['url'];
                              final id = item['_id'];
                              final company = item['company'];
                              final description = item['description'];
                              final isEven = index % 2 == 0;

                              final widget = isEven
                                  ? CustomWidget2(
                                      customBorderColor:
                                          const Color(0xff006F54),
                                      customColor: const Color(0xff006F54),
                                      text: name,
                                      image: image,
                                      routeName: '/insecticide-description',
                                      arguments: {
                                        'typeId': id,
                                        'typeName': name,
                                        'typeCompany': company,
                                        'typeImage': image,
                                        'typeDescription': description,
                                      },
                                    )
                                  : CustomWidget2Reversed(
                                      customBorderColor:
                                          const Color(0xff006F54),
                                      customColor: const Color(0xff006F54),
                                      text: name,
                                      image: image,
                                      routeName: '/insecticide-description',
                                      arguments: {
                                        'typeId': id,
                                        'typeName': name,
                                        'typeCompany': company,
                                        'typeImage': image,
                                        'typeDescription': description,
                                      },
                                    );

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                child: widget,
                              );
                            }),
                          ],
                        ),
        ),
      ),
    );
  }
}
