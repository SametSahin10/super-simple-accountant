import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart' hide WidgetState;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:super_simple_accountant/currency_formatter.dart';
import 'package:super_simple_accountant/default_categories.dart';
import 'package:super_simple_accountant/di/di.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/l10n/generated/app_localizations.dart';
import 'package:super_simple_accountant/models/app_preferences.dart';
import 'package:super_simple_accountant/models/entries_state_model.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/models/receipt/receipt_analysis_result.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';
import 'package:super_simple_accountant/repositories/entry_repository.dart';
import 'package:super_simple_accountant/repositories/file_storage_repository.dart';
import 'package:super_simple_accountant/screens/home_screen.dart';
import 'package:super_simple_accountant/screens/main_screen.dart';
import 'package:super_simple_accountant/screens/receipt_confirmation_screen.dart';
import 'package:super_simple_accountant/screens/reports_screen.dart';
import 'package:super_simple_accountant/services/connectivity_service.dart';
import 'package:super_simple_accountant/state/ai_quota_notifier.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/entries_state_notifier.dart';
import 'package:super_simple_accountant/state/onboarding_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/theme/app_theme.dart';
import 'package:super_simple_accountant/widgets/voice/voice_confirmation_sheet.dart';

class _MockEntryRepository extends Mock implements EntryRepository {}

class _MockConnectivityService extends Mock implements ConnectivityService {}

class _MockFileStorageRepository extends Mock
    implements FileStorageRepository {}

class _StubEntitlementNotifier extends EntitlementNotifier {
  final Entitlement initial;

  _StubEntitlementNotifier(this.initial);

  @override
  Entitlement build() => initial;
}

class _SeedOnboardingNotifier extends OnboardingNotifier {
  @override
  bool? build() => true;
}

class _SeedAiQuotaNotifier extends AiQuotaNotifier {
  @override
  int build() => 4;
}

class _SeedAppPreferencesNotifier extends AppPreferencesNotifier {
  final AppPreferences initial;

  _SeedAppPreferencesNotifier(this.initial);

  @override
  AppPreferences build() => initial;
}

class _SeedEntriesStateNotifier extends EntriesStateNotifier {
  final List<Entry> initialEntries;

  _SeedEntriesStateNotifier(this.initialEntries);

  @override
  EntriesStateModel build() {
    return EntriesStateModel(
      entries: initialEntries,
      widgetState: WidgetState.loaded,
      isSyncing: false,
    );
  }
}

class _CaptureSurface {
  final String name;
  final String folderPrefix;
  final Size physicalSize;
  final double devicePixelRatio;

  const _CaptureSurface({
    required this.name,
    required this.folderPrefix,
    required this.physicalSize,
    required this.devicePixelRatio,
  });
}

const _surfaces = <_CaptureSurface>[
  _CaptureSurface(
    name: 'iphone67',
    folderPrefix: 'raw',
    physicalSize: Size(1290, 2796),
    devicePixelRatio: 3.0,
  ),
  _CaptureSurface(
    name: 'ipad13',
    folderPrefix: 'raw_ipad',
    physicalSize: Size(2064, 2752),
    devicePixelRatio: 2.0,
  ),
];

const _locales = <String>['en', 'tr'];

