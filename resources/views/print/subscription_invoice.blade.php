<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Invoice {{ $invoiceNumber }} - {{ $restaurant->name ?? 'Subscriber' }}</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            background: #f1f5f9;
            color: #0f172a;
            padding: 32px 16px;
            line-height: 1.5;
        }
        .toolbar {
            max-width: 820px;
            margin: 0 auto 16px auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
        }
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 18px;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            color: #1e293b;
            text-decoration: none;
        }
        .btn-primary {
            background: #0f172a;
            color: #ffffff;
            border-color: #0f172a;
        }
        .btn-primary:hover { background: #1e293b; }
        .invoice-box {
            max-width: 820px;
            margin: 0 auto;
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(15, 23, 42, 0.08);
            padding: 44px;
            border: 1px solid #e2e8f0;
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            border-bottom: 2px solid #f1f5f9;
            padding-bottom: 28px;
            margin-bottom: 28px;
        }
        .brand-name {
            font-size: 26px;
            font-weight: 800;
            color: #0f172a;
            letter-spacing: -0.5px;
        }
        .brand-sub {
            font-size: 13px;
            color: #64748b;
            margin-top: 4px;
        }
        .invoice-meta { text-align: right; }
        .invoice-title {
            font-size: 28px;
            font-weight: 800;
            color: #2563eb;
            letter-spacing: 0.5px;
        }
        .meta-line {
            font-size: 13px;
            color: #475569;
            margin-top: 4px;
        }
        .status-badge {
            display: inline-block;
            margin-top: 10px;
            padding: 4px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .status-paid { background: #dcfce7; color: #166534; border: 1px solid #bbf7d0; }
        .status-unpaid { background: #fee2e2; color: #991b1b; border: 1px solid #fecaca; }
        .status-partial { background: #fef3c7; color: #92400e; border: 1px solid #fde68a; }

        .two-col {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 32px;
        }
        .info-card {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 16px 20px;
        }
        .info-label {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            color: #64748b;
            margin-bottom: 8px;
        }
        .info-title {
            font-size: 16px;
            font-weight: 700;
            color: #0f172a;
            margin-bottom: 4px;
        }
        .info-text { font-size: 13px; color: #475569; }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 28px;
        }
        thead th {
            background: #f8fafc;
            color: #475569;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            text-align: left;
            padding: 12px 14px;
            border-top: 1px solid #e2e8f0;
            border-bottom: 1px solid #e2e8f0;
        }
        thead th.right, tbody td.right { text-align: right; }
        tbody td {
            padding: 16px 14px;
            border-bottom: 1px solid #f1f5f9;
            font-size: 14px;
            color: #1e293b;
        }
        .totals {
            display: flex;
            justify-content: flex-end;
            margin-bottom: 28px;
        }
        .totals-box {
            width: 300px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 16px 20px;
        }
        .total-row {
            display: flex;
            justify-content: space-between;
            font-size: 13px;
            color: #475569;
            padding: 5px 0;
        }
        .total-row.grand {
            border-top: 1px solid #cbd5e1;
            margin-top: 8px;
            padding-top: 10px;
            font-size: 16px;
            font-weight: 800;
            color: #0f172a;
        }
        .bank-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 24px;
            font-size: 13px;
            color: #14532d;
        }
        .footer {
            border-top: 1px solid #e2e8f0;
            padding-top: 18px;
            text-align: center;
            font-size: 12px;
            color: #64748b;
        }
        @media print {
            body { background: #ffffff; padding: 0; }
            .toolbar { display: none !important; }
            .invoice-box {
                box-shadow: none;
                border: none;
                padding: 20px;
                max-width: 100%;
            }
        }
    </style>
</head>
<body>
    @php
        $payStatus = $subscription->is_trial ? 'paid' : ($subscription->payment_status ?? 'paid');
        $amountPaid = $subscription->is_trial ? 0 : (float) ($subscription->amount_paid ?? $calculatedTotal);
        $balanceDue = max(0, $calculatedTotal - $amountPaid);
    @endphp

    <div class="toolbar">
        <a href="javascript:window.close()" class="btn">← Close</a>
        <button onclick="window.print()" class="btn btn-primary">Print / Save as PDF</button>
    </div>

    <div class="invoice-box">
        <div class="header">
            <div>
                <div class="brand-name">DineDesk SaaS</div>
                <div class="brand-sub">Restaurant POS &amp; Cloud Management Platform</div>
                @if(!empty($platformSettings->saas_whatsapp_number))
                    <div class="brand-sub">WhatsApp Support: {{ $platformSettings->saas_whatsapp_number }}</div>
                @endif
            </div>
            <div class="invoice-meta">
                <div class="invoice-title">INVOICE</div>
                <div class="meta-line"><strong>Invoice #:</strong> {{ $invoiceNumber }}</div>
                <div class="meta-line"><strong>Issued Date:</strong> {{ now()->format('d M, Y') }}</div>
                @if($subscription->payment_due_date && $payStatus !== 'paid')
                    <div class="meta-line" style="color: #b91c1c;"><strong>Payment Due Date:</strong> {{ \Carbon\Carbon::parse($subscription->payment_due_date)->format('d M, Y') }}</div>
                @endif
                <span class="status-badge status-{{ $payStatus }}">
                    @if($subscription->is_trial)
                        FREE TRIAL
                    @elseif($payStatus === 'paid')
                        PAID
                    @elseif($payStatus === 'partial')
                        PARTIALLY PAID
                    @else
                        UNPAID / PAYMENT PENDING
                    @endif
                </span>
            </div>
        </div>

        <div class="two-col">
            <div class="info-card">
                <div class="info-label">Billed To (Subscriber)</div>
                <div class="info-title">{{ $restaurant->name ?? 'N/A' }}</div>
                @if(!empty($restaurant->email))
                    <div class="info-text">Email: {{ $restaurant->email }}</div>
                @endif
                @if(!empty($restaurant->phone))
                    <div class="info-text">Phone: {{ $restaurant->phone }}</div>
                @endif
                @if(!empty($restaurant->address) && $restaurant->address !== 'N/A')
                    <div class="info-text">Address: {{ $restaurant->address }}</div>
                @endif
            </div>

            <div class="info-card">
                <div class="info-label">Subscription Details</div>
                <div class="info-title">{{ $plan->name ?? 'Standard Plan' }}</div>
                <div class="info-text">Status: {{ ucfirst($subscription->status ?? 'active') }} {{ $subscription->is_trial ? '(Trial)' : '(Paid Plan)' }}</div>
                <div class="info-text">Start Date: {{ $subscription->starts_at ? \Carbon\Carbon::parse($subscription->starts_at)->format('d M, Y') : 'N/A' }}</div>
                <div class="info-text">Valid Until: {{ $subscription->ends_at ? \Carbon\Carbon::parse($subscription->ends_at)->format('d M, Y') : 'N/A' }}</div>
                @if(!empty($subscription->payment_method))
                    <div class="info-text">Method: {{ $subscription->payment_method }}</div>
                @endif
            </div>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Description</th>
                    <th>Billing Cycle</th>
                    <th class="right">Duration</th>
                    <th class="right">Unit Price</th>
                    <th class="right">Total</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>
                        <strong>{{ $plan->name ?? 'Standard' }} Subscription</strong>
                        @if($subscription->is_trial)
                            <div style="font-size: 12px; color: #7e22ce;">Trial Period Activation</div>
                        @elseif(!empty($subscription->payment_notes))
                            <div style="font-size: 12px; color: #64748b; margin-top: 2px;">Note: {{ $subscription->payment_notes }}</div>
                        @endif
                    </td>
                    <td>{{ ucfirst($plan->billing_cycle ?? 'monthly') }}</td>
                    <td class="right">{{ $billedMonths }} Month(s)</td>
                    <td class="right">{{ $currencySymbol }}{{ number_format($subscription->is_trial ? 0 : ($plan->price ?? 0), 2) }}</td>
                    <td class="right"><strong>{{ $currencySymbol }}{{ number_format($calculatedTotal, 2) }}</strong></td>
                </tr>
            </tbody>
        </table>

        <div class="totals">
            <div class="totals-box">
                <div class="total-row">
                    <span>Subtotal</span>
                    <span>{{ $currencySymbol }}{{ number_format($calculatedTotal, 2) }}</span>
                </div>
                <div class="total-row">
                    <span>Amount Paid</span>
                    <span style="color: #15803d; font-weight: 600;">{{ $currencySymbol }}{{ number_format($amountPaid, 2) }}</span>
                </div>
                <div class="total-row grand">
                    <span>Balance Due</span>
                    <span style="color: {{ $balanceDue > 0 ? '#b91c1c' : '#0f172a' }};">{{ $currencySymbol }}{{ number_format($balanceDue, 2) }}</span>
                </div>
            </div>
        </div>

        @if(!empty($platformSettings->bank_name) || !empty($platformSettings->bank_account_number))
            <div class="bank-box">
                <strong style="display: block; margin-bottom: 4px;">Bank Payment Details</strong>
                @if(!empty($platformSettings->bank_name)) <span>Bank: {{ $platformSettings->bank_name }}</span> &bull; @endif
                @if(!empty($platformSettings->bank_account_name)) <span>Account Title: {{ $platformSettings->bank_account_name }}</span> &bull; @endif
                @if(!empty($platformSettings->bank_account_number)) <span>Account / IBAN: {{ $platformSettings->bank_account_number }}</span> @endif
                @if(!empty($platformSettings->bank_instructions))
                    <div style="margin-top: 4px; font-size: 12px;">{{ $platformSettings->bank_instructions }}</div>
                @endif
            </div>
        @endif

        <div class="footer">
            Thank you for partnering with DineDesk SaaS. This is a computer-generated subscription invoice.
        </div>
    </div>
</body>
</html>
