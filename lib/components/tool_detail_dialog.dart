import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'micro_animated_button.dart';

import '../models/brew_package.dart';
import '../services/icon_service.dart';
import '../theme/colors.dart';

class ToolDetailDialog extends StatelessWidget {
  final BrewPackage pkg;
  final bool isFetching;
  final VoidCallback onInstall;
  final VoidCallback onUninstall;
  final VoidCallback onUpgrade;
  final bool isInstalled;

  const ToolDetailDialog({
    super.key,
    required this.pkg,
    required this.isFetching,
    required this.onInstall,
    required this.onUninstall,
    required this.onUpgrade,
    required this.isInstalled,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = pkg.isCask ? AppColors.caskIcon : AppColors.formulaIcon;
    final iconUrl = IconService.getIconUrl(pkg);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
      child: Container(
        width: 800,
        height: 700,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: AppColors.cardBorder, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(40),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: Column(
            children: [
              // Header Section
              _buildHeader(primaryColor, iconUrl, context),
              
              // Content Area
              Expanded(
                child: isFetching
                    ? _buildLoadingState()
                    : _buildRichContent(context),
              ),
              
              // Footer / Actions
              _buildFooter(context),
            ],
          ),
        ),
      ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildHeader(Color primaryColor, String iconUrl, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      color: primaryColor.withAlpha(15),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withAlpha(30),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: iconUrl.isNotEmpty
                  ? Image.network(
                      iconUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        pkg.isCask ? Icons.grid_view_rounded : Icons.terminal_rounded,
                        size: 48,
                        color: primaryColor,
                      ),
                    )
                  : Icon(
                      pkg.isCask ? Icons.grid_view_rounded : Icons.terminal_rounded,
                      size: 48,
                      color: primaryColor,
                    ),
            ),
          ),
          const SizedBox(width: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      pkg.name,
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (isInstalled)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.success.withAlpha(30),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Installed',
                          style: GoogleFonts.inter(
                            color: AppColors.success,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Version ${pkg.version}${pkg.isOutdated ? " (Update Available)" : ""}',
                  style: GoogleFonts.inter(
                    color: pkg.isOutdated ? AppColors.warning : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    _buildInfoBadge(pkg.isCask ? 'macOS App' : 'CLI Tool', primaryColor),
                    if (pkg.installedSize != null)
                      _buildInfoBadge('${pkg.installedSize}MB', AppColors.textSecondary),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, size: 28),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withAlpha(10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(strokeWidth: 3),
          const SizedBox(height: 24),
          Text(
            'Fetching performance data...',
            style: GoogleFonts.inter(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildRichContent(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(40),
      children: [
        // Description
        _buildSectionHeader('Description'),
        Text(
          pkg.description ?? 'No description available.',
          style: GoogleFonts.inter(
            fontSize: 16,
            height: 1.6,
            color: AppColors.textPrimary.withAlpha(200),
          ),
        ),
        const SizedBox(height: 32),

        if (pkg.homepage != null) ...[
          _buildSectionHeader('Website'),
          InkWell(
            onTap: () {
              final uri = Uri.tryParse(pkg.homepage!);
              if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
                launchUrl(uri);
              }
            },
            child: Row(
              children: [
                const Icon(Icons.language_rounded, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  pkg.homepage!,
                  style: GoogleFonts.inter(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],

        // Dependencies
        if (pkg.dependencies.isNotEmpty) ...[
          _buildSectionHeader('Dependencies'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: pkg.dependencies.map((d) => _buildDependencyChip(d)).toList(),
          ),
          const SizedBox(height: 32),
        ],

        // Analytics
        if (pkg.analytics != null) ...[
          _buildSectionHeader('Common Popularity (30d Downloads)'),
          _buildAnalyticsCard(),
          const SizedBox(height: 32),
        ],

        // Caveats
        if (pkg.caveats != null && pkg.caveats!.isNotEmpty) ...[
          _buildSectionHeader('Caveats'),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.warning.withAlpha(15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.warning.withAlpha(30)),
            ),
            child: Text(
              pkg.caveats!,
              style: GoogleFonts.firaCode(
                fontSize: 12,
                color: Colors.orange.shade900,
                height: 1.4,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final canUpdate = isInstalled && pkg.isOutdated;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(
        children: [
          if (isInstalled) ...[
            Expanded(
              child: MicroAnimatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onUninstall();
                },
                label: 'Uninstall',
                icon: Icons.delete_outline_rounded,
                type: ButtonActionType.uninstall,
              ),
            ),
            const SizedBox(width: 20),
            if (canUpdate) ...[
              Expanded(
                child: MicroAnimatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onUpgrade();
                  },
                  label: 'Update Now',
                  icon: Icons.system_update_alt_rounded,
                  type: ButtonActionType.update,
                ),
              ),
              const SizedBox(width: 20),
            ],
          ] else
            Expanded(
              child: MicroAnimatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onInstall();
                },
                label: 'Install Tool',
                icon: Icons.download_rounded,
                type: ButtonActionType.install,
                height: 64,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: AppColors.textSecondary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildInfoBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          color: color.computeLuminance() < 0.5 ? color : color.withAlpha(200),
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildDependencyChip(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighlight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        name,
        style: GoogleFonts.firaCode(fontSize: 12, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildAnalyticsCard() {
    final count = pkg.analytics?['30d']?.toString() ?? 'N/A';
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withAlpha(20), AppColors.primary.withAlpha(5)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withAlpha(30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.trending_up_rounded, size: 40, color: AppColors.primary),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
              Text(
                'downloads in the last 30 days',
                style: GoogleFonts.inter(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
