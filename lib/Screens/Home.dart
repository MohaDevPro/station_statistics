import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/route_manager.dart';
import 'package:station_statistics/Screens/AddUsers.dart';
import 'package:station_statistics/Screens/Login.dart';
import 'package:station_statistics/Screens/ReportScreen.dart';
import 'package:station_statistics/Services/user_preferences.dart';

import '../Database/Entities/Invoices.dart';
import '../Services/LocalDB.dart';
import '../ui/look.dart';

/// A new sale: the fuel, the litres, save.
class Home extends StatefulWidget {
  Home({Key key}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int selected = 0;
  double litres = 0;
  bool saving = false;

  Fuel get fuel => fuels[selected];
  double get total => priceOf(fuel, litres);

  Future<void> save() async {
    if (saving) return;
    if (litres == 0) return say(context, 'اختر الكمية أولا', ok: false);
    saving = true;
    final sum = total;
    final id = await LocalDB().appDatabaseCache.invoiceDAO.insertInvoice(
          Invoice(
            type: fuel.name,
            price: fuel.price,
            quantity: litres,
            timeStamp: DateTime.now().microsecondsSinceEpoch,
            totalPrice: sum,
            isSaved: false,
          ),
        );
    saving = false;
    if (!mounted) return;
    if (id <= 0) return say(context, 'لم يتم الحفظ، حاول مرة أخرى', ok: false);
    setState(() => litres = 0);
    say(context, 'تم حفظ العملية: ${money(sum)}');
  }

  /// Any quantity, also parts of a litre.
  Future<void> typeLitres() async {
    final field =
        TextEditingController(text: litres == 0 ? '' : litresText(litres));
    final typed = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('الكمية باللتر', style: type(20, weight: FontWeight.w700)),
        content: TextField(
          controller: field,
          autofocus: true,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: type(44, weight: FontWeight.w700),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d{0,4}\.?\d{0,2}'))
          ],
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, field.text),
              child: Text('تم',
                  style: type(18, color: blue, weight: FontWeight.w700))),
        ],
      ),
    );
    if (typed != null && mounted)
      setState(() => litres = double.tryParse(typed) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = UserPreferences().getUser().type == 0;
    return Scaffold(
      body: SafeArea(
        child: FitPage(
          least: 580,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text('بيع جديد',
                            style: type(28, weight: FontWeight.w700))),
                    if (isAdmin) ...[
                      RoundButton(Icons.person_add_alt_1_rounded, 'إضافة بائع',
                          () => Get.to(() => AddUsers())),
                      SizedBox(width: 10),
                    ],
                    RoundButton(Icons.bar_chart_rounded, 'التقرير',
                        () => Get.to(() => Report())),
                    SizedBox(width: 10),
                    RoundButton(Icons.logout_rounded, 'خروج', () {
                      UserPreferences().deleteUser();
                      Get.off(() => Login());
                    }),
                  ]),
                  SizedBox(height: 20),
                  Row(children: [
                    for (var i = 0; i < fuels.length; i++) ...[
                      if (i > 0) SizedBox(width: 12),
                      Expanded(child: _fuel(i)),
                    ]
                  ]),
                  SizedBox(height: 16),
                  Expanded(child: _quantity()),
                  SizedBox(height: 16),
                  _total(),
                ]),
          ),
        ),
      ),
    );
  }

  Widget _fuel(int i) {
    final f = fuels[i], on = i == selected;
    // White on yellow is hard to read.
    final front = !on || f.name == '91' ? ink : Colors.white;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: () => setState(() => selected = i),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
              color: on ? f.tint : Colors.white,
              borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            Container(
                padding: EdgeInsets.all(9),
                decoration: BoxDecoration(
                    color: on ? Colors.white : ground, shape: BoxShape.circle),
                child: Image.asset(f.asset, width: 40, height: 40)),
            SizedBox(height: 6),
            Text(f.name,
                style: type(30,
                    height: 1.2, weight: FontWeight.w700, color: front)),
            Text('${f.price}', style: type(15, color: on ? front : soft)),
          ]),
        ),
      ),
    );
  }

  Widget _quantity() => Container(
        padding: EdgeInsets.all(22),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(28)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('الكمية باللتر',
              style: type(16, color: soft, weight: FontWeight.w500)),
          Expanded(
            child: Row(children: [
              _step(Icons.remove, 'أقل',
                  () => setState(() => litres = litres > 1 ? litres - 1 : 0)),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: typeLitres,
                  child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(litresText(litres),
                          key: Key('litres'),
                          style:
                              type(92, height: 1.1, weight: FontWeight.w700))),
                ),
              ),
              _step(Icons.add, 'أكثر', () => setState(() => litres += 1)),
            ]),
          ),
          Row(children: [
            for (final q in [10.0, 20.0, 40.0, 60.0]) ...[
              if (q > 10) SizedBox(width: 8),
              Expanded(child: _quick(q)),
            ]
          ]),
        ]),
      );

  Widget _step(IconData icon, String label, VoidCallback go) => Tooltip(
        message: label,
        child: Material(
            color: ground,
            shape: CircleBorder(),
            child: InkWell(
                customBorder: CircleBorder(),
                onTap: go,
                child: Padding(
                    padding: EdgeInsets.all(15),
                    child: Icon(icon, color: ink, size: 28)))),
      );

  Widget _quick(double q) {
    final on = q == litres;
    return GestureDetector(
        onTap: () => setState(() => litres = q),
        child: Container(
            padding: EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
                color: on ? blue : ground,
                borderRadius: BorderRadius.circular(14)),
            child: Text(litresText(q),
                textAlign: TextAlign.center,
                style: type(18,
                    weight: FontWeight.w600, color: on ? Colors.white : ink))));
  }

  Widget _total() => Container(
        padding: EdgeInsets.fromLTRB(22, 18, 22, 20),
        decoration:
            BoxDecoration(color: ink, borderRadius: BorderRadius.circular(28)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('المجموع', style: type(15, color: Colors.white70)),
              SizedBox(height: 4),
              Text('سعر اللتر ${fuel.price}',
                  style: type(15, color: Colors.white70)),
            ]),
            SizedBox(width: 12),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(money(total),
                    key: Key('total'),
                    style: type(46,
                        color: Colors.white,
                        height: 1.1,
                        weight: FontWeight.w700)),
              ),
            ),
          ]),
          SizedBox(height: 16),
          WideButton('حفظ العملية', save),
        ]),
      );
}
