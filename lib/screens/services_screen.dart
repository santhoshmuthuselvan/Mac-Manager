import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/app_state.dart';
import '../models/brew_package.dart';
import '../theme/colors.dart';
import '../components/activity_toggle_button.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, child) {
        final services = state.services;
        
        return Padding(
          padding: const EdgeInsets.all(48.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Background Services',
                        style: GoogleFonts.inter(
                          fontSize: 32, 
                          fontWeight: FontWeight.w800, 
                          letterSpacing: -1,
                          color: AppColors.textPrimary,
                        ),
                      ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                      const SizedBox(height: 8),
                      Text(
                        'Monitor and control your databases, servers, and background daemons.',
                        style: GoogleFonts.inter(fontSize: 16, color: AppColors.textSecondary),
                      ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: -0.1),
                    ],
                  ),
                  Row(
                    children: [
                      const ActivityToggleButton(),
                      const SizedBox(width: 16),
                      IconButton(
                        onPressed: state.isLoadingServices ? null : () => state.loadServices(),
                        icon: const Icon(Icons.refresh_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceHighlight,
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 48),
              
              if (state.isLoadingServices && services.isEmpty)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else if (services.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.terminal_rounded, size: 64, color: AppColors.textSecondary.withAlpha(30)),
                        const SizedBox(height: 24),
                        Text(
                          'No background services found.',
                          style: GoogleFonts.inter(fontSize: 18, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Services like MySQL or Redis will appear here once installed.',
                          style: GoogleFonts.inter(color: AppColors.textSecondary.withAlpha(150)),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 400,
                      mainAxisExtent: 200,
                      crossAxisSpacing: 24,
                      mainAxisSpacing: 24,
                    ),
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return _ServiceCard(service: service);
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ServiceCard extends StatefulWidget {
  final BrewServiceItem service;

  const _ServiceCard({required this.service});

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final isRunning = widget.service.isRunning;
    final isError = widget.service.isError;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: _isHovering ? AppColors.primary.withAlpha(100) : AppColors.cardBorder,
            width: _isHovering ? 2 : 1,
          ),
          boxShadow: _isHovering ? [
            BoxShadow(
              color: AppColors.primary.withAlpha(30),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ] : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (isRunning ? AppColors.success : (isError ? AppColors.error : AppColors.textSecondary)).withAlpha(20),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isRunning ? Icons.play_arrow_rounded : (isError ? Icons.error_outline_rounded : Icons.stop_rounded),
                    color: isRunning ? AppColors.success : (isError ? AppColors.error : AppColors.textSecondary),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.service.name,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'User: ${widget.service.user ?? "root"}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: widget.service.status),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                if (!isRunning)
                  Expanded(
                    child: _ActionButton(
                      label: 'Start',
                      icon: Icons.play_arrow_rounded,
                      color: AppColors.success,
                      onPressed: () => state.manageService(widget.service.name, 'start'),
                    ),
                  )
                else
                  Expanded(
                    child: _ActionButton(
                      label: 'Stop',
                      icon: Icons.stop_rounded,
                      color: AppColors.error,
                      onPressed: () => state.manageService(widget.service.name, 'stop'),
                    ),
                  ),
                const SizedBox(width: 12),
                _ActionButton(
                  label: 'Restart',
                  icon: Icons.refresh_rounded,
                  color: AppColors.primary,
                  isIconOnly: true,
                  onPressed: () => state.manageService(widget.service.name, 'restart'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status.toLowerCase()) {
      case 'started':
      case 'running':
        color = AppColors.success;
        break;
      case 'error':
      case 'failed':
        color = AppColors.error;
        break;
      default:
        color = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final bool isIconOnly;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.isIconOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isIconOnly) {
      return IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        style: IconButton.styleFrom(
          backgroundColor: color.withAlpha(20),
          foregroundColor: color,
          padding: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
