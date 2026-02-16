import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uyfi_network_intelligence/helpers/scroll_behavior.dart';
import 'package:uyfi_network_intelligence/internationalization/internationalization.dart';
import 'package:uyfi_network_intelligence/router/router.dart';
import 'package:uyfi_network_intelligence/theme/theme.dart';
import 'package:provider/provider.dart';

// Import all providers
import 'package:uyfi_network_intelligence/providers/providers.dart';
import 'package:uyfi_network_intelligence/helpers/globals.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  setPathUrlStrategy();

  // Initialize globals (SharedPreferences for theme)
  await initGlobals();

  GoRouter.optionURLReflectsImperativeAPIs = true;

  // Suprimir error cosmético interno de Syncfusion Charts
  // (RenderChartFadeTransition disposal al navegar entre páginas)
  FlutterError.onError = (FlutterErrorDetails details) {
    final message = details.toString();
    if (message.contains('RenderChartFadeTransition') ||
        message.contains('RenderChartPlotArea') ||
        (message.contains('disposed') && message.contains('Chart'))) {
      return; // Error cosmético interno de Syncfusion - ignorar
    }
    FlutterError.presentError(details);
  };

  runApp(
    MultiProvider(
      providers: [
        // UI state provider (legacy)
        ChangeNotifierProvider(
            create: (context) => VisualStateProvider(context)),

        // Network management providers
        ChangeNotifierProvider(create: (context) => DeviceProvider()),
        ChangeNotifierProvider(create: (context) => SubscriberProvider()),
        ChangeNotifierProvider(create: (context) => LocationProvider()),
        ChangeNotifierProvider(create: (context) => AlertProvider()),
        ChangeNotifierProvider(create: (context) => QoSProfileProvider()),
        ChangeNotifierProvider(create: (context) => AnalyticsProvider()),
        ChangeNotifierProvider(create: (context) => AuditProvider()),
        ChangeNotifierProvider(create: (context) => SettingsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('es');
  ThemeMode _themeMode = AppTheme.themeMode;
  bool _initialized = false;

  void setLocale(Locale value) => setState(() => _locale = value);
  void setThemeMode(ThemeMode mode) => setState(() {
        _themeMode = mode;
        AppTheme.saveThemeMode(mode);
      });

  @override
  void initState() {
    super.initState();
    // Ejecutar inicialización después del primer frame para evitar
    // "setState() or markNeedsBuild() called during build"
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProviders();
    });
  }

  Future<void> _initializeProviders() async {
    // Inicializar todos los providers con datos de MockData
    final deviceProvider = context.read<DeviceProvider>();
    final subscriberProvider = context.read<SubscriberProvider>();
    final locationProvider = context.read<LocationProvider>();
    final alertProvider = context.read<AlertProvider>();
    final qosProfileProvider = context.read<QoSProfileProvider>();
    final analyticsProvider = context.read<AnalyticsProvider>();
    final auditProvider = context.read<AuditProvider>();
    final settingsProvider = context.read<SettingsProvider>();

    // Inicializar en orden (algunos dependen de otros)
    await deviceProvider.initialize();
    await subscriberProvider.initialize();
    await locationProvider.initialize();
    await alertProvider.initialize();
    await qosProfileProvider.initialize();
    await analyticsProvider.initialize();
    await auditProvider.initialize();
    await settingsProvider.initialize();

    // Mantener sincronizados devices entre providers
    locationProvider.updateDevices(deviceProvider.devices);
    qosProfileProvider.updateDevices(deviceProvider.devices);

    setState(() {
      _initialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Mostrar splash screen mientras se inicializan los providers
    if (!_initialized) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text(
                  'Cargando UYFI Network Intelligence...',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'UYFI - Unified Network Intelligence',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es')],
      theme: ThemeData(
        brightness: Brightness.light,
        dividerColor: Colors.grey,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        dividerColor: Colors.grey,
      ),
      themeMode: _themeMode,
      routerConfig: router,
      scrollBehavior: MyCustomScrollBehavior(),
    );
  }
}
