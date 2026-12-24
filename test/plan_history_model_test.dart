import 'package:flutter_test/flutter_test.dart';
import 'package:sixvalley_vendor_app/data/model/response/plan_history_model.dart';

void main() {
  test('plan history survives missing and oddly typed values', () {
    final data = PlanhistoryModel.fromJson({
      'status': true,
      'data': {
        'purchase_date': null,
        'expire_date': 'not a date',
        'active_plan': {'id': 1, 'title': null, 'description': null},
        'plan_history': [
          {'id': '5', 'amount': 499, 'expire_date': null, 'plan': null},
          {
            'id': 6,
            'amount': '99.00',
            'expire_date': '2026-12-31',
            'plan': {'title': 'Gold', 'amount': '99.00', 'shop_bonus': 1.5},
          },
        ],
      },
    });

    expect(data.data!.expireDate, isNull);
    expect(data.data!.activePlan!.title, isNull);
    expect(data.data!.planHistory!.first.amount, '499');
    expect(data.data!.planHistory!.last.plan!.amount, 99);
    expect(data.data!.planHistory!.last.expireDate, DateTime(2026, 12, 31));
    expect(data.toJson(), isNotEmpty);
  });
}
