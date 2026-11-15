import 'package:flutter/material.dart';

class BookingSelectBottom extends StatefulWidget {
  const BookingSelectBottom({
    super.key,
    required this.select,
    this.initialState = 'pending',
    
  });

  final ValueChanged<String> select;
  final String initialState;

  @override
  State<BookingSelectBottom> createState() =>
      _BookingSelectBottomState();
}

class _BookingSelectBottomState extends State<BookingSelectBottom> {
  late String selectedState;

  static const List<_BookingTab> _tabs = [
    _BookingTab(
      title: 'معلقة',
      value: 'pending',
    ),
    _BookingTab(
      title: 'المؤكدة',
      value: 'completed',
    ),
    _BookingTab(
      title: 'المجانية',
      value: 'confirmed',
    ),
    _BookingTab(
      title: 'المنتهية',
      value: 'no_show',
    ),
  ];

  @override
  void initState() {
    super.initState();
    selectedState = _validState(widget.initialState);
  }

  String _validState(String value) {
    return _tabs.any((tab) => tab.value == value)
        ? value
        : 'pending';
  }

  @override
  void didUpdateWidget(covariant BookingSelectBottom oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialState != widget.initialState) {
      selectedState = _validState(widget.initialState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
      
      ),
      child: Row(
        children: _tabs.map((tab) {
          final selected = selectedState == tab.value;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Material(
                color: selected
                    ? colors.primary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () {
                    if (selected) return;

                    setState(() {
                      selectedState = tab.value;
                    });

                    widget.select(tab.value);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tab.title,
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: selected
                              ? colors.onPrimary
                              : colors.onSurfaceVariant,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w100,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BookingTab {
  final String title;
  final String value;

  const _BookingTab({
    required this.title,
    required this.value,
  });
}