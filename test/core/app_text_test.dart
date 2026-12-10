import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interiorapp_flutter_client/core/widget/app_text.dart';

void main() {
  test('단어 안의 한글 사이에만 이음표가 들어간다', () {
    expect(keepKoreanWords('시작해요 지금'), '시⁠작⁠해⁠요 지⁠금');
    expect(keepKoreanWords('1,200만원'), '1,200⁠만⁠원');
    expect(keepKoreanWords('abc def'), 'abc def');
  });

  List<String> linesOf(String text, double width) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: keepKoreanWords(text),
        style: const TextStyle(fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    final String plain = keepKoreanWords(text);
    final List<String> lines = <String>[];
    int start = 0;
    while (start < plain.length) {
      final TextRange range = painter.getLineBoundary(
        TextPosition(offset: start),
      );
      if (range.end <= start) break;
      lines.add(
        plain.substring(range.start, range.end).replaceAll('\u2060', '').trim(),
      );
      start = range.end;
    }
    painter.dispose();
    return lines;
  }

  Future<void> pumpText(WidgetTester tester, String text, double width) {
    return tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: width,
            child: AppText(text, style: const TextStyle(fontSize: 10)),
          ),
        ),
      ),
    );
  }

  testWidgets('줄은 띄어쓰기에서만 바뀌고, 원문으로 찾을 수 있다', (tester) async {
    // 글자 폭 10. 한 줄에 8글자.
    const String sentence = '전기 공사 조명과 콘센트 배선을 시작해요';
    final List<String> lines = linesOf(sentence, 80);
    expect(lines.length, greaterThan(1));
    await pumpText(tester, sentence, 80);
    for (final String line in lines) {
      for (final String word in line.split(' ')) {
        expect('전기 공사 조명과 콘센트 배선을 시작해요'.split(' '), contains(word));
      }
    }
    expect(find.text('전기 공사 조명과 콘센트 배선을 시작해요'), findsOneWidget);
  });

  testWidgets('한 줄보다 긴 단어는 넘치지 않고 단어 안에서 바뀐다', (tester) async {
    await pumpText(tester, '가나다라마바사아자차카타파하가나다라마바사', 80);
    expect(tester.takeException(), isNull);
    final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    expect(paragraph.size.width, lessThanOrEqualTo(80));
    expect(linesOf('가나다라마바사아자차카타파하가나다라마바사', 80).length, greaterThan(1));
  });

  testWidgets('섞인 글도 조각마다 단어를 지키고, 원문으로 찾을 수 있다', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 80,
            child: AppText.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: '내일 ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: '조명과 콘센트 배선을 시작해요'),
                ],
              ),
              style: TextStyle(fontSize: 10),
            ),
          ),
        ),
      ),
    );
    expect(find.text('내일 조명과 콘센트 배선을 시작해요'), findsOneWidget);
    final RichText rich =
        tester.widgetList<RichText>(find.byType(RichText)).first;
    expect(rich.text.toPlainText(), contains('시\u2060작\u2060해\u2060요'));
  });
}
