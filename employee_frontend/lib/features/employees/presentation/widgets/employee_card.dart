import 'package:flutter/material.dart';
import 'package:employee_frontend/features/employees/domain/entities/employee.dart';
import 'package:google_fonts/google_fonts.dart';

/// Green-flag badge shown on employees with tenure > 5 years AND active status.
/// Renders a subtle green pill with a star icon and "5+ yrs • Active" label.
class GreenFlagBadge extends StatelessWidget {
  const GreenFlagBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF00C896).withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF00C896).withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_rounded,
              size: 13, color: Color(0xFF00C896)),
          const SizedBox(width: 4),
          Text(
            '5+ yrs • Active',
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF00C896),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Employee card widget with green-flag visual treatment.
///
/// When [employee.flagGreen] is true:
///   - Green left border accent (4 px)
///   - Subtle green background tint
///   - GreenFlagBadge displayed
class EmployeeCard extends StatefulWidget {
  final EmployeeEntity employee;
  final VoidCallback onTap;

  const EmployeeCard({super.key, required this.employee, required this.onTap});

  @override
  State<EmployeeCard> createState() => _EmployeeCardState();
}

class _EmployeeCardState extends State<EmployeeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _elevationAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _onHoverChange(bool hovering) {
    setState(() => _isHovered = hovering);
    if (hovering) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final emp = widget.employee;
    final isGreen = emp.flagGreen;

    return MouseRegion(
      onEnter: (_) => _onHoverChange(true),
      onExit: (_) => _onHoverChange(false),
      child: AnimatedBuilder(
        animation: _elevationAnimation,
        builder: (context, child) => GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isGreen
                  ? const Color(0xFF00C896).withOpacity(_isHovered ? 0.07 : 0.04)
                  : const Color(0xFF1A1A2E).withOpacity(_isHovered ? 0.95 : 1.0),
              borderRadius: BorderRadius.circular(16),
              // A rounded BoxDecoration only supports a BorderRadius when
              // every border side has the same color. Keep the card border
              // uniform and render the green accent separately below.
              border: Border.all(
                color: Colors.white.withOpacity(_isHovered ? 0.1 : 0.05),
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: isGreen
                            ? const Color(0xFF00C896).withOpacity(0.2)
                            : Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: Stack(
              children: [
                if (isGreen)
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 4,
                          color: const Color(0xFF00C896),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                children: [
                  // ── Avatar ────────────────────────────────────────────
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: isGreen
                            ? [const Color(0xFF00C896), const Color(0xFF009E78)]
                            : [
                                const Color(0xFF6C63FF),
                                const Color(0xFF3ECFCF)
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${emp.firstName[0]}${emp.lastName[0]}',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // ── Info ──────────────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                emp.fullName,
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isGreen) ...[
                              const SizedBox(width: 8),
                              const GreenFlagBadge(),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${emp.designation} · ${emp.department}',
                          style: GoogleFonts.outfit(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _Chip(
                              icon: Icons.calendar_today_rounded,
                              label: '${emp.tenureYears} yr${emp.tenureYears != 1 ? "s" : ""}',
                              color: Colors.white38,
                            ),
                            const SizedBox(width: 8),
                            _Chip(
                              icon: emp.isActive
                                  ? Icons.circle
                                  : Icons.remove_circle_outline,
                              label: emp.status,
                              color: emp.isActive
                                  ? const Color(0xFF00C896)
                                  : Colors.orange,
                              iconSize: 8,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.white24, size: 20),
                ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final double iconSize;

  const _Chip({
    required this.icon,
    required this.label,
    required this.color,
    this.iconSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.outfit(color: color, fontSize: 12),
        ),
      ],
    );
  }
}
