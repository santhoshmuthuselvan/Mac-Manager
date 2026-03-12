import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/app_state.dart';
import '../models/brew_package.dart';
import '../theme/colors.dart';
import '../components/activity_toggle_button.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  final Set<String> _selectedUpdates = {};
  final Set<String> _selectedCleanups = {};

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, child) {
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
                        'Maintenance Hub',
                        style: GoogleFonts.inter(
                          fontSize: 32, 
                          fontWeight: FontWeight.w800, 
                          letterSpacing: -1,
                          color: AppColors.textPrimary,
                        ),
                      ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                      const SizedBox(height: 8),
                      Text(
                        'Optimize and repair your macOS development environment.',
                        style: GoogleFonts.inter(fontSize: 16, color: AppColors.textSecondary),
                      ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideX(begin: -0.1),
                    ],
                  ),
                  Row(
                    children: [
                      const ActivityToggleButton(),
                      const SizedBox(width: 16),
                      IconButton(
                        onPressed: state.isLoadingMaintenance ? null : () => state.loadMaintenanceData(),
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
              
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Bulk Actions
                    Expanded(
                      flex: 4,
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildSelectionCard<OutdatedPackage>(
                              title: 'Software Updates',
                              items: state.outdatedPackages,
                              selectedItems: _selectedUpdates,
                              icon: Icons.system_update_alt_rounded,
                              color: AppColors.primary,
                              buttonLabel: 'Update Selected',
                              onAction: (selected) => state.runUpgradeSelected(selected.toList()),
                              onToggle: (id) => setState(() => _selectedUpdates.contains(id) ? _selectedUpdates.remove(id) : _selectedUpdates.add(id)),
                              onSelectAll: () => setState(() {
                                if (_selectedUpdates.length == state.outdatedPackages.length) {
                                  _selectedUpdates.clear();
                                } else {
                                  _selectedUpdates.addAll(state.outdatedPackages.map((e) => e.name));
                                }
                              }),
                              itemBuilder: (pkg) => _buildUpdateItem(pkg),
                              emptyLabel: 'All packages are up to date.',
                            ),
                            const SizedBox(height: 24),
                            _buildSelectionCard<String>(
                              title: 'Disk Cleanup',
                              items: state.cleanupCandidates,
                              selectedItems: _selectedCleanups,
                              icon: Icons.cleaning_services_rounded,
                              color: AppColors.caskIcon,
                              buttonLabel: 'Cleanup Selected',
                              onAction: (selected) => state.runCleanupSelected(selected.toList()),
                              onToggle: (id) => setState(() => _selectedCleanups.contains(id) ? _selectedCleanups.remove(id) : _selectedCleanups.add(id)),
                              onSelectAll: () => setState(() {
                                if (_selectedCleanups.length == state.cleanupCandidates.length) {
                                  _selectedCleanups.clear();
                                } else {
                                  _selectedCleanups.addAll(state.cleanupCandidates);
                                }
                              }),
                              itemBuilder: (item) => _buildCleanupItem(item),
                              emptyLabel: 'Your system is clean.',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 32),
                    // Right Column: System Doctor
                    Expanded(
                      flex: 3,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'System Doctor',
                                          style: GoogleFonts.inter(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 18,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Diagnostics for brew issues.',
                                          style: GoogleFonts.inter(
                                            color: AppColors.textSecondary,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: state.isLoadingMaintenance ? null : () => state.runDoctor(),
                                    icon: const Icon(Icons.medication_rounded, size: 18),
                                    label: Text(
                                      'Doctor',
                                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary.withAlpha(20),
                                      foregroundColor: AppColors.primary,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                child: state.doctorOutput == null
                                    ? Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.shield_rounded, size: 48, color: AppColors.textSecondary.withAlpha(30)),
                                            const SizedBox(height: 16),
                                            Text(
                                              'Run a checkup.',
                                              style: GoogleFonts.inter(color: AppColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                      )
                                    : SingleChildScrollView(
                                        child: Text(
                                          state.doctorOutput!,
                                          style: GoogleFonts.firaCode(
                                            fontSize: 12,
                                            height: 1.6,
                                            color: AppColors.textPrimary.withAlpha(200),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSelectionCard<T>({
    required String title,
    required List<T> items,
    required Set<String> selectedItems,
    required IconData icon,
    required Color color,
    required String buttonLabel,
    required Function(Set<String>) onAction,
    required Function(String) onToggle,
    required VoidCallback onSelectAll,
    required Widget Function(T) itemBuilder,
    required String emptyLabel,
  }) {
    final bool isEmpty = items.isEmpty;
    final bool allSelected = !isEmpty && selectedItems.length == items.length;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (!isEmpty)
                TextButton(
                  onPressed: onSelectAll,
                  child: Text(
                    allSelected ? 'Deselect All' : 'Select All',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  emptyLabel,
                  style: GoogleFonts.inter(color: AppColors.textSecondary),
                ),
              ),
            )
          else ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 250),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final String id = item is OutdatedPackage ? item.name : item as String;
                  return InkWell(
                    onTap: () => onToggle(id),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      child: Row(
                        children: [
                          Checkbox(
                            value: selectedItems.contains(id),
                            onChanged: (_) => onToggle(id),
                            activeColor: color,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: itemBuilder(item)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedItems.isEmpty ? null : () => onAction(selectedItems),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: color.withAlpha(100),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  disabledBackgroundColor: AppColors.surfaceHighlight,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  selectedItems.isEmpty ? 'Select Items' : '$buttonLabel (${selectedItems.length})',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUpdateItem(OutdatedPackage pkg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          pkg.name,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Text(
              pkg.currentVersion,
              style: GoogleFonts.firaCode(fontSize: 11, color: AppColors.textSecondary),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_rounded, size: 10, color: AppColors.textSecondary.withAlpha(100)),
            const SizedBox(width: 8),
            Text(
              pkg.latestVersion,
              style: GoogleFonts.firaCode(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCleanupItem(String item) {
    return Text(
      item,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.firaCode(fontSize: 12, color: AppColors.textSecondary),
    );
  }
}
