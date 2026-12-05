import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const HimayaApp());
}

const Color ink = Color(0xFF173B35);
const Color teal = Color(0xFF167C70);
const Color sand = Color(0xFFF4F1E8);
const String defaultParentPin = '4444';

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
      ),
      home: const RoleScreen(),
    );
  }
}

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  Future<void> _openParentMode() async {
    final preferences = SharedPreferencesAsync();
    final savedPin = await preferences.getString('parent_pin') ?? defaultParentPin;
    if (!mounted) return;
    final controller = TextEditingController();

    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('دخول وضع الوالد'),
          content: TextField(
            controller: controller,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 8,
            decoration: const InputDecoration(
              labelText: 'رمز الوالد',
              hintText: 'أدخل الرمز',
              prefixIcon: Icon(Icons.lock_outline_rounded),
              counterText: '',
            ),
            onSubmitted: (_) => Navigator.pop(
              dialogContext,
              controller.text == savedPin,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                controller.text == savedPin,
              ),
              child: const Text('دخول'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();
    if (!mounted || accepted == null) return;

    if (accepted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ParentHomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رمز الوالد غير صحيح')),
      );
    }
  }

  void _openChildMode() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChildHomeScreen()),
    );
  }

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
                        errorBuilder: (_, error, stackTrace) => Container(
                          height: 150,
                          width: 150,
                          decoration: BoxDecoration(
                            color: teal.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            size: 76,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'حماية عائلتي',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'مساحة آمنة وواضحة للتواصل بين أفراد العائلة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.blueGrey.shade700,
                      ),
                    ),
                    const SizedBox(height: 34),
                    _RoleCard(
                      icon: Icons.family_restroom_rounded,
                      title: 'وضع الوالد',
                      subtitle: 'إعداد العائلة وإدارة الإعدادات',
                      onTap: _openParentMode,
                    ),
                    const SizedBox(height: 14),
                    _RoleCard(
                      icon: Icons.child_care_rounded,
                      title: 'وضع الطفل',
                      subtitle: 'عرض حالة الحماية والإعدادات بوضوح',
                      onTap: _openChildMode,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'الميزات العائلية المفعّلة تُعرض بوضوح، ولا يعمل التطبيق بتتبع خفي.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey.shade600,
                      ),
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
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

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
              CircleAvatar(
                radius: 27,
                backgroundColor: teal.withValues(alpha: .12),
                child: Icon(icon, color: teal, size: 29),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blueGrey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 17,
                color: teal,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  Future<void> _changePin() async {
    final preferences = SharedPreferencesAsync();
    final currentPin =
        await preferences.getString('parent_pin') ?? defaultParentPin;
    if (!mounted) return;

    final oldController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    final entered = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تغيير رمز الوالد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PinField(
                  controller: oldController,
                  label: 'الرمز الحالي',
                ),
                const SizedBox(height: 12),
                _PinField(
                  controller: newController,
                  label: 'الرمز الجديد (4 إلى 8 أرقام)',
                ),
                const SizedBox(height: 12),
                _PinField(
                  controller: confirmController,
                  label: 'تأكيد الرمز الجديد',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, [
                oldController.text,
                newController.text,
                confirmController.text,
              ]),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    oldController.dispose();
    newController.dispose();
    confirmController.dispose();

    if (!mounted || entered == null) return;

    final oldPin = entered[0];
    final newPin = entered[1];
    final confirmation = entered[2];

    String? error;
    if (oldPin != currentPin) {
      error = 'الرمز الحالي غير صحيح';
    } else if (!RegExp(r'^\d{4,8}$').hasMatch(newPin)) {
      error = 'اجعل الرمز الجديد من 4 إلى 8 أرقام';
    } else if (newPin != confirmation) {
      error = 'تأكيد الرمز غير مطابق';
    }

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    await preferences.setString('parent_pin', newPin);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تغيير رمز الوالد على هذا الجهاز')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة الوالد'),
          backgroundColor: sand,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const _WelcomePanel(
              title: 'مرحباً بك في حماية عائلتي',
              message:
                  'هذه نسخة أولية. يمكنك ضبط رمز دخول الوالد ومراجعة ما هو متاح في التطبيق.',
            ),
            const SizedBox(height: 18),
            const _InfoTile(
              icon: Icons.family_restroom_rounded,
              title: 'أفراد العائلة',
              subtitle: 'ربط الأجهزة يحتاج إلى إعداد خدمة آمنة في إصدار لاحق',
            ),
            _InfoTile(
              icon: Icons.lock_reset_rounded,
              title: 'تغيير رمز الوالد',
              subtitle: 'الرمز الافتراضي الأولي هو 4444',
              onTap: _changePin,
            ),
            const _InfoTile(
              icon: Icons.privacy_tip_outlined,
              title: 'الخصوصية والشفافية',
              subtitle:
                  'لا توجد في هذه النسخة ميزات تسجيل أو تتبع موقع أو مراقبة مخفية',
            ),
          ],
        ),
      ),
    );
  }
}

class ChildHomeScreen extends StatelessWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مساحة الطفل'),
          backgroundColor: sand,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            _WelcomePanel(
              title: 'أهلاً بك في مساحة الطفل',
              message:
                  'هذه المساحة توضّح حالة التطبيق والإعدادات العائلية المتاحة على الجهاز.',
            ),
            SizedBox(height: 18),
            _InfoTile(
              icon: Icons.shield_outlined,
              title: 'حالة الحماية',
              subtitle: 'التطبيق في نسخته الأولية ولا يفعّل مراقبة الجهاز',
            ),
            _InfoTile(
              icon: Icons.visibility_outlined,
              title: 'معلومات واضحة',
              subtitle:
                  'لا يعمل التطبيق في الخلفية لجمع الموقع أو الصوت أو الصور',
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_rounded,
            color: Colors.white,
            size: 34,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            style: const TextStyle(
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _PinField extends StatelessWidget {
  const _PinField({
    required this.controller,
    required this.label,
  });

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 8,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        border: const OutlineInputBorder(),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: teal.withValues(alpha: .12),
          child: Icon(icon, color: teal),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: ink,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: onTap == null
            ? null
            : const Icon(Icons.chevron_left_rounded, color: teal),
      ),
    );
  }
}
