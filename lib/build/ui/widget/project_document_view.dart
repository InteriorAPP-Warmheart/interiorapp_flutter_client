import 'package:flutter/material.dart';
import 'package:interiorapp_flutter_client/build/domain/entity/work_quote.dart';
import 'package:interiorapp_flutter_client/core/document/document_widgets.dart';
import 'package:interiorapp_flutter_client/core/theme/app_colors.dart';

/// 시공 자료의 원본 파일을 기기 앱으로 연다.
Future<void> openOriginalDocument(
  BuildContext context,
  ProjectDocument document,
) {
  return openOriginalFile(
    context,
    url: document.originalUrl,
    fileName: document.fileName.isEmpty ? document.title : document.fileName,
  );
}

/// 시공 자료의 페이지를 앱 안에서 크게 넘겨 본다.
void openDocumentPages(
  BuildContext context,
  ProjectDocument document, {
  int page = 0,
  List<String> captions = const <String>[],
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder:
          (BuildContext context) => DocumentPageViewer(
            title: document.title,
            pages: document.previewPages,
            captions:
                document.pageCaptions.isNotEmpty
                    ? document.pageCaptions
                    : captions,
            initialPage: page,
            onOpenOriginal: () => openOriginalDocument(context, document),
          ),
    ),
  );
}

/// 시공 자료 목록. 받은 자료는 미리보기와 함께 한 장씩, 아직인 자료는 한 카드에 모은다.
class ProjectDocumentList extends StatelessWidget {
  const ProjectDocumentList({
    super.key,
    required this.documents,
    required this.fontScale,
    this.summaryOf,
    this.captionsOf,
  });

  final List<ProjectDocument> documents;
  final double fontScale;

  /// 앱에서 정리해 둔 화면이 있는 자료(예: 계약서)는 그 화면을 여는 동작을 돌려준다.
  final VoidCallback? Function(ProjectDocument document)? summaryOf;

  /// 자료에 장 이름이 없을 때 대신 쓸 이름.
  final List<String> Function(ProjectDocument document)? captionsOf;

  @override
  Widget build(BuildContext context) {
    final List<ProjectDocument> ready = [
      for (final ProjectDocument item in documents)
        if (item.ready) item,
    ];
    final List<ProjectDocument> waiting = [
      for (final ProjectDocument item in documents)
        if (!item.ready) item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < ready.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _DocumentCard(
            document: ready[i],
            fontScale: fontScale,
            onSummary: summaryOf?.call(ready[i]),
            captions: captionsOf?.call(ready[i]) ?? const <String>[],
          ),
        ],
        if (waiting.isNotEmpty) ...[
          if (ready.isNotEmpty) const SizedBox(height: 10),
          _WaitingCard(documents: waiting, fontScale: fontScale),
        ],
      ],
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.document,
    required this.fontScale,
    required this.onSummary,
    required this.captions,
  });

  final ProjectDocument document;
  final double fontScale;
  final VoidCallback? onSummary;
  final List<String> captions;

  @override
  Widget build(BuildContext context) {
    final List<String> pages = document.previewPages;
    final VoidCallback? summary = onSummary;
    return _CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    DocumentFormatBadge(format: document.format),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        document.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16 * fontScale,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (pages.isNotEmpty)
                      Text(
                        '${pages.length}장',
                        style: TextStyle(
                          fontSize: 13 * fontScale,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (document.note.isNotEmpty) document.note,
                    if (document.fileName.isNotEmpty) document.fileName,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13 * fontScale,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (pages.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DocumentPageStrip(
                    pages: pages,
                    height: 96 * fontScale.clamp(1.0, 1.3),
                    onOpenPage:
                        (int page) => openDocumentPages(
                          context,
                          document,
                          page: page,
                          captions: captions,
                        ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pages.isNotEmpty)
                  Expanded(
                    child: _CardAction(
                      icon: Icons.chrome_reader_mode_outlined,
                      label: '크게 보기',
                      fontScale: fontScale,
                      onTap:
                          () => openDocumentPages(
                            context,
                            document,
                            captions: captions,
                          ),
                    ),
                  )
                else if (summary != null)
                  Expanded(
                    child: _CardAction(
                      icon: Icons.article_outlined,
                      label: '정리본 보기',
                      fontScale: fontScale,
                      onTap: summary,
                    ),
                  ),
                if (pages.isNotEmpty || summary != null)
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                Expanded(
                  child: _CardAction(
                    icon: Icons.open_in_new_rounded,
                    label: '원본 열기',
                    fontScale: fontScale,
                    onTap: () => openOriginalDocument(context, document),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.fontScale,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final double fontScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 46,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14 * fontScale,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 아직 받지 않은 자료. 한 카드 안에 줄로 모아 자리를 덜 차지한다.
class _WaitingCard extends StatelessWidget {
  const _WaitingCard({required this.documents, required this.fontScale});

  final List<ProjectDocument> documents;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return _CardBox(
      child: Column(
        children: [
          for (var i = 0; i < documents.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: AppColors.border,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      documents[i].title,
                      style: TextStyle(
                        fontSize: 15 * fontScale,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    '도착하면 여기에서 봐요',
                    style: TextStyle(
                      fontSize: 13 * fontScale,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardBox extends StatelessWidget {
  const _CardBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    );
  }
}
