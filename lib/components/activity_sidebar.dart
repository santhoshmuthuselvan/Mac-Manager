import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/brew_operation.dart';
import '../providers/app_state.dart';
import '../services/icon_service.dart';
import '../theme/colors.dart';

class ActivitySidebar extends StatelessWidget {
  const ActivitySidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: 360,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(180),
            border: Border(left: BorderSide(color: Colors.white.withAlpha(50), width: 1.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 40,
                offset: const Offset(-15, 0),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              Expanded(
                child: Consumer<AppState>(
                  builder: (context, state, child) {
                    if (state.operations.isEmpty) {
                      return _buildEmptyState();
                    }
                    
                    final sortedOps = state.operations.reversed.toList();
                    
                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      itemCount: sortedOps.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) => _OperationItem(op: sortedOps[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 64, 24, 24),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.cardBorder.withAlpha(80))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.history_rounded, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Text(
            'Activity',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -0.8,
            ),
          ),
          const Spacer(),
          Consumer<AppState>(
            builder: (context, state, child) {
              final showClear = state.operations.any((op) => op.isDone);
              return AnimatedOpacity(
                duration: 300.ms,
                opacity: showClear ? 1.0 : 0.0,
                child: TextButton(
                  onPressed: showClear ? () => state.clearCompletedOperations() : null,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    'Clear All',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              );
            }
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(10),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_awesome_rounded, size: 64, color: AppColors.primary.withAlpha(80)),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1.1, 1.1),
            duration: 2.seconds,
            curve: Curves.easeInOut,
          ),
          const SizedBox(height: 32),
          Text(
            'All Quiet Here',
            style: GoogleFonts.inter(
              fontSize: 20,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Your background tasks and installations will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),
    );
  }
}

class _OperationItem extends StatefulWidget {
  final BrewOperation op;

  const _OperationItem({required this.op});

  @override
  State<_OperationItem> createState() => _OperationItemState();
}

class _OperationItemState extends State<_OperationItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final op = widget.op;
    final isRunning = op.status == OperationStatus.running;
    final isSuccess = op.status == OperationStatus.success;
    final isError = op.status == OperationStatus.error;
    
    Color statusColor = AppColors.primary;
    if (isSuccess) statusColor = AppColors.success;
    if (isError) statusColor = AppColors.error;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: 300.ms,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isRunning ? AppColors.primary.withAlpha(40) : (_isHovering ? AppColors.primary.withAlpha(80) : AppColors.cardBorder.withAlpha(100)),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (isRunning ? AppColors.primary : Colors.black).withAlpha(_isHovering || isRunning ? 20 : 5),
              blurRadius: _isHovering || isRunning ? 20 : 10,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHighlight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.network(
                        IconService.getIconUrlByName(op.packageName, op.isCask),
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => 
                          Icon(op.isCask ? Icons.grid_view_rounded : Icons.terminal_rounded, size: 20, color: statusColor),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        op.packageName,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              op.type.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w900,
                                fontSize: 9,
                                color: statusColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!isRunning)
                            Text(
                              isSuccess ? 'Completed' : 'Failed',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isSuccess)
                  const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22)
                else if (isError)
                  const Icon(Icons.error_rounded, color: AppColors.error, size: 22)
                else
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ).animate(onPlay: (c) => c.repeat()).rotate(duration: 2.seconds),
              ],
            ),
            if (isRunning) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  backgroundColor: AppColors.primary.withAlpha(20),
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 1.5.seconds, color: Colors.white.withAlpha(100)),
            ],
            if (op.message != null && !isRunning) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: (isError ? AppColors.error : AppColors.success).withAlpha(10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  op.message!,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isError ? AppColors.error : AppColors.success,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05, curve: Curves.easeOutCubic);
  }
}
