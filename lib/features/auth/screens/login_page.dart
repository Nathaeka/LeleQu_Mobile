import 'package:flutter/material.dart';
import 'package:lelequ/core/theme/app_colors.dart';
import 'package:lelequ/features/auth/models/user_model.dart';
import 'package:lelequ/services/auth_service.dart';
import 'package:lelequ/shared/widgets/lelequ_icons.dart';
import 'package:lelequ/shared/widgets/lelequ_logo.dart';
import 'package:lelequ/shared/components/lelequ_motion.dart';

class LoginPage extends StatefulWidget {
  final ValueChanged<UserModel> onLoginSuccess;

  const LoginPage({
    super.key,
    required this.onLoginSuccess,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController(text: 'pegawai');
  final _passwordController = TextEditingController(text: '123456');
  final _authService = AuthService();

  late final AnimationController _bgFloatController;
  bool _obscurePassword = true;
  String? _authError;

  @override
  void initState() {
    super.initState();
    _bgFloatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgFloatController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    setState(() => _authError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final result = _authService.authenticate(
      username: _usernameController.text,
      password: _passwordController.text,
    );

    if (!result.success || result.user == null) {
      setState(() {
        _authError = result.errorMessage ?? 'Autentikasi gagal.';
      });
      return;
    }

    widget.onLoginSuccess(result.user!);
  }

  void _fillDemoAccount(String username, String password) {
    setState(() {
      _usernameController.text = username;
      _passwordController.text = password;
      _authError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDarkGreen,
      body: Stack(
        children: [
          // Gently breathing circular watermark rings
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _bgFloatController,
                builder: (context, _) => CustomPaint(
                  painter: _LoginWatermarkPainter(
                    progress: _bgFloatController.value,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LeleQuFadeSlide(
                        delayMs: 30,
                        child: Center(
                          child: LeleQuLogo(
                            size: 48,
                            lightMode: true,
                            subtitle: 'Kolam Berkah Lele · Pegawai',
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const LeleQuFadeSlide(
                        delayMs: 90,
                        child: Column(
                          children: [
                            Text(
                              'Selamat Datang',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                color: AppColors.white,
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Masuk dengan akun pegawai untuk mengelola kolam tanggung jawab Anda.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Color(0xE6DCFCE7),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),

                      // White Rounded Login Card
                      LeleQuFadeSlide(
                        delayMs: 150,
                        offsetY: 16,
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x30000000),
                                blurRadius: 24,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Masuk Akun Pegawai',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDarkGreen,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                if (_authError != null) ...[
                                  Container(
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const LeleQuIcon(
                                          LeleQuIconType.alert,
                                          size: 16,
                                          color: AppColors.errorText,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _authError!,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppColors.errorText,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                ],
                                const Text(
                                  'Username / ID Pegawai',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _usernameController,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    hintText: 'Masukkan username',
                                    prefixIcon: Padding(
                                      padding: EdgeInsets.all(13),
                                      child: LeleQuIcon(
                                        LeleQuIconType.profile,
                                        size: 18,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Username tidak boleh kosong';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Kata Sandi',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _handleSubmit(),
                                  decoration: InputDecoration(
                                    hintText: 'Masukkan sandi',
                                    prefixIcon: const Padding(
                                      padding: EdgeInsets.all(13),
                                      child: LeleQuIcon(
                                        LeleQuIconType.lock,
                                        size: 18,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 19,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Kata sandi tidak boleh kosong';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 18),
                                LeleQuButton(
                                  onTap: _handleSubmit,
                                  backgroundColor: AppColors.primaryDarkGreen,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  borderRadius: 14,
                                  child: const Center(
                                    child: Text(
                                      'Masuk ke Beranda Pegawai',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Divider(
                                  height: 1,
                                  color: AppColors.borderSoft,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Akun pegawai dikelola oleh Manager operasional kolam.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Compact Quick-Fill Demo Chips
                      LeleQuFadeSlide(
                        delayMs: 220,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _QuickDemoChip(
                              label: 'Demo Pegawai',
                              onTap: () =>
                                  _fillDemoAccount('pegawai', '123456'),
                            ),
                            const SizedBox(width: 8),
                            _QuickDemoChip(
                              label: 'Demo Manager',
                              onTap: () =>
                                  _fillDemoAccount('manager', '123456'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'LeleKu – Employee Management v1.0',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xB3DCFCE7),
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

class _QuickDemoChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickDemoChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LeleQuTapScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0x22FFFFFF),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0x44DCFCE7)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.mintSurface,
          ),
        ),
      ),
    );
  }
}

class _LoginWatermarkPainter extends CustomPainter {
  final double progress;

  const _LoginWatermarkPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final shift = (progress - 0.5) * 14;
    final ringPaint = Paint()
      ..color = const Color(0x1ADCFCE7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final tr = Offset(size.width - 20 + shift, 44 - shift * 0.6);
    canvas.drawCircle(tr, 122, ringPaint);
    canvas.drawCircle(tr, 82, ringPaint..strokeWidth = 1.4);

    final bl = Offset(20 - shift, size.height - 44 + shift * 0.6);
    canvas.drawCircle(bl, 132, ringPaint..strokeWidth = 2);
    canvas.drawCircle(bl, 90, ringPaint..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(covariant _LoginWatermarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
