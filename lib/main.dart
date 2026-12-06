import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const DanileVpnApp());
}

class DanileVpnApp extends StatefulWidget {
  const DanileVpnApp({super.key});

  @override
  State<DanileVpnApp> createState() => _DanileVpnAppState();
}

class _DanileVpnAppState extends State<DanileVpnApp> {
  int _themeIndex = 0; // 0: White/Neon Green, 1: Dark/Orange, 2: Dark/Purple

  ThemeData _getTheme() {
    if (_themeIndex == 0) {
      return ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF00E676),
        scaffoldBackgroundColor: Colors.white,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF00C853),
          secondary: Color(0xFF00E676),
        ),
        useMaterial3: true,
      );
    } else if (_themeIndex == 1) {
      return ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.orangeAccent,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Colors.orange,
          secondary: Colors.deepOrangeAccent,
        ),
        useMaterial3: true,
      );
    } else {
      return ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.purpleAccent,
        scaffoldBackgroundColor: const Color(0xFF140F1F),
        colorScheme: const ColorScheme.dark(
          primary: Colors.purpleAccent,
          secondary: Colors.deepPurpleAccent,
        ),
        useMaterial3: true,
      );
    }
  }

  void _changeTheme(int index) {
    setState(() => _themeIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DanileVpn',
      debugShowCheckedModeBanner: false,
      theme: _getTheme(),
      home: LoginScreen(
        onThemeChange: _changeTheme,
        currentTheme: _themeIndex,
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final Function(int) onThemeChange;
  final int currentTheme;

  const LoginScreen({
    super.key,
    required this.onThemeChange,
    required this.currentTheme,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  bool _isRegister = false;

  void _submit() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(
          username: _userController.text.isEmpty ? 'کاربر مهمان' : _userController.text,
          onThemeChange: widget.onThemeChange,
          currentTheme: widget.currentTheme,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield_rounded, size: 80, color: primary),
              const SizedBox(height: 16),
              Text(
                'DanileVpn',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: primary),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _userController,
                decoration: InputDecoration(
                  labelText: 'نام کاربری یا شماره موبایل',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  prefixIcon: const Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'رمز عبور',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  prefixIcon: const Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _submit,
                  child: Text(_isRegister ? 'ثبت‌نام و ورود' : 'ورود به برنامه', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => setState(() => _isRegister = !_isRegister),
                child: Text(_isRegister ? 'حساب کاربری دارید؟ وارد شوید' : 'حساب ندارید؟ ثبت‌نام رایگان'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final String username;
  final Function(int) onThemeChange;
  final int currentTheme;

  const HomeScreen({
    super.key,
    required this.username,
    required this.onThemeChange,
    required this.currentTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isConnected = false;
  bool _isConnecting = false;
  bool _splitTunneling = false;
  String _selectedServer = '🇩🇪 آلمان (پینگ 68ms)';
  String _selectedProtocol = 'Smart Auto (VLESS / Hysteria2)';
  int _freeMinutes = 30;
  int _secondsConnected = 0;
  Timer? _timer;

  final List<String> _servers = [
    '🇩🇪 آلمان (پینگ 68ms)',
    '🇳🇱 هلند (پینگ 74ms)',
    '🇫🇮 فنلاند (پینگ 82ms)',
    '🇹🇷 ترکیه VIP (پینگ 52ms)',
    '🇦🇪 امارات VIP (پینگ 45ms)',
  ];

  final List<String> _protocols = [
    'Smart Auto (VLESS / Hysteria2)',
    'VLESS Reality',
    'Hysteria2 (ضد اختلال)',
  ];

  void _toggleVpn() {
    if (_isConnected) {
      _timer?.cancel();
      setState(() {
        _isConnected = false;
        _secondsConnected = 0;
      });
    } else {
      setState(() => _isConnecting = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() {
          _isConnecting = false;
          _isConnected = true;
        });
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() => _secondsConnected++);
        });
      });
    }
  }

  String _formatTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '00:$m:$s';
  }

  void _watchAdForTime() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تبلیغ ویدیویی پخش شد! +۳۰ دقیقه زمان رایگان اضافه شد.')),
    );
    setState(() => _freeMinutes += 30);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: const Text('DanileVpn', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.palette_outlined),
            onSelected: widget.onThemeChange,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 0, child: Text('تم سفید / سبز نئونی')),
              PopupMenuItem(value: 1, child: Text('تم مشکی / نارنجی')),
              PopupMenuItem(value: 2, child: Text('تم مشکی / بنفش')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: primary, child: const Icon(Icons.person, color: Colors.white)),
                title: Text(widget.username, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('زمان باقی‌مانده رایگان: $_freeMinutes دقیقه'),
                trailing: ElevatedButton(
                  onPressed: _watchAdForTime,
                  child: const Text('+۳۰ دقیقه'),
                ),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _isConnecting ? null : _toggleVpn,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isConnected ? primary : primary.withOpacity(0.15),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(_isConnected ? 0.5 : 0.2),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isConnecting ? Icons.hourglass_top : Icons.power_settings_new_rounded,
                      size: 64,
                      color: _isConnected ? Colors.white : primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isConnecting ? 'در حال اتصال...' : (_isConnected ? 'متصل شد' : 'اتصال'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _isConnected ? Colors.white : primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _isConnected ? _formatTime(_secondsConnected) : 'قطع است',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.public),
                    title: const Text('انتخاب سرور'),
                    subtitle: Text(_selectedServer),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => ListView(
                          shrinkWrap: true,
                          children: _servers.map((s) => ListTile(
                            title: Text(s),
                            onTap: () {
                              setState(() => _selectedServer = s);
                              Navigator.pop(context);
                            },
                          )).toList(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.bolt),
                    title: const Text('پروتکل اتصال'),
                    subtitle: Text(_selectedProtocol),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => ListView(
                          shrinkWrap: true,
                          children: _protocols.map((p) => ListTile(
                            title: Text(p),
                            onTap: () {
                              setState(() => _selectedProtocol = p);
                              Navigator.pop(context);
                            },
                          )).toList(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.call_split),
                    title: const Text('تفکیک برنامه‌ها (Split-Tunneling)'),
                    value: _splitTunneling,
                    onChanged: (v) => setState(() => _splitTunneling = v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
