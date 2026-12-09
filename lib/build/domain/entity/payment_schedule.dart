/// 계약할 때 정한 결제 한 차례. 선납금, 중도금, 잔금 순서로 둔다.
///
/// 공정이 아니므로 공정표에는 넣지 않는다.
class PaymentRound {
  const PaymentRound({
    required this.name,
    required this.percent,
    this.dueDate,
    this.paid = false,
  });

  /// 예: 선납금, 중도금, 잔금.
  final String name;

  /// 공사비에서 이 차례가 차지하는 비율.
  final int percent;

  /// 계약할 때 정한 결제일. 아직 날짜를 정하지 않았으면 null.
  final DateTime? dueDate;

  /// 이미 빠져나간 결제.
  final bool paid;
}

/// 아직 남은 결제 중 가장 먼저 오는 것. 다 마쳤으면 null.
PaymentRound? nextPayment(List<PaymentRound> rounds) {
  for (final PaymentRound round in rounds) {
    if (!round.paid) return round;
  }
  return null;
}

/// 공사비를 차례별 금액으로 나눈다. 반올림으로 남는 금액은 마지막 차례에 둔다.
List<int> paymentAmounts(int total, List<PaymentRound> rounds) {
  final List<int> amounts = <int>[];
  var used = 0;
  for (var i = 0; i < rounds.length; i++) {
    if (i == rounds.length - 1) {
      amounts.add(total - used);
      break;
    }
    final int amount = (total * rounds[i].percent / 100).round();
    used += amount;
    amounts.add(amount);
  }
  return amounts;
}
