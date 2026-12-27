import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:intl/intl.dart' as intl;
import 'package:station_statistics/Database/Entities/Invoices.dart';
import 'package:station_statistics/Screens/PdfPreview.dart';

import '../Services/LocalDB.dart';
import '../ui/look.dart';
import 'report_files.dart';

/// The sales between two dates, both days included.
class Report extends StatefulWidget {
  @override
  _ReportState createState() => _ReportState();
}

class _ReportState extends State<Report> {
  static final day = intl.DateFormat('yyyy/MM/dd', 'en'),
      hour = intl.DateFormat('HH:mm', 'en');

  DateTime from, to;
  List<Invoice> sales;
  bool sharing = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    to = DateTime(now.year, now.month, now.day);
    from = to.subtract(Duration(days: 6));
    load();
  }

  Future<void> load() async {
    final last = DateTime(to.year, to.month, to.day + 1);
    final found = await LocalDB()
        .appDatabaseCache
        .invoiceDAO
        .getAllInvoicesBetweenDates(
            from.microsecondsSinceEpoch, last.microsecondsSinceEpoch - 1);
    found.sort((a, b) => b.timeStamp.compareTo(a.timeStamp));
    if (mounted) setState(() => sales = found);
  }

  Future<void> pick(bool first) async {
    final date = await showDatePicker(
      context: context,
      initialDate: first ? from : to,
      firstDate: DateTime(2021),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: ink, onSurface: ink),
          dialogTheme: DialogTheme(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28))),
          textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                  primary: blue,
                  textStyle: type(16, weight: FontWeight.w700)
                      .copyWith(fontFamily: 'Plex'))),
        ),
        child: child,
      ),
    );
    if (date == null) return;
    if (first)
      from = date;
    else
      to = date;
    if (from.isAfter(to)) {
      final swap = to;
      to = from;
      from = swap;
    }
    await load();
  }

  Future<void> share(bool asExcel) async {
    if (sharing || sales == null) return;
    sharing = true;
    try {
      await ReportFiles().share(sales.reversed.toList(), asExcel: asExcel);
    } catch (e) {
      print(e);
      if (mounted) say(context, 'لم يتم إنشاء الملف', ok: false);
    }
    sharing = false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: FitPage(
              least: 640,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        RoundButton(
                            Icons.arrow_back_rounded, 'رجوع', () => Get.back()),
                        SizedBox(width: 14),
                        Expanded(
                            child: Text('تقرير المبيعات',
                                style: type(26, weight: FontWeight.w700))),
                        RoundButton(Icons.visibility_rounded, 'عرض وطباعة', () {
                          if (sales != null)
                            Get.to(() =>
                                PDFPreview(data: sales.reversed.toList()));
                        }),
                      ]),
                      SizedBox(height: 18),
                      Row(children: [
                        Expanded(child: _date('من', from, () => pick(true))),
                        SizedBox(width: 12),
                        Expanded(child: _date('إلى', to, () => pick(false))),
                      ]),
                      SizedBox(height: 14),
                      if (sales == null)
                        Expanded(
                            child: Center(child: CircularProgressIndicator()))
                      else ...[
                        _summary(),
                        SizedBox(height: 14),
                        Expanded(child: _list()),
                      ],
                      SizedBox(height: 14),
                      Row(children: [
                        Expanded(
                            child: _file(
                                'PDF', 'assets/pdf.png', () => share(false))),
                        SizedBox(width: 12),
                        Expanded(
                            child: _file('Excel', 'assets/excel.png',
                                () => share(true))),
                      ]),
                    ]),
              )),
        ),
      );

  Widget _date(String label, DateTime d, VoidCallback onTap) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: type(14, color: soft)),
                      FittedBox(
                        child: Text(day.format(d),
                            textDirection: TextDirection.ltr,
                            style: type(18, weight: FontWeight.w600)),
                      ),
                    ]),
              ),
              Icon(Icons.calendar_today_rounded, size: 18, color: blue),
            ]),
          ),
        ),
      );

  double _sum(Iterable<Invoice> r) => r.fold(0.0, (a, b) => a + b.totalPrice);

  Widget _summary() {
    final all = _sum(sales);
    return Container(
      padding: EdgeInsets.fromLTRB(22, 18, 22, 20),
      decoration:
          BoxDecoration(color: ink, borderRadius: BorderRadius.circular(28)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
              child: Text('إجمالي المبيعات',
                  style: type(15, color: Colors.white70))),
          Text('عدد العمليات ${sales.length}',
              style: type(15, color: Colors.white70)),
        ]),
        Text(money(all),
            key: Key('sum'),
            style: type(42,
                color: Colors.white, height: 1.35, weight: FontWeight.w700)),
        SizedBox(height: 12),
        for (final f in fuels)
          _bar(f, _sum(sales.where((r) => r.type == f.name)), all),
      ]),
    );
  }

  Widget _bar(Fuel f, double v, double all) => Padding(
        padding: EdgeInsets.only(top: 9),
        child: Row(children: [
          SizedBox(
              width: 32,
              child: Text(f.name,
                  style:
                      type(17, color: Colors.white, weight: FontWeight.w700))),
          Expanded(
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LinearProgressIndicator(
                      value: all == 0 ? 0 : v / all,
                      minHeight: 13,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation(
                          f.name == 'D' ? Color(0xFF9DB2D6) : f.tint)))),
          SizedBox(
              width: 84,
              child: Text(money(v),
                  textAlign: TextAlign.end,
                  style: type(15, color: Colors.white))),
        ]),
      );

  /// The newest first, with the day above its sales.
  Widget _list() => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          color: Colors.white,
          child: sales.isEmpty
              ? Center(
                  child: Text('لا توجد مبيعات في هذه الأيام',
                      style: type(16, color: soft)))
              : ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  itemCount: sales.length,
                  itemBuilder: (_, i) {
                    final at = _time(sales[i]);
                    final newDay = i == 0 ||
                        day.format(at) != day.format(_time(sales[i - 1]));
                    return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (newDay)
                            Padding(
                              padding: EdgeInsets.fromLTRB(20, 10, 20, 4),
                              child: Text(day.format(at),
                                  textDirection: TextDirection.ltr,
                                  textAlign: TextAlign.right,
                                  style: type(14,
                                      color: soft, weight: FontWeight.w600)),
                            ),
                          _row(sales[i], at),
                        ]);
                  }),
        ),
      );

  DateTime _time(Invoice r) => DateTime.fromMicrosecondsSinceEpoch(r.timeStamp);

  Widget _row(Invoice r, DateTime at) {
    final f = fuelOf(r.type);
    return Padding(
        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Row(children: [
          Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: f.tint, borderRadius: BorderRadius.circular(14)),
              child: Text(r.type,
                  style: type(18,
                      color: r.type == '91' ? ink : Colors.white,
                      weight: FontWeight.w700))),
          SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('${litresText(r.quantity)} لتر',
                    style: type(17, weight: FontWeight.w600)),
                Text(hour.format(at), style: type(14, color: soft)),
              ])),
          Text(money(r.totalPrice), style: type(19, weight: FontWeight.w700)),
        ]));
  }

  Widget _file(String name, String asset, VoidCallback onTap) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Image.asset(asset, width: 28, height: 28),
              SizedBox(width: 10),
              Text(name, style: type(18, weight: FontWeight.w600)),
            ]),
          ),
        ),
      );
}
