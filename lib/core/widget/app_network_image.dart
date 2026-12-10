import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/widget/app_asset_image.dart';

/// 목록과 카드에서 같은 비율, 같은 로딩·실패 상태로 사진을 보여 준다.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    Color? placeholderColor,
  }) : _placeholderColor = placeholderColor;

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Color? _placeholderColor;
  Color get placeholderColor => _placeholderColor ?? AppColors.imagePlaceholder;

  @override
  Widget build(BuildContext context) {
    if (url.startsWith('/') || url.startsWith('file://')) {
      final String path =
          url.startsWith('file://') ? Uri.parse(url).toFilePath() : url;
      return Image.file(
        File(path),
        fit: fit,
        width: width,
        height: height,
        errorBuilder:
            (context, error, stackTrace) =>
                MissingAssetPlaceholder(color: placeholderColor),
      );
    }

    if (url.startsWith('assets/')) {
      return AppAssetImage(
        url,
        fit: fit,
        width: width,
        height: height,
        placeholderColor: placeholderColor,
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: width,
      height: height,
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: (context, imageUrl) => ColoredBox(color: placeholderColor),
      errorWidget:
          (context, imageUrl, error) =>
              MissingAssetPlaceholder(color: placeholderColor),
    );
  }
}
