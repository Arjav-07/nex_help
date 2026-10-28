import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../app/router/routes.dart';

// ── State ─────────────────────────────────────────────────────────────────────

class _SignUpState {
  const _SignUpState({
    this.usePhone = false,
    this.isLoading = false,
    this.error,
  });
  final bool usePhone;
  final bool isLoading;
  final String? error;

  bool get hasError => error != null;

  _SignUpState copyWith({bool? usePhone, bool? isLoading, String? error}) =>
      _SignUpState(
        usePhone: usePhone ?? this.usePhone,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );

  _SignUpState clearError() =>
      _SignUpState(usePhone: usePhone, isLoading: isLoading);
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class _SignUpNotifier extends AutoDisposeNotifier<_SignUpState> {
  @override
  _SignUpState build() => const _SignUpState();

  void setMode(bool usePhone) =>
      state = state.copyWith(usePhone: usePhone).clearError();

  Future<bool> sendOtp({
    required String fullName,
    required String destination,
  }) async {
    state = state.copyWith(isLoading: true).clearError();
    try {
      if (state.usePhone) {
        await Supabase.instance.client.auth.signInWithOtp(
          phone: destination,
          data: {'full_name': fullName},
        );
      } else {
        await Supabase.instance.client.auth.signInWithOtp(
          email: destination,
          data: {'full_name': fullName},
        );
      }
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
          isLoading: false, error: _friendly(e.message));
      return false;
    } catch (_) {
      state = state.copyWith(
          isLoading: false, error: 'Network error. Please try again.');
      return false;
    }
  }

  static String _friendly(String msg) {
    final m = msg.toLowerCase();
    if (m.contains('rate')) return 'Too many attempts. Wait a moment.';
    if (m.contains('invalid')) return 'Invalid phone number or email.';
    return msg;
  }
}

final _signUpProvider =
    AutoDisposeNotifierProvider<_SignUpNotifier, _SignUpState>(
  _SignUpNotifier.new,
);

