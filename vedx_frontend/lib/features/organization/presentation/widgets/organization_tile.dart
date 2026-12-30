import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_status.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_list_model.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class OrganizationTileCard extends StatelessWidget {
  final OrganizationListModel org;
  final VoidCallback? onTap;

  const OrganizationTileCard({super.key, required this.org, this.onTap});

  @override
  Widget build(BuildContext context) {
    final parts = <String>[org.code, org.type.label];

    return AppCard(
      onTap: onTap,
      isTile: true,
      leading: AppAvatar(
        source: org.logoUrl,
        fallback: org.name,
        size: AppAvatarSize.md,
      ),
      // hasShadow: false,
      // hasBorder: false,
      // margin: EdgeInsets.zero,
      title: Row(
        children: [
          Flexible(
            child: AppText.labelLarge(
              org.name,
              fontWeight: FontWeight.bold,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (org.verified) ...[
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.verified_rounded,
              color: AppColors.primary(context),
              size: 16,
            ),
          ],
        ],
      ),
      subtitle: parts.join(' · '),
      trailing: (org.status != OrganizationStatus.active)
          ? AppChip(
              label: org.status.label,
              color: org.status.color,
              isPill: true,
              size: AppChipSize.small,
            )
          : null,
    );
  }
}
