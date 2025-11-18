import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'providers/reader_settings_provider.dart';
import 'screens/book_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = ReaderSettingsProvider();
  runApp(EbookVipApp(settings: settings));
}

class EbookVipApp extends StatelessWidget {
  final ReaderSettingsProvider settings;
  const EbookVipApp({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: settings,
      child: Consumer<ReaderSettingsProvider>(
        builder: (context, s, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: "Sách điện tử VIP",
            // Use system theme by default. Reader-level dark mode is per-book.
            themeMode: ThemeMode.system,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const BookListScreen(),
          );
        },
      ),
    );
  }
}
