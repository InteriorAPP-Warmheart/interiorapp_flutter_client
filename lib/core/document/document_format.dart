/// 앱에서 다루는 문서 형식. 파일 이름의 확장자로 정한다.
enum DocumentFormat {
  pdf('PDF', ['pdf']),
  excel('엑셀', ['xlsx', 'xls', 'csv']),
  word('워드', ['docx', 'doc']),
  hwp('한글', ['hwp', 'hwpx']),
  other('파일', []);

  const DocumentFormat(this.label, this.extensions);

  /// 배지에 적는 짧은 이름.
  final String label;
  final List<String> extensions;

  static DocumentFormat fromFileName(String fileName) {
    final int dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return DocumentFormat.other;
    final String ext = fileName.substring(dot + 1).toLowerCase();
    for (final DocumentFormat format in DocumentFormat.values) {
      if (format.extensions.contains(ext)) return format;
    }
    return DocumentFormat.other;
  }
}
