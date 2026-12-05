import 'package:flutter/material.dart';

void main() => runApp(const HimayaApp());

const Color ink = Color(0xFF173B35);
const Color teal = Color(0xFF167C70);
const Color sand = Color(0xFFF4F1E8);

class HimayaApp extends StatelessWidget {
  const HimayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'حماية عائلتي',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        scaffoldBackgroundColor: sand,
        fontFamily: 'Roboto',
      ),
      home: const RoleScreen(),
    );
  }
}

class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.asset(
                        'splash.png',
                        height: 150,
                        width: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 150,
                          width: 150,
                          decoration: BoxDecoration(
                            color: teal.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: const Icon(Icons.shield_rounded, size: 76, color: ink),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'حماية عائلتي',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: ink),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'مساحة آمنة وواضحة للتواصل بين أفراد العائلة',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.blueGrey.shade700),
                    ),
                    const SizedBox(height: 34),
                    _RoleCard(
                      icon: Icons.family_restroom_rounded,
                      title: 'وضع الوالد',
                      subtitle: 'إعداد العائلة وإدارة الربط والإعدادات',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeScreen(parent: true))),
                    ),
                    const SizedBox(height: 14),
                    _RoleCard(
                      icon: Icons.child_care_rounded,
                      title: 'وضع الطفل',
                      subtitle: 'عرض حالة الجهاز وإعدادات الحماية بوضوح',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeScreen(parent: false))),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'تعمل الميزات العائلية بموافقة واضحة وإعدادات معلنة.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(19),
          child: Row(
            children: [
              CircleAvatar(radius: 27, backgroundColor: teal.withValues(alpha: .12), child: Icon(icon, color: teal, size: 29)),
              const SizedBox(width: 15),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: ink)),
                const SizedBox(height: 5),
                Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade700)),
              ])),
              const Icon(Icons.arrow_back_ios_new_rounded, size: 17, color: teal),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.parent});
  final bool parent;

  @override
  Widget build(BuildContext context) {
    final title = parent ? 'لوحة الوالد' : 'مساحة الطفل';
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text(title), backgroundColor: sand),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(22)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.shield_rounded, color: Colors.white, size: 34),
                const SizedBox(height: 12),
                Text(parent ? 'مرحباً بك في حماية عائلتي' : 'أهلاً بك في مساحة الطفل',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 7),
                Text(
                  parent
                      ? 'ابدأ بإعداد العائلة وربط الأجهزة بطريقة واضحة وبموافقة أفرادها.'
                      : 'ستظهر هنا حالة الحماية والارتباط العائلي والإعدادات المعلنة.',
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
              ]),
            ),
            const SizedBox(height: 18),
            _InfoTile(icon: Icons.link_rounded, title: 'ربط أفراد العائلة', subtitle: 'ميزة الربط قيد الإعداد في النسخة الأولية'),
            _InfoTile(icon: Icons.tune_rounded, title: 'إعدادات الحماية', subtitle: 'إعدادات واضحة يمكن مراجعتها وتغييرها'),
            _InfoTile(icon: Icons.info_outline_rounded, title: 'حول التطبيق', subtitle: 'نسخة أولية تجريبية من حماية عائلتي'),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      leading: CircleAvatar(backgroundColor: teal.withValues(alpha: .12), child: Icon(icon, color: teal)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
      subtitle: Text(subtitle),
    ),
  );
}
