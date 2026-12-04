import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const purple = Color(0xFF493052);
const kashmiri = Color(0xFFF3E8ED);

void main() => runApp(const LaffaApp());

class LaffaApp extends StatelessWidget {
  const LaffaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'لَفّة',
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: kashmiri,
      colorScheme: ColorScheme.fromSeed(seedColor: purple, surface: Colors.white),
      fontFamily: 'Cairo',
      appBarTheme: const AppBarTheme(backgroundColor: kashmiri, foregroundColor: purple, centerTitle: true),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: purple, foregroundColor: Colors.white)),
    ),
    home: const WelcomePage(),
  );
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Container(
                height: 104, width: 104, alignment: Alignment.center,
                decoration: BoxDecoration(color: purple, borderRadius: BorderRadius.circular(30)),
                child: const Text('لَفّة', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 28),
              const Text('بين البايع والشاري لَفّة', style: TextStyle(fontSize: 25, color: purple, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text('كل اللي محتاجه من منطقتك… في لَفّة واحدة.', style: TextStyle(fontSize: 16, color: Colors.black54)),
              const Spacer(),
              FilledButton(onPressed: () {}, child: const Padding(padding: EdgeInsets.all(14), child: Text('تسجيل الدخول'))),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: () {}, child: const Padding(padding: EdgeInsets.all(14), child: Text('إنشاء حساب جديد'))),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    ),
  );
}
