import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const HimayaApp());

const Color ink = Color(0xFF173B35);
const Color teal = Color(0xFF167C70);
const Color sand = Color(0xFFF4F1E8);
const String defaultParentPin = '4444';

final SharedPreferencesAsync store = SharedPreferencesAsync();

Future<List<String>> readItems(String key) async =>
    await store.getStringList(key) ?? <String>[];

Future<void> addItem(String key, String value) async {
  final items = await readItems(key);
  items.insert(0, value);
  await store.setStringList(key, items.take(100).toList());
}

class HimayaApp extends StatelessWidget {
  const HimayaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'حماية عائلتي',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: teal),
          scaffoldBackgroundColor: sand,
          appBarTheme: const AppBarTheme(
            backgroundColor: sand,
            foregroundColor: ink,
          ),
        ),
        home: const RoleScreen(),
      );
}

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});
  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  Future<void> _parent() async {
    final pin = await store.getString('parent_pin') ?? defaultParentPin;
    if (!mounted) return;
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('دخول وضع الوالد'),
          content: TextField(
            controller: controller,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'رمز الوالد'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, controller.text == pin), child: const Text('دخول')),
          ],
        ),
      ),
    );
    controller.dispose();
    if (!mounted || ok == null) return;
    if (ok) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ParentHomeScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رمز الوالد غير صحيح')));
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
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
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'splash.png',
                          height: 145,
                          width: 145,
                          fit: BoxFit.cover,
                          errorBuilder: (_, error, stack) => Container(
                            height: 145,
                            width: 145,
                            decoration: BoxDecoration(color: teal.withValues(alpha: .12), borderRadius: BorderRadius.circular(28)),
                            child: const Icon(Icons.shield_rounded, size: 76, color: ink),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('حماية عائلتي', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: ink)),
                      const SizedBox(height: 8),
                      Text('مساحة عائلية آمنة وواضحة للتواصل والتنظيم', textAlign: TextAlign.center, style: TextStyle(color: Colors.blueGrey.shade700)),
                      const SizedBox(height: 30),
                      _RoleCard(icon: Icons.family_restroom_rounded, title: 'وضع الوالد', subtitle: 'إدارة الأنشطة والإعدادات العائلية', onTap: _parent),
                      const SizedBox(height: 14),
                      _RoleCard(icon: Icons.child_care_rounded, title: 'وضع الطفل', subtitle: 'إرسال الاطمئنان وطلب المساعدة', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChildHomeScreen()))),
                      const SizedBox(height: 22),
                      Text('البيانات في هذه النسخة تُحفظ محلياً على هذا الجهاز، ولا يوجد تتبع خفي.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade600)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          onTap: onTap,
          leading: CircleAvatar(backgroundColor: teal.withValues(alpha: .12), child: Icon(icon, color: teal)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_left_rounded, color: teal),
        ),
      );
}

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});
  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  int checkIns = 0;
  int alerts = 0;
  int messages = 0;
  bool restMode = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final c = await readItems('checkins');
    final a = await readItems('alerts');
    final m = await readItems('messages');
    final r = await store.getBool('rest_mode') ?? false;
    if (!mounted) return;
    setState(() { checkIns = c.length; alerts = a.length; messages = m.length; restMode = r; });
  }

  Future<void> _setRestMode(bool value) async {
    await store.setBool('rest_mode', value);
    if (!mounted) return;
    setState(() => restMode = value);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value ? 'تم تفعيل وضع الراحة على هذا الجهاز' : 'تم إيقاف وضع الراحة')));
  }

  Future<String?> _ask(String title, {String hint = 'اكتب التفاصيل'}) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(title),
          content: TextField(controller: controller, autofocus: true, maxLines: 3, decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder())),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> _add(String key, String title, {String hint = 'اكتب التفاصيل'}) async {
    final value = await _ask(title, hint: hint);
    if (!mounted || value == null || value.isEmpty) return;
    await addItem(key, '${DateTime.now().toLocal()} • $value');
    await addItem('alerts', '$title: $value');
    await _refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الحفظ على هذا الجهاز')));
  }

  Future<void> _showList(String key, String title) async {
    final items = await readItems(key);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 360,
            child: items.isEmpty
                ? const Text('لا توجد عناصر بعد.')
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (_, i) => Text(items[i]),
                  ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق'))],
        ),
      ),
    );
  }

  Future<void> _changePin() async {
    final old = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    final current = await store.getString('parent_pin') ?? defaultParentPin;
    if (!mounted) return;
    final values = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تغيير رمز الوالد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: old, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الرمز الحالي')),
              TextField(controller: next, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الرمز الجديد')),
              TextField(controller: confirm, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'تأكيد الرمز')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(ctx, [old.text, next.text, confirm.text]), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    old.dispose(); next.dispose(); confirm.dispose();
    if (!mounted || values == null) return;
    String? error;
    if (values[0] != current) {
      error = 'الرمز الحالي غير صحيح';
    } else if (!RegExp(r'^\d{4,8}
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await store.setString('parent_pin', values[1]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تغيير الرمز')));
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('لوحة الوالد'), actions: [IconButton(onPressed: _changePin, icon: const Icon(Icons.lock_reset_rounded), tooltip: 'تغيير الرمز')]),
          body: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(22)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('ملخص العائلة', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(children: [
                      _Stat(label: 'اطمئنان', value: '$checkIns'),
                      _Stat(label: 'تنبيهات', value: '$alerts'),
                      _Stat(label: 'رسائل', value: '$messages'),
                    ]),
                    const SizedBox(height: 8),
                    const Text('الأرقام تخص السجلات المحفوظة محلياً على هذا الجهاز.', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ]),
                ),
                const SizedBox(height: 14),
                Card(
                  color: Colors.white,
                  elevation: 0,
                  child: SwitchListTile(
                    value: restMode,
                    onChanged: _setRestMode,
                    secondary: const CircleAvatar(backgroundColor: Color(0x1F167C70), child: Icon(Icons.nightlight_round, color: teal)),
                    title: const Text('التحكم العائلي: وضع الراحة', style: TextStyle(fontWeight: FontWeight.bold, color: ink)),
                    subtitle: const Text('حالة محلية تظهر في مساحة الطفل على هذا الجهاز فقط'),
                    activeThumbColor: teal,
                  ),
                ),
                _FeatureTile(icon: Icons.rule_rounded, title: 'قواعد العائلة', subtitle: 'إضافة اتفاقات واضحة ومراجعتها', onTap: () => _add('family_rules', 'إضافة قاعدة عائلية')),
                _FeatureTile(icon: Icons.rule_folder_outlined, title: 'عرض قواعد العائلة', subtitle: 'مراجعة القواعد المسجلة', onTap: () => _showList('family_rules', 'قواعد العائلة')),
                _FeatureTile(icon: Icons.schedule_rounded, title: 'التحكم الأبوي ووقت الشاشة', subtitle: 'تحديد أوقات الاستخدام والنوم والراحة', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ParentControlSettingsScreen()))),
                _FeatureTile(icon: Icons.sos_rounded, title: 'طلبات الاستغاثة', subtitle: 'مراجعة طلبات المساعدة المسجلة', onTap: () => _showList('sos', 'طلبات الاستغاثة')),
                _FeatureTile(icon: Icons.notifications_active_outlined, title: 'مركز التنبيهات', subtitle: 'عرض آخر الأنشطة والتنبيهات', onTap: () => _showList('alerts', 'مركز التنبيهات')),
                _FeatureTile(icon: Icons.event_available_rounded, title: 'التقويم العائلي', subtitle: 'إضافة موعد أو نشاط عائلي', onTap: () => _add('calendar', 'موعد عائلي')),
                _FeatureTile(icon: Icons.stars_rounded, title: 'المكافآت والإنجازات', subtitle: 'إضافة هدف أو مكافأة تشجيعية', onTap: () => _add('rewards', 'إضافة مكافأة أو هدف')),
                _FeatureTile(icon: Icons.contact_phone_outlined, title: 'بطاقة الطوارئ', subtitle: 'حفظ أرقام التواصل ومعلومات المساعدة', onTap: () => _add('emergency', 'إضافة معلومات الطوارئ')),
                _FeatureTile(icon: Icons.chat_bubble_outline_rounded, title: 'رسائل العائلة', subtitle: 'قراءة الرسائل المحفوظة على هذا الجهاز', onTap: () => _showList('messages', 'رسائل العائلة')),
                _FeatureTile(icon: Icons.check_circle_outline_rounded, title: 'وصلت بسلام / أنا بخير', subtitle: 'متابعة تسجيلات الاطمئنان', onTap: () => _showList('checkins', 'تسجيلات الاطمئنان')),
                _FeatureTile(icon: Icons.map_outlined, title: 'مشاركة الموقع الحية', subtitle: 'مؤجلة: تحتاج موافقة وصلاحيات وربطاً آمناً بين الأجهزة', enabled: false),
                _FeatureTile(icon: Icons.devices_rounded, title: 'ربط جهاز الوالد والطفل', subtitle: 'مؤجل: يحتاج خادماً وحسابات وربطاً موثقاً', enabled: false),
                _FeatureTile(icon: Icons.privacy_tip_outlined, title: 'الخصوصية والشفافية', subtitle: 'لا يوجد تتبع خفي أو تسجيل للموقع والصوت والصور', enabled: false),
              ],
            ),
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Expanded(child: Column(children: [
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
  ]));
}


