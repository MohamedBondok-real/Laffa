import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const purple = Color(0xFF493052);
const kashmiri = Color(0xFFF3E8ED);
const apiBaseUrl = String.fromEnvironment('LAFFA_API_URL', defaultValue: 'http://localhost:3000/api');

void main() => runApp(const LaffaApp());

class LaffaApi {
  static final dio = Dio(BaseOptions(
    baseUrl: apiBaseUrl,
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 12),
    headers: {'Content-Type': 'application/json'},
  ));
  static String? token;
  static Map<String, dynamic>? user;

  static Options authOptions() => Options(headers: {'Authorization': 'Bearer $token'});
  static String message(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        final value = data['message'];
        return value is List ? value.join('\n') : value.toString();
      }
      if (error.type == DioExceptionType.connectionError || error.type == DioExceptionType.connectionTimeout) {
        return 'مش قادرين نوصل للسيرفر. تأكد إن الـ Backend شغال على $apiBaseUrl';
      }
    }
    return 'حصل خطأ غير متوقع. حاول تاني.';
  }
}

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
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: purple, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      )),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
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
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(padding: const EdgeInsets.all(24), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Container(height: 112, width: 112, alignment: Alignment.center,
              decoration: BoxDecoration(color: purple, borderRadius: BorderRadius.circular(32),
                boxShadow: [BoxShadow(color: purple.withOpacity(.22), blurRadius: 28, offset: const Offset(0, 12))]),
              child: const Text('لَفّة', style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900))),
            const SizedBox(height: 28),
            const Text('بين البايع والشاري لَفّة', style: TextStyle(fontSize: 27, color: purple, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            const Text('كل اللي محتاجه من منطقتك… في لَفّة واحدة.', style: TextStyle(fontSize: 16, color: Colors.black54)),
            const SizedBox(height: 30),
            _Feature(icon: Icons.storefront_rounded, title: 'متاجر من حواليك', subtitle: 'اكتشف المنتجات والخدمات المحلية'),
            _Feature(icon: Icons.delivery_dining_rounded, title: 'توصيل أسهل', subtitle: 'خدمة توصيل من خلال سائقين معتمدين'),
            _Feature(icon: Icons.verified_user_outlined, title: 'مجتمع موثوق', subtitle: 'طلبات انضمام البائعين والسائقين تخضع للمراجعة'),
            const Spacer(),
            FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthPage(register: false))), child: const Text('تسجيل الدخول')),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthPage(register: true))), child: const Text('إنشاء حساب جديد')),
            const SizedBox(height: 16),
          ],
        )),
      ))),
    ),
  );
}

class _Feature extends StatelessWidget {
  final IconData icon; final String title; final String subtitle;
  const _Feature({required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      CircleAvatar(radius: 24, backgroundColor: Colors.white, child: Icon(icon, color: purple)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: purple)),
        Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ])),
    ]),
  );
}

