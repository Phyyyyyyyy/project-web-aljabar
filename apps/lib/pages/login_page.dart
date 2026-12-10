import 'package:material_ui/material_ui.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import 'calculator_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

enum _AuthMode { login, register, forgot }

class _LoginPageState extends State<LoginPage> {
  _AuthMode _mode = _AuthMode.login;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _submit() async {
    if (_isSubmitting) return;

    if (_mode == _AuthMode.forgot) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fitur lupa kata sandi belum tersedia di backend.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      if (_mode == _AuthMode.register) {
        await AuthService.instance.register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (!mounted) return;
        setState(() => _mode = _AuthMode.login);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Akun berhasil dibuat. Silakan masuk.')),
        );
      } else {
        await AuthService.instance.login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const CalculatorPage()),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      body: Row(
        children: [
          if (isWide)
            Expanded(
              flex: 11,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF073E32), Color(0xFF0B6E55)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -90,
                      top: -60,
                      child: Container(
                        width: 300,
                        height: 300,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(64, 48, 64, 48),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.grid_4x4_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'DetMatrix',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          const Text(
                            'Hitung determinan\nlebih cepat.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 52,
                              height: 1.05,
                              letterSpacing: -2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'Alat sederhana untuk matriks 2x2 dan 3x3\nmenggunakan metode ekspansi kofaktor.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 17,
                              height: 1.5,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              _FeatureChip(
                                icon: Icons.calculate_outlined,
                                label: 'Akurat',
                              ),
                              const SizedBox(width: 10),
                              _FeatureChip(
                                icon: Icons.bolt_rounded,
                                label: 'Cepat',
                              ),
                              const SizedBox(width: 10),
                              _FeatureChip(
                                icon: Icons.lock_outline,
                                label: 'Privat',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            flex: isWide ? 9 : 20,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isWide) ...[
                        const Row(
                          children: [
                            Icon(
                              Icons.grid_4x4_rounded,
                              color: Color(0xFF0B6E55),
                              size: 30,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'DetMatrix',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 56),
                      ],
                      Text(
                        _mode == _AuthMode.login
                            ? 'Selamat datang'
                            : _mode == _AuthMode.register
                            ? 'Buat akun baru'
                            : 'Pulihkan akun',
                        style: const TextStyle(
                          fontSize: 34,
                          height: 1.1,
                          letterSpacing: -1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _mode == _AuthMode.login
                            ? 'Masuk untuk melanjutkan ke kalkulator.'
                            : _mode == _AuthMode.register
                            ? 'Daftar dan mulai menghitung determinan.'
                            : 'Masukkan email untuk menerima tautan pemulihan.',
                        style: const TextStyle(
                          color: Color(0xFF7A857E),
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (_mode == _AuthMode.register) ...[
                        const Text('Nama lengkap'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            hintText: 'Nama Anda',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],
                      const Text('Email'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'nama@email.com',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                      ),
                      if (_mode != _AuthMode.forgot) ...[
                        const SizedBox(height: 18),
                        const Text('Kata sandi'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'Minimal 8 karakter',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (_mode == _AuthMode.login) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () =>
                                setState(() => _mode = _AuthMode.forgot),
                            child: const Text('Lupa kata sandi?'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: _isSubmitting ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0B6E55),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _mode == _AuthMode.login
                                      ? 'Masuk'
                                      : _mode == _AuthMode.register
                                      ? 'Buat akun'
                                      : 'Kirim tautan pemulihan',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: TextButton(
                          onPressed: () => setState(
                            () => _mode = _mode == _AuthMode.register
                                ? _AuthMode.login
                                : _AuthMode.register,
                          ),
                          child: Text(
                            _mode == _AuthMode.register
                                ? 'Sudah punya akun? Masuk'
                                : 'Belum punya akun? Daftar',
                          ),
                        ),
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
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
