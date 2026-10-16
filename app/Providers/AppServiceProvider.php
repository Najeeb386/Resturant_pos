<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        $appTz = env('APP_TIMEZONE', 'Asia/Karachi');
        date_default_timezone_set($appTz);
        config(['app.timezone' => $appTz]);

        \Inertia\Inertia::share([
            'auth' => function () {
                $user = auth()->user();
                if (!$user) {
                    return ['user' => null];
                }
                return [
                    'user' => $user->only('id', 'name', 'email', 'role_id', 'restaurant_id'),
                ];
            },
            'tenantSubscription' => function () {
                $user = auth()->user();
                if (!$user) {
                    return null;
                }

                // Super Admin has unrestricted full access
                if ((int)$user->role_id === 1) {
                    return [
                        'status' => 'active',
                        'isSuperAdmin' => true,
                        'features' => ['pos_billing', 'tables', 'kitchen', 'orders', 'menu', 'inventory', 'expenses', 'reports', 'staff'],
                    ];
                }

                if (!$user->restaurant_id) {
                    return [
                        'status' => 'no_sub',
                        'isSuperAdmin' => false,
                        'features' => [],
                    ];
                }

                $sub = \App\Models\Subscription::where('restaurant_id', $user->restaurant_id)
                    ->with('plan')
                    ->first();

                if (!$sub) {
                    return [
                        'status' => 'no_sub',
                        'isSuperAdmin' => false,
                        'features' => [],
                    ];
                }

                $isExpired = $sub->ends_at && \Carbon\Carbon::parse($sub->ends_at)->isPast();
                $status = $sub->status;
                if ($status === 'active' && $isExpired) {
                    $status = 'expired';
                }

                $features = is_array($sub->plan?->features) ? $sub->plan->features : [];

                return [
                    'status' => $status,
                    'isSuperAdmin' => false,
                    'plan_id' => $sub->subscription_plan_id,
                    'plan_name' => $sub->plan?->name ?? 'Standard',
                    'plan_price' => $sub->plan?->price ?? 0,
                    'ends_at' => $sub->ends_at ? \Carbon\Carbon::parse($sub->ends_at)->toFormattedDateString() : null,
                    'features' => $status === 'active' ? $features : [],
                ];
            },
            'platformBankSettings' => function () {
                $settings = \DB::table('platform_settings')->first();
                return [
                    'bank_name' => $settings?->bank_name ?? '',
                    'bank_account_number' => $settings?->bank_account_number ?? '',
                    'bank_account_name' => $settings?->bank_account_name ?? '',
                    'bank_instructions' => $settings?->bank_instructions ?? '',
                    'saas_whatsapp_number' => $settings?->saas_whatsapp_number ?? '',
                ];
            },
            'pendingPaymentProof' => function () {
                $user = auth()->user();
                if (!$user || !$user->restaurant_id) {
                    return null;
                }
                $proof = \App\Models\PaymentProof::where('restaurant_id', $user->restaurant_id)
                    ->latest('id')
                    ->first();
                if (!$proof) {
                    return null;
                }
                return [
                    'id' => $proof->id,
                    'status' => $proof->status,
                    'months' => $proof->months,
                    'total_amount' => (float)$proof->total_amount,
                    'submitted_at' => $proof->submitted_at ? $proof->submitted_at->toFormattedDateString() : null,
                    'notes' => $proof->notes,
                ];
            },
            'subscriptionPlans' => function () {
                return \App\Models\SubscriptionPlan::all(['id', 'name', 'price', 'billing_cycle']);
            },
            'pendingProofsCount' => function () {
                $user = auth()->user();
                if ($user && (int)$user->role_id === 1) {
                    return \App\Models\PaymentProof::where('status', 'pending')->count();
                }
                return 0;
            },
            'pendingWebOrdersCount' => function () {
                $user = auth()->user();
                if (!$user || !$user->restaurant_id) {
                    return 0;
                }
                return \App\Models\Order::where('restaurant_id', $user->restaurant_id)
                    ->where('status', 'pending')
                    ->where(function ($q) {
                        $q->whereIn('order_type', ['delivery', 'takeaway'])
                          ->orWhere('notes', 'LIKE', '%[Online Web Order]%');
                    })
                    ->count();
            },
            'currencySymbol' => function () {
                $settings = \DB::table('platform_settings')->first();
                return $settings?->currency_symbol ?? '$';
            },
            'errors' => function () {
                $sessionErrors = session()->get('errors');
                if (!$sessionErrors) {
                    return (object) [];
                }
                $messages = $sessionErrors->getBag('default')->getMessages();
                $formatted = [];
                foreach ($messages as $key => $msgs) {
                    $formatted[$key] = is_array($msgs) ? $msgs[0] : $msgs;
                }
                return (object) $formatted;
            },
            'flash' => function () {
                return [
                    'success' => session()->get('success'),
                    'error' => session()->get('error'),
                ];
            },
        ]);
    }
}
