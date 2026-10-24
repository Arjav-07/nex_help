import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../app/router/routes.dart';

// ── State ─────────────────────────────────────────────────────────────────────

class _SignInState {
  const _SignInState({
    this.usePhone = false,
    this.isLoading = false,
    this.error,
  });
  final bool usePhone;
  final bool isLoading;
  final String? error;

  bool get hasError => error != null;

  _SignInState copyWith({bool? usePhone, bool? isLoading, String? error}) =>
      _SignInState(
        usePhone: usePhone ?? this.usePhone,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );

  _SignInState clearError() =>
      _SignInState(usePhone: usePhone, isLoading: isLoading);
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class _SignInNotifier extends AutoDisposeNotifier<_SignInState> {
  @override
  _SignInState build() => const _SignInState();

  void setMode(bool usePhone) =>
      state = state.copyWith(usePhone: usePhone).clearError();

  Future<bool> sendOtp(String value) async {
    state = state.copyWith(isLoading: true).clearError();
    try {
      if (state.usePhone) {
        await Supabase.instance.client.auth.signInWithOtp(phone: value);
      } else {
        await Supabase.instance.client.auth.signInWithOtp(email: value);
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

final _signInProvider =
    AutoDisposeNotifierProvider<_SignInNotifier, _SignInState>(
  _SignInNotifier.new,
);

// ── Screen ─────────────────────────────────────────────────────────────────────

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _inputCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    final value = _inputCtrl.text.trim();
    final ok = await ref.read(_signInProvider.notifier).sendOtp(value);
    if (ok && mounted) {
      final isPhone = ref.read(_signInProvider).usePhone;
      context.push(
        '${Routes.otp}?dest=${Uri.encodeComponent(value)}&isPhone=$isPhone',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_signInProvider);
    final usePhone = state.usePhone;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ── SECTION 1: Top bar ─────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // NexHelp logo wordmark
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'NexHelp',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),

                    // "Sign up ↑" pill
                    GestureDetector(
                      onTap: () {
                        // TODO: Sign up flow
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Sign up',
                              style: AppTextStyles.buttonMedium.copyWith(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_upward,
                              color: Colors.white,
                              size: 13,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ── SECTION 2: Heading ─────────────────────────────────────
                Row(
                  children: [
                    const Text(
                      'Sign in',
                      style: TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.person,
                      size: 22,
                      color: AppColors.textPrimary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Find the right services, connect with providers,\nand get things done effortlessly.',
                  style: AppTextStyles.bodyMedium,
                ),

                const SizedBox(height: 28),

                // ── SECTION 3: Toggle pills ────────────────────────────────
                _TogglePills(
                  usePhone: usePhone,
                  onEmail: () =>
                      ref.read(_signInProvider.notifier).setMode(false),
                  onPhone: () =>
                      ref.read(_signInProvider.notifier).setMode(true),
                ),

                const SizedBox(height: 20),

                // ── SECTION 4: Input field ─────────────────────────────────
                TextFormField(
                  controller: _inputCtrl,
                  keyboardType: usePhone
                      ? TextInputType.phone
                      : TextInputType.emailAddress,
                  style: AppTextStyles.bodyLarge,
                  decoration: InputDecoration(
                    prefixIcon: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14),
                      child: usePhone
                          ? const _PhoneIcon()
                          : const _GmailIcon(),
                    ),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 0, minHeight: 0),
                    hintText: usePhone
                        ? 'Enter your mobile number'
                        : 'Enter your email',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return usePhone
                          ? 'Enter your mobile number'
                          : 'Enter your email';
                    }
                    if (!usePhone && !v.contains('@')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _verify(),
                ),

                // ── SECTION 5: Error text ──────────────────────────────────
                if (state.hasError) ...[
                  const SizedBox(height: 8),
                  Text(
                    state.error!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // ── SECTION 6: Verify button ───────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: state.isLoading ? null : _verify,
                    child: state.isLoading
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Text('Verify'),
                  ),
                ),

                const SizedBox(height: 24),

                // ── SECTION 7: "or" divider ────────────────────────────────
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'or',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 24),

                // ── SECTION 8: Social buttons ──────────────────────────────
                _SocialButton(
                  icon: const _GoogleIcon(),
                  label: 'Connect with Google',
                  onTap: () {
                    // TODO: implement Google OAuth (Phase C1)
                  },
                ),

                const SizedBox(height: 12),

                _SocialButton(
                  icon: const Icon(
                    Icons.apple,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: 'Connect with Apple',
                  onTap: () {
                    // TODO: implement Apple Sign-In (Phase C1)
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
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _TogglePills extends StatelessWidget {
  const _TogglePills({
    required this.usePhone,
    required this.onEmail,
    required this.onPhone,
  });

  final bool usePhone;
  final VoidCallback onEmail;
  final VoidCallback onPhone;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _Pill(label: 'Email', selected: !usePhone, onTap: onEmail),
          _Pill(label: 'Mobile', selected: usePhone, onTap: onPhone),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: selected ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.titleMedium.copyWith(
              color: selected
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
              fontWeight:
                  selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: AppColors.socialButton,
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 14),
            Text(
              label,
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.socialButtonText,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right,
              color: Colors.white54,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Icon widgets ───────────────────────────────────────────────────────────────

class _GmailIcon extends StatelessWidget {
  const _GmailIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Center(
        child: Text(
          'M',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFFEA4335), // Gmail red
          ),
        ),
      ),
    );
  }
}

class _PhoneIcon extends StatelessWidget {
  const _PhoneIcon();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.phone_outlined,
      size: 20,
      color: AppColors.textSecondary,
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Center(
        child: Text(
          'G',
          style: TextStyle(
            fontFamily: 'SFPro',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF4285F4),
          ),
        ),
      ),
    );
  }
}