Future<void> _loadFontsForGoldens() async {
  GoogleFonts.config.allowRuntimeFetching = false;

  final jakartaLoader = FontLoader('PlusJakartaSans');
  const fontFiles = <String>[
    'google_fonts/PlusJakartaSans-Regular.ttf',
    'google_fonts/PlusJakartaSans-Medium.ttf',
    'google_fonts/PlusJakartaSans-SemiBold.ttf',
    'google_fonts/PlusJakartaSans-Bold.ttf',
    'google_fonts/PlusJakartaSans-ExtraBold.ttf',
  ];

  for (final path in fontFiles) {
    final file = File(path);

    if (file.existsSync()) {
      final bytes = Uint8List.fromList(file.readAsBytesSync());
      jakartaLoader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    }
  }

  await jakartaLoader.load();

  final interLoader = FontLoader('Inter');
  const interFiles = <String>[
    'google_fonts/Inter-Regular.ttf',
    'google_fonts/Inter-Medium.ttf',
    'google_fonts/Inter-SemiBold.ttf',
    'google_fonts/Inter-Bold.ttf',
    'google_fonts/Inter-ExtraBold.ttf',
  ];

  for (final path in interFiles) {
    final file = File(path);

    if (file.existsSync()) {
      final bytes = Uint8List.fromList(file.readAsBytesSync());
      interLoader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    }
  }

  await interLoader.load();

  const materialFontPath =
      '/Users/sametsahin/work/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final materialFontFile = File(materialFontPath);

  if (materialFontFile.existsSync()) {
    final bytes = Uint8List.fromList(materialFontFile.readAsBytesSync());
    final materialLoader = FontLoader('MaterialIcons')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    await materialLoader.load();
  }
}

Future<void> _configureSurface(
  WidgetTester tester,
  _CaptureSurface surface,
) async {
  tester.view.physicalSize = surface.physicalSize;
  tester.view.devicePixelRatio = surface.devicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

List<Entry> _buildSeedEntries(String localeCode) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 13, 15);
  final yesterday = today.subtract(const Duration(days: 1));
  final twoDaysAgo = today.subtract(const Duration(days: 2));
  final threeDaysAgo = today.subtract(const Duration(days: 3));
  final fourDaysAgo = today.subtract(const Duration(days: 4));
  final fiveDaysAgo = today.subtract(const Duration(days: 5));

  if (localeCode == 'tr') {
    return [
      Entry(
        id: 'tr-1',
        amount: -245.00,
        description: 'Kahve Dünyası & Kahvaltı',
        category: defaultCategories[0],
        createdAt: today,
        source: const EntrySource.voice(
          transcript: 'Kahvaltı ve kahve 245 lira',
        ),
        isSynced: true,
      ),
      Entry(
        id: 'tr-2',
        amount: -1285.50,
        description: 'Yeşil Vadi Market',
        category: defaultCategories[0],
        createdAt: today.subtract(const Duration(hours: 2)),
        source: const EntrySource.receipt(
          imagePath: 'test/screenshots/fixtures/receipt_market.png',
          merchantName: 'Yeşil Vadi Market',
        ),
        isSynced: true,
      ),
      Entry(
        id: 'tr-3',
        amount: 4250.00,
        description: 'Serbest Tasarım Ödemesi',
        category: defaultCategories[6],
        createdAt: yesterday,
        source: const EntrySource.basic(),
        isSynced: true,
      ),
      Entry(
        id: 'tr-4',
        amount: -680.00,
        description: 'Şehir İçi Ulaşım & Yakıt',
        category: defaultCategories[2],
        createdAt: yesterday.subtract(const Duration(hours: 3)),
        source: const EntrySource.basic(),
        isSynced: true,
      ),
      Entry(
        id: 'tr-5',
        amount: -1890.00,
        description: 'Ev İnterneti & Aidat',
        category: defaultCategories[3],
        createdAt: twoDaysAgo,
        source: const EntrySource.basic(),
        isSynced: true,
      ),
      Entry(
        id: 'tr-6',
        amount: 3100.00,
        description: 'Danışmanlık Faturası',
        category: defaultCategories[6],
        createdAt: threeDaysAgo,
        source: const EntrySource.basic(),
        isSynced: true,
      ),
      Entry(
        id: 'tr-7',
        amount: -950.00,
        description: 'Kışlık Giyim Alışverişi',
        category: defaultCategories[1],
        createdAt: fourDaysAgo,
        source: const EntrySource.basic(),
        isSynced: true,
      ),
      Entry(
        id: 'tr-8',
        amount: 2400.00,
        description: 'Haftalık Maaş Avansı',
        category: defaultCategories[6],
        createdAt: fiveDaysAgo,
        source: const EntrySource.basic(),
        isSynced: true,
      ),
      Entry(
        id: 'tr-9',
        amount: -840.00,
        description: 'Sinema & Akşam Yemeği',
        category: defaultCategories[4],
        createdAt: fiveDaysAgo.subtract(const Duration(hours: 2)),
        source: const EntrySource.voice(transcript: 'Sinema 840 lira'),
        isSynced: true,
      ),
    ];
  }

  return [
    Entry(
      id: 'en-1',
      amount: -18.50,
      description: 'Sweetgreen Harvest Bowl',
      category: defaultCategories[0],
      createdAt: today,
      source: const EntrySource.voice(
        transcript: '18.50 lunch at Sweetgreen and 4.50 coffee',
      ),
      isSynced: true,
    ),
    Entry(
      id: 'en-2',
      amount: -42.85,
      description: 'Green Leaf Market',
      category: defaultCategories[0],
      createdAt: today.subtract(const Duration(hours: 2)),
      source: const EntrySource.receipt(
        imagePath: 'test/screenshots/fixtures/receipt_market.png',
        merchantName: 'Green Leaf Market',
      ),
      isSynced: true,
    ),
    Entry(
      id: 'en-3',
      amount: 640.00,
      description: 'Design Studio Payout',
      category: defaultCategories[6],
      createdAt: yesterday,
      source: const EntrySource.basic(),
      isSynced: true,
    ),
    Entry(
      id: 'en-4',
      amount: -84.40,
      description: 'City Transit & Uber',
      category: defaultCategories[2],
      createdAt: yesterday.subtract(const Duration(hours: 3)),
      source: const EntrySource.basic(),
      isSynced: true,
    ),
    Entry(
      id: 'en-5',
      amount: -249.00,
      description: 'Home Utilities & Fiber',
      category: defaultCategories[3],
      createdAt: twoDaysAgo,
      source: const EntrySource.basic(),
      isSynced: true,
    ),
    Entry(
      id: 'en-6',
      amount: 520.00,
      description: 'Client Retainer Deposit',
      category: defaultCategories[6],
      createdAt: threeDaysAgo,
      source: const EntrySource.basic(),
      isSynced: true,
    ),
    Entry(
      id: 'en-7',
      amount: -162.90,
      description: 'Running Gear Outlet',
      category: defaultCategories[1],
      createdAt: fourDaysAgo,
      source: const EntrySource.basic(),
      isSynced: true,
    ),
    Entry(
      id: 'en-8',
      amount: 780.00,
      description: 'Weekly Payroll Deposit',
      category: defaultCategories[6],
      createdAt: fiveDaysAgo,
      source: const EntrySource.basic(),
      isSynced: true,
    ),
    Entry(
      id: 'en-9',
      amount: -118.00,
      description: 'AMC Theater & Dinner',
      category: defaultCategories[4],
      createdAt: fiveDaysAgo.subtract(const Duration(hours: 2)),
      source: const EntrySource.voice(transcript: '118 dinner and movie'),
      isSynced: true,
    ),
  ];
}

