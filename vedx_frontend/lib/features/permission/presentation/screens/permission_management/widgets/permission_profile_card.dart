import 'package:flutter/material.dart';

/// A gradient profile card used across all three permission tabs
/// (Global, Organizations, Memberships). Renders an avatar, detail column,
/// status badge, optional trailing action, and edit/save/discard card actions.
class PermissionProfileCard extends StatelessWidget {
  final List<Color> gradientColors;
  final Color shadowColor;
  final Widget avatar;
  final Widget detailsColumn;
  final Widget statusBadge;
  final Widget? trailingAction;
  final Widget cardActions;
  final VoidCallback? onSwitchTap;

  const PermissionProfileCard({
    super.key,
    required this.gradientColors,
    required this.shadowColor,
    required this.avatar,
    required this.detailsColumn,
    required this.statusBadge,
    this.trailingAction,
    required this.cardActions,
    this.onSwitchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Decorative background elements
            Positioned(
              right: -30,
              top: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -40,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onSwitchTap,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 4.0,
                          horizontal: 4.0,
                        ),
                        child: Row(
                          children: [
                            avatar,
                            const SizedBox(width: 16),
                            Expanded(child: detailsColumn),
                            const SizedBox(width: 8),
                            statusBadge,
                            if (onSwitchTap != null) ...[
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.expand_more_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ],
                            if (trailingAction != null) ...[
                              const SizedBox(width: 8),
                              trailingAction!,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  cardActions,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
