import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/subscription_service.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _profile;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ProfileService.instance.getProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _editProfile() async {
    final profile = _profile;
    if (profile == null || _isSaving) return;

    final nameController = TextEditingController(
      text: profile['name'] as String? ?? '',
    );
    final photoController = TextEditingController(
      text: profile['photo_url'] as String? ?? '',
    );
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              maxLength: 100,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: photoController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL foto profil',
                hintText: 'https://...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan perubahan'),
          ),
        ],
      ),
    );
    if (shouldSave != true || !mounted) {
      nameController.dispose();
      photoController.dispose();
      return;
    }

    setState(() => _isSaving = true);
    try {
      final updated = await ProfileService.instance.updateProfile(
        name: nameController.text.trim(),
        updatePhotoUrl: true,
        photoUrl: photoController.text.trim().isEmpty
            ? null
            : photoController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _profile = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui.')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      nameController.dispose();
      photoController.dispose();
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _openSubscriptionCheckout() async {
    try {
      final checkout = await SubscriptionService.instance.getCheckout();
      final link = checkout['whatsapp_url'];
      if (link is! String) {
        throw const ApiException('Tautan WhatsApp tidak tersedia.');
      }

      final opened = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw const ApiException('Tidak dapat membuka WhatsApp.');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kirim bukti pembayaran di WhatsApp. Premium aktif setelah diverifikasi.',
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  void _showPasswordNotReady() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur ubah kata sandi belum tersedia di backend.'),
      ),
    );
  }

  void _logout() {
    AuthService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Widget _buildAvatar(String name, String? photoUrl) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final fallback = CircleAvatar(
      radius: 38,
      backgroundColor: const Color(0xFFE6EFEA),
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: const TextStyle(
          color: Color(0xFF0B6E55),
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    if (photoUrl == null || photoUrl.isEmpty) return fallback;
    return ClipOval(
      child: Image.network(
        photoUrl,
        width: 76,
        height: 76,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 700;
    final profile = _profile;
    final name = profile?['name'] as String? ?? 'Pengguna';
    final email = profile?['email'] as String? ?? '';
    final photoUrl = profile?['photo_url'] as String?;
    final isPremium = profile?['plan'] == 'premium';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profil',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 48 : 20,
          vertical: 32,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: _isLoading
                ? const CircularProgressIndicator()
                : profile == null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Profil tidak dapat dimuat.'),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () {
                          setState(() => _isLoading = true);
                          _loadProfile();
                        },
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE7ECE8)),
                        ),
                        child: Row(
                          children: [
                            _buildAvatar(name, photoUrl),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    email,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _isSaving ? null : _editProfile,
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(
                                _isSaving ? 'Menyimpan...' : 'Edit profil',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE7ECE8)),
                        ),
                        child: Column(
                          children: [
                            _ProfileField(
                              icon: Icons.person_outline,
                              label: 'Nama',
                              value: name,
                            ),
                            const Divider(height: 1, indent: 72),
                            const ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 6,
                              ),
                              leading: Icon(Icons.lock_outline),
                              title: Text(
                                'Kata sandi',
                                style: TextStyle(
                                  color: Color(0xFF7A857E),
                                  fontSize: 12,
                                ),
                              ),
                              subtitle: Text(
                                '••••••••',
                                style: TextStyle(
                                  color: Color(0xFF18372F),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Divider(height: 1, indent: 72),
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 6,
                              ),
                              leading: const Icon(Icons.lock_reset),
                              title: const Text(
                                'Ubah kata sandi',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: _showPasswordNotReady,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF173E34), Color(0xFF24634F)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isPremium
                                  ? Icons.workspace_premium
                                  : Icons.diamond_outlined,
                              color: const Color(0xFFF1C96B),
                              size: 32,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isPremium
                                        ? 'Paket Premium aktif'
                                        : 'Paket Gratis',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isPremium
                                        ? 'Matriks 2x2 dan 3x3 tersedia'
                                        : 'Matriks 2x2 tersedia',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.68,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!isPremium)
                              FilledButton(
                                onPressed: _openSubscriptionCheckout,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFF1C96B),
                                  foregroundColor: const Color(0xFF4A3900),
                                ),
                                child: const Text('Berlangganan'),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _logout,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            foregroundColor: const Color(0xFFB54A45),
                            side: const BorderSide(color: Color(0xFFF0D2D0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.logout),
                          label: const Text('Keluar'),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: Icon(icon),
      title: Text(
        label,
        style: const TextStyle(color: Color(0xFF7A857E), fontSize: 12),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          color: Color(0xFF18372F),
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