VoiceParseResult _buildSeedVoiceResult(String localeCode) {
  final now = DateTime.now();

  if (localeCode == 'tr') {
    return VoiceParseResult(
      transcript: 'Öğle yemeği 245 lira ve filtre kahve 95 lira',
      remainingFreeActions: 4,
      entries: [
        ParsedVoiceEntry(
          amount: 245.00,
          isExpense: true,
          description: 'Öğle Yemeği',
          categoryId: 1,
          date: now,
        ),
        ParsedVoiceEntry(
          amount: 95.00,
          isExpense: true,
          description: 'Filtre Kahve',
          categoryId: 1,
          date: now,
        ),
      ],
    );
  }

  return VoiceParseResult(
    transcript: '18.50 lunch at Sweetgreen and 4.50 iced oat coffee',
    remainingFreeActions: 4,
    entries: [
      ParsedVoiceEntry(
        amount: 18.50,
        isExpense: true,
        description: 'Sweetgreen Lunch',
        categoryId: 1,
        date: now,
      ),
      ParsedVoiceEntry(
        amount: 4.50,
        isExpense: true,
        description: 'Iced Oat Coffee',
        categoryId: 1,
        date: now,
      ),
    ],
  );
}

ReceiptAnalysisResult _buildSeedReceiptResult(String localeCode) {
  final now = DateTime.now();

  if (localeCode == 'tr') {
    return ReceiptAnalysisResult(
      merchant: 'Yeşil Vadi Market',
      location: 'Kadıköy, İstanbul',
      currencyCode: 'TRY',
      total: 428.50,
      date: now,
      category: defaultCategories[0],
      remainingFreeActions: 4,
      items: const [
        ReceiptItem(name: 'Organik Avokado (3)', price: 119.00),
        ReceiptItem(name: 'Ekşi Mayalı Ekmek', price: 85.00),
        ReceiptItem(name: 'Yulaf Sütü Barista', price: 112.50),
        ReceiptItem(name: 'Soğuk Demleme Kahve', price: 112.00),
      ],
    );
  }

  return ReceiptAnalysisResult(
    merchant: 'Green Leaf Market',
    location: 'San Francisco, CA',
    currencyCode: 'USD',
    total: 42.85,
    date: now,
    category: defaultCategories[0],
    remainingFreeActions: 4,
    items: const [
      ReceiptItem(name: 'Organic Avocados (3)', price: 6.99),
      ReceiptItem(name: 'Artisan Sourdough', price: 5.50),
      ReceiptItem(name: 'Oat Barista Blend', price: 4.75),
      ReceiptItem(name: 'Cold Brew 4-Pack', price: 9.99),
    ],
  );
}

