import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart' as intl;
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share/share.dart';

import '../Database/Entities/Invoices.dart';

/// Writes the report as an Excel or a PDF file.
class ReportFiles {
  final intl.DateFormat formatter = intl.DateFormat('yyyy-MM-dd HH:mm:ss');

  Future<void> share(List<Invoice> sales, {bool asExcel}) async {
    final file = await save(sales, asExcel: asExcel);
    await Share.shareFiles([file.path], text: 'تقرير المبيعات');
  }

  Future<File> save(List<Invoice> sales, {bool asExcel}) async {
    if (!asExcel) return _saveAsFile(PdfPageFormat.a4, sales);
    double allTotal = 0;
    var excel = Excel.createExcel();
    CellStyle cellStyle = CellStyle(
      backgroundColorHex: "#2BBF8A",
      bold: true,
      verticalAlign: VerticalAlign.Center,
      horizontalAlign: HorizontalAlign.Center,
      fontFamily: getFontFamily(FontFamily.Calibri),
    );

    CellStyle cellStyleBody = CellStyle(
      backgroundColorHex: "#FFFFFF",
      bold: true,
      verticalAlign: VerticalAlign.Center,
      horizontalAlign: HorizontalAlign.Center,
      fontFamily: getFontFamily(FontFamily.Calibri),
    );

    CellStyle cellStyleTotal = CellStyle(
      backgroundColorHex: "#FFFC7F12",
      bold: true,
      verticalAlign: VerticalAlign.Center,
      horizontalAlign: HorizontalAlign.Center,
      fontFamily: getFontFamily(FontFamily.Calibri),
    );

    excel.tables['Sheet1'].appendRow(
        ["#", "Date", "Quantity", "Type", "Price For Liter", "Total Price"]);

    excel.tables['Sheet1'].updateCell(
        CellIndex.indexByColumnRow(rowIndex: 0, columnIndex: 0), '#',
        cellStyle: cellStyle);

    excel.tables['Sheet1'].updateCell(
        CellIndex.indexByColumnRow(rowIndex: 0, columnIndex: 1), 'Date',
        cellStyle: cellStyle);

    excel.tables['Sheet1'].updateCell(
        CellIndex.indexByColumnRow(rowIndex: 0, columnIndex: 2), 'Quantity',
        cellStyle: cellStyle);

    excel.tables['Sheet1'].updateCell(
        CellIndex.indexByColumnRow(rowIndex: 0, columnIndex: 3), 'Type',
        cellStyle: cellStyle);

    excel.tables['Sheet1'].updateCell(
        CellIndex.indexByColumnRow(rowIndex: 0, columnIndex: 4),
        'Price For Liter',
        cellStyle: cellStyle);

    excel.tables['Sheet1'].updateCell(
        CellIndex.indexByColumnRow(rowIndex: 0, columnIndex: 5), 'Total Price',
        cellStyle: cellStyle);

    int index = 1;

    for (var data in sales) {
      allTotal += data.totalPrice;
      excel.tables['Sheet1'].appendRow([
        index,
        formatter
            .format(DateTime.fromMicrosecondsSinceEpoch(data.timeStamp))
            .toString(),
        data.quantity,
        data.type,
        data.price,
        data.totalPrice,
      ]);
      excel.tables['Sheet1'].updateCell(
          CellIndex.indexByColumnRow(rowIndex: index, columnIndex: 0), index,
          cellStyle: cellStyleBody);
      excel.tables['Sheet1'].updateCell(
          CellIndex.indexByColumnRow(rowIndex: index, columnIndex: 1),
          formatter.format(DateTime.fromMicrosecondsSinceEpoch(data.timeStamp)),
          cellStyle: cellStyleBody);

      excel.tables['Sheet1'].updateCell(
          CellIndex.indexByColumnRow(rowIndex: index, columnIndex: 2),
          data.quantity,
          cellStyle: cellStyleBody);

      excel.tables['Sheet1'].updateCell(
          CellIndex.indexByColumnRow(rowIndex: index, columnIndex: 3),
          data.type,
          cellStyle: cellStyleBody);

      excel.tables['Sheet1'].updateCell(
          CellIndex.indexByColumnRow(rowIndex: index, columnIndex: 4),
          data.price,
          cellStyle: cellStyleBody);

      excel.tables['Sheet1'].updateCell(
          CellIndex.indexByColumnRow(rowIndex: index, columnIndex: 5),
          data.totalPrice,
          cellStyle: cellStyleBody);
      index++;
    }
    excel.tables['Sheet1'].appendRow(['']);
    excel.tables['Sheet1'].appendRow(['']);
    //====================== All Total ====================================

    excel.tables['Sheet1'].updateCell(
        CellIndex.indexByColumnRow(rowIndex: index, columnIndex: 4),
        'Full Total',
        cellStyle: cellStyleTotal);

    excel.tables['Sheet1'].updateCell(
        CellIndex.indexByColumnRow(rowIndex: index, columnIndex: 5),
        double.parse(allTotal.toStringAsFixed(2)),
        cellStyle: cellStyleTotal);
    //====================== All Total ====================================
    // Save the Changes in file
    final folder = await getApplicationDocumentsDirectory();
    final file = File(join(folder.path, 'Report.xlsx'));
    return file.writeAsBytes(await excel.encode());
  }

