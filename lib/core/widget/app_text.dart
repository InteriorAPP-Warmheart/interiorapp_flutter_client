import 'package:flutter/widgets.dart';

/// 한글을 단어 단위로 줄바꿈하는 [Text].
///
/// Flutter는 한글을 글자마다 끊을 수 있다고 보고 "시작해 / 요"처럼 단어 중간에서
/// 줄을 바꾼다. 큰 글자에서는 이런 줄이 자주 생긴다. 이 위젯은 띄어쓰기로 나뉜
/// 단어 안의 글자 사이에 보이지 않는 이음표(U+2060)를 넣어, 줄이 띄어쓰기에서만
/// 바뀌게 한다. 한 단어가 한 줄보다 길면 그때는 단어 안에서도 바뀐다.
///
/// [data]는 원래 문장 그대로 남는다. 화면 읽기와 테스트의 `find.text`는 원문을 본다.
class AppText extends Text {
  const AppText(
    super.data, {
    super.key,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textDirection,
    super.locale,
    super.softWrap,
    super.overflow,
    super.textScaler,
    super.maxLines,
    super.semanticsLabel,
    super.semanticsIdentifier,
    super.textWidthBasis,
    super.textHeightBehavior,
    super.selectionColor,
  });

  /// 굵기나 색이 섞인 글. 안의 글 조각마다 같은 줄바꿈 규칙을 쓴다.
  const AppText.rich(
    super.textSpan, {
    super.key,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textDirection,
    super.locale,
    super.softWrap,
    super.overflow,
    super.textScaler,
    super.maxLines,
    super.semanticsLabel,
    super.semanticsIdentifier,
    super.textWidthBasis,
    super.textHeightBehavior,
    super.selectionColor,
  }) : super.rich();

  @override
  Widget build(BuildContext context) {
    final InlineSpan? span = textSpan;
    if (span != null) {
      if (maxLines == 1) return super.build(context);
      final InlineSpan joined = _keepSpan(span);
      if (identical(joined, span)) return super.build(context);
      return Text.rich(
        joined,
        style: style,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel ?? span.toPlainText(),
        semanticsIdentifier: semanticsIdentifier,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );
    }
    final String? text = data;
    // 한 줄로 고정한 글이나 한글이 없는 글은 손댈 필요가 없다.
    if (text == null || maxLines == 1 || !hasHangul(text)) {
      return super.build(context);
    }
    final String joined = keepKoreanWords(text);
    // 한 글자처럼 넣을 자리가 없으면 그대로 그린다. 같은 글이 두 번 찾히지 않게 한다.
    if (joined == text) return super.build(context);
    return Text(
      joined,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel ?? text,
      semanticsIdentifier: semanticsIdentifier,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}

/// 글 조각마다 이음표를 넣은 새 조각. 바뀐 것이 없으면 같은 조각을 돌려준다.
InlineSpan _keepSpan(InlineSpan span) {
  if (span is! TextSpan) return span;
  final String? text = span.text;
  final String? joined =
      text != null && hasHangul(text) ? keepKoreanWords(text) : text;
  final List<InlineSpan>? children = span.children;
  List<InlineSpan>? nextChildren = children;
  if (children != null) {
    final List<InlineSpan> mapped = children.map(_keepSpan).toList();
    for (int i = 0; i < mapped.length; i++) {
      if (!identical(mapped[i], children[i])) {
        nextChildren = mapped;
        break;
      }
    }
  }
  if (joined == text && identical(nextChildren, children)) return span;
  return TextSpan(
    text: joined,
    children: nextChildren,
    style: span.style,
    recognizer: span.recognizer,
    mouseCursor: span.mouseCursor,
    onEnter: span.onEnter,
    onExit: span.onExit,
    // 화면 읽기용 원문은 바깥 Text가 통째로 넘긴다.
    semanticsLabel: span.semanticsLabel,
    semanticsIdentifier: span.semanticsIdentifier,
    locale: span.locale,
    spellOut: span.spellOut,
  );
}

const String _wordJoiner = '\u2060';

bool _isHangul(int code) =>
    (code >= 0xAC00 && code <= 0xD7A3) || (code >= 0x3131 && code <= 0x318E);

bool _isSpace(int code) => code == 0x20 || code == 0x0A || code == 0x09;

/// 글에 한글이 있는지.
bool hasHangul(String text) => text.codeUnits.any(_isHangul);

/// 띄어쓰기로 나뉜 단어 안에서는 줄이 바뀌지 않게 이음표를 넣는다.
/// 한글이 붙은 자리에만 넣는다. "1,200만원"처럼 숫자와 붙은 한글도 한 덩어리가 된다.
String keepKoreanWords(String text) {
  final List<int> codes = text.codeUnits;
  if (codes.length < 2) return text;
  final StringBuffer out = StringBuffer()..writeCharCode(codes.first);
  for (int i = 1; i < codes.length; i++) {
    final int prev = codes[i - 1];
    final int code = codes[i];
    if (!_isSpace(prev) &&
        !_isSpace(code) &&
        (_isHangul(prev) || _isHangul(code))) {
      out.write(_wordJoiner);
    }
    out.writeCharCode(code);
  }
  return out.toString();
}
