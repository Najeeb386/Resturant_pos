@php
if (!function_exists('getBarcodeSVG')) {
    function getBarcodeSVG($code, $height = 36, $width = 2) {
        $patterns = [
            '0' => '101001101101', '1' => '110100101011', '2' => '101100101011', '3' => '110110010101',
            '4' => '101001101011', '5' => '110100110101', '6' => '101100110101', '7' => '101001011011',
            '8' => '110100101101', '9' => '101100101101', '*' => '100101101101'
        ];
        $codeStr = '*' . strtoupper((string)$code) . '*';
        $binary = '';
        for ($i = 0; $i < strlen($codeStr); $i++) {
            $c = $codeStr[$i];
            if (isset($patterns[$c])) {
                $binary .= $patterns[$c] . '0';
            }
        }
        $svgWidth = strlen($binary) * $width;
        $svg = "<svg width=\"{$svgWidth}\" height=\"{$height}\" viewBox=\"0 0 {$svgWidth} {$height}\" xmlns=\"http://www.w3.org/2000/svg\" style=\"margin: 0 auto; display: block; shape-rendering: crispEdges;\">\n";
        $svg .= "  <rect width=\"100%\" height=\"100%\" fill=\"#ffffff\" style=\"fill: #ffffff !important;\"/>\n";
        $x = 0;
        for ($i = 0; $i < strlen($binary); $i++) {
            if ($binary[$i] === '1') {
                $svg .= "  <rect x=\"{$x}\" y=\"0\" width=\"{$width}\" height=\"{$height}\" fill=\"#000000\" style=\"fill: #000000 !important;\"/>\n";
            }
            $x += $width;
        }
        $svg .= "</svg>";
        return $svg;
    }
}
@endphp
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Receipt & KOT - {{ $order->order_number ?? $order->id }}</title>
    <style>
        @page {
            size: 80mm auto;
            margin: 0;
        }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            margin: 0;
            padding: 0;
            background-color: #fff;
            color: #000;
            font-size: 12px;
            width: 290px;
            -webkit-font-smoothing: antialiased;
        }
        .container {
            padding: 6px;
            margin: 0 auto;
        }
        .text-center { text-align: center; }
        .text-right { text-align: right; }
        .text-left { text-align: left; }
        .font-bold { font-weight: 700; }
        .mb-1 { margin-bottom: 3px; }
        .mb-2 { margin-bottom: 6px; }
        .mt-2 { margin-top: 6px; }
        .border-top { border-top: 1px dashed #000; }
        .border-bottom { border-bottom: 1px dashed #000; }
        .py-1 { padding: 3px 0; }
        
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 3px 0; vertical-align: top; color: #000; }
        th { border-bottom: 1px solid #000; border-top: 1px solid #000; text-align: left; font-weight: 700; font-size: 11px; text-transform: uppercase; }
        td { font-size: 12px; font-weight: 500; }
        
        .header h1 { margin: 0; font-size: 16px; font-weight: 800; text-transform: uppercase; }
        .header p { margin: 1px 0; font-size: 11px; color: #111; }
        
        .title { text-transform: uppercase; font-weight: 800; font-size: 13px; margin: 6px 0; letter-spacing: 0.5px; border-bottom: 1px solid #000; border-top: 1px solid #000; padding: 3px 0; }
        
        .details p { margin: 2px 0; font-size: 11px; font-weight: 500; color: #000; }

        .items-table td.qty { width: 40px; text-align: center; font-weight: 600; }
        .items-table td.amt { width: 65px; text-align: right; font-weight: 600; }

        .totals-table td { font-size: 12px; font-weight: 500; }
        .totals-table td:last-child { text-align: right; font-weight: 700; }

        .grand-total { font-size: 14px; font-weight: 800; border-top: 1.5px solid #000; border-bottom: 1.5px solid #000; padding: 4px 0; margin-top: 5px; }
        
        /* Thermal Printer Page Cut Divider */
        .page-break {
            page-break-before: always;
            break-before: page;
            clear: both;
            display: block;
        }

        /* KOT Styles */
        .kot-header h1 { margin: 0; font-size: 18px; font-weight: 800; text-transform: uppercase; border-bottom: 2px solid #000; padding-bottom: 3px; }
        .kot-details p { margin: 3px 0; font-size: 12px; font-weight: 600; }
        .kot-highlight { font-size: 14px; font-weight: 800; }
        .kot-items-table td.qty { width: 45px; text-align: center; font-weight: 800; font-size: 14px;}
        .kot-items-table td.item-name { font-size: 14px; font-weight: 700;}

        @media print {
            html, body {
                width: 76mm;
                margin: 0 auto;
                padding: 0;
                background: #fff !important;
                color: #000 !important;
                -webkit-print-color-adjust: exact !important;
                print-color-adjust: exact !important;
            }
            .container { padding: 2px; }
            .page-break { page-break-before: always; break-before: page; display: block; height: 0; page-break-after: avoid; }
        }
    </style>
</head>
<body onload="window.print();">
    <script>
        window.onload = function() {
            window.print();
            setTimeout(function() {
                if (window.opener) {
                    window.close();
                }
            }, 500);
        };
    </script>
    <div class="container">
        <!-- ==================== PART 1: RETAIL RECEIPT ==================== -->
        <div class="header text-center mb-2">
            @if($restaurant->logo)
                <img src="{{ asset('storage/' . $restaurant->logo) }}" alt="{{ $restaurant->name }}" style="max-width: 180px; max-height: 75px; object-fit: contain; margin: 0 auto 6px auto; display: block;" />
            @else
                <h1>{{ $restaurant->name }}</h1>
            @endif
            <p>{{ $restaurant->address }}</p>
            @if($restaurant->phone) <p>PHONE : {{ $restaurant->phone }}</p> @endif
            @if($restaurant->gst_number) <p>GSTIN : {{ $restaurant->gst_number }}</p> @endif
        </div>

        <div class="text-center title">RETAIL INVOICE</div>

        @php
            $appTz = env('APP_TIMEZONE', 'Asia/Karachi');
        @endphp
        <div class="details mb-2">
            <p>Date : {{ $order->created_at ? $order->created_at->copy()->timezone($appTz)->format('d/m/Y, h:i A') : '' }}</p>
            <p class="font-bold" style="font-size: 13px; text-transform: uppercase;">Bill No: #{{ $order->order_number ?? $order->id }}</p>
            <p>Type: {{ ucfirst(str_replace('_', ' ', $order->order_type)) }}</p>
            <p class="font-bold">Payment Method: {{ str_replace('Payment via ', '', $order->notes ?? 'Cash') }}</p>
            <p>Payment Status: {{ ucfirst($order->payment_status) }}</p>
            @if($order->customer_name)
                <p class="font-bold mt-1">Customer: {{ $order->customer_name }}</p>
            @endif
            @if($order->customer_phone)
                <p class="font-bold">Phone: {{ $order->customer_phone }}</p>
            @endif
            @if($order->delivery_address)
                <p class="font-bold" style="margin-top: 4px; border: 1px dashed #000; padding: 4px;">Delivery Address:<br>{{ $order->delivery_address }}</p>
            @endif
            @if($order->rider_name)
                <p class="font-bold">Rider Name: {{ $order->rider_name }}</p>
            @endif
            @if($order->table)
                <p>Table: {{ $order->table->name ?? $order->table->table_number }}</p>
            @endif
        </div>

        <table class="items-table mb-2">
            <thead>
                <tr>
                    <th>Item</th>
                    <th class="text-center">Qty</th>
                    <th class="text-right">Amount</th>
                </tr>
            </thead>
            <tbody>
                @foreach($order->orderItems as $item)
                <tr>
                    <td>
                        <span style="font-weight: 700;">{{ $item->menuItem->name ?? 'Item' }}</span>
                        @php
                            $varName = $item->variant_name;
                        @endphp
                        @if(!empty($varName) && strtolower(trim($varName)) !== strtolower(trim($item->menuItem->name ?? '')))
                            <br><span style="font-size: 11px; font-weight: 800; color: #000;">({{ $varName }})</span>
                        @endif
                        @if(!empty($item->menuItem->is_deal) && $item->menuItem->dealItems && $item->menuItem->dealItems->count() > 0)
                            <div style="font-size: 10px; color: #222; margin-top: 2px; padding-left: 6px; border-left: 2px solid #666;">
                                @foreach($item->menuItem->dealItems as $dItem)
                                    @php
                                        $subQty = ($dItem->pivot->quantity ?? 1) * $item->quantity;
                                    @endphp
                                    <div>- {{ $subQty }}x {{ $dItem->name }}</div>
                                @endforeach
                            </div>
                        @endif
                    </td>
                    <td class="qty">{{ $item->quantity }}</td>
                    <td class="amt">{{ $restaurant->currency_symbol }}{{ number_format($item->price * $item->quantity, 2) }}</td>
                </tr>
                @endforeach
            </tbody>
        </table>

        <table class="totals-table">
            <tr>
                <td>Sub Total</td>
                <td>{{ $restaurant->currency_symbol }}{{ number_format($order->subtotal, 2) }}</td>
            </tr>
            @if($order->tax > 0)
            <tr>
                <td>Tax ({{ $restaurant->tax_percentage }}%)</td>
                <td>{{ $restaurant->currency_symbol }}{{ number_format($order->tax, 2) }}</td>
            </tr>
            @endif
            @if($order->delivery_fee > 0)
            <tr>
                <td>Delivery Fee</td>
                <td>{{ $restaurant->currency_symbol }}{{ number_format($order->delivery_fee, 2) }}</td>
            </tr>
            @endif
            @if($order->extra_charges > 0)
            <tr>
                <td>Extra Charges</td>
                <td>{{ $restaurant->currency_symbol }}{{ number_format($order->extra_charges, 2) }}</td>
            </tr>
            @endif
            @if(($order->discount_amount ?? $order->discount) > 0)
            <tr>
                <td>Discount</td>
                <td>-{{ $restaurant->currency_symbol }}{{ number_format($order->discount_amount ?? $order->discount, 2) }}</td>
            </tr>
            @endif
        </table>

        <div class="grand-total">
            <table style="width: 100%">
                <tr>
                    <td>TOTAL</td>
                    <td class="text-right">{{ $restaurant->currency_symbol }}{{ number_format($order->total, 2) }}</td>
                </tr>
            </table>
        </div>

        <!-- Barcode of Invoice/Order Number above Footer -->
        <div class="text-center mt-2 mb-2" style="margin-top: 15px; margin-bottom: 8px;">
            {!! getBarcodeSVG($order->order_number ?? $order->id) !!}
            <p style="font-size: 10px; margin-top: 2px; font-weight: bold; letter-spacing: 1px;">#{{ sprintf('%06d', $order->order_number ?? $order->id) }}</p>
        </div>

        <div class="header text-center mt-2">
            <p>*** THANK YOU ***</p>
            @if($restaurant->receipt_footer)
                <p>{{ $restaurant->receipt_footer }}</p>
            @endif
            <p style="font-size: 10px; font-weight: bold; margin-top: 10px; letter-spacing: 0.8px; text-transform: uppercase; color: #444;">
                Powered by {{ config('app.name', 'DineDesk') }}
            </p>
        </div>

        <!-- ==================== PART 2: KITCHEN ORDER TICKETS (KOT) ==================== -->
        @php
            $stationsToPrint = !empty($kotStations) ? $kotStations : [['name' => 'KOT', 'items' => $order->orderItems]];
        @endphp

        @foreach($stationsToPrint as $stIndex => $st)
        <div class="page-break" style="page-break-before: always; break-before: page; margin-top: 20px;"></div>

        <div class="kot-header text-center mb-2">
            <h1>{{ strtoupper($st['name']) }}</h1>
            <h2>Ticket #{{ $order->order_number ?? $order->id }}</h2>
        </div>

        <div class="kot-details mb-2">
            <p>Date: {{ $order->created_at ? $order->created_at->copy()->timezone($appTz)->format('d/m/Y, h:i A') : '' }}</p>
            <p>Type: <span class="kot-highlight">{{ strtoupper(str_replace('_', ' ', $order->order_type)) }}</span></p>
            @if($order->customer_name)
                <p>Customer: <span class="kot-highlight">{{ $order->customer_name }}</span></p>
            @endif
            @if($order->customer_phone)
                <p>Phone: <span class="kot-highlight">{{ $order->customer_phone }}</span></p>
            @endif
            @if($order->delivery_address)
                <p style="border: 1px dashed #000; padding: 4px; margin-top: 4px;">Address:<br><span class="kot-highlight">{{ $order->delivery_address }}</span></p>
            @endif
            @if($order->rider_name)
                <p>Rider: <span class="kot-highlight">{{ $order->rider_name }}</span></p>
            @endif
            @if($order->table)
                <p>Table: <span class="kot-highlight">{{ $order->table->name ?? $order->table->table_number }}</span></p>
            @endif
        </div>

        <table class="items-table kot-items-table mb-2">
            <thead>
                <tr>
                    <th class="text-center">Qty</th>
                    <th>Item</th>
                </tr>
            </thead>
            <tbody>
                @foreach($st['items'] as $item)
                <tr>
                    <td class="qty">{{ $item->quantity }} x</td>
                    <td class="item-name">
                        <div>{{ $item->menuItem->name ?? 'Item' }}</div>
                        @php
                            $varName = $item->variant_name;
                        @endphp
                        @if(!empty($varName) && strtolower(trim($varName)) !== strtolower(trim($item->menuItem->name ?? '')))
                            <div style="font-size: 12px; font-weight: 800; color: #000; margin-top: 1px;">
                                ✦ Variant: {{ $varName }}
                            </div>
                        @endif
                        @if(!empty($item->menuItem->is_deal) && $item->menuItem->dealItems && $item->menuItem->dealItems->count() > 0)
                            <div style="font-size: 12px; font-weight: 700; color: #000; margin-top: 2px; padding-left: 8px; border-left: 2px solid #000;">
                                @foreach($item->menuItem->dealItems as $dItem)
                                    @php
                                        $subQty = ($dItem->pivot->quantity ?? 1) * $item->quantity;
                                    @endphp
                                    <div>• {{ $subQty }}x {{ $dItem->name }}</div>
                                @endforeach
                            </div>
                        @endif
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>

        @if($order->notes)
            <div style="border: 1px dashed #000; padding: 5px; margin-top: 10px;">
                <strong>Notes:</strong><br>
                {{ $order->notes }}
            </div>
        @endif
        
        <div class="text-center mt-2" style="margin-top: 20px; border-top: 1px dashed #000; padding-top: 5px;">
            <p style="font-size: 12px;">Kitchen Copy - {{ $st['name'] }}</p>
        </div>
        @endforeach
    </div>
</body>
</html>
