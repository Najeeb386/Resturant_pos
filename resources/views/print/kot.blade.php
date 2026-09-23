<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>KOT - {{ $order->order_number ?? $order->id }}</title>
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
            font-size: 13px;
            font-weight: 600;
            width: 290px;
            -webkit-font-smoothing: antialiased;
        }
        .container {
            padding: 6px;
            margin: 0 auto;
        }
        .text-center { text-align: center; }
        .text-right { text-align: right; }
        .font-bold { font-weight: 800; }
        .mb-2 { margin-bottom: 6px; }
        
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 3px 0; vertical-align: top; color: #000; }
        th { border-bottom: 1.5px solid #000; border-top: 1.5px solid #000; text-align: left; font-weight: 800; font-size: 12px; text-transform: uppercase; }
        
        .header h1 { margin: 0; font-size: 20px; font-weight: 900; text-transform: uppercase; border-bottom: 2px solid #000; padding-bottom: 4px; }
        
        .details p { margin: 3px 0; font-size: 13px; font-weight: 600; color: #000; }
        .highlight { font-size: 15px; font-weight: 800; }

        .items-table td.qty { width: 50px; text-align: center; font-weight: 900; font-size: 15px;}
        .items-table td.item-name { font-size: 15px; font-weight: 800;}
        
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
    @php
        $stationsToPrint = !empty($kotStations) ? $kotStations : [['name' => 'KOT', 'items' => $order->orderItems]];
    @endphp

    @foreach($stationsToPrint as $stIndex => $st)
    <div class="container" style="{{ $stIndex > 0 ? 'page-break-before: always; break-before: page; margin-top: 15px;' : '' }}">
        <!-- Header -->
        <div class="header text-center mb-2">
            <h1>{{ strtoupper($st['name']) }}</h1>
            <h2>Ticket #{{ $order->order_number ?? $order->id }}</h2>
        </div>

        @php
            $appTz = env('APP_TIMEZONE', 'Asia/Karachi');
        @endphp
        <div class="details mb-2">
            <p>Date: {{ $order->created_at ? $order->created_at->copy()->timezone($appTz)->format('d/m/Y, h:i A') : '' }}</p>
            <p>Type: <span class="highlight">{{ strtoupper(str_replace('_', ' ', $order->order_type)) }}</span></p>
            @if($order->customer_name)
                <p>Customer: <span class="highlight">{{ $order->customer_name }}</span></p>
            @endif
            @if($order->customer_phone)
                <p>Phone: <span class="highlight">{{ $order->customer_phone }}</span></p>
            @endif
            @if($order->delivery_address)
                <p style="border: 1px dashed #000; padding: 4px; margin-top: 4px;">Address:<br><span class="highlight">{{ $order->delivery_address }}</span></p>
            @endif
            @if($order->rider_name)
                <p>Rider: <span class="highlight">{{ $order->rider_name }}</span></p>
            @endif
            @if($order->table)
                <p>Table: <span class="highlight">{{ $order->table->name ?? $order->table->table_number }}</span></p>
            @endif
        </div>

        <!-- Items -->
        <table class="items-table mb-2">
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
    </div>
    @endforeach
</body>
</html>
