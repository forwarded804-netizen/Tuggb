import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'coco_auth_service.dart';
import 'coco_i18n.dart';

class CocoHomeScreen extends StatefulWidget {
  const CocoHomeScreen({super.key});

  @override
  State<CocoHomeScreen> createState() => _CocoHomeScreenState();
}

class _CocoHomeScreenState extends State<CocoHomeScreen> {
  final _auth = CocoAuthService();
  final _nameCtrl = TextEditingController();
  bool _loadingProfile = true;
  bool _savingName = false;
  String? _role;
  String? _statusMsg;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = _auth.user;
    if (user == null) {
      if (!mounted) return;
      setState(() => _loadingProfile = false);
      return;
    }

    try {
      final row = await Supabase.instance.client
          .from('profiles')
          .select('display_name, role')
          .eq('id', user.id)
          .maybeSingle();

      if (!mounted) return;
      setState(() {
        _nameCtrl.text = (row?['display_name'] as String?) ?? '';
        _role = (row?['role'] as String?) ?? 'user';
        _loadingProfile = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingProfile = false;
        _statusMsg = CocoI18n.of(context).isAr
            ? 'تعذّر جلب الملف الشخصي.'
            : 'Unable to load profile.';
      });
    }
  }

  Future<void> _updateDisplayName() async {
    final user = _auth.user;
    if (user == null || _savingName) return;

    final i18n = CocoI18n.of(context);
    final newName = _nameCtrl.text.trim();
    if (newName.isEmpty) {
      setState(() => _statusMsg = i18n.errRequired);
      return;
    }

    setState(() {
      _savingName = true;
      _statusMsg = null;
    });

    try {
      await Supabase.instance.client
          .from('profiles')
          .update({'display_name': newName})
          .eq('id', user.id);

      if (!mounted) return;
      setState(() {
        _savingName = false;
        _statusMsg = i18n.isAr ? 'تم تحديث الاسم بنجاح.' : 'Display name updated.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _savingName = false;
        _statusMsg = i18n.isAr ? 'تعذّر تحديث الاسم.' : 'Failed to update name.';
      });
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final i18n = CocoI18n.of(context);
    final user = _auth.user;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: Text(i18n.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: i18n.logoutBtn,
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: _loadingProfile
            ? const Center(child: CircularProgressIndicator(color: Colors.black))
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'ID: ${user?.id ?? '-'}',
                      style: const TextStyle(color: Colors.black87, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Account: ${user?.email ?? user?.phone ?? '-'}',
                      style: const TextStyle(color: Colors.black87, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Role: ${_role ?? '-'}',
                      style: const TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _nameCtrl,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        labelText: i18n.isAr ? 'الاسم المعروض' : 'Display name',
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _savingName ? null : _updateDisplayName,
                        child: Text(i18n.isAr ? 'حفظ الاسم' : 'Save name'),
                      ),
                    ),
                    if (_statusMsg != null) ...[
                      const SizedBox(height: 12),
                      Text(_statusMsg!, style: const TextStyle(color: Colors.black)),
                    ],
                    const Spacer(),
                    Center(
                      child: Text(
                        i18n.copyright,
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
