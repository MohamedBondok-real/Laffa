import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const LaffaAdminApp());

class LaffaAdminApp extends StatelessWidget {
  const LaffaAdminApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'إدارة لَفّة',
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF493052)),
      scaffoldBackgroundColor: const Color(0xFFF3E8ED),
    ),
    home: const AdminHomePage(),
  );
}

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('إدارة لَفّة')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('مرحبًا بك في لوحة الإدارة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF493052))),
          SizedBox(height: 8),
          Text('من هنا ستتم إدارة المنصة ومراجعة طلبات الانضمام.'),
          SizedBox(height: 24),
          _AdminTile(title: 'طلبات البائعين', subtitle: 'مراجعة طلبات الانضمام والمستندات'),
          _AdminTile(title: 'طلبات السائقين', subtitle: 'مراجعة بيانات السائقين والمركبات'),
          _AdminTile(title: 'إدارة المستخدمين', subtitle: 'الحسابات والأدوار وحالات التفعيل'),
          _AdminTile(title: 'إدارة الطلبات', subtitle: 'متابعة الطلبات والتوصيل'),
        ],
      ),
    ),
  );
}

class _AdminTile extends StatelessWidget {
  final String title;
  final String subtitle;
  const _AdminTile({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      leading: const CircleAvatar(backgroundColor: Color(0xFFF3E8ED), child: Icon(Icons.dashboard_outlined, color: Color(0xFF493052))),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_left),
    ),
  );
}
