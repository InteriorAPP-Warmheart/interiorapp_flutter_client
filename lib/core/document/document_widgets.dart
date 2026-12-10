import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/core/document/document_format.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';
import 'package:interiorapp_flutter_client/core/utils/responsive_size.dart';
import 'package:interiorapp_flutter_client/core/widget/app_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

/// 형식마다 다른 색. 목록에서 파일 종류를 한눈에 구분한다.
Color documentFormatColor(DocumentFormat format) {
  switch (format) {
    case DocumentFormat.pdf:
      return AppColors.tone(const Color(0xFFC2453D));
    case DocumentFormat.excel:
      return AppColors.tone(const Color(0xFF1E7A46));
    case DocumentFormat.word:
      return AppColors.tone(const Color(0xFF2B5CB8));
    case DocumentFormat.hwp:
      return AppColors.tone(const Color(0xFF1F8FB8));
    case DocumentFormat.other:
      return AppColors.textSecondary;
  }
}

/// "PDF", "엑셀", "워드", "한글" 배지.
class DocumentFormatBadge extends StatelessWidget {
  const DocumentFormatBadge({
    super.key,
    required this.format,
    this.muted = false,
  });

  final DocumentFormat format;

  /// 아직 받지 않은 파일처럼 흐리게 둘 때.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final Color color =
        muted ? AppColors.textSecondary : documentFormatColor(format);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: AppText(
          format.label,
          style: TextStyle(
            fontSize: 11 * fontScale,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// 문서 페이지를 작은 장으로 옆으로 늘어놓는다. 파일을 열지 않고도 내용을 훑어본다.
/// 페이지 이미지는 서버가 원본(PDF, 엑셀, 워드, 한글)을 바꿔 둔 것이다.
class DocumentPageStrip extends StatelessWidget {
  const DocumentPageStrip({
    super.key,
    required this.pages,
    required this.onOpenPage,
    this.height = 112,
  });

  final List<String> pages;
  final ValueChanged<int> onOpenPage;
  final double height;

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final double width = height * 4 / 3;
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: pages.length,
        separatorBuilder:
            (BuildContext context, int i) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) {
          return Semantics(
            button: true,
            label: '${pages.length}장 중 ${i + 1}장 크게 보기',
            child: GestureDetector(
              onTap: () => onOpenPage(i),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: width,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: AppNetworkImage(url: pages[i]),
                      ),
                      Positioned(
                        left: 6,
                        bottom: 6,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0x99000000),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: AppText(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 11 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 문서 페이지를 앱 안에서 크게 넘겨 본다. 두 손가락으로 키울 수 있다.
class DocumentPageViewer extends StatefulWidget {
  const DocumentPageViewer({
    super.key,
    required this.title,
    required this.pages,
    this.captions = const <String>[],
    this.initialPage = 0,
    this.onOpenOriginal,
  });

  final String title;
  final List<String> pages;

  /// 장마다 붙는 짧은 이름. 없으면 쪽수만 적는다.
  final List<String> captions;
  final int initialPage;

  /// 있으면 오른쪽 위에 "원본" 버튼을 둔다.
  final VoidCallback? onOpenOriginal;

  @override
  State<DocumentPageViewer> createState() => _DocumentPageViewerState();
}

class _DocumentPageViewerState extends State<DocumentPageViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initialPage,
  );
  late int _index = widget.initialPage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (page == _index) return;
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double fontScale = ResponsiveSize.fontScale(context);
    final List<String> pages = widget.pages;
    final String caption =
        _index < widget.captions.length ? widget.captions[_index] : '';
    final VoidCallback? openOriginal = widget.onOpenOriginal;

    return Scaffold(
      backgroundColor: const Color(0xFF14171C),
      appBar: AppBar(toolbarHeight: ResponsiveSize.appBarHeight(context),
        backgroundColor: const Color(0xFF14171C),
        foregroundColor: AppColors.white,
        title: AppText(widget.title),
        actions: [
          if (openOriginal != null)
            TextButton(
              onPressed: openOriginal,
              child: AppText(
                '원본',
                style: TextStyle(
                  fontSize: 15 * fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: pages.length,
              onPageChanged: (int i) => setState(() => _index = i),
              itemBuilder: (BuildContext context, int i) {
                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: AppNetworkImage(
                        url: pages[i],
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (caption.isNotEmpty)
                    AppText(
                      caption,
                      style: TextStyle(
                        fontSize: 15 * fontScale,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  const SizedBox(height: 4),
                  AppText(
                    '${_index + 1} / ${pages.length}',
                    style: TextStyle(
                      fontSize: 13 * fontScale,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xB3FFFFFF),
                    ),
                  ),
                  if (pages.length > 1) ...[
                    const SizedBox(height: 12),
                    _PageThumbRail(
                      pages: pages,
                      index: _index,
                      onSelect: _goTo,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 뷰어 아래 작은 장 미리보기 줄. 누르면 그 장으로 넘어가고, 보고 있는 장을 가운데에 둔다.
class _PageThumbRail extends StatefulWidget {
  const _PageThumbRail({
    required this.pages,
    required this.index,
    required this.onSelect,
  });

  final List<String> pages;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  State<_PageThumbRail> createState() => _PageThumbRailState();
}

class _PageThumbRailState extends State<_PageThumbRail> {
  final ScrollController _scroll = ScrollController();

  // 문서는 세로로 긴 장이 많아 세로가 조금 긴 썸네일로 둔다.
  static const double _width = 44;
  static const double _height = 58;
  static const double _gap = 8;
  static const double _inset = 16;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _center(false));
  }

  @override
  void didUpdateWidget(covariant _PageThumbRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) _center(true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _center(bool animate) {
    if (!mounted || !_scroll.hasClients) return;
    final double viewport = _scroll.position.viewportDimension;
    final double max = _scroll.position.maxScrollExtent;
    final double target = (_inset +
            widget.index * (_width + _gap) +
            _width / 2 -
            viewport / 2)
        .clamp(0, max);
    if (!animate) {
      _scroll.jumpTo(target);
      return;
    }
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 장이 적어 한 줄에 다 들어가면 가운데에 모은다. 넘치면 옆으로 넘겨 본다.
    return SizedBox(
      height: _height,
      child: Center(
        child: ListView.separated(
          controller: _scroll,
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: _inset),
          itemCount: widget.pages.length,
          separatorBuilder:
              (BuildContext context, int index) => const SizedBox(width: _gap),
          itemBuilder: (BuildContext context, int index) {
            final bool selected = index == widget.index;
            return Semantics(
              button: true,
              selected: selected,
              label: '${index + 1}쪽',
              child: GestureDetector(
                onTap: () => widget.onSelect(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: _width,
                  height: _height,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? AppColors.white : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Opacity(
                      opacity: selected ? 1 : 0.42,
                      child: AppNetworkImage(
                        url: widget.pages[index],
                        fit: BoxFit.cover,
                        placeholderColor: const Color(0xFF2A2E35),
                      ),
                    ),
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

/// 원본 파일을 기기의 앱(PDF 보기, 엑셀, 워드, 한글 뷰어 등)으로 연다.
/// 주소가 없거나 열 수 없으면 알림만 띄운다.
Future<void> openOriginalFile(
  BuildContext context, {
  required String url,
  required String fileName,
}) async {
  final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
  final Uri? uri = Uri.tryParse(url.trim());
  if (url.trim().isEmpty || uri == null) {
    messenger?.showSnackBar(
      SnackBar(content: AppText('$fileName 원본을 아직 받지 못했어요')),
    );
    return;
  }
  final bool opened = await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  );
  if (!opened) {
    messenger?.showSnackBar(
      SnackBar(content: AppText('$fileName 원본을 열 수 있는 앱이 없어요')),
    );
  }
}
