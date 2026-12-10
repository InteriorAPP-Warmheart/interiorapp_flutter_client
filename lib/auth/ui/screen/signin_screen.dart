import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/widget/app_asset_image.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

class SigninScreen extends StatelessWidget {
  const SigninScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EdgeInsets screenPadding = ResponsiveSize.textInset(context);
    final double fontScale = ResponsiveSize.fontScale(context);
    final double subGap = ResponsiveSize.subGap(context);
    final double sectionGap = ResponsiveSize.sectionGap(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context), title: const AppText('로그인')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: screenPadding.copyWith(top: sectionGap, bottom: sectionGap),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppText(
                          'XXX에 오신 것을\n환영합니다',
                          style: TextStyle(
                            fontSize: 26 * fontScale,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            letterSpacing: -0.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Column(
                        children: [
              Padding(
                padding: EdgeInsets.only(bottom: subGap),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () {},
                    icon: const AppAssetImage(
                      'assets/images/kakao_icon.png',
                      width: 20,
                      height: 20,
                    ),

                    label: AppText(
                      '카카오로 계속하기',
                      style: TextStyle(
                        color: const Color(0xD9000000),
                        fontWeight: FontWeight.bold,
                        fontSize: 16 * fontScale,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFEE500),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: subGap),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.apple, size: 22),
                    label: const AppText('Apple로 로그인'),
                    style: FilledButton.styleFrom(
                      // 어두운 화면에서는 검은 버튼이 바탕에 묻혀서 흰 버튼으로 뒤집는다.
                      backgroundColor:
                          AppColors.isDark ? Colors.white : Colors.black,
                      foregroundColor:
                          AppColors.isDark ? Colors.black : Colors.white,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: TextStyle(fontSize: 16 * fontScale),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: sectionGap),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const AppAssetImage(
                      'assets/images/google_icon.png',
                      width: 18,
                      height: 18,
                    ),
                    label: AppText(
                      'Google로 계속하기',
                      style: TextStyle(
                        color: const Color(0xFF3C4043),
                        fontWeight: FontWeight.w500,
                        fontSize: 14 * fontScale,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      minimumSize: const Size(double.infinity, 52),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(
                        color: AppColors.border,
                        width: 0.7,
                      ),
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  context.push('/signup');
                },
                child: AppText(
                  '테스트용 회원가입 페이지',
                  style: TextStyle(
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primary,
                    fontSize: 14 * fontScale,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
