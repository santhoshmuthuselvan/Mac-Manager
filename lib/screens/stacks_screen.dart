import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/app_state.dart';
import '../models/stack_definition.dart';
import '../services/icon_service.dart';
import '../theme/colors.dart';
import '../components/activity_toggle_button.dart';

class StacksScreen extends StatelessWidget {
  const StacksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, child) {
        final stacks = state.developerStacks;
        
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
                        'Developer Stacks',
                        style: GoogleFonts.inter(
                          fontSize: 32, 
                          fontWeight: FontWeight.w800, 
                          letterSpacing: -1,
                          color: AppColors.textPrimary,
                        ),
                      ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                      const SizedBox(height: 8),
                      Text(
                        'One-click environment setup for different development workflows.',
                        style: GoogleFonts.inter(fontSize: 16, color: AppColors.textSecondary),
                      ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: -0.1),
                    ],
                  ),
                  const ActivityToggleButton(),
                ],
              ),
              const SizedBox(height: 48),
              
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 500,
                    mainAxisExtent: 460,
                    crossAxisSpacing: 32,
                    mainAxisSpacing: 32,
                  ),
                  itemCount: stacks.length,
                  itemBuilder: (context, index) {
                    final stack = stacks[index];
                    return _StackCard(stack: stack);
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

class _StackCard extends StatefulWidget {
  final StackDefinition stack;

  const _StackCard({required this.stack});

  @override
  State<_StackCard> createState() => _StackCardState();
}

class _StackCardState extends State<_StackCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: _isHovering ? widget.stack.color.withAlpha(200) : AppColors.cardBorder,
            width: _isHovering ? 2 : 1,
          ),
          boxShadow: _isHovering ? [
            BoxShadow(
              color: widget.stack.color.withAlpha(50),
              blurRadius: 30,
              offset: const Offset(0, 15),
            )
          ] : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: widget.stack.color.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.stack.icon, color: widget.stack.color, size: 32),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHighlight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${widget.stack.formulae.length + widget.stack.casks.length} TOOLS',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (widget.stack.isRecommended && context.watch<AppState>().isAiEnabled) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade400, Colors.purple.shade400],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 10),
                        const SizedBox(width: 4),
                        Text(
                          'AI RECOMMENDED',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
                ],
              ],
            ),
            const SizedBox(height: 24),
            Text(
              widget.stack.title,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w900,
                fontSize: 24,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.stack.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...widget.stack.formulae.take(2).map((f) => _ToolChip(name: f, isCask: false)),
                      ...widget.stack.casks.take(2).map((c) => _ToolChip(name: c, isCask: true)),
                      if (widget.stack.formulae.length + widget.stack.casks.length > 4)
                        _ToolChip(name: '+${widget.stack.formulae.length + widget.stack.casks.length - 4} more', isCask: false),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showSelectionDialog(context, state),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.stack.color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: widget.stack.color.withAlpha(100),
                ),
                child: Text(
                  'Install Stack',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSelectionDialog(BuildContext context, AppState state) {
    showDialog(
      context: context,
      builder: (context) => _StackSelectionDialog(
        stack: widget.stack,
        onInstall: (formulae, casks) {
          Navigator.pop(context);
          state.installStack(widget.stack, selectedFormulae: formulae, selectedCasks: casks);
        },
      ),
    );
  }
}

class _StackSelectionDialog extends StatefulWidget {
  final StackDefinition stack;
  final Function(List<String>, List<String>) onInstall;

  const _StackSelectionDialog({required this.stack, required this.onInstall});

  @override
  State<_StackSelectionDialog> createState() => _StackSelectionDialogState();
}

class _StackSelectionDialogState extends State<_StackSelectionDialog> {
  late List<String> selectedFormulae;
  late List<String> selectedCasks;

  @override
  void initState() {
    super.initState();
    selectedFormulae = List.from(widget.stack.formulae);
    selectedCasks = List.from(widget.stack.casks);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 600,
        height: 700,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: widget.stack.color.withAlpha(30),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.stack.color.withAlpha(50),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.stack.icon, color: widget.stack.color, size: 24),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Customize Stack',
                        style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                      Text(
                        widget.stack.title,
                        style: GoogleFonts.inter(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            
            // Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(32),
                children: [
                  _buildSectionHeader('Formulae', Icons.terminal_rounded),
                  ...widget.stack.formulae.map((f) => _buildToolTile(f, false)),
                  const SizedBox(height: 32),
                  _buildSectionHeader('Casks', Icons.window_rounded),
                  ...widget.stack.casks.map((c) => _buildToolTile(c, true)),
                ],
              ),
            ),
            
            // Footer
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => widget.onInstall(selectedFormulae, selectedCasks),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.stack.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text(
                    'Install Selected Tools (${selectedFormulae.length + selectedCasks.length})',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: AppColors.textSecondary,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolTile(String name, bool isCask) {
    final isSelected = isCask ? selectedCasks.contains(name) : selectedFormulae.contains(name);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? widget.stack.color.withAlpha(10) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? widget.stack.color.withAlpha(50) : AppColors.cardBorder,
        ),
      ),
      child: CheckboxListTile(
        value: isSelected,
        onChanged: (val) {
          setState(() {
            if (val == true) {
              isCask ? selectedCasks.add(name) : selectedFormulae.add(name);
            } else {
              isCask ? selectedCasks.remove(name) : selectedFormulae.remove(name);
            }
          });
        },
        title: Text(
          name,
          style: GoogleFonts.firaCode(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        secondary: Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(5),
                blurRadius: 4,
                spreadRadius: 1,
              )
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.network(
              IconService.getIconUrlByName(name, isCask),
              width: 32,
              height: 32,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => 
                Icon(isCask ? Icons.window_rounded : Icons.terminal_rounded, size: 20, color: AppColors.textSecondary),
            ),
          ),
        ),
        activeColor: widget.stack.color,
        checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  final String name;
  final bool isCask;

  const _ToolChip({required this.name, required this.isCask});

  @override
  Widget build(BuildContext context) {
    // For simplicity here, we just try to get the icon.
    final iconUrl = IconService.getIconUrlByName(name, isCask);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHighlight.withAlpha(100),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!name.startsWith('+')) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                iconUrl,
                width: 14,
                height: 14,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            name,
            style: GoogleFonts.firaCode(
              fontSize: 10,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