class ParentControlSettingsScreen extends StatefulWidget {
  const ParentControlSettingsScreen({super.key});
  @override
  State<ParentControlSettingsScreen> createState() => _ParentControlSettingsScreenState();
}

class _ParentControlSettingsScreenState extends State<ParentControlSettingsScreen> {
  TimeOfDay start = const TimeOfDay(hour: 16, minute: 0);
  TimeOfDay end = const TimeOfDay(hour: 21, minute: 0);
  TimeOfDay bedtime = const TimeOfDay(hour: 22, minute: 0);
  int dailyMinutes = 120;
  bool restMode = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  TimeOfDay _parseTime(String? value, TimeOfDay fallback) {
    if (value == null) return fallback;
    final parts = value.split(':');
    if (parts.length != 2) return fallback;
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? fallback.hour,
      minute: int.tryParse(parts[1]) ?? fallback.minute,
    );
  }

  String _timeValue(TimeOfDay value) =>
      value.hour.toString().padLeft(2, '0') +
      ':' +
      value.minute.toString().padLeft(2, '0');

  Future<void> _loadSettings() async {
    final savedStart = await store.getString('parent_start_time');
    final savedEnd = await store.getString('parent_end_time');
    final savedBedtime = await store.getString('parent_bedtime');
    final savedMinutes = await store.getInt('parent_daily_minutes') ?? 120;
    final savedRest = await store.getBool('rest_mode') ?? false;
    if (!mounted) return;
    setState(() {
      start = _parseTime(savedStart, start);
      end = _parseTime(savedEnd, end);
      bedtime = _parseTime(savedBedtime, bedtime);
      dailyMinutes = savedMinutes;
      restMode = savedRest;
    });
  }

  Future<void> _pickTime(
    TimeOfDay current,
    ValueChanged<TimeOfDay> onSelected,
  ) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: current,
    );
    if (selected != null && mounted) {
      setState(() => onSelected(selected));
    }
  }

  Future<void> _saveSettings() async {
    await store.setString('parent_start_time', _timeValue(start));
    await store.setString('parent_end_time', _timeValue(end));
    await store.setString('parent_bedtime', _timeValue(bedtime));
    await store.setInt('parent_daily_minutes', dailyMinutes);
    await store.setBool('rest_mode', restMode);
    await addItem('alerts', 'تم تحديث إعدادات التحكم الأبوي ووقت الاستخدام');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ إعدادات التحكم الأبوي')),
    );
  }

  Widget _timeCard(
    String title,
    TimeOfDay value,
    ValueChanged<TimeOfDay> onSelected,
  ) =>
      Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          title: Text(title),
          trailing: Text(
            value.format(context),
            style: const TextStyle(color: teal, fontWeight: FontWeight.bold),
          ),
          onTap: () => _pickTime(value, onSelected),
        ),
      );

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('التحكم الأبوي')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'إعدادات العائلة ووقت الاستخدام',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _timeCard('بداية الوقت المتفق عليه', start, (v) => start = v),
              _timeCard('نهاية الوقت المتفق عليه', end, (v) => end = v),
              _timeCard('وقت النوم المتفق عليه', bedtime, (v) => bedtime = v),
              Card(
                color: Colors.white,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الحد اليومي المتفق عليه: $dailyMinutes دقيقة',
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Slider(
                        value: dailyMinutes.toDouble(),
                        min: 30,
                        max: 360,
                        divisions: 22,
                        activeColor: teal,
                        label: '$dailyMinutes دقيقة',
                        onChanged: (v) =>
                            setState(() => dailyMinutes = v.round()),
                      ),
                    ],
                  ),
                ),
              ),
              Card(
                color: Colors.white,
                elevation: 0,
                child: SwitchListTile(
                  value: restMode,
                  onChanged: (v) => setState(() => restMode = v),
                  activeThumbColor: teal,
                  title: const Text('تفعيل وضع الراحة'),
                  subtitle: const Text(
                    'يظهر اتفاق الراحة في وضع الطفل على هذا الجهاز',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save_rounded),
                label: const Text('حفظ إعدادات التحكم'),
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  padding: const EdgeInsets.all(15),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'هذه إعدادات واتفاقات داخل التطبيق فقط. لا تقفل تطبيقات الهاتف '
                'ولا تراقب استخدامها تلقائياً. مزامنتها مع جهاز آخر تحتاج '
                'ربطاً آمناً لاحقاً.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.blueGrey, fontSize: 12),
              ),
            ],
          ),
        ),
      );
}

