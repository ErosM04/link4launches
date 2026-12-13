import 'package:material_ui/material_ui.dart';

/// Dark theme for Link4Launches app
ThemeData l4lDarkTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    surface: Color.fromARGB(255, 27, 28, 29),
    primary: Color.fromARGB(255, 3, 101, 140),
    onPrimary: Colors.white,
    secondary: Color.fromARGB(255, 57, 58, 59),
    onSecondary: Colors.white,
    tertiary: Color.fromARGB(255, 151, 151, 151),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color.fromARGB(255, 3, 101, 140),
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.white),
  ),
  scaffoldBackgroundColor: const Color.fromARGB(255, 30, 30, 30),
  cardTheme: const CardThemeData(color: Color.fromARGB(255, 57, 58, 59)),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: Colors.black,
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18))),
    contentTextStyle: TextStyle(color: Colors.white),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: const Color.fromARGB(255, 57, 58, 59),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.all<Color>(
          const Color.fromARGB(255, 4, 117, 162)),
      foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
    ),
  ),
  dividerTheme:
      const DividerThemeData(color: Color.fromRGBO(158, 158, 158, 0.5)),
  popupMenuTheme:
      const PopupMenuThemeData(color: Color.fromARGB(255, 50, 51, 52)),
);

/// Light theme for Link4Launches app
ThemeData l4lLightTheme = ThemeData(
  brightness: Brightness.light,
  colorScheme: const ColorScheme.light(
    surface: Color.fromRGBO(238, 238, 238, 1),
    primary: Color.fromARGB(255, 4, 117, 162),
    onPrimary: Colors.white,
    secondary: Colors.white,
    onSecondary: Colors.white,
    tertiary: Color.fromARGB(255, 151, 151, 151),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color.fromARGB(255, 3, 101, 140),
    elevation: 0,
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    iconTheme: IconThemeData(color: Colors.white),
  ),
  scaffoldBackgroundColor: const Color.fromRGBO(238, 238, 238, 1),
  cardTheme: const CardThemeData(color: Colors.white),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: Color.fromARGB(255, 151, 151, 151),
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18))),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.all<Color>(
          const Color.fromARGB(255, 4, 117, 162)),
      foregroundColor: WidgetStateProperty.all<Color>(Colors.white),
    ),
  ),
  dividerTheme:
      const DividerThemeData(color: Color.fromRGBO(158, 158, 158, 0.27)),
);