Widget _wrapWithProviders({
  required String localeCode,
  required ThemeMode themeMode,
  required List<Entry> seedEntries,
  required Widget home,
}) {
  final locale = localeCode == 'tr'
      ? const Locale('tr', 'TR')
      : const Locale('en', 'US');
  final currencyCode = localeCode == 'tr' ? 'TRY' : 'USD';
  final formatter = CurrencyFormatter.fromLocale(
    locale: locale,
    currencyCode: currencyCode,
  );

  return ProviderScope(
    overrides: [
      userStreamProvider.overrideWith((ref) => Stream<User?>.value(null)),
      entitlementProvider.overrideWith(
        () => _StubEntitlementNotifier(Entitlement.plus),
      ),
      onboardingProvider.overrideWith(() => _SeedOnboardingNotifier()),
      aiQuotaProvider.overrideWith(() => _SeedAiQuotaNotifier()),
      appPreferencesProvider.overrideWith(
        () => _SeedAppPreferencesNotifier(
          AppPreferences(
            currencyCode: currencyCode,
            themeMode: themeMode,
          ),
        ),
      ),
      entriesStateProvider.overrideWith(
        () => _SeedEntriesStateNotifier(seedEntries),
      ),
      currencyFormatterProvider.overrideWithValue(formatter),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      home: home,
    ),
  );
}

