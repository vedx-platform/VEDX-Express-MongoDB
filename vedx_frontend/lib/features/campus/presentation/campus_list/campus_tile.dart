import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_status.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_list_model.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class CampusTileCard extends StatelessWidget {
  final CampusListModel campus;
  final VoidCallback? onTap;

  const CampusTileCard({super.key, required this.campus, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      isTile: true,
      onTap: onTap,
      leading: AppAvatar(
        source: campus.logoUrl,
        fallback: campus.name,
        isCircular: true,
      ),
      title: campus.isPrimary
          ? Row(
              children: [
                Flexible(
                  child: Text(
                    campus.name,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLarge(
                      context,
                    )?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  Icons.star_rounded,
                  color: AppColors.warning(context),
                  size: AppIconSize.xs,
                ),
              ],
            )
          : campus.name,
      subtitle: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          AppChip(
            label: campus.code,
            color: AppColors.primary(context),
            size: AppChipSize.small,
          ),
          if (campus.status != CampusStatus.active)
            AppChip(
              label: campus.status.label,
              color: campus.status.color,
              isPill: true,
              size: AppChipSize.small,
            ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 16,
            color: AppColors.onSurfaceVariant(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: AppText.bodySmall(
              _buildLocationString(),
              color: AppColors.onSurfaceVariant(context),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _buildLocationString() {
    final parts = <String>[];
    if (campus.city != null && campus.city!.isNotEmpty) {
      parts.add(campus.city!);
    }
    if (campus.state != null && campus.state!.isNotEmpty) {
      parts.add(campus.state!);
    }
    return parts.isNotEmpty ? parts.join(', ') : 'No location specified';
  }
}
