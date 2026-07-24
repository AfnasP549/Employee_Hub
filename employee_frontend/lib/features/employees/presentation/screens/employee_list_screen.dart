import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:employee_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:employee_frontend/features/employees/presentation/providers/employee_provider.dart';
import 'package:employee_frontend/features/employees/presentation/widgets/employee_card.dart';

class EmployeeListScreen extends ConsumerStatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  ConsumerState<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends ConsumerState<EmployeeListScreen> {
  final _searchController = TextEditingController();
  String? _selectedStatus; // null = All
  String _selectedSortOption = 'none'; // 'none' | 'name_asc' | 'name_desc' | 'exp_desc' | 'exp_asc'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(employeeListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F1A),
        elevation: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/employeehub.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Employee Hub',
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          // Employee count badge
          if (!state.isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${state.employees.length}',
                    style: GoogleFonts.outfit(
                      color: const Color(0xFF6C63FF),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            key: const Key('logout_button'),
            icon: const Icon(Icons.logout_rounded, color: Colors.white54),
            tooltip: 'Logout',
            onPressed: () => _showLogoutConfirmationDialog(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(115),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Search bar ──────────────────────────────────────────
                TextField(
                  key: const Key('employee_search'),
                  controller: _searchController,
                  style: GoogleFonts.outfit(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search by name…',
                    hintStyle:
                        GoogleFonts.outfit(color: Colors.white38, fontSize: 14),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: Colors.white38, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded,
                                color: Colors.white38, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(employeeListProvider.notifier)
                                  .setSearch('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) =>
                      ref.read(employeeListProvider.notifier).setSearch(v),
                ),
                const SizedBox(height: 10),
                // ── Sorting Dropdown & Status Filter Chips ──────────────
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // 1. Sorting Dropdown (First)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        decoration: BoxDecoration(
                          color: _selectedSortOption != 'none'
                              ? const Color(0xFF6C63FF).withValues(alpha: 0.25)
                              : Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _selectedSortOption != 'none'
                                ? const Color(0xFF6C63FF)
                                : Colors.white.withValues(alpha: 0.12),
                            width: 1,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSortOption,
                            isDense: true,
                            icon: const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(Icons.sort_rounded,
                                  color: Colors.white70, size: 18),
                            ),
                            dropdownColor: const Color(0xFF1F1F38),
                            borderRadius: BorderRadius.circular(16),
                            style: GoogleFonts.outfit(
                              color: _selectedSortOption != 'none'
                                  ? const Color(0xFF3ECFCF)
                                  : Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            items: const [
                              DropdownMenuItem(value: 'none', child: Text('Sort: None')),
                              DropdownMenuItem(value: 'name_asc', child: Text('First Name (A – Z)')),
                              DropdownMenuItem(value: 'name_desc', child: Text('First Name (Z – A)')),
                              DropdownMenuItem(value: 'exp_desc', child: Text('Experience (High → Low)')),
                              DropdownMenuItem(value: 'exp_asc', child: Text('Experience (Low → High)')),
                            ],
                            onChanged: (val) {
                              if (val == null) return;
                              setState(() => _selectedSortOption = val);
                              final notifier = ref.read(employeeListProvider.notifier);
                              if (val == 'none') {
                                notifier.setSortBy(null);
                              } else {
                                notifier.setSortBy(val);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // 2. Status Filters (All, Active, Inactive)
                      _FilterChip(
                        label: 'All',
                        selected: _selectedStatus == null,
                        onTap: () {
                          setState(() => _selectedStatus = null);
                          ref
                              .read(employeeListProvider.notifier)
                              .setStatusFilter(null);
                        },
                      ),
                      const SizedBox(width: 6),
                      _FilterChip(
                        label: 'Active',
                        selected: _selectedStatus == 'active',
                        activeColor: const Color(0xFF00C896),
                        onTap: () {
                          setState(() => _selectedStatus = 'active');
                          ref
                              .read(employeeListProvider.notifier)
                              .setStatusFilter('active');
                        },
                      ),
                      const SizedBox(width: 6),
                      _FilterChip(
                        label: 'Inactive',
                        selected: _selectedStatus == 'inactive',
                        activeColor: Colors.orange,
                        onTap: () {
                          setState(() => _selectedStatus = 'inactive');
                          ref
                              .read(employeeListProvider.notifier)
                              .setStatusFilter('inactive');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildBody(state),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_employee_button'),
        onPressed: () => context.push('/employees/new'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add employee'),
      ),
    );
  }

  Widget _buildBody(EmployeeListState state) {
    if (state.isLoading && state.employees.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF6C63FF),
          strokeWidth: 2,
        ),
      );
    }

    if (state.errorMessage != null && state.employees.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                color: Colors.white24, size: 64),
            const SizedBox(height: 16),
            Text(
              state.errorMessage!,
              style: GoogleFonts.outfit(color: Colors.white38, fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.read(employeeListProvider.notifier).fetch(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      );
    }

    if (state.employees.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_search_rounded,
                color: Colors.white24, size: 64),
            const SizedBox(height: 16),
            Text(
              'No employees found',
              style: GoogleFonts.outfit(color: Colors.white38, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF6C63FF),
      backgroundColor: const Color(0xFF1A1A2E),
      onRefresh: () => ref.read(employeeListProvider.notifier).fetch(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: state.employees.length,
        itemBuilder: (ctx, i) {
          final emp = state.employees[i];
          return EmployeeCard(
            employee: emp,
            onTap: () => context.push('/employees/${emp.id}'),
          );
        },
      ),
    );
  }

  Future<void> _showLogoutConfirmationDialog(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF161626),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white10, width: 1),
          ),
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5252).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFFF5252),
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Logout',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to log out of Employee Hub?',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.outfit(
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF5252),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Logout',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) context.go('/login');
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    this.activeColor = const Color(0xFF6C63FF),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? activeColor : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            color: selected ? activeColor : Colors.white54,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
