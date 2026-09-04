<?php

namespace App\Http\Controllers;

use App\Helpers\MailConfigHelper;
use App\Mail\PaymentProofSubmittedMail;
use App\Models\PaymentProof;
use App\Models\SubscriptionPlan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\DB;

class TenantSubscriptionPaymentController extends Controller
{
    /**
     * Store submitted payment proof screenshot from restaurant side.
     */
    public function store(Request $request)
    {
        $user = auth()->user();
        if (!$user || !$user->restaurant_id) {
            return back()->with('error', 'Unauthorized or missing restaurant profile');
        }

        $validated = $request->validate([
            'plan_id' => 'required|exists:subscription_plans,id',
            'months' => 'required|integer|min:1|max:60',
            'proof_image' => 'required|image|max:5120', // Max 5MB image
        ]);

        $plan = SubscriptionPlan::findOrFail($validated['plan_id']);
        $months = (int) $validated['months'];
        $totalAmount = (float)$plan->price * $months;

        // Store screenshot file in public disk under payment_proofs/
        $path = $request->file('proof_image')->store("payment_proofs/{$user->restaurant_id}", 'public');

        // Create PaymentProof record
        $proof = PaymentProof::create([
            'restaurant_id' => $user->restaurant_id,
            'subscription_plan_id' => $plan->id,
            'months' => $months,
            'total_amount' => $totalAmount,
            'proof_image' => $path,
            'status' => 'pending',
            'submitted_at' => now(),
        ]);

        // Apply SMTP settings & send notification email to SaaS Admin
        try {
            MailConfigHelper::applySettings();
            $settings = DB::table('platform_settings')->first();
            $adminEmail = $settings->mail_from_address ?? env('MAIL_FROM_ADDRESS', 'admin@dinedesk.com');
            
            if ($adminEmail) {
                Mail::to($adminEmail)->send(new PaymentProofSubmittedMail($proof));
            }
        } catch (\Throwable $e) {
            // Log error safely without blocking the user response
            \Log::error('Failed sending PaymentProofSubmittedMail: ' . $e->getMessage());
        }

        return back()->with('success', 'Payment proof submitted successfully! SaaS Admin has been notified.');
    }
}
