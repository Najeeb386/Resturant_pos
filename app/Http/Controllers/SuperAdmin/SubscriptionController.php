<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use App\Models\Subscription;
use App\Models\SubscriptionPlan;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Carbon\Carbon;

class SubscriptionController extends Controller
{
    public function index()
    {
        $subscriptions = Subscription::with(['restaurant', 'plan'])
            ->latest('id')
            ->get();

        $plans = SubscriptionPlan::all();

        return Inertia::render('SuperAdmin/Subscriptions', [
            'subscriptions' => $subscriptions,
            'plans' => $plans,
        ]);
    }

    public function renew(Request $request, Subscription $subscription)
    {
        $request->validate([
            'months' => 'nullable|integer|min:1|max:60',
            'is_trial' => 'nullable|boolean',
            'payment_status' => 'nullable|in:paid,unpaid,partial',
            'amount_due' => 'nullable|numeric|min:0',
            'amount_paid' => 'nullable|numeric|min:0',
            'payment_due_date' => 'nullable|date',
            'payment_method' => 'nullable|string|max:100',
            'payment_notes' => 'nullable|string|max:1000',
        ]);

        $months = (int) $request->input('months', 1);
        $isTrial = $request->has('is_trial') ? $request->boolean('is_trial') : false;

        $baseDate = ($subscription->ends_at && Carbon::parse($subscription->ends_at)->isFuture())
            ? Carbon::parse($subscription->ends_at)
            : now();

        $paymentData = $this->buildPaymentAttributes($request, $subscription, $months, $isTrial);

        $subscription->update(array_merge([
            'status' => 'active',
            'is_trial' => $isTrial,
            'starts_at' => $subscription->starts_at ?? now(),
            'ends_at' => $baseDate->addMonths($months),
        ], $paymentData));

        return back()->with('success', 'Subscription renewed successfully');
    }

    public function extend(Request $request, Subscription $subscription)
    {
        $request->validate([
            'months' => 'required|integer|min:1|max:60',
            'is_trial' => 'nullable|boolean',
            'payment_status' => 'nullable|in:paid,unpaid,partial',
            'amount_due' => 'nullable|numeric|min:0',
            'amount_paid' => 'nullable|numeric|min:0',
            'payment_due_date' => 'nullable|date',
            'payment_method' => 'nullable|string|max:100',
            'payment_notes' => 'nullable|string|max:1000',
        ]);

        $months = (int) $request->input('months');
        $isTrial = $request->has('is_trial') ? $request->boolean('is_trial') : $subscription->is_trial;

        $baseDate = ($subscription->ends_at && Carbon::parse($subscription->ends_at)->isFuture())
            ? Carbon::parse($subscription->ends_at)
            : now();

        $paymentData = $this->buildPaymentAttributes($request, $subscription, $months, $isTrial);

        $subscription->update(array_merge([
            'status' => 'active',
            'is_trial' => $isTrial,
            'ends_at' => $baseDate->addMonths($months),
        ], $paymentData));

        return back()->with('success', "Subscription extended by {$months} month(s)");
    }

    public function markPaid(Request $request, Subscription $subscription)
    {
        $request->validate([
            'amount_paid' => 'nullable|numeric|min:0',
            'payment_method' => 'nullable|string|max:100',
            'payment_notes' => 'nullable|string|max:1000',
        ]);

        $planPrice = (float) ($subscription->plan?->price ?? 0);
        $billedMonths = max(1, (int) ($subscription->last_billed_months ?? 1));
        $totalDue = (float) ($subscription->amount_due > 0 ? $subscription->amount_due : ($planPrice * $billedMonths));
        $amountPaid = $request->filled('amount_paid') ? (float) $request->input('amount_paid') : $totalDue;

        $isPartial = $amountPaid > 0 && $amountPaid < $totalDue;

        $subscription->update([
            'payment_status' => $isPartial ? 'partial' : 'paid',
            'amount_due' => $totalDue,
            'amount_paid' => $amountPaid,
            'payment_due_date' => $isPartial ? $subscription->payment_due_date : null,
            'last_payment_at' => now(),
            'payment_method' => $request->input('payment_method', $subscription->payment_method ?: 'Cash / Bank Transfer'),
            'payment_notes' => $request->input('payment_notes', $subscription->payment_notes),
        ]);

        return back()->with('success', $isPartial ? 'Partial payment recorded' : 'Subscription payment marked as Paid');
    }

    public function invoice(Subscription $subscription)
    {
        $subscription->load(['restaurant', 'plan']);
        $platformSettings = \DB::table('platform_settings')->first();

        $invoiceNumber = $subscription->invoice_number ?: ('INV-SUB-' . str_pad((string) $subscription->id, 5, '0', STR_PAD_LEFT));
        $billedMonths = max(1, (int) ($subscription->last_billed_months ?? 1));
        $planPrice = (float) ($subscription->plan?->price ?? 0);
        $calculatedTotal = $subscription->is_trial ? 0 : ($subscription->amount_due > 0 ? (float) $subscription->amount_due : ($planPrice * $billedMonths));

        return view('print.subscription_invoice', [
            'subscription' => $subscription,
            'restaurant' => $subscription->restaurant,
            'plan' => $subscription->plan,
            'platformSettings' => $platformSettings,
            'currencySymbol' => $platformSettings->currency_symbol ?? 'Rs',
            'invoiceNumber' => $invoiceNumber,
            'billedMonths' => $billedMonths,
            'calculatedTotal' => $calculatedTotal,
        ]);
    }

    public function cancel(Subscription $subscription)
    {
        $subscription->update([
            'status' => 'cancelled',
        ]);

        return back()->with('success', 'Subscription cancelled');
    }

    private function buildPaymentAttributes(Request $request, Subscription $subscription, int $months, bool $isTrial): array
    {
        $subscription->loadMissing('plan');
        $planPrice = (float) ($subscription->plan?->price ?? 0);
        $defaultDue = $isTrial ? 0 : round($planPrice * $months, 2);

        $paymentStatus = $isTrial ? 'paid' : $request->input('payment_status', 'paid');
        $amountDue = $request->filled('amount_due') ? (float) $request->input('amount_due') : $defaultDue;

        if ($isTrial) {
            $amountPaid = 0;
            $dueDate = null;
            $lastPaymentAt = null;
        } elseif ($paymentStatus === 'paid') {
            $amountPaid = $request->filled('amount_paid') ? (float) $request->input('amount_paid') : $amountDue;
            $dueDate = null;
            $lastPaymentAt = now();
        } elseif ($paymentStatus === 'partial') {
            $amountPaid = (float) $request->input('amount_paid', 0);
            $dueDate = $request->input('payment_due_date');
            $lastPaymentAt = $amountPaid > 0 ? now() : $subscription->last_payment_at;
        } else {
            // unpaid / promised to pay later
            $amountPaid = 0;
            $dueDate = $request->input('payment_due_date');
            $lastPaymentAt = $subscription->last_payment_at;
        }

        return [
            'payment_status' => $paymentStatus,
            'amount_due' => $amountDue,
            'amount_paid' => $amountPaid,
            'payment_due_date' => $dueDate,
            'last_payment_at' => $lastPaymentAt,
            'payment_method' => $isTrial ? 'Free Trial' : $request->input('payment_method', $subscription->payment_method),
            'payment_notes' => $request->input('payment_notes'),
            'last_billed_months' => $months,
            'invoice_number' => 'INV-SUB-' . str_pad((string) $subscription->id, 4, '0', STR_PAD_LEFT) . '-' . now()->format('Ymd'),
        ];
    }
}
