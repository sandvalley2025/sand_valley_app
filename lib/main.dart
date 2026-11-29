import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:sand_valley/routes/app_routes.dart';
import 'package:sand_valley/providers/app_state.dart'; // ✅ Import AppState
import 'package:sand_valley/services/connectivity_service.dart';
import 'package:lottie/lottie.dart';
import 'package:sand_valley/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const FlutterSecureStorage secureStorage = FlutterSecureStorage();

  // Admin login now lives in the web dashboard; drop credentials saved by older versions.
  for (final key in const ['token', 'id', 'name', 'username', 'email', 'role']) {
    secureStorage.delete(key: key).catchError((_) {});
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppState(),
        ), // ✅ Global BASE_URL provider
        Provider<FlutterSecureStorage>.value(value: secureStorage),
        Provider<ConnectivityService>(create: (_) => ConnectivityService()),
      ],
      child: const SandValleyApp(),
    ),
  );
}


class SandValleyApp extends StatelessWidget {
  const SandValleyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final connectivityService = Provider.of<ConnectivityService>(
      context,
      listen: false,
    );

    return StreamBuilder<bool>(
      stream: connectivityService.connectionStatusStream,
      initialData: true,
      builder: (context, snapshot) {
        final isConnected = snapshot.data ?? true;

        return MaterialApp(
          title: 'Sand Valley',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          initialRoute: '/',
          routes: AppRoutes.routes,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final scaled = media.copyWith(
              textScaler: media.textScaler.clamp(maxScaleFactor: 1.2),
            );
            if (!isConnected) {
              return Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Lottie animation
                      SizedBox(
                        height: 300,
                        width: 300,
                        child: Lottie.asset(
                          'assets/animations/no_internet.json',
                        ),
                      ),
                      const Text(
                        'no internet connection',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFFF7941D),
                          fontWeight: FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'لا يوجد اتصال بالإنترنت\nسيعود التطبيق للعمل تلقائياً عند عودة الاتصال',
                        style: TextStyle(fontSize: 13, color: Colors.black54, height: 1.5),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }
            return MediaQuery(data: scaled, child: child ?? const SizedBox());
          },
        );
      },
    );
  }
}
