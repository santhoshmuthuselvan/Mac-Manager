import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/app_state.dart';
import '../theme/colors.dart';

class ActivityToggleButton extends StatelessWidget {
  const ActivityToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, child) {
        final activeCount = state.operations.where((op) => !op.isDone).length;
        final isShowing = state.showActivity;

        return InkWell(
          onTap: () => state.toggleActivity(),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: 300.ms,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isShowing ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (isShowing ? AppColors.primary : Colors.black).withAlpha(20),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border.all(
                color: isShowing ? AppColors.primary : AppColors.cardBorder,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.history_rounded, 
                  size: 18, 
                  color: isShowing ? Colors.white : AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Activity',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isShowing ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                if (activeCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isShowing ? Colors.white : AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ).animate(onPlay: (c) => c.repeat()).scale(
                    begin: const Offset(0.8, 0.8),
                    end: const Offset(1.2, 1.2),
                    duration: 600.ms,
                    curve: Curves.easeInOut,
                  ).then().scale(
                    begin: const Offset(1.2, 1.2),
                    end: const Offset(0.8, 0.8),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
