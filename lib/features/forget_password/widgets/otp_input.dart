import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class OtpInput extends StatelessWidget {
  const OtpInput({
    super.key,
    required this.controller,
    required this.focusNode,
    this.length = 4,
    this.hasError = false,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int length;
  final bool hasError;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxSize = math.min(
          60.0,
          (constraints.maxWidth - _gap * (length - 1)) / length,
        );

        return Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([controller, focusNode]),
              builder: (context, _) {
                final code = controller.text;
                final activeIndex = code.length >= length
                    ? length - 1
                    : code.length;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(length, (i) {
                    return Padding(
                      padding: EdgeInsets.only(left: i == 0 ? 0 : _gap),
                      child: _OtpBox(
                        size: boxSize,
                        char: i < code.length ? code[i] : '',
                        isActive: focusNode.hasFocus && i == activeIndex,
                        hasError: hasError,
                      ),
                    );
                  }),
                );
              },
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(length),
                  ],
                  showCursor: false,
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (value) {
                    onChanged?.call(value);
                    if (value.length == length) onCompleted?.call(value);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.size,
    required this.char,
    required this.isActive,
    required this.hasError,
  });

  final double size;
  final String char;
  final bool isActive;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError ? AppColors.error : AppColors.primaryMedium;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: isActive ? 2.5 : 1.5),
      ),
      child: Text(
        char,
        style: AppTextStyles.headlineMedium.copyWith(
          fontSize: 22.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
