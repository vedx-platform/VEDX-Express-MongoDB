import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/explore/presentation/explore/explore_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

class ExplorePage extends GetView<ExploreController> {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: "Explore", showBackButton: false),
      body: Column(
        children: [
          // ================= SEARCH HEADER =================
          Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: TextField(
              onChanged: (val) => controller.searchQuery.value = val,
              decoration: InputDecoration(
                hintText: "Search modules...",
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.primary(context),
                ),
                filled: true,
                fillColor: AppColors.surface(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: AppColors.outline(context).withValues(alpha: 0.2),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: AppColors.outline(context).withValues(alpha: 0.2),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.primary(context)),
                ),
              ),
            ),
          ),

          // ================= GRID BODY =================
          Expanded(
            child: Obx(
              () => GridView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2 columns for bigger, nicer cards
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.4,
                ),
                itemCount: controller.filteredModules.length,
                itemBuilder: (context, index) {
                  final module = controller.filteredModules[index];
                  return _PremiumModuleCard(module: module);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumModuleCard extends StatelessWidget {
  final ExploreModule module;

  const _PremiumModuleCard({required this.module});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.toNamed(module.route),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.outline(context).withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: module.color.withValues(alpha: 0.15),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          gradient: LinearGradient(
            colors: [
              AppColors.surface(context),
              module.color.withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: module.color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(module.icon, color: module.color, size: 32),
            ),
            SizedBox(height: AppSpacing.md),
            AppText.titleLarge(module.name, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
