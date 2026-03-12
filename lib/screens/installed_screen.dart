import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/app_state.dart';
import '../theme/colors.dart';
import '../services/icon_service.dart';
import '../components/tool_detail_dialog.dart';
import '../components/activity_toggle_button.dart';
import '../components/micro_animated_button.dart';

class InstalledScreen extends StatefulWidget {
  const InstalledScreen({super.key});

  @override
  State<InstalledScreen> createState() => _InstalledScreenState();
}

class _InstalledScreenState extends State<InstalledScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: EdgeInsets.all(constraints.maxWidth < 600 ? 24.0 : 48.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Installed Tools',
                          style: GoogleFonts.inter(
                            fontSize: constraints.maxWidth < 600 ? 24 : 32, 
                            fontWeight: FontWeight.w800, 
                            letterSpacing: -1,
                            color: AppColors.textPrimary,
                          ),
                        ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                        const SizedBox(height: 8),
                        Text(
                          'Manage dependencies and applications currently installed via Homebrew.',
                          style: GoogleFonts.inter(
                            fontSize: constraints.maxWidth < 600 ? 14 : 16, 
                            color: AppColors.textSecondary
                          ),
                        ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: -0.1),
                      ],
                    ),
                  ),
                  const ActivityToggleButton(),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Refresh List',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceHighlight,
                      padding: const EdgeInsets.all(12),
                    ),
                    onPressed: () => context.read<AppState>().loadInstalledPackages(),
                  ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.8, 0.8)),
                ],
              ),
              const SizedBox(height: 32),
              TextField(
                style: GoogleFonts.inter(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search installed tools...',
                  hintStyle: GoogleFonts.inter(color: AppColors.textSecondary),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
              const SizedBox(height: 32),
              Expanded(
                child: Consumer<AppState>(
                  builder: (context, state, child) {
                    if (state.isLoadingInstalled) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                    }

                    var filteredPackages = state.installedPackages.where((p) {
                      return p.name.toLowerCase().contains(_searchQuery) ||
                             (p.description?.toLowerCase().contains(_searchQuery) ?? false);
                    }).toList();

                    if (filteredPackages.isEmpty) {
                      return Center(
                        child: Text(
                          'No installed tools match your search.',
                          style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 16),
                        ),
                      ).animate().fadeIn();
                    }

                    return GridView.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        mainAxisSpacing: 32,
                        crossAxisSpacing: 32,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: filteredPackages.length,
                      itemBuilder: (context, index) {
                        final pkg = filteredPackages[index];
                        return _PackageCard(
                          pkg: pkg,
                          onUninstall: () => _showUninstallDialog(context, pkg),
                        ).animate().fadeIn(duration: 400.ms, delay: (index * 40).ms).scale(begin: const Offset(0.9, 0.9));
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showToolDetails(BuildContext context, dynamic pkg) async {
    final state = context.read<AppState>();
    
    // Show dialog immediately with current (basic) data
    showDialog(
      context: context,
      builder: (context) => Consumer<AppState>(
        builder: (context, state, child) {
          return ToolDetailDialog(
            pkg: state.selectedPackage ?? pkg,
            isFetching: state.isFetchingDetails,
            isInstalled: true,
            onInstall: () {}, // Not needed for installed
            onUninstall: () => state.uninstall(pkg),
            onUpgrade: () => state.upgrade(pkg),
          );
        },
      ),
    ).then((_) => state.clearSelectedPackage());

    // Hydrate rich data in the background
    await state.showToolDetails(pkg);
  }

  void _showUninstallDialog(BuildContext context, pkg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Uninstall Tool?', style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        content: Text(
          'Are you sure you want to remove ${pkg.name}?',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), 
            child: Text('Cancel', style: GoogleFonts.inter(color: AppColors.textSecondary, fontWeight: FontWeight.w600))
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AppState>().uninstall(pkg);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              elevation: 4,
              shadowColor: AppColors.error.withAlpha(100),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text('Uninstall', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatefulWidget {
  final dynamic pkg;
  final VoidCallback onUninstall;

  const _PackageCard({required this.pkg, required this.onUninstall});

  @override
  State<_PackageCard> createState() => _PackageCardState();
}

class _PackageCardState extends State<_PackageCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final isCask = widget.pkg.isCask;
    final primaryColor = isCask ? AppColors.caskIcon : AppColors.formulaIcon;
    final gradient = isCask 
      ? const LinearGradient(colors: [Color(0xFFF43F5E), Color(0xFFFB7185)]) // Pink/Red for apps
      : const LinearGradient(colors: [Color(0xFF0EA5E9), Color(0xFF22D3EE)]); // Blue/Cyan for CLI
    
    final iconUrl = IconService.getIconUrl(widget.pkg);

    return GestureDetector(
      onTap: () => (context.findAncestorStateOfType<_InstalledScreenState>())?._showToolDetails(context, widget.pkg),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovering = true),
        onExit: (_) => setState(() => _isHovering = false),
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: _isHovering ? primaryColor.withAlpha(60) : AppColors.cardBorder,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovering ? primaryColor.withAlpha(30) : Colors.black.withAlpha(5),
              blurRadius: _isHovering ? 50 : 20,
              offset: Offset(0, _isHovering ? 25 : 10),
            ),
          ],
        ),
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(_isHovering ? -0.05 : 0.0)
          ..rotateY(_isHovering ? 0.05 : 0.0)
          ..scaleByDouble(_isHovering ? 1.05 : 1.0, _isHovering ? 1.05 : 1.0, 1.0, 1.0),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 4,
                child: Center(
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        if (_isHovering)
                          BoxShadow(
                            color: primaryColor.withAlpha(80),
                            blurRadius: 20,
                            spreadRadius: -5,
                          ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: iconUrl.isNotEmpty
                          ? Image.network(
                              iconUrl,
                              width: 80,
                              height: 80,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(gradient, isCask),
                            )
                          : _buildFallbackIcon(gradient, isCask),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.pkg.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'v${widget.pkg.version}',
                style: GoogleFonts.inter(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _isHovering ? 1.0 : 0.0,
                child: SizedBox(
                  height: 32,
                  width: double.infinity,
                  child: MicroAnimatedButton(
                    onPressed: widget.onUninstall,
                    label: 'Uninstall',
                    icon: Icons.delete_outline_rounded,
                    type: ButtonActionType.uninstall,
                    height: 32,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildFallbackIcon(Gradient gradient, bool isCask) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (gradient as LinearGradient).colors.first.withAlpha(80),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        isCask ? Icons.grid_view_rounded : Icons.terminal_rounded,
        color: Colors.white,
        size: 32,
      ),
    );
  }
}
