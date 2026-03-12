import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/app_state.dart';
import '../theme/colors.dart';
import '../components/activity_toggle_button.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(48.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Environment Overview',
                      style: GoogleFonts.inter(
                        fontSize: 32, 
                        fontWeight: FontWeight.w800, 
                        letterSpacing: -1,
                        color: AppColors.textPrimary,
                      ),
                    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                    const SizedBox(height: 8),
                    Text(
                      'Monitor and manage your Mac development tools.',
                      style: GoogleFonts.inter(fontSize: 16, color: AppColors.textSecondary),
                    ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: -0.1),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const ActivityToggleButton(),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withAlpha(30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'System Optimized',
                      style: GoogleFonts.inter(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms).scale(),
            ],
          ),
          const SizedBox(height: 48),
          Consumer<AppState>(
            builder: (context, state, child) {
              if (state.isLoadingInstalled) {
                return const SizedBox(
                  height: 200,
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }

              final total = state.installedPackages.length;
              final casks = state.installedPackages.where((p) => p.isCask).length;
              final formulae = total - casks;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = (constraints.maxWidth - 48) / 3;
                      final minWidth = 240.0;
                      
                      return Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        children: [
                          _StatCard(
                            width: cardWidth < minWidth ? constraints.maxWidth : cardWidth,
                            title: 'Total Installed', 
                            value: total.toString(), 
                            gradient: const LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)]),
                            icon: Icons.apps_rounded,
                          ),
                          _StatCard(
                            width: cardWidth < minWidth ? constraints.maxWidth : cardWidth,
                            title: 'Formulae (CLI)', 
                            value: formulae.toString(), 
                            gradient: const LinearGradient(colors: [Color(0xFF0EA5E9), Color(0xFF22D3EE)]),
                            icon: Icons.terminal_rounded,
                          ),
                          _StatCard(
                            width: cardWidth < minWidth ? constraints.maxWidth : cardWidth,
                            title: 'Casks (Apps)', 
                            value: casks.toString(), 
                            gradient: const LinearGradient(colors: [Color(0xFFF43F5E), Color(0xFFFB7185)]),
                            icon: Icons.grid_view_rounded,
                          ),
                        ],
                      ).animate().fadeIn(duration: 500.ms, curve: Curves.easeOut).slideY(begin: 0.2);
                    },
                  ),
                  const SizedBox(height: 48),
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.success.withAlpha(20),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.health_and_safety_rounded, color: AppColors.success, size: 32),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'System Health Status',
                                style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Your Homebrew environment is healthy and all packages are accessible.',
                                style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.success.withAlpha(100),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            'HEALTHY', 
                            style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)
                          ),
                        )
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatefulWidget {
  final String title;
  final String value;
  final Gradient gradient;
  final IconData icon;
  final double width;

  const _StatCard({
    required this.title, 
    required this.value, 
    required this.gradient, 
    required this.icon,
    required this.width,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        width: widget.width,
        padding: const EdgeInsets.all(24),
        transform: Matrix4.identity()..translateByDouble(0.0, _isHovering ? -8.0 : 0.0, 0.0, 1.0),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _isHovering ? (widget.gradient as LinearGradient).colors.first.withAlpha(100) : AppColors.cardBorder, 
            width: 1
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovering 
                  ? (widget.gradient as LinearGradient).colors.first.withAlpha(40) 
                  : Colors.black.withAlpha(10),
              blurRadius: _isHovering ? 40 : 20,
              offset: Offset(0, _isHovering ? 20 : 10),
            ),
          ]
        ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: widget.gradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: (widget.gradient as LinearGradient).colors.first.withAlpha(80),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 24),
                  ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: _isHovering ? 1.0 : 0.0,
                    child: Icon(Icons.arrow_forward_rounded, color: (widget.gradient as LinearGradient).colors.first, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                widget.title,
                style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                widget.value,
                style: GoogleFonts.inter(
                  color: AppColors.textPrimary, 
                  fontSize: 40, 
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.5,
                ),
              ),
            ],
          ),
        ),
    );
  }
}
