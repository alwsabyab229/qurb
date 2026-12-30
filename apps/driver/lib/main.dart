import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const QurbDriverApp());

class QurbDriverApp extends StatelessWidget {
  const QurbDriverApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'قُرْب - المندوب',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F75)),
          useMaterial3: true,
        ),
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: DriverHomePage(),
        ),
      );
}

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  bool online = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('قُرْب | المندوب')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: SwitchListTile(
                title: Text(online ? 'أنت متصل' : 'أنت غير متصل'),
                subtitle: Text(online ? 'ستظهر لك المهام عند تفعيل منطقتك' : 'فعّل الاتصال لاستقبال المهام'),
                value: online,
                onChanged: (value) => setState(() => online = value),
              ),
            ),
            const SizedBox(height: 20),
            const Text('المهام المتاحة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.delivery_dining, size: 44, color: Color(0xFF087F75)),
                    SizedBox(height: 10),
                    Text('لا توجد مهام حالياً'),
                    SizedBox(height: 4),
                    Text('ستصل المهام بعد تسجيل الدخول وتحديد منطقة عملك',
                        textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
