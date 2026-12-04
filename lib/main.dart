import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    runApp(const MaterialApp(home: Scaffold(body: Center(child: Text(
      'Supabase keys are not configured. Add GitHub Actions secrets first.',
      textAlign: TextAlign.center,
    )))));
    return;
  }
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const RijalApp());
}

final supabase = Supabase.instance.client;

class RijalApp extends StatelessWidget {
  const RijalApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'رجال الفجر پرو',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff176b55)), useMaterial3: true),
    home: supabase.auth.currentSession == null ? const AuthPage() : const HomePage(),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool signup = false, busy = false;
  String? message;
  Future<void> submit() async {
    setState(() { busy = true; message = null; });
    try {
      if (signup) {
        await supabase.auth.signUp(email: email.text.trim(), password: password.text);
      } else {
        await supabase.auth.signInWithPassword(email: email.text.trim(), password: password.text);
      }
      if (!mounted) return;
      if (supabase.auth.currentSession != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
      } else {
        setState(() => message = 'اپنی ای میل verify کریں، پھر لاگ اِن کریں۔');
      }
    } catch (e) { if (mounted) setState(() => message = 'خرابی: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('رجال الفجر پرو')),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      const Icon(Icons.directions_walk, size: 72, color: Color(0xff176b55)),
      Text(signup ? 'نیا اکاؤنٹ بنائیں' : 'لاگ اِن کریں', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'ای میل')),
      TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'پاس ورڈ')),
      if (message != null) Text(message!),
      const SizedBox(height: 16),
      FilledButton(onPressed: busy ? null : submit, child: Text(busy ? 'انتظار کریں...' : (signup ? 'رجسٹر کریں' : 'لاگ اِن'))),
      TextButton(onPressed: () => setState(() { signup = !signup; message = null; }), child: Text(signup ? 'لاگ اِن' : 'نیا اکاؤنٹ بنائیں')),
    ]),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  final prayers = const ['فجر', 'ظہر', 'عصر', 'مغرب', 'عشاء'];
  bool busy = false;
  String? message;

  Future<void> submitPhoto(String prayer) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    setState(() { busy = true; message = null; });
    try {
      // Camera only. No gallery selection is exposed.
      final photo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 75);
      if (photo == null) return;
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final ext = photo.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      final storagePath = '${user.id}/$date/${prayer}_${DateTime.now().microsecondsSinceEpoch}.$ext';
      await supabase.storage.from('prayer-evidence').upload(
        storagePath, File(photo.path),
        fileOptions: FileOptions(contentType: ext == 'png' ? 'image/png' : 'image/jpeg'),
      );
      await supabase.from('prayer_submissions').insert({
        'user_id': user.id, 'prayer_name': prayer, 'prayer_date': date,
        'storage_path': storagePath, 'status': 'pending',
      });
      if (mounted) setState(() => message = '$prayer کی تصویر ایڈمن کے جائزے کے لیے جمع ہوگئی۔');
    } catch (e) { if (mounted) setState(() => message = 'جمع نہیں ہو سکی: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AuthPage()), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('رجال الفجر پرو'), actions: [IconButton(onPressed: logout, icon: const Icon(Icons.logout))]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Text('السلام علیکم', style: Theme.of(context).textTheme.headlineSmall),
      const Text('نماز کے لیے نئی تصویر صرف کیمرے سے جمع کروائیں۔'),
      const Card(child: Padding(padding: EdgeInsets.all(12), child: Text('تصویر جمع ہونا نماز یا مسجد میں موجودگی کا خودکار ثبوت نہیں۔ تصویر نجی طور پر محفوظ ہوگی۔'))),
      if (message != null) Text(message!),
      for (final prayer in prayers) Card(child: ListTile(
        leading: const Icon(Icons.camera_alt_outlined),
        title: Text(prayer),
        subtitle: const Text('کیمرے سے نئی تصویر'),
        trailing: FilledButton(onPressed: busy ? null : () => submitPhoto(prayer), child: const Text('تصویر')),
      )),
      const Text('یہ ابتدائی ورژن ہے؛ ایڈمن منظوری، 40 دن کی اہلیت اور انعامی ادائیگی ابھی شامل نہیں۔'),
    ]),
  );
}
