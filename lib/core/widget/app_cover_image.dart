import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/widget/app_logo.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';

/// 카드와 상세의 표지. 사진이 없으면 앱 기본 표지(네이비 바탕 + 로고)를 그린다.
class AppCoverImage extends StatelessWidget {
  const AppCoverImage({super.key, required this.url});

  /// 표지 사진 경로. null이거나 비어 있으면 앱 기본 표지다.
  final String? url;

  @override
  Widget build(BuildContext context) {
    final String? photo = url;
    if (photo == null || photo.trim().isEmpty) return const AppDefaultCover();
    return AppNetworkImage(url: photo);
  }
}

/// 사진도, 업종 이미지도 없을 때 쓰는 앱 기본 표지.
/// 로고는 가로로 긴 워드마크라 꽉 채우지 않고, 위쪽 가운데에 작게 얹는다.
/// 카드 아래쪽에는 제목이 올라가므로 로고를 조금 위로 올려 둔다.
class AppDefaultCover extends StatelessWidget {
  const AppDefaultCover({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primary,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width =
              constraints.hasBoundedWidth ? constraints.maxWidth : 320;
          // 워드마크 비율이 약 7.4:1이라, 폭의 36%를 차지하는 높이로 맞춘다.
          final double logoHeight = (width * 0.36 / 7.4).clamp(12.0, 30.0);
          return Align(
            alignment: const Alignment(0, -0.25),
            child: Opacity(
              opacity: 0.92,
              child: AppLogo(onDark: true, height: logoHeight),
            ),
          );
        },
      ),
    );
  }
}
