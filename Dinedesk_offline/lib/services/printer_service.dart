import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

enum PrintOption { receiptOnly, kotOnly, both }

class PrinterService {
  static String _formatTime(String createdAt) {
    if (createdAt.trim().isEmpty) return '';
    try {
      String formatted = createdAt.trim();
      if (!formatted.contains('T') && formatted.contains(' ')) {
        formatted = formatted.replaceFirst(' ', 'T');
      }
      if (!formatted.endsWith('Z') && !RegExp(r'[+-]\d{2}:?\d{2}$').hasMatch(formatted)) {
        formatted = '${formatted}Z';
      }
      DateTime dt = DateTime.parse(formatted).toLocal();
      int hour12 = dt.hour % 12;
      if (hour12 == 0) hour12 = 12;
      String hh = hour12.toString().padLeft(2, '0');
      String mm = dt.minute.toString().padLeft(2, '0');
      String ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} $hh:$mm $ampm';
    } catch (_) {
      return createdAt;
    }
  }

  static String _formatOrderType(String type) {
    if (type == 'dine_in') return 'Dine In';
    if (type == 'takeaway') return 'Takeaway';
    if (type == 'delivery') return 'Delivery';
    return type.replaceAll('_', ' ').toUpperCase();
  }

  static String _formatPaymentMethod(String method) {
    if (method.contains('[LOCAL_ID:') || method.trim().isEmpty) {
      return 'Cash';
    }
    return method;
  }

  static String _formatCustomerName(String name) {
    if (name.trim().isEmpty || name.trim() == 'N/A') {
      return 'Walk-in';
    }
    return name;
  }

  static String _formatBarcodeNumber(String orderNum) {
    int? parsed = int.tryParse(orderNum.replaceAll(RegExp(r'[^0-9]'), ''));
    if (parsed != null) {
      if (parsed > 999999) {
        parsed = parsed % 1000000;
      }
      return parsed.toString().padLeft(6, '0');
    }
    return orderNum.padLeft(6, '0');
  }

  static Widget _buildBarcodePreviewWidget(String code) {
    const Map<String, String> patterns = {
      '0': '101001101101', '1': '110100101011', '2': '101100101011', '3': '110110010101',
      '4': '101001101011', '5': '110100110101', '6': '101100110101', '7': '101001011011',
      '8': '110100101101', '9': '101100101101', '*': '100101101101'
    };
    String codeStr = '*${code.toUpperCase()}*';
    StringBuffer binary = StringBuffer();
    for (int i = 0; i < codeStr.length; i++) {
      String char = codeStr[i];
      if (patterns.containsKey(char)) {
        binary.write('${patterns[char]}0');
      } else {
        binary.write('${patterns['0']}0');
      }
    }
    String bStr = binary.toString();

    return SizedBox(
      height: 32,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(bStr.length, (index) {
          return Container(
            width: 1.5,
            color: bStr[index] == '1' ? Colors.black : Colors.white,
          );
        }),
      ),
    );
  }

  /// Builds a 80mm thermal receipt/KOT PDF document matching web receipt template
  static Future<Uint8List> generatePdf(
    OrderModel order,
    AppProvider provider, {
    PrintOption option = PrintOption.both,
  }) async {
    try {
      final pdf = pw.Document();

      Uint8List? logoBytes;
      if (provider.restaurantLogo.isNotEmpty) {
        try {
          if (provider.restaurantLogo.contains('base64,')) {
            logoBytes = base64Decode(provider.restaurantLogo.split('base64,').last);
          } else if (!provider.restaurantLogo.startsWith('http')) {
            logoBytes = base64Decode(provider.restaurantLogo);
          }
        } catch (_) {}
      }

      // Page 1: RETAIL INVOICE
      if (option == PrintOption.receiptOnly || option == PrintOption.both) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.roll80,
            margin: const pw.EdgeInsets.all(4 * PdfPageFormat.mm),
            build: (pw.Context context) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: _buildReceiptPageWidgets(order, provider, logoBytes),
            ),
          ),
        );
      }

      // Page 2+: KITCHEN TICKET(S) (Triggers thermal hardware autocut between each station ticket)
      if (option == PrintOption.kotOnly || option == PrintOption.both) {
        List<Map<String, dynamic>> stations = buildKotStations(order, provider);
        for (var st in stations) {
          String stName = st['name']?.toString() ?? 'KOT';
          List<CartItem> stItems = (st['items'] as List).cast<CartItem>();
          pdf.addPage(
            pw.Page(
              pageFormat: PdfPageFormat.roll80,
              margin: const pw.EdgeInsets.all(4 * PdfPageFormat.mm),
              build: (pw.Context context) => pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: _buildKotPageWidgets(order, provider, stName, stItems),
              ),
            ),
          );
        }
      }

      return await pdf.save();
    } catch (e, stack) {
      if (kDebugMode) {
        print('PDF Generation Error: $e\n$stack');
      }
      final fallbackPdf = pw.Document();
      fallbackPdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80,
          build: (context) => pw.Center(
            child: pw.Text('Receipt Order #${order.displayOrderNum}\nTotal: ${provider.currencySymbol}${order.total}'),
          ),
        ),
      );
      return await fallbackPdf.save();
    }
  }

  static List<pw.Widget> _buildReceiptPageWidgets(
    OrderModel order,
    AppProvider provider,
    Uint8List? logoBytes,
  ) {
    String shortId = order.displayOrderNum;
    String currency = provider.currencySymbol;
    List<pw.Widget> widgets = [];

    // Header: Show logo if uploaded, otherwise restaurant name text
    if (logoBytes != null && logoBytes.isNotEmpty) {
      widgets.add(
        pw.Center(
          child: pw.Image(
            pw.MemoryImage(logoBytes),
            height: 48,
            fit: pw.BoxFit.contain,
          ),
        ),
      );
    } else {
      widgets.add(
        pw.Center(
          child: pw.Text(
            provider.restaurantName.toUpperCase(),
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            textAlign: pw.TextAlign.center,
          ),
        ),
      );
    }

    if (provider.completeAddress.isNotEmpty && provider.completeAddress != 'N/A') {
      widgets.add(
        pw.Center(
          child: pw.Text(
            provider.completeAddress,
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        ),
      );
    }

    if (provider.restaurantPhone.isNotEmpty) {
      widgets.add(
        pw.Center(
          child: pw.Text(
            'PHONE : ${provider.restaurantPhone}',
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        ),
      );
    }

    if (provider.gstTaxNumber.isNotEmpty) {
      widgets.add(
        pw.Center(
          child: pw.Text(
            'GSTIN : ${provider.gstTaxNumber}',
            style: const pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        ),
      );
    }

    widgets.add(pw.SizedBox(height: 4));

    // Banner: RETAIL INVOICE
    widgets.add(
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(width: 1.5, color: PdfColors.black),
            bottom: pw.BorderSide(width: 1.5, color: PdfColors.black),
          ),
        ),
        child: pw.Center(
          child: pw.Text(
            'RETAIL INVOICE',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, letterSpacing: 0.5),
          ),
        ),
      ),
    );

    widgets.add(pw.SizedBox(height: 4));

    // Order Details
    widgets.add(
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Date : ${_formatTime(order.createdAt)}', style: const pw.TextStyle(fontSize: 9)),
          pw.Text('BILL NO: #$shortId', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          pw.Text('Type: ${_formatOrderType(order.orderType)}', style: const pw.TextStyle(fontSize: 9)),
          pw.Text('Payment Method: ${_formatPaymentMethod(order.paymentMethod)}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
          pw.Text('Payment Status: ${order.paymentStatus.toUpperCase()}', style: const pw.TextStyle(fontSize: 9)),
          pw.Text('Customer: ${_formatCustomerName(order.customerName)}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
          if (order.customerPhone != null && order.customerPhone!.isNotEmpty)
            pw.Text('Phone: ${order.customerPhone}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
          if (order.deliveryAddress != null && order.deliveryAddress!.isNotEmpty)
            pw.Container(
              margin: const pw.EdgeInsets.only(top: 2, bottom: 2),
              padding: const pw.EdgeInsets.all(3),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(width: 0.5, style: pw.BorderStyle.dashed),
              ),
              child: pw.Text('Delivery Address:\n${order.deliveryAddress}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
            ),
          if (order.riderName != null && order.riderName!.isNotEmpty)
            pw.Text('Rider: ${order.riderName}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
          if (order.tableId != null)
            pw.Text('Table: Table ${order.tableId}', style: const pw.TextStyle(fontSize: 9)),
        ],
      ),
    );

    widgets.add(pw.SizedBox(height: 6));

    // Items Table Header
    widgets.add(
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(width: 1.5, color: PdfColors.black),
            bottom: pw.BorderSide(width: 1.5, color: PdfColors.black),
          ),
        ),
        child: pw.Row(
          children: [
            pw.Expanded(flex: 3, child: pw.Text('ITEM', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold))),
            pw.Expanded(flex: 1, child: pw.Text('QTY', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center)),
            pw.Expanded(flex: 2, child: pw.Text('AMOUNT', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.right)),
          ],
        ),
      ),
    );

    // Items Rows
    for (var item in order.items) {
      MenuItem? menuItem;
      try {
        menuItem = provider.menuItems.firstWhere((m) => m.id == item.menuItemId);
      } catch (_) {}

      widgets.add(
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(item.name, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    if (item.variantName != null && item.variantName!.isNotEmpty && item.variantName != item.name)
                      pw.Text('(${item.variantName})', style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
                    if (menuItem != null && menuItem.isDeal && menuItem.dealItems.isNotEmpty)
                      for (var dItem in menuItem.dealItems)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 4, top: 1),
                          child: pw.Text('- ${dItem.quantity * item.qty}x ${dItem.name}', style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.black)),
                        ),
                  ],
                ),
              ),
              pw.Expanded(
                flex: 1,
                child: pw.Text('${item.qty}', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold), textAlign: pw.TextAlign.center),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  '$currency${(item.price * item.qty).toStringAsFixed(2)}',
                  style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      );
    }

    widgets.add(pw.Divider(thickness: 0.5));

    // Totals Section
    widgets.add(_rowPdf('Sub Total', '$currency${order.subtotal.toStringAsFixed(2)}'));
    if (order.tax > 0) {
      widgets.add(_rowPdf('Tax (${provider.taxPercentage.toStringAsFixed(2)}%)', '$currency${order.tax.toStringAsFixed(2)}'));
    }
    if (order.deliveryFee > 0) {
      widgets.add(_rowPdf('Delivery Fee', '$currency${order.deliveryFee.toStringAsFixed(2)}'));
    }
    if (order.extraCharges > 0) {
      widgets.add(_rowPdf('Extra Charges', '$currency${order.extraCharges.toStringAsFixed(2)}'));
    }
    if (order.discountAmount > 0) {
      widgets.add(_rowPdf('Discount', '-$currency${order.discountAmount.toStringAsFixed(2)}'));
    }

    widgets.add(pw.SizedBox(height: 4));

    // Grand Total Box (1.5px top & bottom borders)
    widgets.add(
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(width: 1.5, color: PdfColors.black),
            bottom: pw.BorderSide(width: 1.5, color: PdfColors.black),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('TOTAL', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
            pw.Text('$currency${order.total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      ),
    );

    widgets.add(pw.SizedBox(height: 8));

    // Barcode Section
    String barcodeId = _formatBarcodeNumber(shortId);
    widgets.add(
      pw.Center(
        child: pw.Column(
          children: [
            pw.BarcodeWidget(
              barcode: pw.Barcode.code128(),
              data: shortId,
              width: 140,
              height: 35,
              drawText: false,
            ),
            pw.SizedBox(height: 2),
            pw.Text('#$barcodeId', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, letterSpacing: 1)),
          ],
        ),
      ),
    );

    widgets.add(pw.SizedBox(height: 8));

    // Footer
    widgets.add(
      pw.Center(
        child: pw.Column(
          children: [
            pw.Text('*** THANK YOU ***', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
            if (provider.receiptFooterMessage.isNotEmpty)
              pw.Text(
                provider.receiptFooterMessage,
                style: const pw.TextStyle(fontSize: 8),
                textAlign: pw.TextAlign.center,
              ),
            pw.SizedBox(height: 4),
            pw.Text(
              'POWERED BY DINEDESK',
              style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, letterSpacing: 0.8),
              textAlign: pw.TextAlign.center,
            ),
          ],
        ),
      ),
    );

    return widgets;
  }

  static List<Map<String, dynamic>> buildKotStations(OrderModel order, AppProvider provider) {
    var kotSettings = provider.kotSettings;
    if (kotSettings != null) {
      bool isEnabled = kotSettings['enabled'] == true ||
          kotSettings['enabled'] == 1 ||
          kotSettings['enabled'] == '1' ||
          kotSettings['enabled'] == 'true';

      if (isEnabled && kotSettings['stations'] != null && kotSettings['stations'] is List) {
        List stations = kotSettings['stations'] as List;
        List<Map<String, dynamic>> result = [];
        Set<CartItem> assignedItems = {};

        for (var s in stations) {
          if (s is Map) {
            String stationName = s['name']?.toString() ?? 'KOT';
            bool isAll = s['is_all'] == true ||
                s['is_all'] == 1 ||
                s['is_all'] == '1' ||
                s['is_all'] == 'true';
            List catIds = (s['category_ids'] as List? ?? [])
                .map((id) => int.tryParse(id.toString()) ?? 0)
                .toList();

            List<CartItem> stationItems = order.items.where((item) {
              if (isAll) return true;
              int itemCatId = -1;
              try {
                var menuItem = provider.menuItems.firstWhere(
                  (m) =>
                      m.id == item.menuItemId ||
                      m.name.trim().toLowerCase() == item.name.trim().toLowerCase(),
                );
                itemCatId = menuItem.categoryId;
              } catch (_) {}
              return catIds.contains(itemCatId);
            }).toList();

            if (stationItems.isNotEmpty) {
              assignedItems.addAll(stationItems);
              result.add({
                'name': stationName,
                'items': stationItems,
              });
            }
          }
        }

        // Collect any items that weren't assigned to specific category stations into a general Kitchen KOT
        List<CartItem> unassignedItems = order.items.where((i) => !assignedItems.contains(i)).toList();
        if (unassignedItems.isNotEmpty && result.isNotEmpty) {
          result.add({
            'name': 'Kitchen KOT',
            'items': unassignedItems,
          });
        }

        if (result.isNotEmpty) return result;
      }
    }

    return [
      {
        'name': 'KOT',
        'items': order.items,
      }
    ];
  }

  static List<pw.Widget> _buildKotPageWidgets(
    OrderModel order,
    AppProvider provider,
    String stationName,
    List<CartItem> stationItems,
  ) {
    String shortId = order.displayOrderNum;
    List<pw.Widget> widgets = [];

    // Header Banner: Station Name / KOT
    widgets.add(
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(width: 1.5, color: PdfColors.black),
            bottom: pw.BorderSide(width: 1.5, color: PdfColors.black),
          ),
        ),
        child: pw.Center(
          child: pw.Text(
            stationName.toUpperCase(),
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, letterSpacing: 1),
          ),
        ),
      ),
    );

    widgets.add(pw.SizedBox(height: 6));

    // Ticket Number
    widgets.add(
      pw.Center(
        child: pw.Text(
          'Ticket #$shortId',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
      ),
    );

    widgets.add(pw.SizedBox(height: 6));

    // Order Details
    widgets.add(
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Date: ${_formatTime(order.createdAt)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          pw.Text('Type: ${_formatOrderType(order.orderType).toUpperCase()}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          pw.Text('Customer: ${_formatCustomerName(order.customerName)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          if (order.customerPhone != null && order.customerPhone!.isNotEmpty)
            pw.Text('Phone: ${order.customerPhone}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          if (order.deliveryAddress != null && order.deliveryAddress!.isNotEmpty)
            pw.Container(
              margin: const pw.EdgeInsets.only(top: 2, bottom: 2),
              padding: const pw.EdgeInsets.all(3),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(width: 0.5, style: pw.BorderStyle.dashed),
              ),
              child: pw.Text('Address:\n${order.deliveryAddress}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
            ),
          if (order.riderName != null && order.riderName!.isNotEmpty)
            pw.Text('Rider: ${order.riderName}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          if (order.tableId != null)
            pw.Text('Table: Table ${order.tableId}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );

    widgets.add(pw.SizedBox(height: 6));

    // Items Table Header
    widgets.add(
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(width: 1.5, color: PdfColors.black),
            bottom: pw.BorderSide(width: 1.5, color: PdfColors.black),
          ),
        ),
        child: pw.Row(
          children: [
            pw.Container(width: 45, child: pw.Text('QTY', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))),
            pw.Expanded(child: pw.Text('ITEM', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold))),
          ],
        ),
      ),
    );

    // Items Rows
    for (var item in stationItems) {
      MenuItem? menuItem;
      try {
        menuItem = provider.menuItems.firstWhere((m) => m.id == item.menuItemId);
      } catch (_) {}

      widgets.add(
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 3),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: 45,
                child: pw.Text('${item.qty} x', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
              ),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(item.name, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    if (item.variantName != null && item.variantName!.isNotEmpty && item.variantName != item.name)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 1),
                        child: pw.Text('✦ Variant: ${item.variantName}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ),
                    if (menuItem != null && menuItem.isDeal && menuItem.dealItems.isNotEmpty)
                      for (var dItem in menuItem.dealItems)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 1, left: 4),
                          child: pw.Text('• ${dItem.quantity * item.qty}x ${dItem.name}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    widgets.add(pw.Divider(thickness: 0.5));

    // Notes Box
    if (order.localId.isNotEmpty && !order.localId.contains('-')) {
      widgets.add(
        pw.Container(
          width: double.infinity,
          margin: const pw.EdgeInsets.only(top: 6),
          padding: const pw.EdgeInsets.all(5),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(width: 0.8, style: pw.BorderStyle.dashed, color: PdfColors.black),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Notes:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
              pw.Text(order.localId, style: const pw.TextStyle(fontSize: 9)),
            ],
          ),
        ),
      );
    }

    widgets.add(pw.SizedBox(height: 12));

    // KOT Footer
    widgets.add(
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 10),
        padding: const pw.EdgeInsets.only(top: 5),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(width: 0.5, style: pw.BorderStyle.dashed, color: PdfColors.black),
          ),
        ),
        child: pw.Center(
          child: pw.Text('Kitchen Copy - $stationName', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.normal)),
        ),
      ),
    );

    return widgets;
  }

  static pw.Widget _rowPdf(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 8)),
        pw.Text(value, style: const pw.TextStyle(fontSize: 8)),
      ],
    );
  }

  /// Generates a PDF for a single KOT station
  static Future<Uint8List> generateSingleKotPdf(
    OrderModel order,
    AppProvider provider,
    Map<String, dynamic> station,
  ) async {
    try {
      final pdf = pw.Document();
      String stName = station['name']?.toString() ?? 'KOT';
      List<CartItem> stItems = (station['items'] as List).cast<CartItem>();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80,
          margin: const pw.EdgeInsets.all(4 * PdfPageFormat.mm),
          build: (pw.Context context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: _buildKotPageWidgets(order, provider, stName, stItems),
          ),
        ),
      );
      return await pdf.save();
    } catch (e, stack) {
      if (kDebugMode) {
        print('Single KOT PDF Generation Error: $e\n$stack');
      }
      return await generatePdf(order, provider, option: PrintOption.kotOnly);
    }
  }

  /// Triggers direct cross-platform print or opens OS print dialog (Android & Windows Desktop & Web)
  /// Sends Receipts and KOT(s) as separate print jobs so thermal receipt printers issue a paper cut between them.
  static Future<void> directPrint(
    OrderModel order,
    AppProvider provider, {
    PrintOption option = PrintOption.both,
  }) async {
    if (option == PrintOption.both) {
      // 1. Print Receipt Job first (triggers paper cut after receipt)
      final receiptBytes = await generatePdf(order, provider, option: PrintOption.receiptOnly);
      await Printing.layoutPdf(
        onLayout: (format) async => receiptBytes,
        name: 'Receipt_${order.displayOrderNum}',
      );

      // 2. Print KOT Job(s) second (triggers paper cut after each station KOT)
      List<Map<String, dynamic>> stations = buildKotStations(order, provider);
      if (stations.isNotEmpty) {
        for (var st in stations) {
          final kotBytes = await generateSingleKotPdf(order, provider, st);
          await Printing.layoutPdf(
            onLayout: (format) async => kotBytes,
            name: 'KOT_${order.displayOrderNum}_${st['name'] ?? 'Kitchen'}',
          );
        }
      }
    } else if (option == PrintOption.kotOnly) {
      List<Map<String, dynamic>> stations = buildKotStations(order, provider);
      if (stations.length > 1) {
        for (var st in stations) {
          final kotBytes = await generateSingleKotPdf(order, provider, st);
          await Printing.layoutPdf(
            onLayout: (format) async => kotBytes,
            name: 'KOT_${order.displayOrderNum}_${st['name'] ?? 'Kitchen'}',
          );
        }
      } else {
        final pdfBytes = await generatePdf(order, provider, option: PrintOption.kotOnly);
        await Printing.layoutPdf(
          onLayout: (format) async => pdfBytes,
          name: 'KOT_${order.displayOrderNum}',
        );
      }
    } else {
      // PrintOption.receiptOnly
      final pdfBytes = await generatePdf(order, provider, option: PrintOption.receiptOnly);
      await Printing.layoutPdf(
        onLayout: (format) async => pdfBytes,
        name: 'Receipt_${order.displayOrderNum}',
      );
    }
  }

  /// Displays interactive Print Preview Modal dialog with clean white background and pure orange accents
  static void showPrintPreview(
    BuildContext context,
    OrderModel order,
    AppProvider provider,
  ) {
    PrintOption selectedOption = PrintOption.both;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.print_rounded, color: Colors.orange, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Receipt Print Preview',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Order #${order.displayOrderNum} • Thermal 80mm',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            content: SizedBox(
              width: 480,
              height: 520,
              child: Column(
                children: [
                  // Print Option Toggle Selector
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _optionChip(
                          'Both',
                          PrintOption.both,
                          selectedOption,
                          () => setModalState(() => selectedOption = PrintOption.both),
                        ),
                        _optionChip(
                          'Receipt',
                          PrintOption.receiptOnly,
                          selectedOption,
                          () => setModalState(() => selectedOption = PrintOption.receiptOnly),
                        ),
                        _optionChip(
                          'KOT Only',
                          PrintOption.kotOnly,
                          selectedOption,
                          () => setModalState(() => selectedOption = PrintOption.kotOnly),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Live PdfPreview Widget
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: PdfPreview(
                        build: (format) => generatePdf(order, provider, option: selectedOption),
                        allowPrinting: false,
                        allowSharing: false,
                        canChangePageFormat: false,
                        canChangeOrientation: false,
                        canDebug: false,
                        dpi: 300,
                        maxPageWidth: 360,
                        loadingWidget: const Center(
                          child: CircularProgressIndicator(color: Colors.orange),
                        ),
                        onError: (context, error) => _buildVisualReceiptFallback(order, provider, selectedOption),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  await directPrint(order, provider, option: selectedOption);
                },
                icon: const Icon(Icons.print, size: 18),
                label: const Text('Print Now', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  static Widget _optionChip(
    String label,
    PrintOption option,
    PrintOption current,
    VoidCallback onTap,
  ) {
    bool isSelected = option == current;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.orange : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildVisualReceiptFallback(
    OrderModel order,
    AppProvider provider,
    PrintOption option,
  ) {
    String currency = provider.currencySymbol;
    String shortId = order.displayOrderNum;
    String barcodeId = _formatBarcodeNumber(shortId);
    Uint8List? logoBytes;
    if (provider.restaurantLogo.isNotEmpty) {
      try {
        if (provider.restaurantLogo.contains('base64,')) {
          logoBytes = base64Decode(provider.restaurantLogo.split('base64,').last);
        } else if (!provider.restaurantLogo.startsWith('http')) {
          logoBytes = base64Decode(provider.restaurantLogo);
        }
      } catch (_) {}
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (option == PrintOption.receiptOnly || option == PrintOption.both) ...[
              if (logoBytes != null && logoBytes.isNotEmpty)
                Center(
                  child: Image.memory(
                    logoBytes,
                    height: 50,
                    fit: BoxFit.contain,
                  ),
                )
              else if (provider.restaurantLogo.startsWith('http'))
                Center(
                  child: Image.network(
                    provider.restaurantLogo,
                    height: 50,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Text(
                      provider.restaurantName.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
                    ),
                  ),
                )
              else
                Center(
                  child: Text(
                    provider.restaurantName.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
                  ),
                ),
              if (provider.completeAddress.isNotEmpty && provider.completeAddress != 'N/A')
                Center(
                  child: Text(
                    provider.completeAddress,
                    style: const TextStyle(fontSize: 10, color: Colors.black87),
                  ),
                ),
              if (provider.restaurantPhone.isNotEmpty)
                Center(
                  child: Text(
                    'PHONE : ${provider.restaurantPhone}',
                    style: const TextStyle(fontSize: 10, color: Colors.black87),
                  ),
                ),
              if (provider.gstTaxNumber.isNotEmpty)
                Center(
                  child: Text(
                    'GSTIN : ${provider.gstTaxNumber}',
                    style: const TextStyle(fontSize: 10, color: Colors.black87),
                  ),
                ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.black, width: 1.5),
                    bottom: BorderSide(color: Colors.black, width: 1.5),
                  ),
                ),
                child: const Center(
                  child: Text(
                    'RETAIL INVOICE',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text('Date : ${_formatTime(order.createdAt)}', style: const TextStyle(fontSize: 11)),
              Text('BILL NO: #${order.displayOrderNum}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text('Type: ${_formatOrderType(order.orderType)}', style: const TextStyle(fontSize: 11)),
              Text('Payment Method: ${_formatPaymentMethod(order.paymentMethod)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              Text('Payment Status: ${order.paymentStatus.toUpperCase()}', style: const TextStyle(fontSize: 11)),
              Text('Customer: ${_formatCustomerName(order.customerName)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              if (order.customerPhone != null && order.customerPhone!.isNotEmpty)
                Text('Phone: ${order.customerPhone}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              if (order.deliveryAddress != null && order.deliveryAddress!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(border: Border.all(color: Colors.black54, style: BorderStyle.solid)),
                  child: Text('Delivery Address:\n${order.deliveryAddress}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              if (order.riderName != null && order.riderName!.isNotEmpty)
                Text('Rider: ${order.riderName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              if (order.tableId != null)
                Text('Table: Table ${order.tableId}', style: const TextStyle(fontSize: 11)),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.black, width: 1.5),
                    bottom: BorderSide(color: Colors.black, width: 1.5),
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(flex: 3, child: Text('ITEM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                    Expanded(flex: 1, child: Text('QTY', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                    Expanded(flex: 2, child: Text('AMOUNT', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                  ],
                ),
              ),
              for (var item in order.items)
                Builder(
                  builder: (context) {
                    MenuItem? menuItem;
                    try {
                      menuItem = provider.menuItems.firstWhere((m) => m.id == item.menuItemId);
                    } catch (_) {}
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                if (item.variantName != null && item.variantName!.isNotEmpty && item.variantName != item.name)
                                  Text('(${item.variantName})', style: const TextStyle(fontSize: 10, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold, color: Colors.black)),
                                if (menuItem != null && menuItem.isDeal && menuItem.dealItems.isNotEmpty)
                                  for (var dItem in menuItem.dealItems)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 6, top: 1),
                                      child: Text('- ${dItem.quantity * item.qty}x ${dItem.name}', style: const TextStyle(fontSize: 9.5, color: Colors.black87)),
                                    ),
                              ],
                            ),
                          ),
                          Expanded(flex: 1, child: Text('${item.qty}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text('$currency${(item.price * item.qty).toStringAsFixed(2)}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                        ],
                      ),
                    );
                  },
                ),
              const Divider(height: 16, thickness: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sub Total', style: TextStyle(fontSize: 11)),
                  Text('$currency${order.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11)),
                ],
              ),
              if (order.tax > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tax (${provider.taxPercentage.toStringAsFixed(2)}%)', style: const TextStyle(fontSize: 11)),
                    Text('$currency${order.tax.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              if (order.deliveryFee > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Delivery Fee', style: TextStyle(fontSize: 11)),
                    Text('$currency${order.deliveryFee.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              if (order.extraCharges > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Extra Charges', style: TextStyle(fontSize: 11)),
                    Text('$currency${order.extraCharges.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              if (order.discountAmount > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Discount', style: TextStyle(fontSize: 11)),
                    Text('-$currency${order.discountAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.black, width: 1.5),
                    bottom: BorderSide(color: Colors.black, width: 1.5),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text('$currency${order.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.orange)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Barcode Section matching receipt.blade.php
              Center(
                child: Column(
                  children: [
                    _buildBarcodePreviewWidget(shortId),
                    const SizedBox(height: 2),
                    Text(
                      '#$barcodeId',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Column(
                  children: [
                    const Text('*** THANK YOU ***', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    if (provider.receiptFooterMessage.isNotEmpty)
                      Text(provider.receiptFooterMessage, style: const TextStyle(fontSize: 10, color: Colors.black54)),
                    const SizedBox(height: 4),
                    const Text('POWERED BY DINEDESK', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (option == PrintOption.kotOnly || option == PrintOption.both) ...[
                  for (var st in buildKotStations(order, provider)) ...[
                    if (option == PrintOption.both || st != buildKotStations(order, provider).first)
                      const Divider(height: 24, thickness: 2, color: Colors.grey),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.black, width: 1.5),
                          bottom: BorderSide(color: Colors.black, width: 1.5),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          st['name'].toString().toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text('Ticket #${order.displayOrderNum}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 6),
                    Text('Date: ${_formatTime(order.createdAt)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    Text('Type: ${_formatOrderType(order.orderType).toUpperCase()}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    Text('Customer: ${_formatCustomerName(order.customerName)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    if (order.customerPhone != null && order.customerPhone!.isNotEmpty)
                      Text('Phone: ${order.customerPhone}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    if (order.tableId != null)
                      Text('Table: Table ${order.tableId}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.black, width: 1.5),
                          bottom: BorderSide(color: Colors.black, width: 1.5),
                        ),
                      ),
                      child: const Row(
                        children: [
                          SizedBox(width: 45, child: Text('QTY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          Expanded(child: Text('ITEM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                        ],
                      ),
                    ),
                    for (var item in st['items'] as List<CartItem>)
                      Builder(
                        builder: (context) {
                          MenuItem? menuItem;
                          try {
                            menuItem = provider.menuItems.firstWhere((m) => m.id == item.menuItemId);
                          } catch (_) {}
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 45,
                                  child: Text('${item.qty} x', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                      if (item.variantName != null && item.variantName!.isNotEmpty && item.variantName != item.name)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 1),
                                          child: Text('✦ Variant: ${item.variantName}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                        ),
                                      if (menuItem != null && menuItem.isDeal && menuItem.dealItems.isNotEmpty)
                                        for (var dItem in menuItem.dealItems)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 1, left: 6),
                                            child: Text('• ${dItem.quantity * item.qty}x ${dItem.name}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                          ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    const Divider(height: 16, thickness: 1),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.only(top: 5),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.black, width: 0.5, style: BorderStyle.solid),
                        ),
                      ),
                      child: Center(
                        child: Text('Kitchen Copy - ${st['name']}', style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ],
            ),
          ),
        );
      }
    }
