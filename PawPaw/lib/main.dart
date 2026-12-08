import 'package:flutter/material.dart';
import 'dependencies.dart';
import 'UI/pets/pet_screen.dart';
import 'UI/shop/shop_screen.dart';
import 'UI/wallet/wallet_screen.dart';
import 'UI/expedition/expedition_screen.dart';
import 'UI/achievement/achievement_screen.dart';
import 'UI/main/main_screen.dart';
import 'UI/main/achievement_banner.dart';

const _cream = Color(0xFFFFF9E9);
const _brown = Color(0xFF765039);
const _ink = Color(0xFF59452F);
const _muted = Color(0xFF856D54);
const _border = Color(0xFFE7DCC8);
const _yellow = Color(0xFFFFCF5C);
const _gold = Color(0xFFFFE9B9);
const _blue = Color(0xFFDDF1FA);
const _teal = Color(0xFF65C6BB);

ThemeData _pawPawTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: _brown,
    brightness: Brightness.light,
  ).copyWith(
    primary: _brown,
    onPrimary: Colors.white,
    primaryContainer: _gold,
    onPrimaryContainer: _ink,
    secondary: const Color(0xFF26776E),
    onSecondary: Colors.white,
    secondaryContainer: _blue,
    onSecondaryContainer: _ink,
    tertiary: const Color(0xFF7253AC),
    onTertiary: Colors.white,
    tertiaryContainer: const Color(0xFFF8D1DF),
    onTertiaryContainer: _ink,
    surface: _cream,
    onSurface: _ink,
    onSurfaceVariant: _muted,
    outline: _muted,
    outlineVariant: _border,
    surfaceTint: Colors.transparent,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: _cream,
  );

  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: _border),
  );

  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: _ink, displayColor: _brown)
        .copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        color: _brown, fontWeight: FontWeight.w900,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        color: _brown, fontWeight: FontWeight.w900,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        color: _brown, fontWeight: FontWeight.bold,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        color: _ink, fontWeight: FontWeight.bold,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: _cream,
      foregroundColor: _brown,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: _brown, fontSize: 22, fontWeight: FontWeight.w900,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _yellow,
        foregroundColor: _ink,
        disabledBackgroundColor: const Color(0xFFE7DCC8),
        disabledForegroundColor: const Color(0xFF856D54),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        shape: buttonShape,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _teal,
        foregroundColor: _ink,
        elevation: 0,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _brown,
        side: const BorderSide(color: _border),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        shape: buttonShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _brown,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        shape: buttonShape,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: _gold,
      selectedColor: _blue,
      labelStyle: const TextStyle(
        color: _ink, fontWeight: FontWeight.w700,
      ),
      iconTheme: const IconThemeData(color: _brown, size: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      side: const BorderSide(color: _border),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFFFFF4DE),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 76,
      indicatorColor: _blue,
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
        return IconThemeData(
          color: states.contains(WidgetState.selected) ? _brown : _muted,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
        return TextStyle(
          fontSize: 11,
          color: states.contains(WidgetState.selected) ? _brown : _muted,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.bold : FontWeight.w500,
        );
      }),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFF26776E),
      linearTrackColor: Color(0xFFD1F0F2),
      circularTrackColor: Color(0xFFD1F0F2),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: _brown, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: _cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: _border),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: _brown,
      contentTextStyle: const TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    iconTheme: const IconThemeData(color: _brown),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final dependencies = await AppDependencies.create();
    runApp(MyApp(dependencies: dependencies));
  } catch (error, stack) {
    debugPrint('Startup gagal: $error\n$stack');
    runApp(MaterialApp(
      theme: _pawPawTheme(),
      debugShowCheckedModeBanner: false,
      home: const Scaffold(body: Center(
        child: Text('Data permainan gagal dimuat. Tutup dan buka kembali aplikasi.'),
      )),
    ));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.dependencies});
  final AppDependencies dependencies;
  @override
  Widget build(BuildContext context) {
    final d = dependencies;
    return MaterialApp(
      title: 'PawPaw', debugShowCheckedModeBanner: false,
      theme: _pawPawTheme(),
      builder: (context, child) => AchievementBanner(viewModel: d.mainViewModel,
          child: child ?? const SizedBox.shrink()),
      home: MainScreen(viewModel: d.mainViewModel,
          pages: [PetScreen(viewModel: d.petViewModel), ShopScreen(viewModel: d.shopViewModel),
            ExpeditionScreen(viewModel: d.expeditionViewModel),
            AchievementScreen(viewModel: d.achievementViewModel)],
          walletBuilder: (_) => WalletScreen(viewModel: d.walletViewModel)),
    );
  }
}