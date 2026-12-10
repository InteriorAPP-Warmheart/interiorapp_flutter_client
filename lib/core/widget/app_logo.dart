import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/widget/app_asset_image.dart';

/// 밝은 배경용 네이비 워드마크와 어두운 배경용 화이트 워드마크.
///
/// [onDark]를 주지 않으면 화면 모드를 따른다. 어두운 화면에서는 남색 로고가
/// 바탕에 묻히므로 화이트 워드마크를 쓴다. 사진이나 남색 띠 위에서는 true로 고정한다.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.onDark, this.height = 22});

  final bool? onDark;
  final double height;

  static const String onLightAsset = 'assets/logo/wapll_logo_defalut.png';
  static const String onDarkAsset = 'assets/logo/wapll_logo_darkbackground.png';

  @override
  Widget build(BuildContext context) {
    return AppAssetImage(
      (onDark ?? AppColors.isDark) ? onDarkAsset : onLightAsset,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'WAPLL',
    );
  }
}