// ── Screen ─────────────────────────────────────────────────────────────────────

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final isPhone = ref.read(_signUpProvider).usePhone;
    final fullName = _nameCtrl.text.trim();
    final rawDest = (isPhone ? _phoneCtrl.text : _emailCtrl.text).trim();
    final destination = isPhone
        ? EnglishDigitOnlyFormatter.extractEnglishDigits(rawDest)
        : rawDest;

    final ok = await ref.read(_signUpProvider.notifier).sendOtp(
      fullName: fullName,
      destination: destination,
    );
    if (ok && mounted) {
      context.push(
        '${Routes.otp}?dest=${Uri.encodeComponent(destination)}&isPhone=$isPhone',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_signUpProvider);
    final usePhone = state.usePhone;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ── Top Bar: Logo on left, "Sign in" pill on right ─────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Brand Logo
                    Image.asset(
                      'assets/images/nexhelp1.png',
                      height: 28,
                      fit: BoxFit.contain,
                      color: const Color(0xFF111827),
                      errorBuilder: (context, error, stackTrace) => const Text(
                        'NexHelp',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),

                    // "Sign in" Blue Pill Button
                    GestureDetector(
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          context.pop();
                        } else {
                          context.go(Routes.signIn);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E60FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Sign in',
                              style: TextStyle(
                                fontFamily: 'SFPro',
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Image.asset(
                              'assets/icons/signin.png',
                              width: 14,
                              height: 14,
                              color: Colors.white,
                              errorBuilder: (context, error, stackTrace) => const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 36),

                // ── Heading: "Sign up" + signup.png icon ───────────────────
                Row(
                  children: [
                    const Text(
                      'Sign up',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Image.asset(
                      'assets/icons/signup.png',
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                      color: const Color(0xFF111827),
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.person_add,
                        size: 20,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create an account to discover verified services and get help anytime.',
                  style: TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF6B7280),
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 28),

                // ── Smooth Sliding Segmented Toggle Pills (Email / Mobile) ──
                _SlidingSegmentedPills(
                  usePhone: usePhone,
                  onEmail: () {
                    ref.read(_signUpProvider.notifier).setMode(false);
                  },
                  onPhone: () {
                    ref.read(_signUpProvider.notifier).setMode(true);
                  },
                ),

                const SizedBox(height: 20),

                // ── Full Name Input Field ───────────────────────────────────
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFE5E7EB),
                      width: 1.5,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3F4F6),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/icons/signin.png',
                            width: 18,
                            height: 18,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                              Icons.person_outline,
                              size: 18,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _nameCtrl,
                          keyboardType: TextInputType.name,
                          textCapitalization: TextCapitalization.words,
                          textAlignVertical: TextAlignVertical.center,
                          style: const TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF111827),
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: false,
                            fillColor: Colors.transparent,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'Enter your full name',
                            hintStyle: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Enter your full name';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ── Smooth Sliding Email/Mobile Input Field ─────────────────
                GestureDetector(
                  onHorizontalDragEnd: (details) {
                    if (details.primaryVelocity != null) {
                      if (details.primaryVelocity! < -100 && !usePhone) {
                        ref.read(_signUpProvider.notifier).setMode(true);
                      } else if (details.primaryVelocity! > 100 && usePhone) {
                        ref.read(_signUpProvider.notifier).setMode(false);
                      }
                    }
                  },
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: state.hasError
                            ? const Color(0xFFEF4444)
                            : const Color(0xFFE5E7EB),
                        width: 1.5,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final isPhoneField = child.key == const ValueKey('phone');
                          final beginOffset = isPhoneField
                              ? const Offset(0.3, 0.0)
                              : const Offset(-0.3, 0.0);
                          final endOffset = isPhoneField
                              ? const Offset(-0.3, 0.0)
                              : const Offset(0.3, 0.0);

                          final inAnim = Tween<Offset>(
                            begin: beginOffset,
                            end: Offset.zero,
                          ).animate(animation);

                          final outAnim = Tween<Offset>(
                            begin: endOffset,
                            end: Offset.zero,
                          ).animate(animation);

                          return SlideTransition(
                            position: animation.status == AnimationStatus.forward
                                ? inAnim
                                : outAnim,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: usePhone
                            ? _buildPhoneRow()
                            : _buildEmailRow(),
                      ),
                    ),
                  ),
                ),

                // Error text
                if (state.hasError) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      state.error!,
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 12,
                        color: Color(0xFFEF4444),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // ── Create Account Primary Button ───────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: state.isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E60FF),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    child: state.isLoading
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Text(
                            'Create Account',
                            style: TextStyle(
                              fontFamily: 'SFPro',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 28),

                // ── "or" Divider ───────────────────────────────────────────
                Row(
                  children: const [
                    Expanded(
                      child: Divider(
                        color: Color(0xFFE5E7EB),
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'or',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 13,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: Color(0xFFE5E7EB),
                        thickness: 1,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Social Connect Buttons (Pill shape, black) ─────────────
                _SocialConnectButton(
                  iconPath: 'assets/icons/google.png',
                  label: 'Connect with Google',
                  onTap: () {
                    // Google OAuth action
                  },
                ),

                const SizedBox(height: 12),

                _SocialConnectButton(
                  iconPath: 'assets/icons/apple-logo.png',
                  iconColor: Colors.white,
                  label: 'Connect with Apple',
                  onTap: () {
                    // Apple Sign-In action
                  },
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailRow() {
    return Row(
      key: const ValueKey('email'),
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: Color(0xFFF3F4F6),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Image.asset(
              'assets/icons/mail.png',
              width: 22,
              height: 22,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.mail,
                size: 18,
                color: Color(0xFFEA4335),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
            decoration: const InputDecoration(
              isDense: true,
              filled: false,
              fillColor: Colors.transparent,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: 'Enter your email',
              hintStyle: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF9CA3AF),
              ),
            ),
            validator: (v) {
              final isPhone = ref.read(_signUpProvider).usePhone;
              if (isPhone) return null;
              if (v == null || v.trim().isEmpty) {
                return 'Enter your email';
              }
              if (!v.contains('@')) {
                return 'Enter a valid email';
              }
              return null;
            },
            onFieldSubmitted: (_) => _submit(),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneRow() {
    return Row(
      key: const ValueKey('phone'),
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: Color(0xFFDCE7FE),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Image.asset(
              'assets/icons/mobile.png',
              width: 20,
              height: 20,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.phone,
                size: 18,
                color: Color(0xFF1E60FF),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            textAlignVertical: TextAlignVertical.center,
            inputFormatters: const [
              EnglishPhoneNumberFormatter(),
            ],
            style: const TextStyle(
              fontFamily: 'SFPro',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: Color(0xFF111827),
            ),
            decoration: const InputDecoration(
              isDense: true,
              filled: false,
              fillColor: Colors.transparent,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: 'Enter your mobile number',
              hintStyle: TextStyle(
                fontFamily: 'SFPro',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF9CA3AF),
              ),
            ),
            validator: (v) {
              final isPhone = ref.read(_signUpProvider).usePhone;
              if (!isPhone) return null;
              final clean = EnglishDigitOnlyFormatter.extractEnglishDigits(v ?? '');
              if (clean.length < 10) {
                return 'Enter a valid 10-digit mobile number';
              }
              return null;
            },
            onFieldSubmitted: (_) => _submit(),
          ),
        ),
      ],
    );
  }
}

// ── Smooth Sliding Segmented Toggle Pills ─────────────────────────────────────

class _SlidingSegmentedPills extends StatelessWidget {
  const _SlidingSegmentedPills({
    required this.usePhone,
    required this.onEmail,
    required this.onPhone,
  });

  final bool usePhone;
  final VoidCallback onEmail;
  final VoidCallback onPhone;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tabWidth = (constraints.maxWidth - 8) / 2;

        return Container(
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFD6E4FF).withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(25),
          ),
          padding: const EdgeInsets.all(4),
          child: Stack(
            children: [
              // ── Animated Sliding White Indicator Pill ────────────────────
              AnimatedAlign(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeInOutCubic,
                alignment: usePhone
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: tabWidth,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(21),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Interactive Tap Labels ────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onEmail,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 14,
                            fontWeight: !usePhone
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: !usePhone
                                ? const Color(0xFF111827)
                                : const Color(0xFF4B5563),
                          ),
                          child: const Text('Email'),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPhone,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 14,
                            fontWeight: usePhone
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: usePhone
                                ? const Color(0xFF111827)
                                : const Color(0xFF4B5563),
                          ),
                          child: const Text('Mobile'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Social Connect Button (Full Black Pill) ───────────────────────────────────

class _SocialConnectButton extends StatelessWidget {
  const _SocialConnectButton({
    required this.iconPath,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final String iconPath;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFF0F0F12),
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: 20,
                  height: 20,
                  color: iconColor,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.login,
                    size: 18,
                    color: iconColor ?? Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'SFPro',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: -0.2,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right,
              color: Colors.white60,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
