import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'login_page.dart';
import 'profile_page.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/subscription_service.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, this.isPremium = false});

  final bool isPremium;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  int _size = 2;
  int _selectedNav = 0;
  bool _isPremium = false;
  List<TextEditingController> _controllers = [];
  double? _result;

  @override
  void initState() {
    super.initState();
    _isPremium =
        widget.isPremium ||
        AuthService.instance.currentUser?['plan'] == 'premium';
    _buildControllers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSubscriptionStatus();
    });
  }

  Future<void> _loadSubscriptionStatus() async {
    try {
      final status = await SubscriptionService.instance.getStatus();
      if (!mounted) return;
      setState(() => _isPremium = status['plan'] == 'premium');
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _openCheckout() async {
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
      if (!opened) {
        throw const ApiException('Tidak dapat membuka WhatsApp.');
      }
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

  void _logout() {
    AuthService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  void _buildControllers() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    _controllers = List.generate(
      _size * _size,
      (_) => TextEditingController(text: '0'),
    );
    _result = null;
  }

  void _changeSize(int size) {
    if (size == 3 && !_isPremium) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _PremiumSheet(
          onSubscribe: () {
            Navigator.pop(context);
            _openCheckout();
          },
        ),
      );
      return;
    }
    setState(() {
      _size = size;
      _buildControllers();
    });
  }

  void _calculate() {
    final values = <double>[];
    for (final controller in _controllers) {
      final value = double.tryParse(controller.text.trim());
      if (value == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua elemen harus berupa angka.')),
        );
        return;
      }
      values.add(value);
    }

    setState(() {
      if (_size == 2) {
        _result = values[0] * values[3] - values[1] * values[2];
      } else {
        _result =
            values[0] * (values[4] * values[8] - values[5] * values[7]) -
            values[1] * (values[3] * values[8] - values[5] * values[6]) +
            values[2] * (values[3] * values[7] - values[4] * values[6]);
      }
    });
  }

  void _clear() {
    setState(() {
      for (final controller in _controllers) {
        controller.text = '0';
      }
      _result = null;
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.grid_4x4_rounded, color: Color(0xFF0B6E55)),
            SizedBox(width: 9),
            Text(
              'DetMatrix',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF18372F),
              ),
            ),
          ],
        ),
        actions: [
          if (_isPremium)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3CC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.workspace_premium,
                    size: 17,
                    color: Color(0xFFA56C00),
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Premium',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          IconButton(
            tooltip: 'Profil',
            onPressed: () async {
              await Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
              if (!mounted) return;
              _loadSubscriptionStatus();
            },
            icon: const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFE6EFEA),
              child: Text(
                'AN',
                style: TextStyle(
                  color: Color(0xFF0B6E55),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: isWide ? null : _buildDrawer(),
      body: Row(
        children: [
          if (isWide) SizedBox(width: 240, child: _buildDrawer()),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 20,
                vertical: isWide ? 34 : 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kalkulator Determinan',
                        style: TextStyle(
                          fontSize: 30,
                          letterSpacing: -1,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF18372F),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Masukkan nilai matriks, lalu hitung dengan ekspansi kofaktor.',
                        style: TextStyle(color: Color(0xFF7A857E)),
                      ),
                      const SizedBox(height: 28),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stack = constraints.maxWidth < 720;
                          final matrixCard = _MatrixCard(
                            size: _size,
                            controllers: _controllers,
                            onClear: _clear,
                            onCalculate: _calculate,
                          );
                          final resultCard = _ResultCard(
                            size: _size,
                            result: _result,
                            isPremium: _isPremium,
                            onSubscribe: () => _changeSize(3),
                          );
                          if (stack) {
                            return Column(
                              children: [
                                matrixCard,
                                const SizedBox(height: 16),
                                resultCard,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: matrixCard),
                              const SizedBox(width: 16),
                              Expanded(flex: 2, child: resultCard),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFE8ECE9))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                'Ukuran matriks',
                style: TextStyle(
                  color: Color(0xFF7A857E),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              _NavTile(
                icon: Icons.grid_view_rounded,
                label: 'Matriks 2x2',
                selected: _size == 2,
                onTap: () => _changeSize(2),
              ),
              const SizedBox(height: 6),
              _NavTile(
                icon: Icons.grid_3x3_rounded,
                label: 'Matriks 3x3',
                selected: _size == 3,
                locked: !_isPremium,
                onTap: () => _changeSize(3),
              ),
              const Spacer(),
              _NavTile(
                icon: Icons.person_outline,
                label: 'Profil',
                selected: _selectedNav == 1,
                onTap: () async {
                  setState(() => _selectedNav = 1);
                  await Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                  if (!mounted) return;
                  setState(() => _selectedNav = 0);
                  _loadSubscriptionStatus();
                },
              ),
              const SizedBox(height: 6),
              _NavTile(icon: Icons.logout, label: 'Keluar', onTap: _logout),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    this.selected = false,
    this.locked = false,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF3EF) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 19,
              color: selected
                  ? const Color(0xFF0B6E55)
                  : const Color(0xFF738078),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? const Color(0xFF0B6E55)
                      : const Color(0xFF4E5B54),
                ),
              ),
            ),
            if (locked)
              const Icon(
                Icons.lock_outline,
                size: 16,
                color: Color(0xFFA5ACA8),
              ),
          ],
        ),
      ),
    );
  }
}

class _MatrixCard extends StatelessWidget {
  const _MatrixCard({
    required this.size,
    required this.controllers,
    required this.onClear,
    required this.onCalculate,
  });

  final int size;
  final List<TextEditingController> controllers;
  final VoidCallback onClear;
  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) {
    final fieldSize = size == 2 ? 92.0 : 82.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7ECE8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Matriks $size x $size',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 24),
          Center(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(
                size * size,
                (index) => SizedBox(
                  width: fieldSize,
                  child: TextField(
                    controller: controllers[index],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 15,
                      ),
                      hintText: '0',
                      fillColor: const Color(0xFFF7F9F7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onClear,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Hapus'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onCalculate,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.calculate_outlined, size: 18),
                  label: const Text('Hitung'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.size,
    required this.result,
    required this.isPremium,
    required this.onSubscribe,
  });

  final int size;
  final double? result;
  final bool isPremium;
  final VoidCallback onSubscribe;

  String _format(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF173E34),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hasil',
            style: TextStyle(color: Color(0xFFBED1C9), fontSize: 13),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 94,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              result == null ? '-' : _format(result!),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 38,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Determinan matriks $size x $size',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 13,
            ),
          ),
          if (size == 2 && !isPremium) ...[
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Butuh matriks 3x3?',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Berlangganan untuk membuka fitur premium.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.62),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onSubscribe,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF76A392)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Lihat paket'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PremiumSheet extends StatelessWidget {
  const _PremiumSheet({required this.onSubscribe});

  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDE4DF),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 22),
            const CircleAvatar(
              radius: 30,
              backgroundColor: Color(0xFFFFF2C9),
              child: Icon(
                Icons.workspace_premium,
                color: Color(0xFFA56C00),
                size: 34,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Buka Matriks 3x3',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Premium Rp100.000 untuk 2 bulan. Kirim bukti pembayaran melalui WhatsApp.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF7A857E)),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: onSubscribe,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Aktifkan Premium'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
