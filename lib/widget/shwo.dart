
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class Show {
  static void dialog({
    required BuildContext context,
    required String title,
    required String content,
    required String icon,
    int waitSeconds = 0,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return _CountdownDialog(
          title: title,
          content: content,
          icon: icon,
          waitSeconds: waitSeconds,
        );
      },
    );
  }
}

class _CountdownDialog extends StatefulWidget {
  final String title;
  final String content;
  final String icon;
  final int waitSeconds;

  const _CountdownDialog({
    required this.title,
    required this.content,
    required this.icon,
    required this.waitSeconds,
  });

  @override
  State<_CountdownDialog> createState() => _CountdownDialogState();
}

class _CountdownDialogState extends State<_CountdownDialog> {
  late int _seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _seconds = widget.waitSeconds;

    if (_seconds > 0) {
      _timer = Timer.periodic(
        const Duration(seconds: 1),
        (timer) {
          if (!mounted) {
            timer.cancel();
            return;
          }

          if (_seconds <= 1) {
            timer.cancel();
            setState(() {
              _seconds = 0;
            });
          } else {
            setState(() {
              _seconds--;
            });
          }
        },
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor =
        theme.brightness == Brightness.light
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.onPrimaryContainer;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Lottie.asset(
            widget.icon,
            width: 100,
            height: 100,
            fit: BoxFit.contain,
          ),
        ),
      ),
      title: Text(
        widget.title,
        style:Theme.of(context).textTheme.headlineSmall,

        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.content,
            style:Theme.of(context).textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
          if (_seconds > 0) ...[
            const SizedBox(height: 15),
            Text(
              'الوقت المتبقي: $_seconds ثانية',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _seconds > 0
                ? null
                : () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              _seconds > 0
                  ? 'انتظر $_seconds ثانية'
                  : 'حسنًا، إعادة المحاولة',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
