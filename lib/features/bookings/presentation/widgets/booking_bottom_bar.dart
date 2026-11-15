
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playzone/core/utils/slot_generator.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:simple_animations/simple_animations.dart';

class BookingBottomBar extends StatefulWidget {
  final FieldEntity field;
  final TimeSlot? selectedSlot;

  // العربون للحجز العادي.
  final ValueChanged<double> onConfirmBooking;

  // هل لدى المستخدم مكافأة مجانية متاحة؟
  final bool hasFreeHourReward;

  // تنفيذ الحجز المجاني.
  final VoidCallback onFreeBooking;

  const BookingBottomBar({
    super.key,
    required this.field,
    required this.selectedSlot,
    required this.onConfirmBooking,
    this.hasFreeHourReward = false,
    required this.onFreeBooking,
  });

  @override
  State<BookingBottomBar> createState() => _BookingBottomBarState();
}

class _BookingBottomBarState extends State<BookingBottomBar> {
  late final TextEditingController _depositController;
  bool _useFreeHour = false;

  @override
  void initState() {
    super.initState();
    _depositController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant BookingBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.hasFreeHourReward) {
      _useFreeHour = false;
    }
  }

  @override
  void dispose() {
    _depositController.dispose();
    super.dispose();
  }

  double? get _depositAmount {
    final text = _depositController.text.trim();

    if (text.isEmpty) return null;

    return double.tryParse(text);
  }

  bool get _isDepositValid {
    final deposit = _depositAmount;

    return deposit != null &&
        deposit >= 1000 &&
        deposit <= widget.field.pricePerHour;
  }

  void _confirmBooking() {
    if (widget.selectedSlot == null) return;

    FocusScope.of(context).unfocus();

    if (_useFreeHour) {
      widget.onFreeBooking();
      return;
    }

    if (!_isDepositValid) return;

    widget.onConfirmBooking(_depositAmount!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final bool hasSelectedSlot = widget.selectedSlot != null;
    final double fieldPrice = widget.field.pricePerHour;
    final deposit = _depositAmount;

    final bool exceedsPrice = deposit != null && deposit > fieldPrice;
    final bool canConfirm = hasSelectedSlot &&
        (_useFreeHour || _isDepositValid);

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: PlayAnimationBuilder<Movie>(
          tween: MovieTween()
            ..tween(
              'y',
              Tween<double>(begin: 120, end: 0),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutBack,
            )
            ..tween(
              'scale',
              Tween<double>(begin: 0.92, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutBack,
            )
            ..tween(
              'opacity',
              Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOut,
            ),
          duration: const Duration(milliseconds: 900),
          builder: (context, value, child) {
            final y = value.get('y') as double;
            final scale = value.get('scale') as double;
            final opacity = value.get('opacity') as double;

            return Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, y),
                child: Transform.scale(
                  alignment: Alignment.bottomCenter,
                  scale: scale,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      border: Border(
                        top: BorderSide(
                          color: colorScheme.outline,
                          width: 1,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.25),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // خيار استخدام الساعة المجانية.
                        if (widget.hasFreeHourReward)
                          CheckboxListTile(
                            value: _useFreeHour,
                            onChanged: (value) {
                              setState(() {
                                _useFreeHour = value ?? false;
                              });
                            },
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            secondary: Icon(
                              Icons.card_giftcard,
                              color: colorScheme.primary,
                            ),
                            title: const Text(
                              'استخدام الساعة المجانية',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: const Text(
                              'ساعة واحدة دون عربون أو دفع',
                            ),
                          ),

                        // إخفاء العربون عند استخدام المكافأة.
                        if (!_useFreeHour) ...[
                          TextField(
                            controller: _depositController,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.rtl,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: 'مبلغ العربون',
                              hintText: 'أدخل مبلغ العربون بالريال اليمني',
                              prefixIcon: const Icon(
                                Icons.account_balance_wallet_outlined,
                              ),
                              suffixText: 'ريال',
                              errorText: exceedsPrice
                                  ? 'العربون لا يمكن أن يتجاوز سعر الحجز'
                                  : null,
                              filled: true,
                              fillColor:
                                  colorScheme.surfaceContainerHighest,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: colorScheme.outline,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: colorScheme.primary,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'سعر الحجز',
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  AnimatedSwitcher(
                                    duration:
                                        const Duration(milliseconds: 300),
                                    child: Text(
                                      !hasSelectedSlot
                                          ? 'اختر وقتًا'
                                          : _useFreeHour
                                              ? 'مجانًا'
                                              : '${fieldPrice.toStringAsFixed(0)} ريال',
                                      key: ValueKey(
                                        '${hasSelectedSlot}_$_useFreeHour',
                                      ),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        color: _useFreeHour
                                            ? Colors.green
                                            : colorScheme.primary,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 52,
                                child: ElevatedButton(
                                  onPressed:
                                      canConfirm ? _confirmBooking : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _useFreeHour
                                        ? Colors.green
                                        : colorScheme.primary,
                                    foregroundColor: colorScheme.onPrimary,
                                    disabledBackgroundColor:
                                        colorScheme.surfaceContainerHighest,
                                    disabledForegroundColor:
                                        colorScheme.onSurfaceVariant,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _useFreeHour
                                            ? Icons.card_giftcard
                                            : Icons.check_circle_outline,
                                        size: 21,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          !hasSelectedSlot
                                              ? 'اختر وقت الحجز'
                                              : _useFreeHour
                                                  ? 'احجز مجانًا'
                                                  : canConfirm
                                                      ? 'تأكيد الحجز'
                                                      : 'أدخل العربون',
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
