import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/colors.dart';
import '../services/smart_command_service.dart';
import 'ai_settings_dialog.dart';
import 'dart:async';

class CommandPalette extends StatefulWidget {
  const CommandPalette({super.key});

  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  final _controller = TextEditingController();
  List<SmartAction> _suggestions = [];
  int _highlightedIndex = 0;
  bool _isAiLoading = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _controller.text;
    
    // Immediate local results
    setState(() {
      _suggestions = SmartCommandService.getSuggestions(query);
      _highlightedIndex = 0;
    });

    // Debounced AI results
    final state = context.read<AppState>();
    if (state.isAiEnabled && query.length > 3) {
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 800), () async {
        if (!mounted) return;
        setState(() => _isAiLoading = true);
        
        final aiSuggestions = await state.resolveAiIntent(query);
        
        if (mounted) {
          setState(() {
            // Merge AI suggestions if they aren't already in the list
            for (var aiAction in aiSuggestions) {
              if (!_suggestions.any((s) => s.title == aiAction.title)) {
                _suggestions.add(aiAction);
              }
            }
            _isAiLoading = false;
          });
        }
      });
    }
  }

  void _handleAction(SmartAction action) {
    final state = context.read<AppState>();
    state.closeCommandPalette();

    switch (action.type) {
      case SmartActionType.installStack:
        state.navigateTo(5); // Go to Stacks
        state.installStack(action.data);
        break;
      case SmartActionType.openScreen:
        final screens = ['dashboard', 'installed', 'discover', 'maintenance', 'services', 'stacks'];
        final index = screens.indexOf(action.data as String);
        if (index != -1) state.navigateTo(index);
        break;
      case SmartActionType.searchPackage:
        state.navigateTo(2); // Go to Discover
        state.search(action.data as String);
        break;
      case SmartActionType.unknown:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Blur backdrop
          GestureDetector(
            onTap: () => context.read<AppState>().closeCommandPalette(),
            child: Container(
              color: Colors.black.withAlpha(20),
            ).animate().fadeIn(),
          ),
          
          // Command Box
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 40),
              width: 700,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(210),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withAlpha(150), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(50),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Input Area
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Row(
                          children: [
                            const Icon(Icons.flash_on_rounded, color: AppColors.primary, size: 28),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                autofocus: true,
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Type a command or setup (e.g., "Fullstack Dev")...',
                                  hintStyle: GoogleFonts.inter(
                                    color: AppColors.textSecondary.withAlpha(150),
                                  ),
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (_) {
                                  if (_suggestions.isNotEmpty) {
                                    _handleAction(_suggestions[_highlightedIndex]);
                                  }
                                },
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceHighlight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'ESC',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => const AiSettingsDialog(),
                                );
                              },
                              icon: const Icon(Icons.settings_outlined, size: 20),
                              tooltip: 'AI Settings',
                            ),
                          ],
                        ),
                      ),
                      
                      if (_isAiLoading)
                        const LinearProgressIndicator(
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                          minHeight: 1,
                        ).animate().fadeIn(),
                      
                      const Divider(height: 1),

                      // Suggestions Area
                      if (_suggestions.isEmpty && _controller.text.isEmpty)
                        _buildEmptyState()
                      else
                        _buildResultList(),
                        
                      // Footer
                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ).animate().slideY(begin: 0.1, duration: 400.ms, curve: Curves.easeOutQuart).fadeIn(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.auto_awesome_rounded, size: 48, color: AppColors.primary.withAlpha(40)),
          const SizedBox(height: 16),
          Text(
            'Mac EnvManager AI Assistant',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary.withAlpha(100),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try "Setup Web Dev" or "Go to Services"',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary.withAlpha(150),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultList() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 400),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _suggestions.length,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemBuilder: (context, index) {
          final action = _suggestions[index];
          final isHighlighted = index == _highlightedIndex;
          
          return MouseRegion(
            onEnter: (_) => setState(() => _highlightedIndex = index),
            child: GestureDetector(
              onTap: () => _handleAction(action),
              child: AnimatedContainer(
                duration: 200.ms,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isHighlighted ? AppColors.primary.withAlpha(30) : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isHighlighted ? AppColors.primary.withAlpha(50) : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _getIconBgColor(action.type, isHighlighted),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getIconForAction(action.type),
                        size: 20,
                        color: isHighlighted ? AppColors.primary : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            action.title,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            action.description,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isHighlighted)
                      const Icon(Icons.keyboard_return_rounded, size: 16, color: AppColors.primary)
                        .animate(onPlay: (c) => c.repeat())
                        .shimmer(duration: 1.seconds),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      color: Colors.black.withAlpha(5),
      child: Row(
        children: [
          _buildShortcutHint(Icons.arrow_upward_rounded, Icons.arrow_downward_rounded, 'Navigate'),
          const SizedBox(width: 24),
          _buildShortcutHint(null, Icons.keyboard_return_rounded, 'Execute'),
          const Spacer(),
          Text(
            'Powered by Mac EnvManager AI',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary.withAlpha(100),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutHint(IconData? icon1, IconData icon2, String label) {
    return Row(
      children: [
        if (icon1 != null) ...[
           Icon(icon1, size: 12, color: AppColors.textSecondary),
           const SizedBox(width: 2),
        ],
        Icon(icon2, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getIconBgColor(SmartActionType type, bool isHighlighted) {
    if (isHighlighted) return AppColors.primary.withAlpha(40);
    return Colors.black.withAlpha(10);
  }

  IconData _getIconForAction(SmartActionType type) {
    switch (type) {
      case SmartActionType.installStack: return Icons.layers_rounded;
      case SmartActionType.openScreen: return Icons.navigation_rounded;
      case SmartActionType.searchPackage: return Icons.search_rounded;
      default: return Icons.help_outline_rounded;
    }
  }
}
