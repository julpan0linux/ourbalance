import 'package:material_ui/material_ui.dart';

const hitamPekat = Color(0xFF14161A);
const abuTeks = Color(0xFF6B7280);
const abuGaris = Color(0xFFE5E7EB);
const abuIsian = Color(0xFFB8BCC4);
const aksen = hitamPekat;
const aksenMuda = Color(0xFFE3E5E8);
const warnaMasuk = Color(0xFF15803D);
const warnaKeluar = Color(0xFFC62828);
const latarMasuk = Color(0xFFE6F4EA);
const latarKeluar = Color(0xFFFDE8E8);

const _skema = ColorScheme.light(
  primary: hitamPekat,
  onPrimary: Colors.white,
  secondary: aksen,
  onSecondary: Colors.white,
  secondaryContainer: aksenMuda,
  onSecondaryContainer: hitamPekat,
  surface: Colors.white,
  onSurface: hitamPekat,
  onSurfaceVariant: abuTeks,
  outline: abuIsian,
  outlineVariant: abuGaris,
  error: Color(0xFFD32F2F),
  surfaceTint: Colors.transparent,
);

ThemeData buatTema() {
  final bentuk = BorderRadius.circular(12);
  final garisIsian = OutlineInputBorder(
    borderRadius: bentuk,
    borderSide: const BorderSide(color: abuIsian),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: _skema,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarThemeData(
      backgroundColor: Colors.white,
      foregroundColor: hitamPekat,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: bentuk,
        side: const BorderSide(color: abuGaris),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: garisIsian,
      enabledBorder: garisIsian,
      focusedBorder: OutlineInputBorder(
        borderRadius: bentuk,
        borderSide: const BorderSide(color: hitamPekat, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: bentuk),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: bentuk),
        side: const BorderSide(color: abuIsian),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: aksenMuda,
      showCheckmark: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: abuIsian),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: abuGaris,
      thickness: 1,
      space: 1,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: aksen,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: CircleBorder(),
    ),
  );
}

Color warnaLunas(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface;

Color warnaKurang(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface;

Color warnaBelum(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface;

Color warnaLebih(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface;

Color warnaPeringatan(BuildContext context) =>
    Theme.of(context).colorScheme.onSurface;