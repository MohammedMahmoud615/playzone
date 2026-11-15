
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpInputWidget extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final bool enabled;

  const OtpInputWidget({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.enabled = true,
  });

  static const int otpLength = 6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    final code = controller.text;

    return GestureDetector(
      onTap: enabled ? focusNode.requestFocus : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // TextField الحقيقي
          Opacity(
            opacity: 0,
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: enabled,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: otpLength,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                ),
                onChanged: onChanged,
              ),
            ),
          ),

          // مربعات OTP
          IgnorePointer(
            child: Row(
              textDirection: TextDirection.ltr,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                otpLength,
                (index) {
                  final hasValue = index < code.length;

                  final isFocused =
                      focusNode.hasFocus &&
                      index == code.length &&
                      enabled;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 40,
                    height: 55,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isFocused
                            ? colors.primary
                            : colors.outline,
                        width: isFocused ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      hasValue ? code[index] : '',
                      style: textTheme.titleLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
