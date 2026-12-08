import 'package:interiorapp_flutter_client/core/document/document_format.dart';

/// 금액이 이번 견적과 어떤 관계인지.
enum PriceEffect {
  included('포함'),
  extra('별도'),
  mayChange('변동'),
  leftOut('제외');

  const PriceEffect(this.mark);

  /// 카드에 붙는 짧은 표시.
  final String mark;
}

/// 시공안에서 금액이 움직인 판단 하나.
/// 상담에서 나온 말은 근거로 남기고, 결론은 담당자가 정한다.
class QuoteJudgment {
  const QuoteJudgment({
    required this.conclusion,
    required this.customerNote,
    required this.staffNote,
    required this.effect,
    this.tradeName = '',
  });

  final String conclusion;
  final String customerNote;
  final String staffNote;
  final PriceEffect effect;

  /// 이 판단이 붙는 공사항목. 없으면 비운다.
  final String tradeName;
}

/// 고객이 받는 자료 종류.
enum ProjectDocumentKind { estimate, proposal, model, draft, contract }

/// 견적서, 제안서, 3D 도면, 공사시안, 계약서.
///
/// 원본은 PDF, 엑셀, 워드, 한글 파일이다. 앱에서는 서버가 원본을 페이지 이미지로
/// 바꿔 둔 [previewPages]로 파일을 열지 않고 훑어보고, 원본은 [originalUrl]로 기기 앱에서 연다.
class ProjectDocument {
  const ProjectDocument({
    required this.kind,
    required this.title,
    required this.note,
    this.fileName = '',
    this.ready = false,
    this.previewPages = const <String>[],
    this.pageCaptions = const <String>[],
    this.originalUrl = '',
  });

  final ProjectDocumentKind kind;
  final String title;
  final String note;

  /// 원본 파일 이름. 아직 없으면 비운다.
  final String fileName;

  /// 받은 자료인지. 아직이면 "도착하면 여기에서 봐요"로 둔다.
  final bool ready;

  /// 원본을 장마다 바꿔 둔 이미지 주소. 비어 있으면 미리보기가 없다.
  final List<String> previewPages;

  /// 장마다 붙는 짧은 이름. 없으면 쪽수만 적는다.
  final List<String> pageCaptions;

  /// 원본 파일 주소. 비어 있으면 아직 받지 못한 것이다.
  final String originalUrl;

  DocumentFormat get format => DocumentFormat.fromFileName(fileName);
}

/// 제안서 한 장. 원본은 도면 PDF다.
class ProposalPage {
  const ProposalPage({required this.title, required this.caption});

  final String title;
  final String caption;
}

/// 항목에 들어가는 자재 하나. 규격, 수량, 금액은 서버에서 온다.
class EstimateMaterial {
  const EstimateMaterial({
    required this.name,
    this.spec = '',
    this.unit = '',
    this.quantity = '',
    this.amount,
  });

  final String name;
  final String spec;
  final String unit;
  final String quantity;

  /// 이 자재의 금액. 아직 없으면 null.
  final int? amount;
}

/// 견적 세부 한 줄. 공사항목 안에서 품목과 자재는 매번 달라진다.
class EstimateLine {
  const EstimateLine({
    required this.name,
    this.spec = '',
    this.unit = '',
    this.quantity = '',
    this.material,
    this.labor,
    this.materials = const <EstimateMaterial>[],
  });

  final String name;
  final String spec;
  final String unit;
  final String quantity;

  /// 자재별 금액이 없을 때 쓰는 재료비. 칸이 비어 있으면 null.
  final int? material;

  /// 노무비 금액. 항목마다 나누지 않고 공종 합계로만 보여 준다.
  final int? labor;

  /// 이 항목에 들어가는 자재. 비어 있으면 아직 자재 내역이 없는 것이다.
  final List<EstimateMaterial> materials;

  bool get hasMaterialPrices =>
      materials.any((EstimateMaterial item) => item.amount != null);

  /// 자재별 금액이 있으면 그 합이고, 없으면 [material]이다.
  int? get materialTotal {
    if (!hasMaterialPrices) return material;
    return materials.fold<int>(
      0,
      (int sum, EstimateMaterial item) => sum + (item.amount ?? 0),
    );
  }

  bool get hasMoney => materialTotal != null || labor != null;

  int get total => (materialTotal ?? 0) + (labor ?? 0);
}

/// 견적서에서 고정으로 두는 공사항목.
class EstimateTrade {
  const EstimateTrade({
    required this.name,
    this.lines = const <EstimateLine>[],
  });

  final String name;
  final List<EstimateLine> lines;

  int get material => lines.fold(
    0,
    (int sum, EstimateLine line) => sum + (line.materialTotal ?? 0),
  );

  int get labor =>
      lines.fold(0, (int sum, EstimateLine line) => sum + (line.labor ?? 0));

  int get total => material + labor;
}

/// 엑셀 견적서의 본문. 표지 문구와 조건, 공사항목을 담는다.
///
/// 공사비는 원가(재료비 + 노무비)로 집행하고, 회사는 그 원가의 [profitRate]만
/// 기업이윤으로 받는다. 부가세는 원가와 기업이윤을 더한 금액에 붙는다.
class EstimateSheet {
  const EstimateSheet({
    required this.trades,
    this.conditions = const <String>[],
    this.vatRate = 0.1,
    this.profitRate = 0.1,
  });

  final List<EstimateTrade> trades;
  final List<String> conditions;

  /// 부가세 비율. 0.1이면 10% 별도.
  final double vatRate;

  /// 기업이윤 비율. 원가에 곱한다. 0.1이면 원가의 10%.
  final double profitRate;

  int get material =>
      trades.fold(0, (int sum, EstimateTrade trade) => sum + trade.material);

  int get labor =>
      trades.fold(0, (int sum, EstimateTrade trade) => sum + trade.labor);

  /// 원가. 실제 공사에 들어가는 재료비와 노무비.
  int get cost => material + labor;

  /// 기업이윤. 원가의 [profitRate]만큼이다.
  int get profit => (cost * profitRate).round();

  /// 부가세 전 공사비. 원가에 기업이윤을 더한 금액이고, 계약 금액의 기준이다.
  int get subtotal => cost + profit;

  int get vat => (subtotal * vatRate).round();

  int get grandTotal => subtotal + vat;

  EstimateTrade? tradeNamed(String name) {
    for (final EstimateTrade trade in trades) {
      if (trade.name == name) return trade;
    }
    return null;
  }
}

/// 시공 판단과 견적, 받은 자료를 한곳에 둔 묶음.
class WorkQuote {
  const WorkQuote({
    required this.documentTitle,
    required this.company,
    required this.statusLabel,
    required this.sheet,
    this.judgments = const <QuoteJudgment>[],
    this.documents = const <ProjectDocument>[],
    this.proposalPages = const <ProposalPage>[],
  });

  /// 견적서 표지에 적힌 공사명.
  final String documentTitle;
  final String company;
  final String statusLabel;
  final EstimateSheet sheet;
  final List<QuoteJudgment> judgments;
  final List<ProjectDocument> documents;
  final List<ProposalPage> proposalPages;

  ProjectDocument? documentOf(ProjectDocumentKind kind) {
    for (final ProjectDocument item in documents) {
      if (item.kind == kind) return item;
    }
    return null;
  }
}

/// 금액을 천 단위로 끊는다. 원 단위 글자는 붙이지 않는다.
String formatWon(int value) {
  final String digits = value.abs().toString();
  final StringBuffer buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  final String body = buffer.toString();
  return value < 0 ? '-$body' : body;
}