class AuthPage extends StatefulWidget {
  final bool register;
  const AuthPage({super.key, required this.register});
  @override State<AuthPage> createState() => _AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  final name = TextEditingController(), phone = TextEditingController(), email = TextEditingController(), password = TextEditingController();
  bool loading = false, obscure = true;
  Future<void> submit() async {
    if (phone.text.trim().isEmpty || password.text.length < 8 || (widget.register && name.text.trim().length < 3)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('راجع البيانات، وكلمة المرور لازم تكون 8 أحرف على الأقل')));
      return;
    }
    setState(() => loading = true);
    try {
      final response = await LaffaApi.dio.post(widget.register ? '/auth/register' : '/auth/login', data: {
        if (widget.register) 'fullName': name.text.trim(),
        'phone': phone.text.trim(),
        if (widget.register && email.text.trim().isNotEmpty) 'email': email.text.trim(),
        'password': password.text,
      });
      LaffaApi.token = response.data['accessToken']?.toString();
      LaffaApi.user = Map<String, dynamic>.from(response.data['user'] as Map);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomePage()), (_) => false);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(LaffaApi.message(e))));
    } finally { if (mounted) setState(() => loading = false); }
  }
  @override void dispose() { name.dispose(); phone.dispose(); email.dispose(); password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: Text(widget.register ? 'حساب جديد' : 'تسجيل الدخول')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 24), const Text('أهلاً بيك في لَفّة', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: purple)),
      const SizedBox(height: 8), Text(widget.register ? 'أنشئ حسابك وابدأ رحلتك معانا.' : 'سجّل دخولك علشان تكمل.', style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 28),
      if (widget.register) ...[const _FieldLabel('الاسم بالكامل'), TextField(controller: name, decoration: const InputDecoration(hintText: 'اسمك بالكامل')), const SizedBox(height: 16)],
      const _FieldLabel('رقم الموبايل'), TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: '01xxxxxxxxx')),
      if (widget.register) ...[const SizedBox(height: 16), const _FieldLabel('البريد الإلكتروني (اختياري)'), TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'name@example.com'))],
      const SizedBox(height: 16), const _FieldLabel('كلمة المرور'),
      TextField(controller: password, obscureText: obscure, decoration: InputDecoration(hintText: '8 أحرف على الأقل', suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility : Icons.visibility_off)))),
      const SizedBox(height: 24),
      FilledButton(onPressed: loading ? null : submit, child: loading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(widget.register ? 'إنشاء الحساب' : 'دخول')),
      const SizedBox(height: 12),
      TextButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AuthPage(register: !widget.register))), child: Text(widget.register ? 'عندك حساب؟ سجّل دخول' : 'لسه معندكش حساب؟ أنشئ حساب')),
    ]))),
  ));
}

class _FieldLabel extends StatelessWidget {
  final String value; const _FieldLabel(this.value);
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: purple)));
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  List<dynamic> applications = []; bool loading = false;
  String get role => LaffaApi.user?['role']?.toString() ?? 'USER';
  @override void initState() { super.initState(); loadApplications(); }
  Future<void> loadApplications() async {
    setState(() => loading = true);
    try { final r = await LaffaApi.dio.get('/applications/mine', options: LaffaApi.authOptions()); applications = List<dynamic>.from(r.data as List); }
    catch (_) {} finally { if (mounted) setState(() => loading = false); }
  }
  void logout() { LaffaApi.token = null; LaffaApi.user = null; Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const WelcomePage()), (_) => false); }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('لَفّة'), actions: [IconButton(onPressed: logout, tooltip: 'تسجيل الخروج', icon: const Icon(Icons.logout))]),
    body: RefreshIndicator(onRefresh: loadApplications, child: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: purple, borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('أهلاً بيك 👋', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 6), Text(LaffaApi.user?['fullName']?.toString() ?? 'مستخدم لَفّة', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10), Text('نوع الحساب: $role', style: const TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 20), const Text('خدمات لَفّة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: purple)),
      const SizedBox(height: 12),
      _HomeAction(icon: Icons.storefront, title: 'انضم كبائع', subtitle: 'قدّم طلب لفتح متجرك', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JoinPage(type: 'SELLER'))).then((_) => loadApplications())),
      _HomeAction(icon: Icons.delivery_dining, title: 'انضم كسائق', subtitle: 'قدّم طلب للانضمام لفريق التوصيل', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JoinPage(type: 'DRIVER'))).then((_) => loadApplications())),
      const SizedBox(height: 18), Row(children: [const Expanded(child: Text('طلبات الانضمام', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: purple))), IconButton(onPressed: loadApplications, icon: const Icon(Icons.refresh))]),
      if (loading) const Center(child: CircularProgressIndicator())
      else if (applications.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(18), child: Text('لسه مفيش طلبات انضمام. تقدر تقدم من الخدمات اللي فوق.')))
      else ...applications.map((a) => _ApplicationCard(data: Map<String, dynamic>.from(a as Map))),
      const SizedBox(height: 20), const Text('قريبًا: المتاجر والمنتجات والطلبات والتوصيل داخل التطبيق.', style: TextStyle(color: Colors.black54)),
    ])),
  ));
}

