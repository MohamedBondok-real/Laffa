import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const purple = Color(0xFF493052);
const kashmiri = Color(0xFFF3E8ED);
const apiBaseUrl = String.fromEnvironment('LAFFA_API_URL', defaultValue: 'http://localhost:3000/api');

void main() => runApp(const LaffaAdminApp());

class LaffaAdminApp extends StatelessWidget {
  const LaffaAdminApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'إدارة لَفّة', debugShowCheckedModeBanner: false, locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')], localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: purple), scaffoldBackgroundColor: kashmiri),
    home: const AdminLoginPage(),
  );
}

class AdminLoginPage extends StatefulWidget { const AdminLoginPage({super.key}); @override State<AdminLoginPage> createState() => _AdminLoginPageState(); }
class _AdminLoginPageState extends State<AdminLoginPage> {
  final phone = TextEditingController(), password = TextEditingController(); bool busy = false;
  Future<void> login() async {
    setState(() => busy = true);
    try {
      final r = await Dio(BaseOptions(baseUrl: apiBaseUrl)).post('/auth/login', data: {'phone': phone.text.trim(), 'password': password.text});
      final token = r.data['accessToken'].toString();
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AdminDashboard(token: token, adminName: r.data['user']['fullName'].toString())));
    } catch (e) {
      final msg = e is DioException ? (e.response?.data?['message']?.toString() ?? 'تعذر تسجيل الدخول') : 'حصل خطأ';
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Padding(padding: const EdgeInsets.all(24), child: Card(
      child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const CircleAvatar(radius: 34, backgroundColor: purple, child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 34)),
        const SizedBox(height: 18), const Text('لوحة إدارة لَفّة', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: purple)),
        const SizedBox(height: 8), const Text('سجّل دخول بحساب الأدمن المعتمد', textAlign: TextAlign.center),
        const SizedBox(height: 24), TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الموبايل')),
        const SizedBox(height: 12), TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور')),
        const SizedBox(height: 20), FilledButton(onPressed: busy ? null : login, child: busy ? const CircularProgressIndicator(color: Colors.white) : const Text('دخول لوحة الإدارة')),
      ]),
    )))),
  ));
}

class AdminDashboard extends StatefulWidget { final String token, adminName; const AdminDashboard({super.key, required this.token, required this.adminName}); @override State<AdminDashboard> createState() => _AdminDashboardState(); }
class _AdminDashboardState extends State<AdminDashboard> {
  late final Dio dio = Dio(BaseOptions(baseUrl: apiBaseUrl, headers: {'Authorization': 'Bearer ${widget.token}'}));
  List<dynamic> items = []; bool busy = false; String filter = 'ALL'; String? error;
  Future<void> load() async {
    setState(() { busy = true; error = null; });
    try {
      final r = await dio.get('/admin/applications', queryParameters: filter == 'ALL' ? {} : {'status': filter});
      items = List<dynamic>.from(r.data as List);
    } catch (e) {
      error = e is DioException ? (e.response?.data?['message']?.toString() ?? 'تعذر تحميل الطلبات') : 'حصل خطأ';
    } finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> review(String id, String status) async {
    try {
      await dio.patch('/admin/applications/$id/review', data: {'status': status});
      await load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(status == 'APPROVED' ? 'تم قبول الطلب وتفعيل الدور.' : 'تم رفض الطلب.')));
    } catch (e) {
      final msg = e is DioException ? (e.response?.data?['message']?.toString() ?? 'تعذر تنفيذ المراجعة') : 'حصل خطأ';
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }
  @override void initState() { super.initState(); load(); }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('إدارة لَفّة'), actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))]),
    body: RefreshIndicator(onRefresh: load, child: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: purple, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('لوحة التحكم', style: TextStyle(color: Colors.white70)), const SizedBox(height: 6),
        Text('أهلاً، ${widget.adminName}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6), Text('طلبات الانضمام: ${items.length}', style: const TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 18), const Text('طلبات الانضمام', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: purple)),
      const SizedBox(height: 12), Wrap(spacing: 8, children: [
        _FilterChip(label: 'الكل', selected: filter == 'ALL', onTap: () { setState(() => filter = 'ALL'); load(); }),
        _FilterChip(label: 'قيد المراجعة', selected: filter == 'PENDING', onTap: () { setState(() => filter = 'PENDING'); load(); }),
        _FilterChip(label: 'مقبول', selected: filter == 'APPROVED', onTap: () { setState(() => filter = 'APPROVED'); load(); }),
        _FilterChip(label: 'مرفوض', selected: filter == 'REJECTED', onTap: () { setState(() => filter = 'REJECTED'); load(); }),
      ]),
      const SizedBox(height: 14),
      if (busy) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
      else if (error != null) Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(error!)))
      else if (items.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('مفيش طلبات في الفلتر ده حاليًا.')))
      else ...items.map((raw) {
        final a = Map<String, dynamic>.from(raw as Map);
        final u = Map<String, dynamic>.from(a['user'] as Map);
        final status = a['status'].toString();
        final pending = status == 'PENDING' || status == 'NEEDS_INFO';
        final payload = a['payload'] is Map ? Map<String, dynamic>.from(a['payload'] as Map) : <String, dynamic>{};
        return Card(margin: const EdgeInsets.only(bottom: 12), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(a['type'] == 'SELLER' ? 'طلب بائع' : 'طلب سائق', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: purple))), Chip(label: Text(_status(status)))]),
          Text(u['fullName']?.toString() ?? 'بدون اسم', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('موبايل: ${u['phone'] ?? '-'}'),
          Text('المنطقة: ${payload['city'] ?? '-'}'),
          if ((payload['details'] ?? '').toString().isNotEmpty) Text('التفاصيل: ${payload['details']}'),
          if (pending) ...[
            const SizedBox(height: 12), Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => review(a['id'].toString(), 'REJECTED'), child: const Text('رفض'))),
              const SizedBox(width: 8), Expanded(child: FilledButton(onPressed: () => review(a['id'].toString(), 'APPROVED'), child: const Text('قبول'))),
            ]),
          ],
        ])));
      }),
    ])),
  ));
  String _status(String s) => {'PENDING':'قيد المراجعة','APPROVED':'مقبول','REJECTED':'مرفوض','NEEDS_INFO':'مطلوب بيانات'}[s] ?? s;
}

class _FilterChip extends StatelessWidget {
  final String label; final bool selected; final VoidCallback onTap;
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  @override Widget build(BuildContext context) => ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap(), selectedColor: purple.withOpacity(.16));
}
