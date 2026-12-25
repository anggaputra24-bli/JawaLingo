import 'package:material_ui/material_ui.dart';

/// Token warna dari pustaka Figma. Widget tidak boleh menulis kode warna sendiri.
abstract final class AppColors {
  static const zamrud = Color(0xFF086444); // aksi utama
  static const hutan = Color(0xFF063F32);
  static const tinta = Color(0xFF193D34); // teks utama
  static const redup = Color(0xFF536E65); // teks sekunder
  static const daun = Color(0xFF15805C); // progres, benar
  static const pucat = Color(0xFFE2F4EA);
  static const kertas = Color(0xFFFCFCF8); // latar layar
  static const putih = Color(0xFFFFFFFF);
  static const garis = Color(0xFFDBE6DE);
  static const mentega = Color(0xFFFFE6A4);
  static const krem = Color(0xFFFFF1D9); // balon konteks
  static const emas = Color(0xFFFFD377);
  static const jingga = Color(0xFFFFA32B);
  static const soga = Color(0xFF80451E);
  static const ungu = Color(0xFFEAE6FA);
  static const koral = Color(0xFFFFEBE2); // latar salah
  static const salah = Color(0xFF9A391C); // teks salah
  static const pudar = Color(0xFFEFF3EF);
  // Kontras di bawah 4,5:1 pada latar kertas: hanya untuk kontrol nonaktif.
  static const abu = Color(0xFF74867E);
  static const latar = Color(0xFFE8EEE9);
  static const langit = Color(0xFFDDEFF3);
}

abstract final class AppFonts {
  static const heading = 'Poppins';
  static const body = 'DMSans';
  static const javanese = 'NotoSansJavanese';
}

/// Jarak tepi kiri dan kanan layar.
const screenPadding = 22.0;
const cornerRadius = 16.0;

ThemeData buildTheme() {
  TextStyle heading(double size) => TextStyle(
    fontFamily: AppFonts.heading,
    fontFamilyFallback: const [AppFonts.javanese],
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 1.3,
    letterSpacing: size * -0.025,
    color: AppColors.tinta,
  );
  TextStyle body(double size, {Color color = AppColors.tinta, FontWeight? weight}) => TextStyle(
    fontFamily: AppFonts.body,
    fontFamilyFallback: const [AppFonts.javanese],
    fontWeight: weight ?? FontWeight.w400,
    fontSize: size,
    height: 1.45,
    letterSpacing: 0,
    color: color,
  );
  OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(cornerRadius),
    borderSide: BorderSide(color: color, width: width),
  );
  Color selectedOr(Set<WidgetState> states, Color selected, Color other) =>
      states.contains(WidgetState.selected) ? selected : other;

  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.zamrud,
      primary: AppColors.zamrud,
      onPrimary: AppColors.putih,
      surface: AppColors.kertas,
      onSurface: AppColors.tinta,
      error: AppColors.salah,
    ),
    scaffoldBackgroundColor: AppColors.kertas,
    fontFamily: AppFonts.body,
    fontFamilyFallback: const [AppFonts.javanese],
    textTheme: TextTheme(
      headlineMedium: heading(27),
      titleLarge: heading(20),
      titleMedium: heading(16),
      bodyLarge: body(16),
      bodyMedium: body(14),
      bodySmall: body(13, color: AppColors.redup),
      labelLarge: heading(16),
      labelSmall: body(
        11,
        color: AppColors.zamrud,
        weight: FontWeight.w700,
      ).copyWith(letterSpacing: 1.2),
    ),
    cardTheme: CardThemeData(
      color: AppColors.putih,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.garis),
      ),
    ),
    // Tombol kembali dan tutup: lingkaran putih bergaris.
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        backgroundColor: AppColors.putih,
        side: const BorderSide(color: AppColors.garis),
        minimumSize: const Size.square(48),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.zamrud,
        minimumSize: const Size.square(48),
        textStyle: body(15, weight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.putih,
      hintStyle: body(15, color: AppColors.redup),
      errorStyle: body(13, color: AppColors.salah),
      errorMaxLines: 4,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: inputBorder(AppColors.garis),
      focusedBorder: inputBorder(AppColors.zamrud, 2),
      errorBorder: inputBorder(AppColors.salah),
      focusedErrorBorder: inputBorder(AppColors.salah, 2),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: AppColors.daun,
      linearTrackColor: AppColors.garis,
      linearMinHeight: 9,
      borderRadius: BorderRadius.circular(5),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      color: WidgetStateProperty.resolveWith(
        (states) => selectedOr(states, AppColors.zamrud, AppColors.pudar),
      ),
      labelStyle: body(13, weight: FontWeight.w700).copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => selectedOr(states, AppColors.putih, AppColors.redup),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: AppColors.putih,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.pucat,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => body(
          11,
          color: selectedOr(states, AppColors.zamrud, AppColors.redup),
          weight: FontWeight.w700,
        ),
      ),
    ),
  );
}
