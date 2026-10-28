import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../app/router/routes.dart';

/// OTP verification screen — matches Figma OTP - Email and OTP - Mobile designs.
class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.destination,
    required this.isPhone,
  });

  final String destination;
  final bool isPhone;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  String? _error;
  int _countdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    _startTimer();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNodes[0].requestFocus());
  }

  void _startTimer() {
    _countdown = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  void _onDigit(int index, String val) {
    if (val.length == 1) {
      if (index < 5) _focusNodes[index + 1].requestFocus();
      if (_otp.length == 6) _verify();
    } else if (val.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  Future<void> _verify() async {
    if (_otp.length < 6) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      if (widget.isPhone) {
        await Supabase.instance.client.auth.verifyOTP(
          phone: widget.destination,
          token: _otp,
          type: OtpType.sms,
        );
      } else {
        await Supabase.instance.client.auth.verifyOTP(
          email: widget.destination,
          token: _otp,
          type: OtpType.email,
        );
      }
      if (mounted) context.go(Routes.home);
    } on AuthException catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.message.toLowerCase().contains('expired')
            ? 'Code expired. Request a new one.'
            : 'Wrong code. Please try again.';
      });
      for (final c in _controllers) {
        c.clear();
      }
      _focusNodes[0].requestFocus();
    } catch (_) {
      setState(() {
        _isLoading = false;
        _error = 'Network error. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // ── Top Bar: Logo/Back on left, "Sign up" pill on right ──────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: const Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            size: 18,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      Image.asset(
                        'assets/images/nexhelp1.png',
                        height: 28,
                        fit: BoxFit.contain,
                        color: const Color(0xFF111827),
                        errorBuilder: (context, error, stackTrace) =>
                            const Text(
                          'NexHelp',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // "Sign up" Blue Pill Button (matching Figma)
                  Container(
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
                          'Sign up',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Image.asset(
                          'assets/icons/signup.png',
                          width: 14,
                          height: 14,
                          color: Colors.white,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.person_add,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 36),

              // ── Title Row: "Email" + mail.png or "Mobile" + mobile.png ────
              Row(
                children: [
                  Text(
                    widget.isPhone ? 'Mobile' : 'Email',
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (widget.isPhone)
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E60FF),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/mobile.png',
                          width: 14,
                          height: 14,
                          color: Colors.white,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.phone,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else
                    Image.asset(
                      'assets/icons/mail.png',
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(
                        Icons.mail,
                        size: 22,
                        color: Color(0xFFEA4335),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 8),

              // ── Subtitle ─────────────────────────────────────────────────
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontFamily: 'SFPro',
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                    height: 1.4,
                  ),
                  children: [
                    TextSpan(
                      text: widget.isPhone
                          ? 'Please enter the 6-digit OTP sent to your mobile number '
                          : 'Please enter the 6-digit OTP sent to your email\n',
                    ),
                    TextSpan(
                      text: widget.destination,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 36),

              // ── 6 Oval OTP Input Boxes ───────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  6,
                  (i) => _OvalOtpBox(
                    controller: _controllers[i],
                    focusNode: _focusNodes[i],
                    hasError: _error != null,
                    onChanged: (v) => _onDigit(i, v),
                  ),
                ),
              ),

              // Error text
              if (_error != null) ...[
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontFamily: 'SFPro',
                      fontSize: 13,
                      color: Color(0xFFEF4444),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // ── Resend Text (Didn't receive an email? Resend) ─────────────
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.isPhone
                          ? "Didn't receive an SMS? "
                          : "Didn't receive an email? ",
                      style: const TextStyle(
                        fontFamily: 'SFPro',
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    GestureDetector(
                      onTap: _countdown == 0
                          ? () {
                              _startTimer();
                              // Re-trigger OTP
                            }
                          : null,
                      child: Text(
                        _countdown > 0 ? 'Resend (${_countdown}s)' : 'Resend',
                        style: TextStyle(
                          fontFamily: 'SFPro',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _countdown > 0
                              ? const Color(0xFF9CA3AF)
                              : const Color(0xFF111827),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Submit Button ─────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _otp.length == 6 && !_isLoading ? _verify : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E60FF),
                    disabledBackgroundColor:
                        const Color(0xFF1E60FF).withValues(alpha: 0.5),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text(
                          'Submit',
                          style: TextStyle(
                            fontFamily: 'SFPro',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Oval OTP Input Box ────────────────────────────────────────────────────────

class _OvalOtpBox extends StatelessWidget {
  const _OvalOtpBox({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isFocused = focusNode.hasFocus;
    final isFilled = controller.text.isNotEmpty;

    return Container(
      width: 48,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: hasError
              ? const Color(0xFFEF4444)
              : (isFocused || isFilled)
                  ? const Color(0xFF1E60FF)
                  : const Color(0xFFD6E4FF),
          width: (isFocused || hasError) ? 2.0 : 1.5,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: const Color(0xFF1E60FF).withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Center(
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          style: const TextStyle(
            fontFamily: 'SFPro',
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
          decoration: const InputDecoration(
            counterText: '',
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
          ),
          inputFormatters: const [
            EnglishDigitOnlyFormatter(maxLength: 1),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
