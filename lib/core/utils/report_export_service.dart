import 'dart:io';
import 'dart:typed_data';

import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/export_report_model.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ReportColumn {
  const ReportColumn({
    required this.header,
    required this.flex,
    required this.value,
    required this.isRtl,
  });

  final String header;
  final double flex;
  final String Function(ExportRow row) value;
  final bool isRtl;
}

class ReportExportService {
  static const String fontAsset = 'assets/fonts/Cairo-Regular.ttf';

  static List<ReportColumn> columns({
    required bool includeName,
    required bool includeDistance,
    required bool includeScore,
    required bool includeMock,
  }) {
    return [
      ReportColumn(
        header: StringsManager.sessionLabel,
        flex: 3,
        isRtl: false,
        value: (row) => row.sessionNumber,
      ),
      ReportColumn(
        header: StringsManager.colDate,
        flex: 1.6,
        isRtl: false,
        value: (row) => row.dateLabel,
      ),
      if (includeName) ...[
        ReportColumn(
          header: StringsManager.studentColumn,
          flex: 3.2,
          isRtl: true,
          value: (row) => row.studentName,
        ),
        ReportColumn(
          header: StringsManager.studentIdColumn,
          flex: 2.2,
          isRtl: false,
          value: (row) => row.studentId,
        ),
      ],
      ReportColumn(
        header: StringsManager.statusColumn,
        flex: 2,
        isRtl: true,
        value: (row) => statusLabel(row.status),
      ),
      if (includeDistance)
        ReportColumn(
          header: StringsManager.colDistance,
          flex: 1.8,
          isRtl: false,
          value: (row) => row.distanceLabel,
        ),
      if (includeScore)
        ReportColumn(
          header: StringsManager.colQuizScore,
          flex: 1.8,
          isRtl: false,
          value: (row) => row.scoreLabel,
        ),
      if (includeMock)
        ReportColumn(
          header: StringsManager.colMockFlag,
          flex: 2.2,
          isRtl: true,
          value: (row) => row.mockLocation ? StringsManager.mockFlagYes : '',
        ),
    ];
  }

  static String statusLabel(String status) {
    switch (status) {
      case 'present':
        return StringsManager.present;
      case 'rejected':
        return StringsManager.rejected;
      default:
        return StringsManager.absent;
    }
  }

  static String modeLabel(String mode) {
    switch (mode) {
      case 'quiz':
        return StringsManager.modeQuiz;
      default:
        return StringsManager.modePunchIn;
    }
  }

  static String buildCsv({
    required List<ExportSection> sections,
    required List<ReportColumn> columns,
  }) {
    final buffer = StringBuffer();
    buffer.write('\uFEFF');
    buffer.write(columns.map((column) => _csvCell(column.header)).join(','));
    buffer.write('\r\n');
    for (final section in sections) {
      for (final row in section.rows) {
        buffer.write(
          columns.map((column) => _csvCell(column.value(row))).join(','),
        );
        buffer.write('\r\n');
      }
    }
    return buffer.toString();
  }

  static const String _formulaLeaders = '=+-@\t\r';

  static String _csvCell(String value) {
    var safe = value;
    if (safe.isNotEmpty && _formulaLeaders.contains(safe[0])) {
      safe = "'$safe";
    }
    final escaped = safe.replaceAll('"', '""');
    return '"$escaped"';
  }

  static Future<Uint8List> buildPdf({
    required String className,
    required String subtitle,
    required String rangeLabel,
    required String generatedLabel,
    required String basisLabel,
    required List<ExportSection> sections,
    required List<ReportColumn> columns,
  }) async {
    final font = await _loadFont();
    final document = pw.Document();
    const ink = PdfColor.fromInt(0xFF1F1B1A);
    const grey = PdfColor.fromInt(0xFF6F5E5B);
    const line = PdfColor.fromInt(0xFFE4E0DC);
    const headBg = PdfColor.fromInt(0xFF1F1B1A);

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(26),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: font, bold: font),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerLeft,
          margin: const pw.EdgeInsets.only(top: 10),
          child: pw.Text(
            '${context.pageNumber} / ${context.pagesCount}',
            textDirection: pw.TextDirection.ltr,
            style: const pw.TextStyle(fontSize: 8, color: grey),
          ),
        ),
        build: (context) => [
          pw.Text(
            StringsManager.exportReport,
            style: const pw.TextStyle(fontSize: 18, color: ink),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            className,
            style: const pw.TextStyle(fontSize: 11, color: ink),
          ),
          pw.Text(
            subtitle,
            style: const pw.TextStyle(fontSize: 9.5, color: grey),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            '$rangeLabel · $generatedLabel',
            style: const pw.TextStyle(fontSize: 9, color: grey),
          ),
          pw.Text(
            basisLabel,
            style: const pw.TextStyle(fontSize: 8.5, color: grey),
          ),
          pw.Container(
            height: 0.6,
            color: line,
            margin: const pw.EdgeInsets.only(top: 8, bottom: 2),
          ),
          for (final section in sections) ...[
            pw.Container(
              margin: const pw.EdgeInsets.only(top: 12, bottom: 4),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    '${section.session.sessionNumber} · ${section.history.dateLabel}',
                    textDirection: pw.TextDirection.ltr,
                    style: const pw.TextStyle(fontSize: 10, color: ink),
                  ),
                  pw.Text(
                    modeLabel(section.session.mode),
                    style: const pw.TextStyle(fontSize: 9, color: grey),
                  ),
                  pw.Text(
                    section.ratioLabel,
                    textDirection: pw.TextDirection.ltr,
                    style: const pw.TextStyle(fontSize: 9, color: grey),
                  ),
                ],
              ),
            ),
            pw.Table(
              border: pw.TableBorder.all(color: line, width: 0.5),
              columnWidths: {
                for (var i = 0; i < columns.length; i++)
                  i: pw.FlexColumnWidth(columns[i].flex),
              },
              children: [
                pw.TableRow(
                  repeat: true,
                  decoration: const pw.BoxDecoration(color: headBg),
                  children: [
                    for (final column in columns)
                      _cell(
                        column.header,
                        isRtl: true,
                        color: PdfColors.white,
                      ),
                  ],
                ),
                for (final row in section.rows)
                  pw.TableRow(
                    children: [
                      for (final column in columns)
                        _cell(
                          _pdfValue(column.value(row)),
                          isRtl: column.isRtl,
                          color: ink,
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    return document.save();
  }

  static String _pdfValue(String value) => value.isEmpty ? '—' : value;

  static pw.Widget _cell(
      String text, {
        required bool isRtl,
        required PdfColor color,
      }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: pw.Text(
        text,
        textDirection: isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        style: pw.TextStyle(fontSize: 8, color: color),
      ),
    );
  }

  static Future<pw.Font> _loadFont() async {
    try {
      final data = await rootBundle.load(fontAsset);
      return pw.Font.ttf(data);
    } catch (_) {
      throw AuthException(StringsManager.exportPdfNeedsFont);
    }
  }

  static Future<void> shareFile({
    required String fileName,
    required String mimeType,
    required List<int> bytes,
  }) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: fileName,
      ),
    );
  }
}