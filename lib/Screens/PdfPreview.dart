import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:station_statistics/Database/Entities/Invoices.dart';
import 'package:station_statistics/Screens/pdfController.dart';

import '../ui/look.dart';

class PDFPreview extends StatelessWidget {
  final List<Invoice> data;
  final int invoiceNumber;

  const PDFPreview({
    Key key,
    this.data,
    this.invoiceNumber,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(children: [
                RoundButton(Icons.arrow_back_rounded, 'رجوع',
                    () => Navigator.maybePop(context)),
                SizedBox(width: 14),
                Expanded(
                    child: Text('عرض وطباعة',
                        style: type(26, weight: FontWeight.w700))),
              ]),
            ),
            Expanded(child: _document()),
          ]),
        ),
      ),
    );
  }

  Widget _document() => FutureBuilder(
        future: PDFController().buildPdf(PdfPageFormat.a4, data, invoiceNumber),
        builder: (BuildContext context, AsyncSnapshot<Uint8List> snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());
          return Theme(
            // The bar with the buttons takes its colour from here.
            data: Theme.of(context).copyWith(primaryColor: ink),
            child: PdfPreview(
              maxPageWidth: 700,
              build: (format) => snapshot.data,
              scrollViewDecoration: BoxDecoration(color: ground),
              pdfPreviewPageDecoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: ink.withOpacity(.12),
                      blurRadius: 20,
                      offset: Offset(0, 6)),
                ],
              ),
              onPrinted: (context) => say(context, 'تمت طباعة الملف بنجاح'),
              onShared: (context) => say(context, 'تمت مشاركة الملف بنجاح'),
            ),
          );
        },
      );
}
