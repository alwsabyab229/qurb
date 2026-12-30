import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const QurbCustomerApp());

class QurbCustomerApp extends StatelessWidget {
  const QurbCustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF087F75);
    return MaterialApp(
      title: 'قُرْب',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        useMaterial3: true,
        fontFamily: 'Cairo',
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: CustomerHomePage(),
      ),
    );
  }
}

class CustomerHomePage extends StatelessWidget {
  const CustomerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قُرْب', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F3EF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('كل اللي تحتاجه… قريب منك', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('اكتشف المتاجر القريبة منك في مدينة إب'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('عنوان التوصيل', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('حدد موقعك'),
              subtitle: const Text('اختر عنواناً داخل مناطق التغطية'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 20),
          const Text('التصنيفات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _CategoryChip(icon: Icons.restaurant, label: 'مطاعم'),
              _CategoryChip(icon: Icons.local_grocery_store, label: 'بقالة'),
              _CategoryChip(icon: Icons.local_cafe, label: 'قهوة'),
              _CategoryChip(icon: Icons.local_pharmacy, label: 'صيدليات'),
            ],
          ),
          const SizedBox(height: 24),
          const Text('قريباً منك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                children: [
                  Icon(Icons.storefront_outlined, size: 38, color: Color(0xFF087F75)),
                  SizedBox(height: 8),
                  Text('ستظهر المتاجر المتاحة بعد تحديد عنوانك'),
                  SizedBox(height: 4),
                  Text('نبدأ بحي واحد في مدينة إب', style: TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'طلباتي'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        backgroundColor: Colors.white,
        side: BorderSide(color: Colors.teal.shade100),
      );
}
