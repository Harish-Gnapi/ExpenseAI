import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';
import '../../utils/constants.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _error;

  // ── Animation controllers ────────────────────────────────────────────────
  late AnimationController _entranceCtrl;
  late AnimationController _gradientCtrl;
  late AnimationController _shakeCtrl;
  late AnimationController _logoBreathCtrl;
  late AnimationController _shimmerCtrl;

  // Entrance stagger
  late Animation<double> _logoFade;
  late Animation<Offset> _logoSlide;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _field1Fade;
  late Animation<Offset> _field1Slide;
  late Animation<double> _field2Fade;
  late Animation<Offset> _field2Slide;
  late Animation<double> _btnFade;

  // Gradient background shift
  late Animation<double> _gradientAnim;

  // Error shake
  late Animation<double> _shakeAnim;

  // Logo floating breath
  late Animation<double> _logoTranslateAnim;
  late Animation<double> _logoGlowAnim;

  // Button shimmer sweep
  late Animation<double> _shimmerAnim;

  // Button press scale
  bool _buttonPressed = false;

  @override
  void initState() {
    super.initState();

    // Entrance (1.1 s staggered)
    _entranceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100));

    _logoFade = _interval(0.00, 0.40);
    _logoSlide = _slideInterval(0.00, 0.50);
    _titleFade = _interval(0.18, 0.55);
    _titleSlide = _slideInterval(0.18, 0.55);
    _field1Fade = _interval(0.35, 0.68);
    _field1Slide = _slideInterval(0.35, 0.68);
    _field2Fade = _interval(0.50, 0.80);
    _field2Slide = _slideInterval(0.50, 0.80);
    _btnFade = _interval(0.65, 1.00);

    // Gradient shift (cycles)
    _gradientCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..repeat(reverse: true);
    _gradientAnim =
        CurvedAnimation(parent: _gradientCtrl, curve: Curves.easeInOut);

    // Shake (triggered on error or validation fail)
    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 550));
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -12), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -12, end: 12), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 12, end: -8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: 0), weight: 1),
    ]).animate(_shakeCtrl);

    // Logo floating breath
    _logoBreathCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _logoTranslateAnim = Tween<double>(begin: 0.0, end: -6.0).animate(
      CurvedAnimation(parent: _logoBreathCtrl, curve: Curves.easeInOut),
    );

    _logoGlowAnim = Tween<double>(begin: 15.0, end: 32.0).animate(
      CurvedAnimation(parent: _logoBreathCtrl, curve: Curves.easeInOut),
    );

    // Button shimmer sweep
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _shimmerAnim = Tween<double>(begin: -1.5, end: 1.5).animate(
      CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut),
    );

    // Respect reduced motion
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.of(context).disableAnimations) {
        _entranceCtrl.value = 1.0;
      } else {
        _entranceCtrl.forward();
      }
    });
  }

  Animation<double> _interval(double start, double end) {
    return CurvedAnimation(
      parent: _entranceCtrl,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
  }

  Animation<Offset> _slideInterval(double start, double end) {
    return Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceCtrl,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    ));
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _entranceCtrl.dispose();
    _gradientCtrl.dispose();
    _shakeCtrl.dispose();
    _logoBreathCtrl.dispose();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      _shakeCtrl.forward(from: 0.0);
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await SupabaseService.client.auth.signInWithPassword(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
        HapticFeedback.heavyImpact();
        _shakeCtrl.forward(from: 0);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
        HapticFeedback.heavyImpact();
        _shakeCtrl.forward(from: 0);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _gradientAnim,
      builder: (context, child) {
        final t = _gradientAnim.value;
        return Scaffold(
          backgroundColor: Color.lerp(
            Theme.of(context).scaffoldBackgroundColor,
            Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF080C20)
                : const Color(0xFFF0F2FA),
            t * 0.3,
          ),
          body: child!,
        );
      },
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
            child: Form(
              key: _formKey,
              child: AnimatedBuilder(
                animation: _shakeAnim,
                builder: (_, child) => Transform.translate(
                  offset: Offset(_error != null || _shakeCtrl.isAnimating ? _shakeAnim.value : 0, 0),
                  child: child,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Breathing Glowing Logo ───────────────────────────
                    FadeTransition(
                      opacity: _logoFade,
                      child: SlideTransition(
                        position: _logoSlide,
                        child: AnimatedBuilder(
                          animation: _logoBreathCtrl,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0.0, _logoTranslateAnim.value),
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryStart.withOpacity(0.4),
                                      blurRadius: _logoGlowAnim.value,
                                      spreadRadius: 1,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // ── Title ────────────────────────────────────────────
                    FadeTransition(
                      opacity: _titleFade,
                      child: SlideTransition(
                        position: _titleSlide,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1.0,
                                    color: cs.onSurface,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Sign in to continue tracking',
                              style: TextStyle(
                                color: cs.onSurface.withOpacity(0.5),
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // ── Error banner ─────────────────────────────────────
                    if (_error != null) ...[
                      FadeTransition(
                        opacity: _btnFade,
                        child: _buildErrorBanner(_error!),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // ── Email ────────────────────────────────────────────
                    FadeTransition(
                      opacity: _field1Fade,
                      child: SlideTransition(
                        position: _field1Slide,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Email'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              textInputAction: TextInputAction.next,
                              style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface),
                              decoration: const InputDecoration(
                                hintText: 'you@example.com',
                                prefixIcon: Icon(Icons.email_outlined, size: 20),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Email is required';
                                }
                                if (!v.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Password ─────────────────────────────────────────
                    FadeTransition(
                      opacity: _field2Fade,
                      child: SlideTransition(
                        position: _field2Slide,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Password'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _signIn(),
                              style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface),
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                prefixIcon: const Icon(Icons.lock_outline_rounded,
                                    size: 20),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 20,
                                  ),
                                  onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Password is required';
                                }
                                if (v.length < 6) return 'Minimum 6 characters';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // ── Sign In Button ────────────────────────────────────
                    FadeTransition(
                      opacity: _btnFade,
                      child: GestureDetector(
                        onTapDown: (_) => setState(() => _buttonPressed = true),
                        onTapUp: (_) {
                          setState(() => _buttonPressed = false);
                          _signIn();
                        },
                        onTapCancel: () => setState(() => _buttonPressed = false),
                        child: AnimatedScale(
                          scale: _buttonPressed ? 0.95 : 1.0,
                          duration: const Duration(milliseconds: 100),
                          curve: Curves.easeOutCubic,
                          child: _buildPrimaryButton(
                            label: 'Sign In',
                            isLoading: _isLoading,
                            onPressed: _signIn,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ── Sign Up link ──────────────────────────────────────
                    FadeTransition(
                      opacity: _btnFade,
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account?  ",
                              style: TextStyle(
                                color: cs.onSurface.withOpacity(0.5),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const SignupScreen()),
                                );
                              },
                              child: const Text(
                                'Create Account',
                                style: TextStyle(
                                  color: AppColors.primaryStart,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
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
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
        text,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.55),
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      );

  Widget _buildErrorBanner(String msg) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: AppColors.accent.withOpacity(0.35), width: 1),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.accent, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(msg,
                  style:
                      const TextStyle(color: AppColors.accent, fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );

  Widget _buildPrimaryButton({
    required String label,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    Widget buttonContent = Container(
      alignment: Alignment.center,
      child: isLoading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: Colors.white),
            )
          : Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
    );

    // Apply glowing sweep shimmer if not loading
    if (!isLoading) {
      buttonContent = AnimatedBuilder(
        animation: _shimmerAnim,
        builder: (context, child) {
          return ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: const [
                  Colors.transparent,
                  Colors.white54,
                  Colors.transparent,
                ],
                stops: [
                  (_shimmerAnim.value - 0.25).clamp(0.0, 1.0),
                  _shimmerAnim.value.clamp(0.0, 1.0),
                  (_shimmerAnim.value + 0.25).clamp(0.0, 1.0),
                ],
              ).createShader(bounds);
            },
            blendMode: BlendMode.srcOver,
            child: child!,
          );
        },
        child: buttonContent,
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: isLoading
                ? LinearGradient(colors: [
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                    Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                  ])
                : AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isLoading
                ? []
                : [
                    BoxShadow(
                      color: AppColors.primaryStart.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: buttonContent,
        ),
      ),
    );
  }
}