class ChildHomeScreen extends StatefulWidget {
  const ChildHomeScreen({super.key});
  @override
  State<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends State<ChildHomeScreen> {
  bool restMode = false;

  @override
  void initState() {
    super.initState();
    _loadRestMode();
  }

  Future<void> _loadRestMode() async {
    final value = await store.getBool('rest_mode') ?? false;
    if (!mounted) return;
    setState(() => restMode = value);
  }

  Future<void> _record(String key, String label, {String? details}) async {
    String? extra = details;
    if (details == null) {
      final controller = TextEditingController();
      extra = await showDialog<String>(
        context: context,
        builder: (ctx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(label),
            content: TextField(controller: controller, maxLines: 2, decoration: const InputDecoration(hintText: 'رسالة اختيارية')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('إرسال')),
            ],
          ),
        ),
      );
      controller.dispose();
    }
    if (!mounted || extra == null) return;
    final entry = '${DateTime.now().toLocal()} • $label${extra.isEmpty ? '' : ': $extra'}';
    await addItem(key, entry);
    await addItem('alerts', entry);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label تم تسجيله على هذا الجهاز')));
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('مساحة الطفل')),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(22)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.shield_rounded, color: Colors.white, size: 34),
                SizedBox(height: 10),
                Text('أهلاً بك', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('تقدر تطمئن عائلتك أو تطلب المساعدة. السجلات هنا محلية على هذا الجهاز.', style: TextStyle(color: Colors.white70, height: 1.5)),
              ]),
            ),
            const SizedBox(height: 14),
            Card(
              color: restMode ? const Color(0xFFE8F1EC) : Colors.white,
              elevation: 0,
              child: ListTile(
                leading: Icon(restMode ? Icons.nightlight_round : Icons.wb_sunny_outlined, color: teal),
                title: Text(restMode ? 'وضع الراحة مفعّل' : 'الوضع العائلي طبيعي', style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
                subtitle: Text(restMode ? 'اتفاق عائلي مسجل على هذا الجهاز' : 'لا يوجد وضع راحة مفعّل حالياً'),
              ),
            ),
            _FeatureTile(icon: Icons.check_circle_rounded, title: 'أنا بخير', subtitle: 'سجّل رسالة اطمئنان للعائلة', onTap: () => _record('checkins', 'أنا بخير')),
            _FeatureTile(icon: Icons.directions_walk_rounded, title: 'وصلت بسلام', subtitle: 'سجّل وصولك إلى المكان', onTap: () => _record('checkins', 'وصلت بسلام')),
            _FeatureTile(icon: Icons.sos_rounded, title: 'طلب مساعدة SOS', subtitle: 'سجّل طلب مساعدة واضحاً', onTap: () => _record('sos', 'طلب استغاثة')),
            _FeatureTile(icon: Icons.chat_outlined, title: 'رسالة للعائلة', subtitle: 'اكتب رسالة تظهر في سجل العائلة على هذا الجهاز', onTap: () => _record('messages', 'رسالة من مساحة الطفل')),
            _FeatureTile(icon: Icons.event_note_rounded, title: 'مواعيد العائلة', subtitle: 'عرض المواعيد المحفوظة', onTap: () async {
              final items = await readItems('calendar');
              if (!context.mounted) return;
              await showDialog<void>(context: context, builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(title: const Text('التقويم العائلي'), content: Text(items.isEmpty ? 'لا توجد مواعيد.' : items.join('\n\n')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق'))])));
            }),
            const SizedBox(height: 12),
            const Text('ملاحظة: هذه الإجراءات لا ترسل إشعارات إلى جهاز آخر بعد؛ يلزم إكمال الربط الآمن بين الأجهزة.', textAlign: TextAlign.center, style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
          ]),
        ),
      );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.title, required this.subtitle, this.onTap, this.enabled = true});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        child: ListTile(
          enabled: enabled,
          onTap: enabled ? onTap : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          leading: CircleAvatar(backgroundColor: teal.withValues(alpha: .11), child: Icon(icon, color: enabled ? teal : Colors.blueGrey)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
          subtitle: Text(subtitle),
          trailing: enabled ? const Icon(Icons.chevron_left_rounded, color: teal) : const Text('لاحقاً', style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
        ),
      );
}
).hasMatch(values[1])) {
      error = 'استخدم من 4 إلى 8 أرقام';
    } else if (values[1] != values[2]) {
      error = 'تأكيد الرمز غير مطابق';
    }
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    await store.setString('parent_pin', values[1]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تغيير الرمز')));
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('لوحة الوالد'), actions: [IconButton(onPressed: _changePin, icon: const Icon(Icons.lock_reset_rounded), tooltip: 'تغيير الرمز')]),
          body: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(22)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('ملخص العائلة', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(children: [
                      _Stat(label: 'اطمئنان', value: '$checkIns'),
                      _Stat(label: 'تنبيهات', value: '$alerts'),
                      _Stat(label: 'رسائل', value: '$messages'),
                    ]),
                    const SizedBox(height: 8),
                    const Text('الأرقام تخص السجلات المحفوظة محلياً على هذا الجهاز.', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ]),
                ),
                const SizedBox(height: 14),
                Card(
                  color: Colors.white,
                  elevation: 0,
                  child: SwitchListTile(
                    value: restMode,
                    onChanged: _setRestMode,
                    secondary: const CircleAvatar(backgroundColor: Color(0x1F167C70), child: Icon(Icons.nightlight_round, color: teal)),
                    title: const Text('التحكم العائلي: وضع الراحة', style: TextStyle(fontWeight: FontWeight.bold, color: ink)),
                    subtitle: const Text('حالة محلية تظهر في مساحة الطفل على هذا الجهاز فقط'),
                    activeColor: teal,
                  ),
                ),
                _FeatureTile(icon: Icons.rule_rounded, title: 'قواعد العائلة', subtitle: 'إضافة اتفاقات واضحة ومراجعتها', onTap: () => _add('family_rules', 'إضافة قاعدة عائلية')),
                _FeatureTile(icon: Icons.rule_folder_outlined, title: 'عرض قواعد العائلة', subtitle: 'مراجعة القواعد المسجلة', onTap: () => _showList('family_rules', 'قواعد العائلة')),
                _FeatureTile(icon: Icons.schedule_rounded, title: 'التحكم الأبوي ووقت الشاشة', subtitle: 'تحديد أوقات الاستخدام والنوم والراحة', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ParentControlSettingsScreen()))),
                _FeatureTile(icon: Icons.sos_rounded, title: 'طلبات الاستغاثة', subtitle: 'مراجعة طلبات المساعدة المسجلة', onTap: () => _showList('sos', 'طلبات الاستغاثة')),
                _FeatureTile(icon: Icons.notifications_active_outlined, title: 'مركز التنبيهات', subtitle: 'عرض آخر الأنشطة والتنبيهات', onTap: () => _showList('alerts', 'مركز التنبيهات')),
                _FeatureTile(icon: Icons.event_available_rounded, title: 'التقويم العائلي', subtitle: 'إضافة موعد أو نشاط عائلي', onTap: () => _add('calendar', 'موعد عائلي')),
                _FeatureTile(icon: Icons.stars_rounded, title: 'المكافآت والإنجازات', subtitle: 'إضافة هدف أو مكافأة تشجيعية', onTap: () => _add('rewards', 'إضافة مكافأة أو هدف')),
                _FeatureTile(icon: Icons.contact_phone_outlined, title: 'بطاقة الطوارئ', subtitle: 'حفظ أرقام التواصل ومعلومات المساعدة', onTap: () => _add('emergency', 'إضافة معلومات الطوارئ')),
                _FeatureTile(icon: Icons.chat_bubble_outline_rounded, title: 'رسائل العائلة', subtitle: 'قراءة الرسائل المحفوظة على هذا الجهاز', onTap: () => _showList('messages', 'رسائل العائلة')),
                _FeatureTile(icon: Icons.check_circle_outline_rounded, title: 'وصلت بسلام / أنا بخير', subtitle: 'متابعة تسجيلات الاطمئنان', onTap: () => _showList('checkins', 'تسجيلات الاطمئنان')),
                _FeatureTile(icon: Icons.map_outlined, title: 'مشاركة الموقع الحية', subtitle: 'مؤجلة: تحتاج موافقة وصلاحيات وربطاً آمناً بين الأجهزة', enabled: false),
                _FeatureTile(icon: Icons.devices_rounded, title: 'ربط جهاز الوالد والطفل', subtitle: 'مؤجل: يحتاج خادماً وحسابات وربطاً موثقاً', enabled: false),
                _FeatureTile(icon: Icons.privacy_tip_outlined, title: 'الخصوصية والشفافية', subtitle: 'لا يوجد تتبع خفي أو تسجيل للموقع والصوت والصور', enabled: false),
              ],
            ),
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Expanded(child: Column(children: [
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
  ]));
}


