<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use App\Helpers\MailConfigHelper;
use App\Mail\PaymentProofStatusMail;
use App\Models\PaymentProof;
use App\Models\Subscription;
use App\Models\Restaurant;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;
use Inertia\Inertia;

class PaymentVerificationController extends Controller
{
    /**
     * Display all payment verification requests for Super Admin.
     */
    public function index()
    {
        $proofs = PaymentProof::with(['restaurant', 'plan'])
            ->orderBy('id', 'desc')
            ->get()
            ->map(function ($p) {
                return [
                    'id' => $p->id,
                    'restaurant' => [
                        'id' => $p->restaurant?->id,
                        'name' => $p->restaurant?->name ?? 'N/A',
                        'email' => $p->restaurant?->email ?? 'N/A',
                        'phone' => $p->restaurant?->phone ?? '',
                    ],
                    'plan' => [
                        'id' => $p->plan?->id,
                        'name' => $p->plan?->name ?? 'Standard',
                        'price' => $p->plan?->price ?? 0,
                    ],
                    'months' => $p->months,
                    'total_amount' => (float)$p->total_amount,
                    'proof_image_url' => $p->proof_image ? asset('storage/' . $p->proof_image) : null,
                    'status' => $p->status,
                    'notes' => $p->notes,
                    'submitted_at' => $p->submitted_at ? $p->submitted_at->toFormattedDateString() . ' ' . $p->submitted_at->format('h:i A') : 'N/A',
                    'actioned_at' => $p->actioned_at ? $p->actioned_at->toFormattedDateString() : null,
                ];
            });

        return Inertia::render('SuperAdmin/PaymentVerifications', [
            'proofs' => $proofs,
        ]);
    }

    /**
     * Approve a payment proof and automatically extend/renew the tenant subscription.
     */
    public function approve(Request $request, PaymentProof $paymentProof)
    {
        if ($paymentProof->status === 'approved') {
            return back()->with('error', 'This payment proof has already been approved.');
        }

        \DB::transaction(function () use ($paymentProof) {
            // Update payment proof status
            $paymentProof->update([
                'status' => 'approved',
                'actioned_at' => now(),
            ]);

            // Update or create subscription for restaurant
            $restaurant = $paymentProof->restaurant;
            if ($restaurant) {
                $sub = Subscription::where('restaurant_id', $restaurant->id)->first();
                $months = (int) $paymentProof->months;

                $baseDate = ($sub && $sub->ends_at && Carbon::parse($sub->ends_at)->isFuture())
                    ? Carbon::parse($sub->ends_at)
                    : now();

                if ($sub) {
                    $sub->update([
                        'subscription_plan_id' => $paymentProof->subscription_plan_id ?? $sub->subscription_plan_id,
                        'status' => 'active',
                        'is_trial' => false,
                        'starts_at' => $sub->starts_at ?? now(),
                        'ends_at' => $baseDate->addMonths($months),
                    ]);
                } else {
                    Subscription::create([
                        'restaurant_id' => $restaurant->id,
                        'subscription_plan_id' => $paymentProof->subscription_plan_id,
                        'status' => 'active',
                        'is_trial' => false,
                        'starts_at' => now(),
                        'ends_at' => now()->addMonths($months),
                    ]);
                }
            }
        });

        // Send confirmation email to restaurant owner
        try {
            MailConfigHelper::applySettings();
            if ($paymentProof->restaurant?->email) {
                Mail::to($paymentProof->restaurant->email)->send(new PaymentProofStatusMail($paymentProof, 'approved'));
            }
        } catch (\Throwable $e) {
            \Log::error('Failed sending approval email to restaurant: ' . $e->getMessage());
        }

        return back()->with('success', 'Payment proof approved! Subscription renewed for ' . $paymentProof->months . ' month(s).');
    }

    /**
     * Reject a payment proof with optional notes.
     */
    public function reject(Request $request, PaymentProof $paymentProof)
    {
        $request->validate([
            'notes' => 'nullable|string|max:1000',
        ]);

        $paymentProof->update([
            'status' => 'rejected',
            'notes' => $request->notes ?? 'Payment screenshot could not be verified by admin.',
            'actioned_at' => now(),
        ]);

        // Send rejection email to restaurant owner
        try {
            MailConfigHelper::applySettings();
            if ($paymentProof->restaurant?->email) {
                Mail::to($paymentProof->restaurant->email)->send(new PaymentProofStatusMail($paymentProof, 'rejected', $request->notes));
            }
        } catch (\Throwable $e) {
            \Log::error('Failed sending rejection email to restaurant: ' . $e->getMessage());
        }

        return back()->with('success', 'Payment proof rejected.');
    }
}
