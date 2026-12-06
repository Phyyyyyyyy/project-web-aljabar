import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import '../pages/beranda.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BerandaLogin extends StatefulWidget {
  const BerandaLogin({super.key});

  @override
  State<BerandaLogin> createState() => _BerandaLoginState();
}

class _BerandaLoginState extends State<BerandaLogin> {
  Offset _cardOffset = Offset.zero;
  int _dipilih = 0;
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _katasandiController = TextEditingController();



  void _login() {
    if (_usernameController.text.trim().isEmpty ||
        _katasandiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi username dan password dulu')),
      );
      return;
    }
  
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HalamanBeranda()),
    );
  }
  
  Future<void> _register() async {
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _katasandiController.text;

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi username, email, dan password dulu')),
      );
      return;
    }

    try {
      final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user;
      if (user == null) {
        await FirebaseAuth.instance.signOut();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data akun baru tidak ditemukan')),
        );
        return;
      }

      await user.updateDisplayName(username);
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      _usernameController.clear();
      _emailController.clear();
      _katasandiController.clear();
      setState(() {
        _dipilih = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun berhasil dibuat. Silakan login.')),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pendaftaran gagal: ${error.message ?? error.code}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/pages_login/download (15).jpeg',
              fit: BoxFit.cover,
            ),
          ),
          Center(
            child: Transform.translate(
              offset: _cardOffset,
              child: Container(
                padding: const EdgeInsets.only(right: 10, left: 10, bottom: 10),
                width: 570,
                height: 570,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: AlignmentGeometry.centerRight,
                    colors: [
                      Color.fromARGB(255, 83, 178, 255),
                      Color.fromARGB(255, 255, 117, 117),
                      Color.fromARGB(255, 240, 146, 255),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border(
                    right: BorderSide(color: Color(0xA3FF6E6E), width: 4),
                    bottom: BorderSide(color: Color(0xA3FF6E6E), width: 4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerMove: (event) {
                        if ((event.buttons & kPrimaryMouseButton) != 0) {
                          setState(() {
                            _cardOffset += event.delta;
                          });
                        }
                      },
                      child: Container(
                        height: 48,
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/pages_login/chrome.png',
                              width: 32,
                              height: 32,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Chrome.hehe😛',
                                style: TextStyle(fontFamily: 'PixelifySans'),
                              ),
                            ),
                            Image.asset(
                              'assets/pages_login/d51dfa86-f143-449a-8b43-d362eff13e9a_removalai_preview.png',
                              width: 32,
                              height: 32,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(0xFFFFFFFF),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x66000000),
                            blurRadius: 4,
                            offset: Offset(-4, -4),
                            blurStyle: BlurStyle.inner,
                          ),
                          BoxShadow(
                            color: Color(0x66FFEDB5),
                            blurRadius: 4,
                            offset: Offset(4, 4),
                            blurStyle: BlurStyle.inner,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                _dipilih = 0;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFFFF),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: _dipilih == 0
                                  ? const [
                                    BoxShadow(
                                      color: Color(0xFFA2CCF6),
                                      offset: Offset(-2, -2),
                                      blurRadius: 3,
                                      blurStyle: BlurStyle.inner,
                                    ),
                                  ]
                                : const []
                              ),
                              child: const Text(
                                'Login',
                                style: TextStyle(fontFamily: 'PixelifySans'),
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('|'),
                          SizedBox(width: 10),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _dipilih = 1;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFFFF),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: _dipilih == 1
                                  ? const [
                                    BoxShadow(
                                      color: Color(0xFFA2CCF6),
                                      offset: Offset(-2, -2),
                                      blurRadius: 3,
                                      blurStyle: BlurStyle.inner,
                                    ),
                                  ]
                                : const []
                              ),
                              child: const Text(
                                'Registere',
                                style: TextStyle(fontFamily: 'PixelifySans'),
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('|'),
                          SizedBox(width: 10),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _dipilih = 2;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFFFF),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: _dipilih == 2
                                  ? const [
                                    BoxShadow(
                                      color: Color(0xFFA2CCF6),
                                      offset: Offset(-2, -2),
                                      blurRadius: 3,
                                      blurStyle: BlurStyle.inner,
                                    ),
                                  ]
                                : const []
                              ),
                              child: const Text(
                                'forgot ur acc',
                                style: TextStyle(fontFamily: 'PixelifySans'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                          color: Color(0xFFFFFFFF),
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(10),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66000000),
                              blurRadius: 4,
                              offset: Offset(-4, -4),
                              blurStyle: BlurStyle.inner,
                            ),
                            BoxShadow(
                              color: Color(0x66FFEDB5),
                              blurRadius: 4,
                              offset: Offset(4, 4),
                              blurStyle: BlurStyle.inner,
                            ),
                          ],
                        ),
                        child: _dipilih == 0
                          ? Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Image.asset(
                                'assets/pages_login/WhatsApp Image 2026-12-03 at 23.34.07.png',
                                width: 400,
                                height: 150,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/pages_login/mail.png',
                                    width: 40,
                                    height: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 300,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF8ECCFF),
                                      borderRadius: BorderRadius.circular(5),
                                      boxShadow: const[
                                        BoxShadow(
                                          color: Color(0x668ECCFF),
                                          offset: Offset(-2, -2),
                                        ),
                                      ]
                                    ),
                                    child: TextField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      style: const TextStyle(fontFamily: 'PixelifySans'),
                                      decoration: InputDecoration(
                                        hintText: 'Email',
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                        hintStyle: TextStyle(fontFamily: 'PixelifySans')
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/pages_login/search.png',
                                    width: 40,
                                    height: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 300,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF8ECCFF),
                                      borderRadius: BorderRadius.circular(5),
                                      boxShadow: const[
                                        BoxShadow(
                                          color: Color(0x668ECCFF),
                                          offset: Offset(-2, -2),
                                        ),
                                      ]
                                    ),
                                    child: TextField(
                                      controller: _katasandiController,
                                      onSubmitted: (_) => _login(),
                                      obscureText: true,
                                      style: const TextStyle(fontFamily: 'PixelifySans'),
                                      decoration: InputDecoration(
                                        hintText: 'Sandi kamu hehe',
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                        hintStyle: TextStyle(fontFamily: 'PixelifySans')
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                                  Container(
                                    height: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x668ECCFF),
                                          offset: Offset(4, 4), // kanan 4, bawah 4
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: _login,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF8ECCFF),
                                        foregroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadiusGeometry.circular(5),
                                        ),
                                      ),
                                      child: const Text(
                                        'Login',
                                        style: TextStyle(
                                          fontFamily: 'PixelifySans',
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                            ],
                          )
                          : _dipilih == 1
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Image.asset(
                                'assets/pages_login/WhatsApp Image 2026-12-03 at 23.34.07.png',
                                width: 400,
                                height: 150,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 20),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/pages_login/mail.png',
                                    width: 40,
                                    height: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 300,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF8ECCFF),
                                      borderRadius: BorderRadius.circular(5),
                                      boxShadow: const[
                                        BoxShadow(
                                          color: Color(0x668ECCFF),
                                          offset: Offset(-2, -2),
                                        ),
                                      ]
                                    ),
                                    child: TextField(
                                      controller: _usernameController,
                                      style: const TextStyle(fontFamily: 'PixelifySans'),
                                      decoration: InputDecoration(
                                        hintText: 'Buat username hehe',
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                        hintStyle: TextStyle(fontFamily: 'PixelifySans')
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/pages_login/mail.png',
                                    width: 40,
                                    height: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 300,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF8ECCFF),
                                      borderRadius: BorderRadius.circular(5),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x668ECCFF),
                                          offset: Offset(-2, -2),
                                        ),
                                      ],
                                    ),
                                    child: TextField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      style: const TextStyle(
                                        fontFamily: 'PixelifySans',
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Masukkan email',
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        hintStyle: const TextStyle(
                                          fontFamily: 'PixelifySans',
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/pages_login/search.png',
                                    width: 40,
                                    height: 40,
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 300,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF8ECCFF),
                                      borderRadius: BorderRadius.circular(5),
                                      boxShadow: const[
                                        BoxShadow(
                                          color: Color(0x668ECCFF),
                                          offset: Offset(-2, -2),
                                        ),
                                      ]
                                    ),
                                    child: TextField(
                                      controller: _katasandiController,
                                      onSubmitted: (_) => _register(),
                                      obscureText: true,
                                      style: const TextStyle(fontFamily: 'PixelifySans'),
                                      decoration: InputDecoration(
                                        hintText: 'Buat sandi kamu hehe',
                                        border: InputBorder.none,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 12,
                                            ),
                                        hintStyle: TextStyle(fontFamily: 'PixelifySans')
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                                  Container(
                                    height: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x668ECCFF),
                                          offset: Offset(4, 4), // kanan 4, bawah 4
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: _register,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF8ECCFF),
                                        foregroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadiusGeometry.circular(5),
                                        ),
                                      ),
                                      child: const Text(
                                        'Registere',
                                        style: TextStyle(
                                          fontFamily: 'PixelifySans',
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            )
                              : Column(
                                  children: [
                                    const Text(
                                      'Hubungi Atmin dibawah',
                                      style: TextStyle(
                                        fontFamily: 'PixelifySans',
                                        fontSize: 32,
                                      ),
                                    ),
                                    SizedBox(height: 20,),
                                    const Text(
                                      'Atmin 1 : +62 822-2329-5518',
                                      style: TextStyle(
                                        fontFamily: 'PixelifySans',
                                        fontSize: 25,
                                      ),
                                    ),
                                    SizedBox(height: 20,),
                                    const Text(
                                      'Atmin 2 : +62 878-9466-3927',
                                      style: TextStyle(
                                        fontFamily: 'PixelifySans',
                                        fontSize: 25,
                                      ),
                                    ),
                                    SizedBox(height: 20,),
                                    const Text(
                                      'Atmin 3 : +62 853-2697-5989',
                                      style: TextStyle(
                                        fontFamily: 'PixelifySans',
                                        fontSize: 25,
                                      ),
                                    ),
                                    SizedBox(height: 40,),
                                    const Text(
                                      'Peringatan!!!',
                                      style: TextStyle(
                                        fontFamily: 'PixelifySans',
                                        fontSize: 25,
                                        color: Color(0xFFF54927)
                                      ),
                                    ),
                                    SizedBox(height: 20,),
                                    const Text(
                                      'selain nomor yang disini SCAM',
                                      style: TextStyle(
                                        fontFamily: 'PixelifySans',
                                        fontSize: 25,
                                        color: Color(0xFFF54927)
                                      ),
                                    ),
                                  ],
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
