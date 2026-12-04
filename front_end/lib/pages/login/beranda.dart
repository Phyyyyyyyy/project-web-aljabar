import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  Offset _cardOffset = Offset.zero;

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
                      Color(0xFF8ECCFF),
                      Color(0xFFFFD0D0),
                      Color(0xFFF3A6FF),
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
                        children: const [
                          Text(
                            'Login',
                            style: TextStyle(fontFamily: 'PixelifySans'),
                          ),
                          SizedBox(width: 10),
                          Text('|'),
                          SizedBox(width: 10),
                          Text(
                            'Register',
                            style: TextStyle(fontFamily: 'PixelifySans'),
                          ),
                          SizedBox(width: 10),
                          Text('|'),
                          SizedBox(width: 10),
                          Text(
                            'Forgot ur acc',
                            style: TextStyle(fontFamily: 'PixelifySans'),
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
                        child: Column(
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
                                    decoration: InputDecoration(
                                      hintText: 'Username',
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
                            const SizedBox(height: 10),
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
                                    decoration: InputDecoration(
                                      hintText: 'Password',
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
