import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:employee_frontend/features/employees/domain/entities/employee.dart';
import 'package:employee_frontend/features/employees/presentation/providers/employee_provider.dart';
import 'package:employee_frontend/features/employees/presentation/widgets/employee_card.dart';

class EmployeeDetailScreen extends ConsumerWidget {
  final String employeeId;

  const EmployeeDetailScreen({super.key, required this.employeeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEmployee = ref.watch(employeeDetailProvider(employeeId));

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Employee Detail',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: asyncEmployee.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6C63FF),
            strokeWidth: 2,
          ),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: Colors.white24, size: 56),
              const SizedBox(height: 12),
              Text(
                'Failed to load employee',
                style: GoogleFonts.outfit(color: Colors.white38, fontSize: 15),
              ),
            ],
          ),
        ),
        data: (emp) => _DetailBody(employee: emp),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final EmployeeEntity employee;

  const _DetailBody({required this.employee});

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('MMM d, yyyy');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hero card ────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: employee.flagGreen
                    ? [
                        const Color(0xFF00C896).withOpacity(0.15),
                        const Color(0xFF009E78).withOpacity(0.05),
                      ]
                    : [
                        const Color(0xFF6C63FF).withOpacity(0.15),
                        const Color(0xFF3ECFCF).withOpacity(0.05),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: employee.flagGreen
                    ? const Color(0xFF00C896).withOpacity(0.3)
                    : Colors.white.withOpacity(0.08),
                width: employee.flagGreen ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                // Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: employee.flagGreen
                          ? [
                              const Color(0xFF00C896),
                              const Color(0xFF009E78),
                            ]
                          : [
                              const Color(0xFF6C63FF),
                              const Color(0xFF3ECFCF),
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (employee.flagGreen
                                ? const Color(0xFF00C896)
                                : const Color(0xFF6C63FF))
                            .withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${employee.firstName[0]}${employee.lastName[0]}',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  employee.fullName,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  '${employee.designation} · ${employee.department}',
                  style: GoogleFonts.outfit(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (employee.flagGreen) ...[
                  const SizedBox(height: 12),
                  const GreenFlagBadge(),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Details grid ─────────────────────────────────────────────
          _SectionHeader(title: 'Employment Details'),
          const SizedBox(height: 12),
          _InfoGrid(children: [
            _InfoTile(
              icon: Icons.badge_outlined,
              label: 'Status',
              value: employee.status.toUpperCase(),
              valueColor: employee.isActive
                  ? const Color(0xFF00C896)
                  : Colors.orange,
            ),
            _InfoTile(
              icon: Icons.timer_outlined,
              label: 'Tenure',
              value:
                  '${employee.tenureYears} year${employee.tenureYears != 1 ? "s" : ""}',
              valueColor: employee.flagGreen ? const Color(0xFF00C896) : null,
            ),
            _InfoTile(
              icon: Icons.calendar_month_outlined,
              label: 'Date of Joining',
              value: dateFormatter.format(employee.dateOfJoining),
            ),
            _InfoTile(
              icon: Icons.business_outlined,
              label: 'Department',
              value: employee.department,
            ),
          ]),
          const SizedBox(height: 24),

          _SectionHeader(title: 'Contact'),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: employee.email,
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => context.push('/employees/${employee.id}/edit'),
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Edit employee'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        color: Colors.white38,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final List<Widget> children;
  const _InfoGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: children,
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white38, size: 14),
              const SizedBox(width: 4),
              Text(label,
                  style: GoogleFonts.outfit(
                      color: Colors.white38, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.outfit(
              color: valueColor ?? Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white38, size: 18),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.outfit(
                      color: Colors.white38, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value,
                  style: GoogleFonts.outfit(
                      color: Colors.white, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }
}
