import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const QurbCustomerApp());

class QurbCustomerApp extends StatelessWidget {
  const QurbCustomerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'قُرْب',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F75)),
          useMaterial3: true,
          fontFamily: 'Cairo',
          scaffoldBackgroundColor: const Color(0xFFF7F9F8),
        ),
        home: const Directionality(textDirection: TextDirection.rtl, child: CustomerHomePage()),
      );
}

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});
  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  int index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('قُرْب', style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [IconButton(tooltip: 'الإشعارات', onPressed: () {}, icon: const Icon(Icons.notifications_none))],
        ),
        body: index == 2 ? const CustomerLoginPage() : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: const Color(0xFFE2F3EF), borderRadius: BorderRadius.circular(20)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('كل اللي تحتاجه… قريب منك', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                SizedBox(height: 8), Text('اكتشف المتاجر القريبة منك في مدينة إب'),
              ]),
            ),
            const SizedBox(height: 20),
            const Text('عنوان التوصيل', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(child: ListTile(
              leading: const Icon(Icons.location_on_outlined), title: const Text('حدد موقعك'),
              subtitle: const Text('اختر عنواناً داخل مناطق التغطية'), trailing: const Icon(Icons.chevron_left), onTap: () {},
            )),
            const SizedBox(height: 20),
            const Text('التصنيفات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Wrap(spacing: 10, runSpacing: 10, children: [
              _CategoryChip(icon: Icons.restaurant, label: 'مطاعم'),
              _CategoryChip(icon: Icons.local_grocery_store, label: 'بقالة'),
              _CategoryChip(icon: Icons.local_cafe, label: 'قهوة'),
              _CategoryChip(icon: Icons.local_pharmacy, label: 'صيدليات'),
            ]),
            const SizedBox(height: 24),
            const Text('قريباً منك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Card(child: Padding(padding: EdgeInsets.all(18), child: Column(children: [
              Icon(Icons.storefront_outlined, size: 38, color: Color(0xFF087F75)),
              SizedBox(height: 8), Text('ستظهر المتاجر المتاحة بعد تحديد عنوانك'),
              SizedBox(height: 4), Text('نبدأ بحي واحد في مدينة إب', style: TextStyle(color: Colors.black54)),
            ]))),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'طلباتي'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
          ],
        ),
      );
}

class CustomerLoginPage extends StatefulWidget {
  const CustomerLoginPage({super.key});
  @override
  State<CustomerLoginPage> createState() => _CustomerLoginPageState();
}

class _CustomerLoginPageState extends State<CustomerLoginPage> {
  static const _webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static const _apiBaseUrl = String.fromEnvironment('QURB_API_BASE_URL');
  static const _storage = FlutterSecureStorage();

  late final GoogleSignIn _google = GoogleSignIn(
    serverClientId: _webClientId.isEmpty ? null : _webClientId,
    scopes: const ['email'],
  );

  bool _loading = false;
  String? _error;
  String? _signedInEmail;
  final _http = http.Client();

  @override
  void dispose() {
    _http.close();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    if (_webClientId.isEmpty) {
      setState(() => _error = 'إعداد Google Client ID غير مكتمل في نسخة التطبيق.');
      return;
    }
    if (_apiBaseUrl.isEmpty) {
      setState(() => _error = 'خادم قُرْب غير منشور بعد؛ تعذر إكمال تسجيل الدخول.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final account = await _google.signIn();
      if (account == null) return;
      final googleAuth = await account.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception('لم يُرجع Google رمز هوية. تحقق من إعداد Web Client ID وSHA-1.');
      }
      final base = _apiBaseUrl.replaceFirst(RegExp(r'/+$'), '');
      final response = await _http.post(
        Uri.parse('$base/api/v1/auth/google'),
        headers: const {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'idToken': idToken}),
      ).timeout(const Duration(seconds: 25));
      final payload = jsonDecode(response.body);
      if (response.statusCode != 200 || payload is! Map<String, dynamic> ||
          payload['accessToken'] is! String) {
        throw Exception('رفض الخادم تسجيل الدخول (HTTP ${response.statusCode}).');
      }
      await _storage.write(key: 'qurb_access_token', value: payload['accessToken'] as String);
      if (!mounted) return;
      setState(() => _signedInEmail = account.email);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    await _google.signOut();
    await _storage.delete(key: 'qurb_access_token');
    if (mounted) setState(() => _signedInEmail = null);
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(22),
    children: [
      const SizedBox(height: 28),
      const Icon(Icons.account_circle_outlined, size: 76, color: Color(0xFF087F75)),
      const SizedBox(height: 12),
      const Text('مرحباً بك في قُرْب', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('سجّل الدخول بحساب Google. رقم الهاتف اختياري وسنطلبه عند أول طلب.',
        textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 28),
      if (_signedInEmail != null) ...[
        const Icon(Icons.verified_user, color: Color(0xFF087F75), size: 36),
        Text('تم تسجيل الدخول', textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium),
        Text(_signedInEmail!, textAlign: TextAlign.center),
        const SizedBox(height: 18),
        OutlinedButton(onPressed: _signOut, child: const Text('تسجيل الخروج')),
      ] else
        FilledButton.icon(
          onPressed: _loading ? null : _signInWithGoogle,
          icon: _loading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.login),
          label: Text(_loading ? 'جارٍ تسجيل الدخول…' : 'المتابعة باستخدام Google'),
        ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        Text(_error!, textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red, fontSize: 13)),
      ],
      const SizedBox(height: 20),
      const Text('لا نطلب رقم الهاتف عند إنشاء الحساب. يلزم إضافته لاحقاً لإتمام طلب التوصيل.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
    ],
  );
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, size: 18), label: Text(label), backgroundColor: Colors.white,
    side: BorderSide(color: Colors.teal.shade100),
  );
}
