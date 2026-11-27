import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/order_status.dart';

class StepRow extends StatefulWidget {
  final String status;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;

  const StepRow({
    super.key,
    required this.status,
    required this.isDone,
    required this.isCurrent,
    required this.isLast,
  });

  @override
  State<StepRow> createState() => _StepRowState();
}

class _StepRowState extends State<StepRow> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = widget.isDone || widget.isCurrent;
    final color = active ? AppColors.primary : Colors.grey.withAlpha(120);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, child) {
                    final glow = widget.isCurrent ? _pulse.value * 10 : 0.0;
                    return Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isDone
                            ? AppColors.primary
                            : Colors.transparent,
                        border: Border.all(color: color, width: 2.5),
                        boxShadow: widget.isCurrent
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withAlpha(90),
                                  blurRadius: glow,
                                  spreadRadius: glow / 2,
                                ),
                              ]
                            : null,
                      ),
                      child: widget.isDone
                          ? const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: Colors.white,
                            )
                          : null,
                    );
                  },
                ),
                if (!widget.isLast)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 3,
                      color: widget.isDone
                          ? AppColors.primary
                          : Colors.grey.withAlpha(70),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: widget.isLast ? 0 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${OrderStatus.emoji(widget.status)}  ${OrderStatus.label(widget.status)}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: widget.isCurrent
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: active ? null : Colors.grey,
                    ),
                  ),
                  if (widget.isCurrent)
                    Text(
                      OrderStatus.hint(widget.status),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
