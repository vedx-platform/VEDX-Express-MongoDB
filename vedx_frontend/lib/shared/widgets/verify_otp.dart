import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class AppVerifyOtpWidget extends StatefulWidget {
  final String phoneNumber;
  final Future<void> Function(String otp) onVerified;
  final Future<void> Function()? onResend;
  final int resendDurationSeconds;
  const AppVerifyOtpWidget({
    super.key,
    required this.phoneNumber,
    required this.onVerified,
    this.onResend,
    this.resendDurationSeconds = 30,
  });

  @override
  State<AppVerifyOtpWidget> createState() => _AppVerifyOtpWidgetState();
}

class _AppVerifyOtpWidgetState extends State<AppVerifyOtpWidget>
    with CodeAutoFill {
  final _otpController = TextEditingController();
  final _focusNode = FocusNode();
  bool _isLoading = false;
  bool _isResendEnabled = false;
  int _resendTimer = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _otpController.addListener(_onOtpChanged);
    _focusNode.addListener(_onFocusChanged);
    _resendTimer = widget.resendDurationSeconds;
    _isResendEnabled = false;
    listenForCode();
    _startTimer();
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _focusNode.removeListener(_onFocusChanged);
    _otpController.removeListener(_onOtpChanged);
    _otpController.dispose();
    _focusNode.dispose();
    SmsAutoFill().unregisterListener();
    super.dispose();
  }

  void _onOtpChanged() {
    if (mounted) {
      setState(() {});
      if (_otpController.text.length == 6) {
        _verifyOtp();
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _resendTimer--;
          if (_resendTimer <= 0) {
            timer.cancel();
            _isResendEnabled = true;
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void codeUpdated() {
    if (code != null && code!.length == 6) {
      _otpController.text = code!;
      _verifyOtp();
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text;
    if (otp.length != 6 || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.onVerified(otp);
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _resendOtp() async {
    if (!_isResendEnabled || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.onResend?.call();
      _otpController.clear();
      setState(() {
        _resendTimer = widget.resendDurationSeconds;
        _isResendEnabled = false;
      });
      _startTimer();
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildOtpField(BuildContext context) {
    final text = _otpController.text;
    final isFocused = _focusNode.hasFocus;

    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. Visual Box Display (BEHIND)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(6, (index) {
              final hasChar = text.length > index;
              final char = hasChar ? text[index] : '';
              final isCurrentBoxFocused =
                  isFocused &&
                  (text.length == index || (text.length == 6 && index == 5));

              return Container(
                width: 44,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow(context),
                  border: Border.all(
                    color: isCurrentBoxFocused
                        ? AppColors.primary(context)
                        : AppColors.outline(context).withValues(alpha: 0.6),
                    width: isCurrentBoxFocused ? 2.0 : 1.0,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppText.headlineMedium(
                  char,
                  color: AppColors.onSurface(context),
                  fontWeight: FontWeight.bold,
                ),
              );
            }),
          ),

          // 2. Native Transparent Input Field (ON TOP)
          Positioned.fill(
            child: TextField(
              controller: _otpController,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 6,
              autofocus: true,
              showCursor: false,
              cursorColor: Colors.transparent,
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                counterText: '',
                fillColor: Colors.transparent,
                filled: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildOtpField(context),
          const SizedBox(height: AppSpacing.xl),

          AppButton(
            label: "Verify OTP",
            isLoading: _isLoading,
            isEnabled: _otpController.text.length == 6,
            onPressed: _verifyOtp,
          ),
          const SizedBox(height: AppSpacing.lg),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppText.bodyMedium(
                "Didn't get OTP? ",
                color: AppColors.onSurfaceVariant(context),
              ),
              GestureDetector(
                onTap: _isResendEnabled && !_isLoading ? _resendOtp : null,
                child: AppText.bodyMedium(
                  _isResendEnabled ? "Resend" : "Resend in ${_resendTimer}s",
                  fontWeight: FontWeight.bold,
                  color: _isResendEnabled
                      ? AppColors.primary(context)
                      : AppColors.disabledForeground(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
