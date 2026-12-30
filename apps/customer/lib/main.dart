import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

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
  final phone = TextEditingController();
  final otp = TextEditingController();
  bool codeRequested = false;
  @override
  void dispose() { phone.dispose(); otp.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: [
    const SizedBox(height: 28),
    const Icon(Icons.account_circle_outlined, size: 76, color: Color(0xFF087F75)),
    const SizedBox(height: 12),
    const Text('مرحباً بك في قُرْب', textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('سجّل دخولك برقم هاتفك للمتابعة', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 28),
    TextField(controller: phone, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr,
      decoration: const InputDecoration(labelText: 'رقم الهاتف', hintText: '+9677XXXXXXXX', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder())),
    if (codeRequested) ...[
      const SizedBox(height: 14),
      TextField(controller: otp, keyboardType: TextInputType.number, textDirection: TextDirection.ltr, maxLength: 6,
        decoration: const InputDecoration(labelText: 'رمز التحقق', hintText: 'أدخل الرمز المكوّن من 6 أرقام', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder())),
    ],
    const SizedBox(height: 18),
    FilledButton.icon(onPressed: () => setState(() => codeRequested = true),
      icon: Icon(codeRequested ? Icons.verified_user_outlined : Icons.sms_outlined),
      label: Text(codeRequested ? 'تحقق وتسجيل الدخول' : 'إرسال رمز التحقق')),
    const SizedBox(height: 14),
    const Text('تسجيل الدخول برقم الهاتف ورمز لمرة واحدة. لن يتم إنشاء حساب أو تسجيل دخول فعلي حتى يتم ربط خدمة التحقق الآمنة بالخادم.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
  ]);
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
