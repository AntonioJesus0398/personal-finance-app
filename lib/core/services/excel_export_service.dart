import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:mis_finanzas/features/categories/domain/entities/category.dart';
import 'package:mis_finanzas/features/employers/domain/entities/employer.dart';
import 'package:mis_finanzas/features/transactions/domain/entities/transaction.dart';

class ExcelExportService {
  /// Exports [transactions] to an Excel file at [savePath].
  static Future<void> export({
    required List<Transaction> transactions,
    required List<Category> categories,
    required List<Employer> employers,
    required String savePath,
    String? sheetName,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel[sheetName ?? 'Transacciones'];

    // Remove the default sheet if different
    if (sheetName != null && excel.sheets.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    // ── Headers ──────────────────────────────────────────────────────────────
    final headers = [
      'Fecha',
      'Tipo',
      'Descripción',
      'Monto',
      'Moneda',
      'Categoría',
      'Empleador',
      'Método de pago',
      'Monto destino',
      'Moneda destino',
      'Notas',
    ];

    for (var i = 0; i < headers.length; i++) {
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
      );
      cell.value = TextCellValue(headers[i]);
      cell.cellStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#1E88E5'),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      );
    }

    // ── Rows ─────────────────────────────────────────────────────────────────
    final dateFmt = DateFormat('dd/MM/yyyy');
    final categoryMap = {for (final c in categories) c.id: c.name};
    final employerMap = {for (final e in employers) e.id: e.name};

    for (var i = 0; i < transactions.length; i++) {
      final t = transactions[i];
      final rowIndex = i + 1;

      final values = [
        dateFmt.format(t.date),
        _typeLabel(t.type),
        t.description,
        t.amount,
        t.currency,
        t.categoryId != null ? (categoryMap[t.categoryId] ?? '') : '',
        t.employerId != null ? (employerMap[t.employerId] ?? '') : '',
        t.paymentMethod == PaymentMethod.digital ? 'Digital' : 'Efectivo',
        t.toAmount ?? '',
        t.toCurrency ?? '',
        t.notes ?? '',
      ];

      for (var col = 0; col < values.length; col++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex),
        );
        final v = values[col];
        if (v is double) {
          cell.value = DoubleCellValue(v);
        } else if (v is String) {
          cell.value = TextCellValue(v);
        }
        // alternate row shading
        if (i.isOdd) {
          cell.cellStyle = CellStyle(
            backgroundColorHex: ExcelColor.fromHexString('#F5F5F5'),
          );
        }
      }
    }

    // ── Auto-width approximation ──────────────────────────────────────────────
    sheet.setColumnWidth(0, 14);  // Fecha
    sheet.setColumnWidth(1, 12);  // Tipo
    sheet.setColumnWidth(2, 30);  // Descripción
    sheet.setColumnWidth(3, 14);  // Monto
    sheet.setColumnWidth(4, 10);  // Moneda
    sheet.setColumnWidth(5, 20);  // Categoría
    sheet.setColumnWidth(6, 20);  // Empleador
    sheet.setColumnWidth(7, 16);  // Método
    sheet.setColumnWidth(8, 14);  // Monto destino
    sheet.setColumnWidth(9, 14);  // Moneda destino
    sheet.setColumnWidth(10, 30); // Notas

    // ── Save ─────────────────────────────────────────────────────────────────
    final bytes = excel.save();
    if (bytes == null) throw Exception('No se pudo generar el archivo Excel');

    await File(savePath).writeAsBytes(bytes);
  }

  static String _typeLabel(TransactionType type) => switch (type) {
        TransactionType.income => 'Ingreso',
        TransactionType.expense => 'Gasto',
        TransactionType.exchange => 'Cambio',
      };
}
