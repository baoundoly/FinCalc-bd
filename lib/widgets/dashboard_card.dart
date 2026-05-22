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
    return OpenContainer(
      transitionType: ContainerTransitionType.fade,
      closedElevation: 0,
      openBuilder: (context, _) => child,
      closedBuilder: (context, action) => InkWell(
        onTap: action,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 18, offset: Offset(0, 8))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [module.color, AppColors.darkBg]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(module.icon, color: Colors.white),
                ),
                const Spacer(),
                Text(module.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(module.subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