Future<void> _settleFontsAndImages(WidgetTester tester) async {
  for (var round = 0; round < 2; round++) {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() async {
      await GoogleFonts.pendingFonts().timeout(
        const Duration(seconds: 3),
        onTimeout: () => [],
      );
      await Future<void>.delayed(const Duration(milliseconds: 40));
    });
  }

  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  late Uint8List receiptImageBytes;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await _loadFontsForGoldens();

    getIt.allowReassignment = true;
    final mockRepo = _MockEntryRepository();
    final mockConnectivity = _MockConnectivityService();
    final mockStorage = _MockFileStorageRepository();

    when(() => mockConnectivity.hasInternetConnection())
        .thenAnswer((_) async => false);
    when(
      () => mockRepo.getEntries(
        userId: any(named: 'userId'),
        isPlusUser: any(named: 'isPlusUser'),
      ),
    ).thenAnswer((_) async => []);

    getIt.registerSingleton<EntryRepository>(mockRepo);
    getIt.registerSingleton<ConnectivityService>(mockConnectivity);
    getIt.registerSingleton<FileStorageRepository>(mockStorage);

    receiptImageBytes = Uint8List.fromList(
      File('test/screenshots/fixtures/receipt_market.png').readAsBytesSync(),
    );
  });

  for (final surface in _surfaces) {
    for (final locale in _locales) {
      final prefix = '${surface.folderPrefix}/$locale';

      testWidgets('${surface.name} [$locale] 01 Talk to Track', (
        tester,
      ) async {
        await _configureSurface(tester, surface);
        final seedEntries = _buildSeedEntries(locale);

        await tester.pumpWidget(
          _wrapWithProviders(
            localeCode: locale,
            themeMode: ThemeMode.light,
            seedEntries: seedEntries,
            home: const HomeScreen(),
          ),
        );
        await _settleFontsAndImages(tester);

        final context = tester.element(find.byType(HomeScreen));
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => VoiceConfirmationSheet(
            result: _buildSeedVoiceResult(locale),
          ),
        );
        await _settleFontsAndImages(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$prefix/01_talk_to_track.png'),
        );
      });

      testWidgets('${surface.name} [$locale] 02 Snap Any Receipt', (
        tester,
      ) async {
        await _configureSurface(tester, surface);
        final seedEntries = _buildSeedEntries(locale);

        await tester.pumpWidget(
          _wrapWithProviders(
            localeCode: locale,
            themeMode: ThemeMode.light,
            seedEntries: seedEntries,
            home: ReceiptConfirmationScreen(
              receiptAnalysisResult: _buildSeedReceiptResult(locale),
              imagePath: 'test/screenshots/fixtures/receipt_market.png',
              imageInBytes: receiptImageBytes,
            ),
          ),
        );
        await _settleFontsAndImages(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$prefix/02_snap_receipt.png'),
        );
      });

      testWidgets('${surface.name} [$locale] 03 Clean Monthly Dashboard', (
        tester,
      ) async {
        await _configureSurface(tester, surface);
        final seedEntries = _buildSeedEntries(locale);

        await tester.pumpWidget(
          _wrapWithProviders(
            localeCode: locale,
            themeMode: ThemeMode.light,
            seedEntries: seedEntries,
            home: const MainScreen(),
          ),
        );
        await _settleFontsAndImages(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$prefix/03_monthly_dashboard.png'),
        );
      });

      testWidgets('${surface.name} [$locale] 04 Visual Reports', (
        tester,
      ) async {
        await _configureSurface(tester, surface);
        final seedEntries = _buildSeedEntries(locale);

        await tester.pumpWidget(
          _wrapWithProviders(
            localeCode: locale,
            themeMode: ThemeMode.light,
            seedEntries: seedEntries,
            home: const MainScreen(),
          ),
        );
        await _settleFontsAndImages(tester);

        await tester.tap(find.byKey(const ValueKey('nav_reports_tab')));
        await _settleFontsAndImages(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$prefix/04_visual_reports.png'),
        );
      });

      testWidgets('${surface.name} [$locale] 05 Export PDF & CSV', (
        tester,
      ) async {
        await _configureSurface(tester, surface);
        final seedEntries = _buildSeedEntries(locale);

        await tester.pumpWidget(
          _wrapWithProviders(
            localeCode: locale,
            themeMode: ThemeMode.light,
            seedEntries: seedEntries,
            home: const ReportsScreen(),
          ),
        );
        await _settleFontsAndImages(tester);

        await tester.tap(find.byKey(const ValueKey('reports_export_button')));
        await _settleFontsAndImages(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$prefix/05_export_share.png'),
        );
      });

      testWidgets('${surface.name} [$locale] 06 Dark Mode Dashboard', (
        tester,
      ) async {
        await _configureSurface(tester, surface);
        final seedEntries = _buildSeedEntries(locale);

        await tester.pumpWidget(
          _wrapWithProviders(
            localeCode: locale,
            themeMode: ThemeMode.dark,
            seedEntries: seedEntries,
            home: const MainScreen(),
          ),
        );
        await _settleFontsAndImages(tester);

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$prefix/06_dark_mode.png'),
        );
      });
    }
  }
}