  Future<Uint8List> buildPdf(
      PdfPageFormat pageFormat, List<Invoice> data) async {
    // Create a PDF document.
    final doc = pw.Document();

    // _logo = await rootBundle.loadString('assets/logo.svg');
    // _bgShape = await rootBundle.loadString('assets/invoice.svg');

    // Add page to the PDF
    doc.addPage(
      pw.MultiPage(
        pageTheme: _buildTheme(
          pageFormat,
        ),
        build: (context) => [
          _contentTable(context, data),
          pw.SizedBox(height: 20),
          _contentFooter(
              context, data.fold(0.0, (sum, d) => sum + d.totalPrice)),
          pw.SizedBox(height: 20),
        ],
      ),
    );

    // Return the PDF file content
    return doc.save();
  }

  Future<File> _saveAsFile(PdfPageFormat pageFormat, List<Invoice> data) async {
    final bytes = await buildPdf(pageFormat, data);

    final appDocDir = await getApplicationDocumentsDirectory();
    final appDocPath = appDocDir.path;
    final file = File(appDocPath + '/' + 'Report.pdf');
    print('Save as file ${file.path} ...');
    await file.writeAsBytes(bytes);
    return file;
    // await OpenFile.open(file.path);
  }

  pw.PageTheme _buildTheme(
    PdfPageFormat pageFormat,
  ) {
    return pw.PageTheme(
      pageFormat: pageFormat,
      theme: pw.ThemeData.base(),
      // buildBackground: (context) => pw.FullPage(
      //   ignoreMargins: true,
      //   // child: pw.SvgImage(svg: _bgShape),
      // ),
    );
  }

  var baseColor = PdfColor.fromInt(0xFF1767E8);
  var accentColor = PdfColor.fromInt(0xFF10203A);

  pw.Widget _contentFooter(pw.Context context, double _total) {
    const _darkColor = PdfColor.fromInt(0xFF10203A);
    const _lightColor = PdfColors.white;
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 1,
          child: pw.DefaultTextStyle(
            style: const pw.TextStyle(
              fontSize: 10,
              color: _darkColor,
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Full Total:'),
                    pw.Text(_total.toStringAsFixed(2)),
                  ],
                ),
                pw.SizedBox(height: 5),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Tax:'),
                    pw.Text('${(_total * 0.15).toStringAsFixed(2)}'),
                  ],
                ),
                pw.Divider(color: accentColor),
                pw.DefaultTextStyle(
                  style: pw.TextStyle(
                    color: baseColor,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Net Total: '),
                      pw.Text("${(_total - _total * 0.15).toStringAsFixed(2)}"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _contentTable(pw.Context context, List<Invoice> data) {
    const tableHeaders = [
      "#",
      "Date",
      "Quantity",
      "Type",
      "Price For Liter",
      "Total Price"
    ];
    var baseColor = PdfColor.fromInt(0xFF1767E8);
    var accentColor = PdfColor.fromInt(0xFF10203A);
    return pw.Table.fromTextArray(
      border: null,
      cellAlignment: pw.Alignment.centerLeft,
      headerDecoration: pw.BoxDecoration(
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
        color: baseColor,
      ),
      headerHeight: 25,
      cellHeight: 40,
      cellAlignments: {
        0: pw.Alignment.center,
        1: pw.Alignment.center,
        2: pw.Alignment.center,
        3: pw.Alignment.center,
        4: pw.Alignment.center,
        5: pw.Alignment.center,
      },
      headerStyle: pw.TextStyle(
        color: PdfColors.white,
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
      ),
      cellStyle: const pw.TextStyle(
        color: PdfColors.black,
        fontSize: 10,
      ),
      rowDecoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(
            color: accentColor,
            width: .5,
          ),
        ),
      ),
      headers: List<String>.generate(
        tableHeaders.length,
        (col) => tableHeaders[col],
      ),
      data: List<List<String>>.generate(
        data.length,
        (row) => List<String>.generate(
          tableHeaders.length,
          (col) => data[row].getIndex(col, row),
        ),
      ),
    );
  }
}
