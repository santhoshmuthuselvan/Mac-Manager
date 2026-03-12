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

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _searchController = TextEditingController();

  void _performSearch() {
    if (_searchController.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    context.read<AppState>().search(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;
        
        return Padding(
          padding: EdgeInsets.all(isCompact ? 24.0 : 48.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Discover & Install',
                    style: GoogleFonts.inter(
                      fontSize: isCompact ? 24 : 32, 
                      fontWeight: FontWeight.w800, 
                      letterSpacing: -1,
                      color: AppColors.textPrimary,
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                  const ActivityToggleButton(),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Search the Homebrew registry for new CLI tools and macOS applications.',
                style: GoogleFonts.inter(
                  fontSize: isCompact ? 14 : 16, 
                  color: AppColors.textSecondary
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: -0.1),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: GoogleFonts.inter(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search for developer tools (e.g., node, docker, figma)...',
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
                      onSubmitted: (_) => _performSearch(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _performSearch,
                    icon: const Icon(Icons.travel_explore_rounded, size: 20),
                    label: Text(
                      isCompact ? '' : 'Search', 
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold)
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 16 : 32, 
                        vertical: 20
                      ),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shadowColor: AppColors.primary.withAlpha(100),
                      elevation: 8,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
              const SizedBox(height: 32),
              Expanded(
                child: Consumer<AppState>(
                  builder: (context, state, child) {
                    if (state.isSearching) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(color: AppColors.primary),
                            const SizedBox(height: 24),
                            Text(
                              'Searching Homebrew...',
                              style: GoogleFonts.inter(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ).animate().fadeIn();
                    }

                    if (state.searchResults.isEmpty && _searchController.text.isNotEmpty) {
                      return Center(
                        child: Text(
                          'No tools found matching "${_searchController.text}".',
                          style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 16),
                        ),
                      ).animate().fadeIn();
                    } else if (state.searchResults.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.explore_off_rounded, size: 64, color: AppColors.textSecondary.withAlpha(50)),
                            const SizedBox(height: 16),
                            Text(
                              'Enter a search term above to begin.',
                              style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 16),
                            ),
                          ],
                        ),
                      ).animate().fadeIn();
                    }

                    return GridView.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 220,
                        mainAxisSpacing: 32,
                        crossAxisSpacing: 32,
                        childAspectRatio: 0.58,
                      ),
                      itemCount: state.searchResults.length,
                      itemBuilder: (context, index) {
                        final pkg = state.searchResults[index];
                        final isInstalled = state.installedPackages.any((p) => p.name == pkg.name);

                        return _DiscoverCard(
                          pkg: pkg,
                          isInstalled: isInstalled,
                          onInstall: () => context.read<AppState>().install(pkg),
                        ).animate().fadeIn(duration: 400.ms, delay: (index * 40).ms).scale(begin: const Offset(0.9, 0.9));
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  void _showToolDetails(BuildContext context, dynamic pkg, bool isInstalled) async {
    final state = context.read<AppState>();
    
    showDialog(
      context: context,
      builder: (context) => Consumer<AppState>(
        builder: (context, state, child) {
          return ToolDetailDialog(
            pkg: state.selectedPackage ?? pkg,
            isFetching: state.isFetchingDetails,
            isInstalled: isInstalled,
            onInstall: () => state.install(pkg),
            onUninstall: () => state.uninstall(pkg),
            onUpgrade: () => state.upgrade(pkg),
          );
        },
      ),
    ).then((_) => state.clearSelectedPackage());

    await state.showToolDetails(pkg);
  }
}

class _DiscoverCard extends StatefulWidget {
  final dynamic pkg;
  final bool isInstalled;
  final VoidCallback onInstall;

  const _DiscoverCard({
    required this.pkg, 
    required this.isInstalled, 
    required this.onInstall
  });

  @override
  State<_DiscoverCard> createState() => _DiscoverCardState();
}

class _DiscoverCardState extends State<_DiscoverCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final isCask = widget.pkg.isCask;
    final primaryColor = isCask ? AppColors.caskIcon : AppColors.formulaIcon;
    final gradient = isCask 
      ? const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)]) // Purple for apps
      : const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF67E8F9)]); // Cyan for CLI
    
    final iconUrl = IconService.getIconUrl(widget.pkg);

    return GestureDetector(
      onTap: () => (context.findAncestorStateOfType<_DiscoverScreenState>())?._showToolDetails(context, widget.pkg, widget.isInstalled),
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
                              width: 70,
                              height: 70,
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
                isCask ? 'Cask' : 'Formula',
                style: GoogleFonts.inter(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _isHovering ? 1.0 : 0.0,
                  child: MicroAnimatedButton(
                    onPressed: widget.isInstalled ? null : widget.onInstall,
                    label: widget.isInstalled ? 'Installed' : 'Install',
                    icon: widget.isInstalled ? Icons.check_circle_rounded : Icons.download_rounded,
                    type: widget.isInstalled ? ButtonActionType.generic : ButtonActionType.install,
                    height: 40,
                    backgroundColor: widget.isInstalled ? AppColors.success.withAlpha(40) : null,
                    foregroundColor: widget.isInstalled ? AppColors.success : null,
                  ),
                ),
                const SizedBox(height: 4), // Tiny bit of bottom breathing room
              ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildFallbackIcon(Gradient gradient, bool isCask) {
    return Container(
      width: 70,
      height: 70,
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
