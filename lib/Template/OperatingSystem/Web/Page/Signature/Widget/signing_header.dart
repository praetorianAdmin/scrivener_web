import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../../Utils/Constant/colors.dart';
import '../Controller/base_web_document_controller.dart';
import '../Controller/signing_controller.dart';

class SigningHeader extends StatelessWidget {
  final BaseWebDocumentController controller;
  final bool readOnly;

  const SigningHeader({
    super.key,
    required this.controller,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = context.width <= 900;
    return Container(
      width: double.infinity,
      height: isMobile ? 56 : 64,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Branding Logo
          SvgPicture.asset(
            'assets/images/logo.svg',
            height: isMobile ? 24 : 28,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),

          // Vertical Divider (More subtle but clean)
          Container(
            width: 1,
            height: 24,
            margin: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20),
            color: Colors.white.withValues(alpha: 0.15),
          ),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (readOnly)
                  Obx(
                    () => Text(
                      controller.documentName.value ?? 'Completed Document',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  Text(
                    'Review and complete',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                if (!isMobile && !readOnly && controller is SigningController)
                  Obx(() {
                    final signingController = controller as SigningController;
                    final total = signingController.fields.length;
                    final completed = signingController.fields
                        .where((f) => f.value != null)
                        .length;

                    return Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '$completed of $total fields completed',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(width: 16),
          if (!readOnly) _buildHeaderActions(context),
          if (readOnly) _buildReadOnlyActions(context),
        ],
      ),
    );
  }

  Widget _buildReadOnlyActions(BuildContext context) {
    final bool isMobile = context.width <= 900;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElevatedButton.icon(
          onPressed: controller.downloadDocument,
          icon: const Icon(Icons.download_rounded, size: 18),
          label: Text(isMobile ? 'PDF' : 'Download PDF'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary,
            elevation: 0,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 20,
              vertical: 10,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderActions(BuildContext context) {
    if (controller is! SigningController) return const SizedBox.shrink();
    final signingController = controller as SigningController;
    final bool isMobile = context.width <= 900;

    return Obx(() {
      // Guarantee GetX tracking by explicitly reading the observable's length
      final int _ = signingController.fields.length;
      final bool allDone =
          signingController.fields.isNotEmpty &&
          signingController.fields.every((f) => f.value != null);

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress indicator (Optional/Subtle)
          if (!isMobile) ...[
            _buildQuickHelp(context),
            const SizedBox(width: 16),
          ],

          // Finish Button Group
          Container(
            height: isMobile ? 36 : 40,
            decoration: BoxDecoration(
              color: allDone
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(
                color: allDone
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
              boxShadow: allDone
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: allDone ? signingController.finishSigning : null,
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(6.r),
                        right: allDone ? Radius.zero : Radius.circular(6.r),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Center(
                          child: Text(
                            'Finish',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: allDone
                                      ? AppColors.primary
                                      : Colors.white60,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (allDone) ...[
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      indent: 8,
                      endIndent: 8,
                      color: AppColors.primary.withValues(alpha: 0.2),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {}, // Dropdown visual for now
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(6.r),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (!isMobile) ...[
            const SizedBox(width: 12),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_vert, color: Colors.white),
              tooltip: 'Other Actions',
              splashRadius: 24,
            ),
          ],
        ],
      );
    });
  }

  Widget _buildQuickHelp(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              const Icon(Icons.help_outline, color: Colors.white70, size: 18),
              const SizedBox(width: 6),
              Text(
                'Help',
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
