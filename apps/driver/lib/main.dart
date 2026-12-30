import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const QurbDriverApp());

class QurbDriverApp extends StatelessWidget {
  const QurbDriverApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'قُرْب - المندوب', debugShowCheckedModeBanner: false,
    locale: const Locale('ar'), supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F75)), useMaterial3: true),
    home: const Directionality(textDirection: TextDirection.rtl, child: DriverLoginPage()),
  );
}

class DriverLoginPage extends StatefulWidget {
  const DriverLoginPage({super.key});
  @override
  State<DriverLoginPage> createState() => _DriverLoginPageState();
}
class _DriverLoginPageState extends State<DriverLoginPage> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  bool codeRequested = false;
  @override
  void dispose() { phone.dispose(); otp.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('قُرْب | المندوب')),
    body: ListView(padding: const EdgeInsets.all(22), children: [
      const SizedBox(height: 34),
      const Icon(Icons.delivery_dining, size: 82, color: Color(0xFF087F75)),
      const SizedBox(height: 12),
      const Text('دخول المندوب', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('استخدم رقم الهاتف المسجل لدى إدارة قُرْب', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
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
      const Text('دخول المندوب يتطلب اعتماد الحساب من الإدارة. إرسال الرمز والتحقق الفعلي يحتاجان إلى تفعيل مزود الرسائل وربط الخادم.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
    ]),
  );
}