class ParentControlSettingsScreen extends StatefulWidget {
  const ParentControlSettingsScreen({super.key});
  @override
  State<ParentControlSettingsScreen> createState() => _ParentControlSettingsScreenState();
}

class _ParentControlSettingsScreenState extends State<ParentControlSettingsScreen> {
  TimeOfDay start = const TimeOfDay(hour: 16, minute: 0);
  TimeOfDay end = const TimeOfDay(hour: 21, minute: 0);
  TimeOfDay bedtime = const TimeOfDay(hour: 22, minute: 0);
  int dailyMinutes = 120;
  bool restMode = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  TimeOfDay _parseTime(String? value, TimeOfDay fallback) {
    if (value == null) return fallback;
    final parts = value.split(':');
    if (parts.length != 2) return fallback;
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? fallback.hour,
      minute: int.tryParse(parts[1]) ?? fallback.minute,
    );
  }

  String _timeValue(TimeOfDay value) =>
      value.hour.toString().padLeft(2, '0') +
      ':' +
      value.minute.toString().padLeft(2, '0');

  Future<void> _loadSettings() async {
    final savedStart = await store.getString('parent_start_time');
    final savedEnd = await store.getString('parent_end_time');
    final savedBedtime = await store.getString('parent_bedtime');
    final savedMinutes = await store.getInt('parent_daily_minutes') ?? 120;
    final savedRest = await store.getBool('rest_mode') ?? false;
    if (!mounted) return;
    setState(() {
      start = _parseTime(savedStart, start);
      end = _parseTime(savedEnd, end);
      bedtime = _parseTime(savedBedtime, bedtime);
      dailyMinutes = savedMinutes;
      restMode = savedRest;
    });
  }

  Future<void> _pickTime(
    TimeOfDay current,
    ValueChanged<TimeOfDay> onSelected,
  ) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: current,
    );
    if (selected != null && mounted) {
      setState(() => onSelected(selected));
    }
  }

  Future<void> _saveSettings() async {
    await store.setString('parent_start_time', _timeValue(start));
    await store.setString('parent_end_time', _timeValue(end));
    await store.setString('parent_bedtime', _timeValue(bedtime));
    await store.setInt('parent_daily_minutes', dailyMinutes);
    await store.setBool('rest_mode', restMode);
    await addItem('alerts', 'تم تحديث إعدادات التحكم الأبوي ووقت الاستخدام');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ إعدادات التحكم الأبوي')),
    );
  }

  Widget _timeCard(
    String title,
    TimeOfDay value,
    ValueChanged<TimeOfDay> onSelected,
  ) =>
      Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          title: Text(title),
          trailing: Text(
            value.format(context),
            style: const TextStyle(color: teal, fontWeight: FontWeight.bold),
          ),
          onTap: () => _pickTime(value, onSelected),
        ),
      );

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('التحكم الأبوي')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'إعدادات العائلة ووقت الاستخدام',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _timeCard('بداية الوقت المتفق عليه', start, (v) => start = v),
              _timeCard('نهاية الوقت المتفق عليه', end, (v) => end = v),
              _timeCard('وقت النوم المتفق عليه', bedtime, (v) => bedtime = v),
              Card(
                color: Colors.white,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الحد اليومي المتفق عليه: $dailyMinutes دقيقة',
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Slider(
                        value: dailyMinutes.toDouble(),
                        min: 30,
                        max: 360,
                        divisions: 22,
                        activeColor: teal,
                        label: '$dailyMinutes دقيقة',
                        onChanged: (v) =>
                            setState(() => dailyMinutes = v.round()),
                      ),
                    ],
                  ),
                ),
              ),
              Card(
                color: Colors.white,
                elevation: 0,
                child: SwitchListTile(
                  value: restMode,
                  onChanged: (v) => setState(() => restMode = v),
                  activeColor: teal,
                  title: const Text('تفعيل وضع الراحة'),
                  subtitle: const Text(
                    'يظهر اتفاق الراحة في وضع الطفل على هذا الجهاز',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save_rounded),
                label: const Text('حفظ إعدادات التحكم'),
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  padding: const EdgeInsets.all(15),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'هذه إعدادات واتفاقات داخل التطبيق فقط. لا تقفل تطبيقات الهاتف '
                'ولا تراقب استخدامها تلقائياً. مزامنتها مع جهاز آخر تحتاج '
                'ربطاً آمناً لاحقاً.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.blueGrey, fontSize: 12),
              ),
            ],
          ),
        ),
      );
}

