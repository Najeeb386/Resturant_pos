import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';

enum PrintOption { receiptOnly, kotOnly, both }

class PrinterService {
  // ESC/POS Commands
  static const List<int> cmdInit = [0x1B, 0x40]; // ESC @
  static const List<int> cmdCenter = [0x1B, 0x61, 0x01]; // ESC a 1
  static const List<int> cmdLeft = [0x1B, 0x61, 0x00]; // ESC a 0
  static const List<int> cmdBoldOn = [0x1B, 0x45, 0x01]; // ESC E 1
  static const List<int> cmdBoldOff = [0x1B, 0x45, 0x00]; // ESC E 0
  static const List<int> cmdDoubleSize = [0x1D, 0x21, 0x11]; // GS ! 0x11
  static const List<int> cmdNormalSize = [0x1D, 0x21, 0x00]; // GS ! 0x00
  static const List<int> cmdCutPaper = [0x1D, 0x56, 0x41, 0x00]; // GS V 65 0 (Full Paper Cut)

  static String _padRow(String left, String right, {int width = 32}) {
    int totalLength = left.length + right.length;
    if (totalLength >= width) {
      return '$left $right\n';
    }
    int spaces = width - totalLength;
    return left + (' ' * spaces) + right + '\n';
  }

  static String _formatTime(String createdAt) {
    try {
      DateTime dt = DateTime.parse(createdAt);
      String hh = dt.hour.toString().padLeft(2, '0');
      String mm = dt.minute.toString().padLeft(2, '0');
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} $hh:$mm';
    } catch (_) {
      return createdAt;
    }
  }

  static Uint8List buildPrintBytes(
    OrderModel order,
    AppProvider provider, {
    PrintOption option = PrintOption.both,
  }) {
    List<int> bytes = [];

    String shortId = order.localId.length >= 4 ? order.localId.substring(order.localId.length - 4) : order.localId;

    // --- 1. RECEIPT SECTION ---
    if (option == PrintOption.receiptOnly || option == PrintOption.both) {
      bytes.addAll(cmdInit);
      bytes.addAll(cmdCenter);
      bytes.addAll(cmdDoubleSize);
      bytes.addAll(cmdBoldOn);
      bytes.addAll(utf8.encode('${provider.restaurantName}\n'));
      bytes.addAll(cmdNormalSize);
      bytes.addAll(cmdBoldOff);

      if (provider.receiptHeaderMessage.isNotEmpty) {
        bytes.addAll(utf8.encode('${provider.receiptHeaderMessage}\n'));
      }
      if (provider.completeAddress.isNotEmpty && provider.completeAddress != 'N/A') {
        bytes.addAll(utf8.encode('${provider.completeAddress}\n'));
      }
      if (provider.restaurantPhone.isNotEmpty) {
        bytes.addAll(utf8.encode('Tel: ${provider.restaurantPhone}\n'));
      }

      bytes.addAll(utf8.encode('--------------------------------\n'));
      bytes.addAll(cmdLeft);
      bytes.addAll(utf8.encode(_padRow('Order #: $shortId', order.orderType.toUpperCase())));
      bytes.addAll(utf8.encode(_padRow('Date: ${_formatTime(order.createdAt)}', order.tableId != null ? 'Table ${order.tableId}' : 'Walk-in')));
      if (order.riderName != null && order.riderName!.isNotEmpty) {
        bytes.addAll(utf8.encode('Rider: ${order.riderName}\n'));
      }
      bytes.addAll(utf8.encode('--------------------------------\n'));
      bytes.addAll(utf8.encode(_padRow('Item', 'Qty x Price')));
      bytes.addAll(utf8.encode('--------------------------------\n'));

      for (var item in order.items) {
        String line1 = item.name;
        String line2 = '${item.qty} x ${provider.currencySymbol}${item.price.toStringAsFixed(0)} = ${provider.currencySymbol}${(item.price * item.qty).toStringAsFixed(0)}';
        bytes.addAll(utf8.encode('$line1\n'));
        bytes.addAll(utf8.encode('   $line2\n'));
      }

      bytes.addAll(utf8.encode('--------------------------------\n'));
      bytes.addAll(utf8.encode(_padRow('Subtotal:', '${provider.currencySymbol} ${order.subtotal.toStringAsFixed(2)}')));
      if (order.tax > 0) {
        bytes.addAll(utf8.encode(_padRow('Tax (${provider.taxPercentage.toStringAsFixed(1)}%):', '${provider.currencySymbol} ${order.tax.toStringAsFixed(2)}')));
      }
      if (order.deliveryFee > 0) {
        bytes.addAll(utf8.encode(_padRow('Delivery Fee:', '${provider.currencySymbol} ${order.deliveryFee.toStringAsFixed(2)}')));
      }
      if (order.extraCharges > 0) {
        bytes.addAll(utf8.encode(_padRow('Extra Charges:', '${provider.currencySymbol} ${order.extraCharges.toStringAsFixed(2)}')));
      }
      if (order.discountAmount > 0) {
        bytes.addAll(utf8.encode(_padRow('Discount:', '-${provider.currencySymbol} ${order.discountAmount.toStringAsFixed(2)}')));
      }

      bytes.addAll(cmdBoldOn);
      bytes.addAll(utf8.encode(_padRow('TOTAL:', '${provider.currencySymbol} ${order.total.toStringAsFixed(2)}')));
      bytes.addAll(cmdBoldOff);

      if (provider.cashReceived > 0) {
        bytes.addAll(utf8.encode(_padRow('Cash Received:', '${provider.currencySymbol} ${provider.cashReceived.toStringAsFixed(2)}')));
        double change = provider.cashReceived - order.total;
        if (change >= 0) {
          bytes.addAll(utf8.encode(_padRow('Change Return:', '${provider.currencySymbol} ${change.toStringAsFixed(2)}')));
        }
      }

      bytes.addAll(utf8.encode('--------------------------------\n'));
      bytes.addAll(cmdCenter);
      if (provider.receiptFooterMessage.isNotEmpty) {
        bytes.addAll(utf8.encode('${provider.receiptFooterMessage}\n'));
      }
      bytes.addAll(utf8.encode('Powered by DineDesk POS\n\n\n'));

      // CUT PAPER AFTER RECEIPT
      bytes.addAll(cmdCutPaper);
    }

    // --- 2. KOT (KITCHEN ORDER TICKET) SECTION ---
    if (option == PrintOption.kotOnly || option == PrintOption.both) {
      bytes.addAll(cmdInit);
      bytes.addAll(cmdCenter);
      bytes.addAll(cmdDoubleSize);
      bytes.addAll(cmdBoldOn);
      bytes.addAll(utf8.encode('--- KITCHEN TICKET ---\n'));
      bytes.addAll(cmdNormalSize);
      bytes.addAll(cmdBoldOff);

      bytes.addAll(cmdLeft);
      bytes.addAll(utf8.encode(_padRow('KOT #: $shortId', order.orderType.toUpperCase())));
      bytes.addAll(utf8.encode(_padRow('Time: ${_formatTime(order.createdAt)}', order.tableId != null ? 'TABLE ${order.tableId}' : 'TAKEAWAY')));
      bytes.addAll(utf8.encode('--------------------------------\n'));

      bytes.addAll(cmdBoldOn);
      for (var item in order.items) {
        bytes.addAll(utf8.encode('${item.qty} x ${item.name}\n'));
      }
      bytes.addAll(cmdBoldOff);

      bytes.addAll(utf8.encode('--------------------------------\n\n\n'));

      // CUT PAPER AFTER KOT
      bytes.addAll(cmdCutPaper);
    }

    return Uint8List.fromList(bytes);
  }
}