class _HomeAction extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  const _HomeAction({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override Widget build(BuildContext context) => Card(child: ListTile(onTap: onTap, contentPadding: const EdgeInsets.all(12), leading: CircleAvatar(backgroundColor: kashmiri, child: Icon(icon, color: purple)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_left)));
}

class _ApplicationCard extends StatelessWidget {
  final Map<String, dynamic> data; const _ApplicationCard({required this.data});
  @override Widget build(BuildContext context) {
    final status = data['status']?.toString() ?? '';
    final label = {'PENDING':'قيد المراجعة','APPROVED':'تمت الموافقة','REJECTED':'مرفوض','NEEDS_INFO':'مطلوب بيانات إضافية'}[status] ?? status;
    return Card(child: ListTile(leading: const Icon(Icons.assignment_outlined, color: purple), title: Text(data['type'] == 'SELLER' ? 'طلب بائع' : 'طلب سائق'), subtitle: Text(label), trailing: const Icon(Icons.chevron_left)));
  }
}

class JoinPage extends StatefulWidget { final String type; const JoinPage({super.key, required this.type}); @override State<JoinPage> createState() => _JoinPageState(); }
class _JoinPageState extends State<JoinPage> {
  final fullName = TextEditingController(), nationalId = TextEditingController(), city = TextEditingController(), details = TextEditingController();
  bool loading = false;
  Future<void> submit() async {
    if (fullName.text.trim().length < 3 || city.text.trim().isEmpty || (nationalId.text.trim().isNotEmpty && nationalId.text.trim().length != 14)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('راجع الاسم والمنطقة. الرقم القومي لو هتدخله لازم يكون 14 رقم.'))); return;
    }
    setState(() => loading = true);
    try {
      await LaffaApi.dio.post('/applications', options: LaffaApi.authOptions(), data: {
        'type': widget.type,
        'payload': {'fullName': fullName.text.trim(), 'city': city.text.trim(), 'details': details.text.trim(),
          if (nationalId.text.trim().isNotEmpty) 'nationalId': nationalId.text.trim()},
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال طلبك للإدارة بنجاح.')));
      Navigator.pop(context);
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(LaffaApi.message(e)))); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override void dispose() { fullName.dispose(); nationalId.dispose(); city.dispose(); details.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: Text(widget.type == 'SELLER' ? 'طلب الانضمام كبائع' : 'طلب الانضمام كسائق')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('بيانات طلب الانضمام', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: purple)),
      const SizedBox(height: 8), const Text('الطلب هيوصل للإدارة للمراجعة، ومش هتتفعّل صلاحية البائع أو السائق إلا بعد الموافقة.'),
      const SizedBox(height: 20), const _FieldLabel('الاسم بالكامل'), TextField(controller: fullName, decoration: const InputDecoration(hintText: 'الاسم رباعي')),
      const SizedBox(height: 16), const _FieldLabel('المنطقة / المدينة'), TextField(controller: city, decoration: const InputDecoration(hintText: 'مثال: طنطا')),
      const SizedBox(height: 16), const _FieldLabel('الرقم القومي (اختياري للاختبار المحلي)'), TextField(controller: nationalId, keyboardType: TextInputType.number, maxLength: 14, decoration: const InputDecoration(hintText: '14 رقمًا')),
      const SizedBox(height: 8), const Text('تنبيه خصوصية: لا تستخدم بياناتك الحقيقية أو ترفع صورة بطاقة في نسخة التطوير. تخزين مستندات الهوية بشكل خاص وآمن لم يُنفّذ بعد.', style: TextStyle(color: Colors.redAccent, fontSize: 12)),
      const SizedBox(height: 16), const _FieldLabel('تفاصيل إضافية'), TextField(controller: details, maxLines: 4, decoration: InputDecoration(hintText: widget.type == 'SELLER' ? 'نوع المنتجات واسم المتجر...' : 'نوع المركبة ومعلومات التوصيل...')),
      const SizedBox(height: 24), FilledButton(onPressed: loading ? null : submit, child: loading ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال الطلب')),
    ]),
  ));
}
