import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:interiorapp_flutter_client/core/settings/app_settings.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/theme/app_spacing.dart';
import 'package:interiorapp_flutter_client/core/theme/app_typography.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_card.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 마이페이지에서 들어오는 앱 설정. 화면 모드와 글자 크기를 고른다.
/// 고르는 즉시 앱 전체에 적용되고 기기에 남는다.
class AppSettingsScreen extends ConsumerWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(appSettingsProvider);
    final AppSettingsNotifier notifier = ref.read(appSettingsProvider.notifier);
    final EdgeInsets inset = ResponsiveSize.textInset(context);
    final double subGap = ResponsiveSize.subGap(context);
    final double sectionGap = ResponsiveSize.sectionGap(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: ResponsiveSize.appBarHeight(context),
        title: const AppText('앱 설정'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          inset.left,
          subGap,
          inset.right,
          MediaQuery.paddingOf(context).bottom + sectionGap,
        ),
        children: [
          const _SectionTitle(title: '글자 크기', message: '앱 안의 글자가 모두 함께 커져요'),
          SizedBox(height: subGap),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _TextPreview(),
                const SizedBox(height: AppSpacing.cardInset),
                _TextSizePicker(
                  selected: settings.textSize,
                  onSelected: notifier.setTextSize,
                ),
              ],
            ),
          ),
          SizedBox(height: sectionGap),
          const _SectionTitle(
            title: '화면 모드',
            message: '어두운 화면은 밤이나 어두운 곳에서 눈이 덜 부셔요',
          ),
          SizedBox(height: subGap),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final AppThemeChoice choice in AppThemeChoice.values) ...[
                  if (choice != AppThemeChoice.values.first)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: AppSpacing.cardInset,
                      endIndent: AppSpacing.cardInset,
                      color: AppColors.border,
                    ),
                  _ThemeChoiceRow(
                    choice: choice,
                    selected: settings.theme == choice,
                    onTap: () => notifier.setTheme(choice),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(title, style: AppTypography.title(context)),
        const SizedBox(height: 4),
        AppText(
          message,
          style: AppTypography.label(
            context,
          ).copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// 고른 글자 크기가 실제 화면에서 어떻게 보이는지 미리 보여 준다.
class _TextPreview extends StatelessWidget {
  const _TextPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardInset),
      decoration: BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText('이렇게 보여요', style: AppTypography.subtitle(context)),
          const SizedBox(height: 6),
          AppText(
            '다음 결제일은 12월 20일이에요. 중도금 1,200만 원을 준비해 주세요.',
            style: AppTypography.body(
              context,
            ).copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _TextSizePicker extends StatelessWidget {
  const _TextSizePicker({required this.selected, required this.onSelected});

  final AppTextSize selected;
  final ValueChanged<AppTextSize> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final AppTextSize size in AppTextSize.values) ...[
          if (size != AppTextSize.values.first) const SizedBox(width: 8),
          Expanded(
            child: _TextSizeOption(
              size: size,
              selected: size == selected,
              onTap: () => onSelected(size),
            ),
          ),
        ],
      ],
    );
  }
}

class _TextSizeOption extends StatelessWidget {
  const _TextSizeOption({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final AppTextSize size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = selected ? AppColors.onPrimary : AppColors.textPrimary;
    final BorderRadius radius = BorderRadius.circular(AppSpacing.radius);

    return Semantics(
      button: true,
      selected: selected,
      label: '글자 크기 ${size.label}',
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // '가'는 고른 뒤의 크기가 아니라 단계끼리의 차이를 보여 준다.
                  // 그래서 화면 글자 배율을 받지 않는다.
                  AppText(
                    '가',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: 18 * size.factor * size.factor,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  AppText(
                    size.label,
                    textAlign: TextAlign.center,
                    style: AppTypography.label(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600, color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeChoiceRow extends StatelessWidget {
  const _ThemeChoiceRow({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final AppThemeChoice choice;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (choice) {
    AppThemeChoice.system => Icons.smartphone_outlined,
    AppThemeChoice.light => Icons.light_mode_outlined,
    AppThemeChoice.dark => Icons.dark_mode_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardInset,
            vertical: 14,
          ),
          child: Row(
            children: [
              Icon(_icon, size: 22, color: AppColors.textPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      choice.label,
                      style: AppTypography.bodyLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      choice.description,
                      style: AppTypography.label(
                        context,
                      ).copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 24,
                color: selected ? AppColors.primary : AppColors.hint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