class ChildHomeScreen extends StatefulWidget {
  const ChildHomeScreen({super.key});
  @override
  State<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends State<ChildHomeScreen> {
  bool restMode = false;

  @override
  void initState() {
    super.initState();
    _loadRestMode();
  }

  Future<void> _loadRestMode() async {
    final value = await store.getBool('rest_mode') ?? false;
    if (!mounted) return;
    setState(() => restMode = value);
  }

  Future<void> _record(String key, String label, {String? details}) async {
    String? extra = details;
    if (details == null) {
      final controller = TextEditingController();
      extra = await showDialog<String>(
        context: context,
        builder: (ctx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(label),
            content: TextField(controller: controller, maxLines: 2, decoration: const InputDecoration(hintText: 'رسالة اختيارية')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('إرسال')),
            ],
          ),
        ),
      );
      controller.dispose();
    }
    if (!mounted || extra == null) return;
    final entry = '${DateTime.now().toLocal()} • $label${extra.isEmpty ? '' : ': $extra'}';
    await addItem(key, entry);
    await addItem('alerts', entry);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label تم تسجيله على هذا الجهاز')));
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('مساحة الطفل')),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(22)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.shield_rounded, color: Colors.white, size: 34),
                SizedBox(height: 10),
                Text('أهلاً بك', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('تقدر تطمئن عائلتك أو تطلب المساعدة. السجلات هنا محلية على هذا الجهاز.', style: TextStyle(color: Colors.white70, height: 1.5)),
              ]),
            ),
            const SizedBox(height: 14),
            Card(
              color: restMode ? const Color(0xFFE8F1EC) : Colors.white,
              elevation: 0,
              child: ListTile(
                leading: Icon(restMode ? Icons.nightlight_round : Icons.wb_sunny_outlined, color: teal),
                title: Text(restMode ? 'وضع الراحة مفعّل' : 'الوضع العائلي طبيعي', style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
                subtitle: Text(restMode ? 'اتفاق عائلي مسجل على هذا الجهاز' : 'لا يوجد وضع راحة مفعّل حالياً'),
              ),
            ),
            _FeatureTile(icon: Icons.check_circle_rounded, title: 'أنا بخير', subtitle: 'سجّل رسالة اطمئنان للعائلة', onTap: () => _record('checkins', 'أنا بخير')),
            _FeatureTile(icon: Icons.directions_walk_rounded, title: 'وصلت بسلام', subtitle: 'سجّل وصولك إلى المكان', onTap: () => _record('checkins', 'وصلت بسلام')),
            _FeatureTile(icon: Icons.sos_rounded, title: 'طلب مساعدة SOS', subtitle: 'سجّل طلب مساعدة واضحاً', onTap: () => _record('sos', 'طلب استغاثة')),
            _FeatureTile(icon: Icons.chat_outlined, title: 'رسالة للعائلة', subtitle: 'اكتب رسالة تظهر في سجل العائلة على هذا الجهاز', onTap: () => _record('messages', 'رسالة من مساحة الطفل')),
            _FeatureTile(icon: Icons.event_note_rounded, title: 'مواعيد العائلة', subtitle: 'عرض المواعيد المحفوظة', onTap: () async {
              final items = await readItems('calendar');
              if (!mounted) return;
              await showDialog<void>(context: context, builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(title: const Text('التقويم العائلي'), content: Text(items.isEmpty ? 'لا توجد مواعيد.' : items.join('\n\n')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق'))])));
            }),
            const SizedBox(height: 12),
            const Text('ملاحظة: هذه الإجراءات لا ترسل إشعارات إلى جهاز آخر بعد؛ يلزم إكمال الربط الآمن بين الأجهزة.', textAlign: TextAlign.center, style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
          ]),
        ),
      );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.title, required this.subtitle, this.onTap, this.enabled = true});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        child: ListTile(
          enabled: enabled,
          onTap: enabled ? onTap : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          leading: CircleAvatar(backgroundColor: teal.withValues(alpha: .11), child: Icon(icon, color: enabled ? teal : Colors.blueGrey)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
          subtitle: Text(subtitle),
          trailing: enabled ? const Icon(Icons.chevron_left_rounded, color: teal) : const Text('لاحقاً', style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
        ),
      );
}
