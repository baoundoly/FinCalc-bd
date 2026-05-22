import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/calculator_module.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard({super.key, required this.module, required this.child});

  final CalculatorModule module;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final accent = module.color.shiftLightness(-0.18);
    return OpenContainer(
      transitionType: ContainerTransitionType.fade,
      closedElevation: 0,
      openBuilder: (context, _) => child,
      closedBuilder: (context, action) => InkWell(
        onTap: action,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [module.color, accent],
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: module.color.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(module.icon, color: Colors.white),
                ),
                const Spacer(),
                Text(
                  module.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  module.subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
