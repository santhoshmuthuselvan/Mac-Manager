import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'providers/app_state.dart';
import 'screens/dashboard_screen.dart';
import 'screens/installed_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/maintenance_screen.dart';
import 'screens/services_screen.dart';
import 'screens/stacks_screen.dart';
import 'components/activity_sidebar.dart';
import 'components/welcome_overlay.dart';
import 'components/command_palette.dart';
import 'theme/colors.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mac Environment Manager',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.success,
          surface: AppColors.surface,
          error: AppColors.error,
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.light().textTheme,
        ).apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surface,
          elevation: 2,
          shadowColor: AppColors.cardShadow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
      home: const MainLayout(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {

  final List<Widget> _screens = [
    const DashboardScreen(),
    const InstalledScreen(),
    const DiscoverScreen(),
    const MaintenanceScreen(),
    const ServicesScreen(),
    const StacksScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () {
          context.read<AppState>().toggleCommandPalette();
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          body: Consumer<AppState>(
            builder: (context, state, child) {
              return Stack(
            fit: StackFit.expand,
            children: [
              Row(
                children: [
                  // Floating Premium Sidebar
                  AnimatedContainer(
                    duration: 500.ms,
                    curve: Curves.easeOutBack,
                    width: state.isSidebarCollapsed ? 90 : 280,
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(200),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: AppColors.cardBorder.withAlpha(100)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(30),
                          blurRadius: 30,
                          offset: const Offset(10, 0),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 32),
                        // Collapse Toggle Button
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: IconButton(
                              icon: Icon(
                                state.isSidebarCollapsed ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                                color: AppColors.primary,
                              ),
                              onPressed: state.toggleSidebar,
                            ),
                          ),
                        ),
                        
                        // Premium Logo Area
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const NeverScrollableScrollPhysics(),
                          clipBehavior: Clip.none,
                          child: Container(
                            width: state.isSidebarCollapsed ? 58 : 248, // Match internal sidebar width
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                              AnimatedContainer(
                                duration: 400.ms,
                                padding: EdgeInsets.all(state.isSidebarCollapsed ? 12 : 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(10),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Icon(Icons.apple_rounded, size: state.isSidebarCollapsed ? 24 : 32, color: Colors.black),
                              ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.8, 0.8)),
                              if (!state.isSidebarCollapsed) ...[
                                const SizedBox(height: 16),
                                Text(
                                  'Mac EnvManager',
                                  style: GoogleFonts.inter(
                                    fontSize: 18, 
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                    letterSpacing: -0.5,
                                  ),
                                ).animate().fadeIn(duration: 600.ms, delay: 200.ms),
                              ],
                            ],
                          ),
                        ),
                      ),
                        const SizedBox(height: 40),
                        
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            children: [
                                _SidebarItem(
                                icon: Icons.dashboard_rounded,
                                label: 'Dashboard',
                                isActive: state.selectedIndex == 0,
                                onTap: () => state.navigateTo(0),
                                isCollapsed: state.isSidebarCollapsed,
                              ),
                              const SizedBox(height: 12),
                              _SidebarItem(
                                icon: Icons.grid_view_rounded,
                                label: 'Installed Tools',
                                isActive: state.selectedIndex == 1,
                                onTap: () => state.navigateTo(1),
                                isCollapsed: state.isSidebarCollapsed,
                              ),
                              const SizedBox(height: 12),
                              _SidebarItem(
                                icon: Icons.explore_rounded,
                                label: 'Discover',
                                isActive: state.selectedIndex == 2,
                                onTap: () => state.navigateTo(2),
                                isCollapsed: state.isSidebarCollapsed,
                              ),
                              const SizedBox(height: 12),
                              _SidebarItem(
                                icon: Icons.build_circle_rounded,
                                label: 'Maintenance',
                                isActive: state.selectedIndex == 3,
                                onTap: () => state.navigateTo(3),
                                badge: state.outdatedPackages.isNotEmpty ? '${state.outdatedPackages.length}' : null,
                                isCollapsed: state.isSidebarCollapsed,
                              ),
                              const SizedBox(height: 12),
                              _SidebarItem(
                                icon: Icons.dns_rounded,
                                label: 'Services',
                                isActive: state.selectedIndex == 4,
                                onTap: () => state.navigateTo(4),
                                isCollapsed: state.isSidebarCollapsed,
                              ),
                              const SizedBox(height: 12),
                              _SidebarItem(
                                icon: Icons.auto_awesome_motion_rounded,
                                label: 'Developer Stacks',
                                isActive: state.selectedIndex == 5,
                                onTap: () => state.navigateTo(5),
                                isCollapsed: state.isSidebarCollapsed,
                              ),
                            ],
                          ),
                        ),
                        
                        // User Profile & Settings
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: state.isSidebarCollapsed ? 4 : 24, 
                            vertical: state.isSidebarCollapsed ? 12 : 24,
                          ),
                          child: AnimatedContainer(
                            duration: 500.ms,
                            curve: Curves.easeOutQuart,
                            padding: EdgeInsets.symmetric(
                              horizontal: state.isSidebarCollapsed ? 0 : 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceHighlight.withAlpha(150),
                              borderRadius: BorderRadius.circular(state.isSidebarCollapsed ? 16 : 20),
                              border: Border.all(color: AppColors.cardBorder.withAlpha(100)),
                            ),
                            alignment: state.isSidebarCollapsed ? Alignment.center : Alignment.centerLeft,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const NeverScrollableScrollPhysics(),
                              clipBehavior: Clip.none,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AppColors.primary,
                                    child: Icon(Icons.person_rounded, size: 16, color: Colors.white),
                                  ),
                                  if (!state.isSidebarCollapsed) ...[
                                    const SizedBox(width: 12),
                                    SizedBox(
                                      width: 150, // Fixed width for child during expansion to prevent layout thrashing
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Local User',
                                              style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
                                              overflow: TextOverflow.clip,
                                              maxLines: 1,
                                            ),
                                          ),
                                          const Icon(Icons.settings_rounded, size: 18, color: AppColors.textSecondary),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),

                  // Main Content Area
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _screens[state.selectedIndex]
                          .animate(key: ValueKey(state.selectedIndex))
                          .fadeIn(duration: 400.ms, curve: Curves.easeOut)
                          .slideX(begin: 0.02, curve: Curves.easeOutQuad),

                        // Activity Sidebar (Floating Overlay)
                        if (state.showActivity) ...[
                          GestureDetector(
                            onTap: () => state.toggleActivity(),
                            child: AnimatedContainer(
                              duration: 400.ms,
                              color: Colors.black.withAlpha(state.showActivity ? 40 : 0),
                            ),
                          ).animate().fadeIn(duration: 400.ms),
                          
                          Align(
                            alignment: Alignment.centerRight,
                            child: const ActivitySidebar()
                              .animate()
                              .fadeIn(duration: 400.ms)
                              .slideX(begin: 0.2, curve: Curves.easeOutCubic),
                          ),
                        ],

                        // Overlay for critical states (Sudo Password)
                        if (state.needsPassword)
                          _PasswordDialog(onSubmitted: state.providePassword),
                      ],
                    ),
                  ),
                ],
              ),
              // Welcome Overlay (First Launch Only)
              if (!state.hasSeenWelcome)
                const WelcomeOverlay(),

              // AI Smart Command Palette (Cmd + K)
              if (state.showCommandPalette)
                const CommandPalette(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  final Function(String) onSubmitted;
  const _PasswordDialog({required this.onSubmitted});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withAlpha(150),
      child: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(20),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.lock_rounded, color: AppColors.error),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'System Password',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w900, fontSize: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'This operation requires system permissions. Please enter your Mac password to continue.',
                style: GoogleFonts.inter(color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                obscureText: true,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Password',
                  filled: true,
                  fillColor: AppColors.surfaceHighlight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(Icons.vpn_key_rounded, size: 20),
                ),
                onSubmitted: widget.onSubmitted,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => widget.onSubmitted(_controller.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('Authenticate', style: GoogleFonts.inter(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final String? badge;
  final bool isCollapsed;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badge,
    this.isCollapsed = false,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovering ? 1.02 : 1.0,
          duration: 200.ms,
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: 300.ms,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isCollapsed ? 0 : 16, 
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: widget.isActive 
                  ? AppColors.primary.withAlpha(20) 
                  : (_isHovering ? AppColors.surfaceHighlight.withAlpha(100) : Colors.transparent),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: widget.isActive 
                    ? AppColors.primary.withAlpha(40) 
                    : Colors.transparent,
              ),
            ),
            alignment: widget.isCollapsed ? Alignment.center : Alignment.centerLeft,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              clipBehavior: Clip.none,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: widget.isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        widget.icon,
                        color: widget.isActive ? AppColors.primary : AppColors.textSecondary,
                        size: 24,
                      ),
                      if (widget.isCollapsed && widget.badge != null)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (!widget.isCollapsed) ...[
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 140, // Constraint for text during animation
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.label,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: widget.isActive ? FontWeight.w800 : FontWeight.w600,
                                color: widget.isActive ? AppColors.primary : AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (widget.badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              margin: const EdgeInsets.only(left: 8),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                widget.badge!,
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            )
                          else if (widget.isActive)
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(left: 8),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ).animate().scale(),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
