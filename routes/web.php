<?php

use Illuminate\Support\Facades\Route;
use Inertia\Inertia;
use App\Models\Restaurant;
use App\Models\Subscription;

use App\Models\SubscriptionPlan;

Route::get('/', function () {
    // Check if current HTTP host matches a tenant custom domain
    $host = request()->getHost();
    $customWebsite = \App\Models\RestaurantWebsite::where('custom_domain', $host)->where('is_active', true)->first();
    if ($customWebsite) {
        return app(\App\Http\Controllers\WebStoreFrontController::class)->showStore($customWebsite->subdomain_slug);
    }

    if (auth()->check()) {
        return auth()->user()->role_id === 1 ? redirect('/admin/dashboard') : redirect('/dashboard');
    }
    
    $plans = SubscriptionPlan::all();
    $settings = \DB::table('platform_settings')->first() ?? (object) [
        'currency_symbol' => 'Rs',
    ];

    return Inertia::render('Landing', [
        'plans' => $plans,
        'currencySymbol' => $settings->currency_symbol ?? 'Rs',
    ]);
});

Route::get('/login', function () {
    return Inertia::render('Login');
})->middleware('guest')->name('login');

// Public Legal & Policy Pages
Route::get('/privacy-policy', function () {
    $settings = \DB::table('platform_settings')->first();
    return Inertia::render('PrivacyPolicy', [
        'content' => $settings->privacy_policy ?? null,
    ]);
});

Route::get('/terms-and-conditions', function () {
    $settings = \DB::table('platform_settings')->first();
    return Inertia::render('TermsAndConditions', [
        'content' => $settings->terms_and_conditions ?? null,
    ]);
});

// Public Customer QR Table Digital Self-Ordering Routes
Route::get('/table-order/{restaurant}/{table}', [\App\Http\Controllers\CustomerOrderController::class, 'showMenu'])->name('customer.qr.menu');
Route::post('/table-order/checkout', [\App\Http\Controllers\CustomerOrderController::class, 'storeOrder'])->name('customer.qr.checkout');

// Public Multi-Tenant Web Storefront & REST API Routes
Route::get('/store/{slug}', [\App\Http\Controllers\WebStoreFrontController::class, 'showStore']);
Route::get('/api/v1/store/{slug}/config', [\App\Http\Controllers\API\WebStoreApiController::class, 'getConfig']);
Route::get('/api/v1/store/{slug}/menu', [\App\Http\Controllers\API\WebStoreApiController::class, 'getMenu']);
Route::get('/api/v1/store/{slug}/offers', [\App\Http\Controllers\API\WebStoreApiController::class, 'getOffers']);
Route::post('/api/v1/store/{slug}/orders', [\App\Http\Controllers\API\WebStoreApiController::class, 'createOrder']);

// Storage Fallback Route (fixes Hostinger 403 Forbidden symlink restriction)
Route::get('/storage/{path}', function ($path) {
    $filePath = storage_path('app/public/' . $path);
    if (!file_exists($filePath) || is_dir($filePath)) {
        abort(404);
    }
    return response()->file($filePath, [
        'Access-Control-Allow-Origin' => '*',
        'Cache-Control' => 'public, max-age=31536000',
    ]);
})->where('path', '.*');

// App Download Route (Windows .exe and Android .apk)
Route::get('/downloads/{filename}', function ($filename) {
    // 1. Check in public_path('downloads/' . $filename)
    $publicFile = public_path('downloads/' . $filename);
    if (file_exists($publicFile) && !is_dir($publicFile)) {
        return response()->download($publicFile);
    }

    // 2. Check in storage_path('app/public/downloads/' . $filename)
    $storageFile = storage_path('app/public/downloads/' . $filename);
    if (file_exists($storageFile) && !is_dir($storageFile)) {
        return response()->download($storageFile);
    }

    // 3. Fallback: check platform_settings table URL
    $settings = \DB::table('platform_settings')->first();
    $ext = strtolower(pathinfo($filename, PATHINFO_EXTENSION));

    if (($ext === 'apk' || str_contains(strtolower($filename), 'apk')) && !empty($settings->offline_app_android_url)) {
        return redirect($settings->offline_app_android_url);
    }
    if (($ext === 'exe' || str_contains(strtolower($filename), 'exe') || str_contains(strtolower($filename), 'setup')) && !empty($settings->offline_app_windows_url)) {
        return redirect($settings->offline_app_windows_url);
    }

    // 4. Find latest matching file in public/downloads or storage/app/public/downloads
    foreach ([public_path('downloads'), storage_path('app/public/downloads')] as $dir) {
        if (file_exists($dir)) {
            $pattern = $ext ? $dir . '/*.' . $ext : $dir . '/*';
            $files = glob($pattern);
            if (!empty($files)) {
                usort($files, function ($a, $b) {
                    return filemtime($b) - filemtime($a);
                });
                return response()->download($files[0]);
            }
        }
    }

    return response()->make("The requested installer file ($filename) has not been uploaded yet by the SaaS Admin. Please upload the .exe or .apk package from SaaS Admin Portal > Settings.", 404);
});

// One-click Storage Permission & Symlink Fixer Route
Route::get('/fix-storage', function () {
    try {
        $publicPath = storage_path('app/public');
        if (!file_exists($publicPath)) {
            @mkdir($publicPath, 0755, true);
        }

        // Create .htaccess inside storage/app/public
        $htaccessPath = $publicPath . '/.htaccess';
        $htaccessContent = "<IfModule mod_authz_core.c>\n    Require all granted\n</IfModule>\n<IfModule !mod_authz_core.c>\n    Order allow,deny\n    Allow from all\n</IfModule>\n";
        @file_put_contents($htaccessPath, $htaccessContent);
        @chmod($htaccessPath, 0644);

        // Symlink re-creation if missing
        $target = storage_path('app/public');
        $shortcut = public_path('storage');
        if (!file_exists($shortcut)) {
            @symlink($target, $shortcut);
        }

        if (function_exists('shell_exec')) {
            @shell_exec('chmod -R 755 ' . escapeshellarg($publicPath));
            @shell_exec('find ' . escapeshellarg($publicPath) . ' -type f -exec chmod 644 {} +');
        }

        // Recursively fix directory and file permissions
        $fixedCount = 0;
        if (file_exists($publicPath)) {
            try {
                $iterator = new RecursiveIteratorIterator(
                    new RecursiveDirectoryIterator($publicPath, RecursiveDirectoryIterator::SKIP_DOTS),
                    RecursiveIteratorIterator::SELF_FIRST
                );

                foreach ($iterator as $item) {
                    try {
                        if ($item->isDir()) {
                            @chmod($item->getPathname(), 0755);
                        } else {
                            @chmod($item->getPathname(), 0644);
                        }
                        $fixedCount++;
                    } catch (\Throwable $err) {
                        // Suppress individual permission failures
                    }
                }
            } catch (\Throwable $err) {
                // Suppress iterator failure
            }
        }

        return response()->json([
            'status' => 'success',
            'message' => "Storage permissions updated cleanly on {$fixedCount} items!",
            'htaccess_created' => file_exists($htaccessPath),
            'symlink_exists' => file_exists($shortcut),
        ]);
    } catch (\Throwable $e) {
        return response()->json([
            'status' => 'warning',
            'message' => $e->getMessage()
        ], 200);
    }
});

Route::post('/login', [App\Http\Controllers\API\AuthController::class, 'login'])->middleware('guest');

Route::get('/register', function () {
    return Inertia::render('Register', [
        'plans' => SubscriptionPlan::all(),
        'currencySymbol' => \DB::table('platform_settings')->first()?->currency_symbol ?? '$',
    ]);
})->middleware('guest')->name('register');

Route::post('/register', function (\Illuminate\Http\Request $request) {
    $request->validate([
        'restaurant_name' => 'required|string|max:255',
        'name' => 'required|string|max:255',
        'email' => 'required|email|unique:users',
        'password' => 'required|min:8',
        'plan_id' => 'required|exists:subscription_plans,id',
    ]);

    // Create Restaurant
    $restaurant = \App\Models\Restaurant::create([
        'name' => $request->restaurant_name,
        'currency' => 'USD',
        'currency_symbol' => '$',
        'tax_percentage' => 0,
    ]);

    // Create User (Role 2 = Restaurant Admin)
    $user = \App\Models\User::create([
        'name' => $request->name,
        'email' => $request->email,
        'password' => \Hash::make($request->password),
        'role_id' => 2,
        'restaurant_id' => $restaurant->id,
    ]);

    // Create Trial Subscription
    \App\Models\Subscription::create([
        'restaurant_id' => $restaurant->id,
        'subscription_plan_id' => $request->plan_id,
        'starts_at' => now(),
        'ends_at' => now()->addDays(14), // 14-day free trial
        'status' => 'active',
    ]);

    auth()->login($user);

    return redirect('/dashboard');
})->middleware('guest');

Route::get('/admin/login', function () {
    return Inertia::render('SuperAdmin/Login');
})->middleware('guest')->name('admin.login');

Route::post('/admin/login', [App\Http\Controllers\API\AuthController::class, 'adminLogin'])->middleware('guest');

Route::middleware('auth')->group(function () {
    Route::get('/dashboard', [\App\Http\Controllers\DashboardController::class, 'index'])->name('dashboard');

    Route::get('/pos', [\App\Http\Controllers\PosController::class, 'index']);
    Route::post('/pos/checkout', [\App\Http\Controllers\PosController::class, 'checkout']);
    Route::post('/pos/draft', [\App\Http\Controllers\PosController::class, 'saveDraft']);

    Route::resource('tables', \App\Http\Controllers\TableController::class)->except(['create', 'show', 'edit']);
    
    Route::get('/settings/profile', [\App\Http\Controllers\RestaurantProfileController::class, 'edit'])->name('profile.edit');
    Route::post('/settings/profile', [\App\Http\Controllers\RestaurantProfileController::class, 'update'])->name('profile.update');
    Route::post('/settings/password', [\App\Http\Controllers\RestaurantProfileController::class, 'changePassword'])->name('profile.password');

    Route::resource('staff', \App\Http\Controllers\StaffController::class)->except(['create', 'show', 'edit']);

    Route::get('/kitchen', [\App\Http\Controllers\KitchenController::class, 'index'])->name('kitchen.index');
    Route::get('/kitchen/live-orders', [\App\Http\Controllers\KitchenController::class, 'liveOrders'])->name('kitchen.liveOrders');
    Route::post('/kitchen/{order}/status', [\App\Http\Controllers\KitchenController::class, 'updateStatus'])->name('kitchen.updateStatus');
    Route::post('/kitchen/{order}/confirm-update', [\App\Http\Controllers\KitchenController::class, 'confirmUpdate'])->name('kitchen.confirmUpdate');

    Route::get('/orders', [\App\Http\Controllers\OrderController::class, 'index'])->name('orders.index');
    Route::put('/orders/{order}', [\App\Http\Controllers\OrderController::class, 'update'])->name('orders.update');
    Route::post('/orders/{order}/payment-status', [\App\Http\Controllers\OrderController::class, 'updatePaymentStatus'])->name('orders.updatePaymentStatus');

    Route::get('/web-orders', [\App\Http\Controllers\WebOrderController::class, 'index'])->name('web-orders.index');
    Route::post('/web-orders/{order}/status', [\App\Http\Controllers\WebOrderController::class, 'updateStatus'])->name('web-orders.updateStatus');
    Route::post('/orders/{order}/status', [\App\Http\Controllers\OrderController::class, 'updateStatus'])->name('orders.updateStatus');
    Route::get('/orders/{order}/receipt', [\App\Http\Controllers\OrderController::class, 'printReceipt'])->name('orders.printReceipt');
    Route::get('/orders/{order}/kot', [\App\Http\Controllers\OrderController::class, 'printKOT'])->name('orders.printKOT');
    Route::get('/orders/{order}/both', [\App\Http\Controllers\OrderController::class, 'printBoth'])->name('orders.printBoth');

    // Web Storefront Orders Portal
    Route::get('/web-orders', [\App\Http\Controllers\WebOrderController::class, 'index'])->name('web-orders.index');
    Route::post('/web-orders/{order}/status', [\App\Http\Controllers\WebOrderController::class, 'updateStatus'])->name('web-orders.updateStatus');

    // Menu Management
    Route::get('/menu', [\App\Http\Controllers\MenuController::class, 'index'])->name('menu.index');
    Route::post('/menu/category', [\App\Http\Controllers\MenuController::class, 'storeCategory'])->name('menu.category.store');
    Route::delete('/menu/category/{category}', [\App\Http\Controllers\MenuController::class, 'destroyCategory'])->name('menu.category.destroy');
    Route::post('/menu/item', [\App\Http\Controllers\MenuController::class, 'storeItem'])->name('menu.item.store');
    Route::post('/menu/item/{menuItem}', [\App\Http\Controllers\MenuController::class, 'updateItem'])->name('menu.item.update');
    Route::delete('/menu/item/{menuItem}', [\App\Http\Controllers\MenuController::class, 'destroyItem'])->name('menu.item.destroy');

    // AI 3D Menu Studio
    Route::get('/menu/3d-studio', [\App\Http\Controllers\ThreedStudioController::class, 'index'])->name('menu.3d-studio');
    Route::post('/menu/3d-studio/generate', [\App\Http\Controllers\ThreedStudioController::class, 'generate3dModel'])->name('menu.3d-studio.generate');
    Route::delete('/menu/3d-studio/{menuItem}', [\App\Http\Controllers\ThreedStudioController::class, 'destroy3dModel'])->name('menu.3d-studio.destroy');

    // Expenses
    Route::get('/expenses', [\App\Http\Controllers\ExpenseController::class, 'index']);
    Route::post('/expenses', [\App\Http\Controllers\ExpenseController::class, 'store']);
    Route::put('/expenses/{expense}', [\App\Http\Controllers\ExpenseController::class, 'update']);
    Route::delete('/expenses/{expense}', [\App\Http\Controllers\ExpenseController::class, 'destroy']);

    // Reports
    Route::get('/reports', [\App\Http\Controllers\ReportController::class, 'index']);

    // Inventory & Procurement
    Route::get('/inventory', [\App\Http\Controllers\InventoryController::class, 'index']);
    Route::post('/inventory', [\App\Http\Controllers\InventoryController::class, 'store']);
    Route::put('/inventory/{inventory}', [\App\Http\Controllers\InventoryController::class, 'update']);
    Route::delete('/inventory/{inventory}', [\App\Http\Controllers\InventoryController::class, 'destroy']);
    Route::post('/inventory/{inventory}/restock', [\App\Http\Controllers\InventoryController::class, 'restock']);

    // Website Builder Module
    Route::get('/website-builder', [\App\Http\Controllers\WebsiteBuilderController::class, 'index']);
    Route::post('/website-builder/settings', [\App\Http\Controllers\WebsiteBuilderController::class, 'updateSettings']);
    Route::post('/website-builder/regenerate-key', [\App\Http\Controllers\WebsiteBuilderController::class, 'regenerateApiKey']);
    Route::post('/website-builder/toggle-active', [\App\Http\Controllers\WebsiteBuilderController::class, 'toggleActive']);
    Route::post('/website-builder/content', [\App\Http\Controllers\WebsiteBuilderController::class, 'storeContent']);
    Route::post('/website-builder/content/{id}', [\App\Http\Controllers\WebsiteBuilderController::class, 'updateContent']);
    Route::delete('/website-builder/content/{id}', [\App\Http\Controllers\WebsiteBuilderController::class, 'destroyContent']);

    // Super Admin Routes (SaaS Portal)
    Route::prefix('admin')->group(function () {
        Route::get('/dashboard', function () {
            $totalTenants = Restaurant::count();
            $activeRestaurants = Subscription::where('status', 'active')
                ->distinct('restaurant_id')
                ->count('restaurant_id');
            $totalMRR = Subscription::where('status', 'active')
                ->where('is_trial', false)
                ->join('subscription_plans', 'subscriptions.subscription_plan_id', '=', 'subscription_plans.id')
                ->sum('subscription_plans.price');

            $settings = \DB::table('platform_settings')->first() ?? (object) [
                'currency' => 'USD',
                'currency_symbol' => '$',
            ];

            $expiringSubscriptions = Subscription::where('status', 'active')
                ->whereBetween('ends_at', [now(), now()->addDays(30)])
                ->count();

            // Monthly revenue for last 6 months (chart - excludes trial subscriptions)
            $monthlyRevenue = Subscription::where('status', 'active')
                ->where('is_trial', false)
                ->join('subscription_plans', 'subscriptions.subscription_plan_id', '=', 'subscription_plans.id')
                ->selectRaw('DATE_FORMAT(starts_at, "%b") as month, SUM(subscription_plans.price) as revenue')
                ->groupBy('month')
                ->orderByRaw('MIN(starts_at)')
                ->limit(6)
                ->pluck('revenue', 'month')
                ->toArray();

            $chartData = collect(['Jan','Feb','Mar','Apr','May','Jun'])
                ->map(fn($m) => ['name' => $m, 'revenue' => $monthlyRevenue[$m] ?? 0])
                ->toArray();

            $recentSignups = Restaurant::with('subscription.plan')
                ->latest()
                ->take(5)
                ->get()
                ->map(function ($r) {
                    return [
                        'name' => $r->name,
                        'plan' => $r->subscription?->plan?->name ?? 'N/A',
                        'status' => $r->subscription?->status ? ucfirst($r->subscription->status) : 'No Subscription',
                        'time' => $r->created_at->diffForHumans(),
                    ];
                });

            return Inertia::render('SuperAdmin/Dashboard', [
                'stats' => [
                    'mrr' => number_format($totalMRR, 2),
                    'activeRestaurants' => $activeRestaurants,
                    'totalTenants' => $totalTenants,
                    'expiringSubscriptions' => $expiringSubscriptions,
                ],
                'currencySymbol' => $settings->currency_symbol,
                'chartData' => $chartData,
                'recentSignups' => $recentSignups,
            ]);
        });
        
        Route::get('/restaurants', [\App\Http\Controllers\SuperAdmin\RestaurantController::class, 'index']);
        Route::post('/restaurants', [\App\Http\Controllers\SuperAdmin\RestaurantController::class, 'store']);
        Route::put('/restaurants/{restaurant}', [\App\Http\Controllers\SuperAdmin\RestaurantController::class, 'update']);
        Route::delete('/restaurants/{restaurant}', [\App\Http\Controllers\SuperAdmin\RestaurantController::class, 'destroy']);
        Route::post('/restaurants/{restaurant}/clean-data', [\App\Http\Controllers\SuperAdmin\RestaurantController::class, 'cleanData']);

        Route::get('/subscriptions', [\App\Http\Controllers\SuperAdmin\SubscriptionController::class, 'index'])->name('admin.subscriptions.index');
        Route::post('/subscriptions/{subscription}/renew', [\App\Http\Controllers\SuperAdmin\SubscriptionController::class, 'renew'])->name('admin.subscriptions.renew');
        Route::post('/subscriptions/{subscription}/extend', [\App\Http\Controllers\SuperAdmin\SubscriptionController::class, 'extend'])->name('admin.subscriptions.extend');
        Route::post('/subscriptions/{subscription}/mark-paid', [\App\Http\Controllers\SuperAdmin\SubscriptionController::class, 'markPaid'])->name('admin.subscriptions.markPaid');
        Route::get('/subscriptions/{subscription}/invoice', [\App\Http\Controllers\SuperAdmin\SubscriptionController::class, 'invoice'])->name('admin.subscriptions.invoice');
        Route::post('/subscriptions/{subscription}/cancel', [\App\Http\Controllers\SuperAdmin\SubscriptionController::class, 'cancel'])->name('admin.subscriptions.cancel');
        
        Route::get('/plans', [\App\Http\Controllers\SuperAdmin\PlanController::class, 'index']);
        Route::post('/plans', [\App\Http\Controllers\SuperAdmin\PlanController::class, 'store']);
        Route::put('/plans/{plan}', [\App\Http\Controllers\SuperAdmin\PlanController::class, 'update']);
        Route::delete('/plans/{plan}', [\App\Http\Controllers\SuperAdmin\PlanController::class, 'destroy']);

        Route::get('/expenses', [\App\Http\Controllers\SuperAdmin\ExpenseController::class, 'index'])->name('admin.expenses.index');
        Route::post('/expenses', [\App\Http\Controllers\SuperAdmin\ExpenseController::class, 'store']);
        Route::put('/expenses/{expense}', [\App\Http\Controllers\SuperAdmin\ExpenseController::class, 'update']);
        Route::delete('/expenses/{expense}', [\App\Http\Controllers\SuperAdmin\ExpenseController::class, 'destroy']);

        Route::get('/reports', [\App\Http\Controllers\SuperAdmin\ReportController::class, 'index'])->name('admin.reports.index');

        // Payment Verifications Portal
        Route::get('/payment-verifications', [\App\Http\Controllers\SuperAdmin\PaymentVerificationController::class, 'index']);
        Route::post('/payment-verifications/{paymentProof}/approve', [\App\Http\Controllers\SuperAdmin\PaymentVerificationController::class, 'approve']);
        Route::post('/payment-verifications/{paymentProof}/reject', [\App\Http\Controllers\SuperAdmin\PaymentVerificationController::class, 'reject']);

        // Super Admin Settings
        Route::get('/settings', function () {
            $settings = \DB::table('platform_settings')->first() ?? (object)[
                'currency' => 'USD',
                'currency_symbol' => '$',
            ];

            return Inertia::render('SuperAdmin/Settings', [
                'auth' => ['user' => auth()->user()],
                'settings' => $settings,
            ]);
        });

        Route::post('/settings/profile', function (\Illuminate\Http\Request $request) {
            $user = auth()->user();
            $request->validate([
                'name' => 'required|string|max:255',
                'email' => 'required|email|max:255|unique:users,email,' . $user->id,
            ]);
            $user->update([
                'name' => $request->name,
                'email' => $request->email,
            ]);
            return back()->with('success', 'Profile & email updated successfully');
        });

        Route::post('/settings/password', function (\Illuminate\Http\Request $request) {
            $request->validate([
                'current_password' => 'required',
                'password' => 'required|confirmed|min:8',
            ]);

            if (!\Hash::check($request->current_password, auth()->user()->password)) {
                return back()->withErrors(['current_password' => 'Current password is incorrect']);
            }

            auth()->user()->update(['password' => \Hash::make($request->password)]);
            return back()->with('success', 'Password updated successfully');
        });

        Route::post('/settings/currency', function (\Illuminate\Http\Request $request) {
            $request->validate([
                'currency' => 'required|string|max:10',
                'currency_symbol' => 'required|string|max:5',
            ]);

            \DB::table('platform_settings')->updateOrInsert(
                ['id' => 1],
                [
                    'currency' => $request->currency,
                    'currency_symbol' => $request->currency_symbol,
                    'updated_at' => now(),
                    'created_at' => now(),
                ]
            );

            return back()->with('success', 'Currency settings saved');
        });

        Route::post('/settings/bank', function (\Illuminate\Http\Request $request) {
            $request->validate([
                'bank_name' => 'nullable|string|max:255',
                'bank_account_number' => 'nullable|string|max:255',
                'bank_account_name' => 'nullable|string|max:255',
                'bank_instructions' => 'nullable|string|max:2000',
                'saas_whatsapp_number' => 'nullable|string|max:50',
            ]);

            \DB::table('platform_settings')->updateOrInsert(
                ['id' => 1],
                [
                    'bank_name' => $request->bank_name,
                    'bank_account_number' => $request->bank_account_number,
                    'bank_account_name' => $request->bank_account_name,
                    'bank_instructions' => $request->bank_instructions,
                    'saas_whatsapp_number' => $request->saas_whatsapp_number,
                    'updated_at' => now(),
                    'created_at' => now(),
                ]
            );

            return back()->with('success', 'Bank Account & WhatsApp Settings saved successfully!');
        });

        Route::post('/settings/smtp', function (\Illuminate\Http\Request $request) {
            $request->validate([
                'mail_host' => 'required|string',
                'mail_port' => 'required|integer',
                'mail_username' => 'required|string',
                'mail_password' => 'nullable|string',
                'mail_encryption' => 'nullable|string',
                'mail_from_address' => 'required|email',
                'mail_from_name' => 'required|string',
            ]);

            \DB::table('platform_settings')->updateOrInsert(
                ['id' => 1],
                [
                    'mail_mailer' => 'smtp',
                    'mail_host' => trim($request->mail_host),
                    'mail_port' => (int)$request->mail_port,
                    'mail_username' => trim($request->mail_username),
                    'mail_password' => $request->mail_password ?? '',
                    'mail_encryption' => trim($request->mail_encryption ?? 'tls'),
                    'mail_from_address' => trim($request->mail_from_address),
                    'mail_from_name' => trim($request->mail_from_name),
                    'updated_at' => now(),
                    'created_at' => now(),
                ]
            );

            return back()->with('success', 'SMTP Mail Server settings saved successfully!');
        });

        Route::post('/settings/test-smtp', function (\Illuminate\Http\Request $request) {
            $request->validate(['test_email' => 'required|email']);
            
            \App\Helpers\MailConfigHelper::applySettings();

            try {
                \Illuminate\Support\Facades\Mail::raw('Hello! This is a test email sent from DineDesk POS SaaS Admin Portal to verify your SMTP server configuration.', function ($message) use ($request) {
                    $message->to($request->test_email)
                            ->subject('DineDesk POS - SMTP Test Email');
                });

                return back()->with('success', 'Test email sent successfully to ' . $request->test_email);
            } catch (\Throwable $e) {
                return back()->with('error', 'SMTP Test Failed: ' . $e->getMessage());
            }
        });

        Route::post('/settings/app-release', function (\Illuminate\Http\Request $request) {
            $request->validate([
                'offline_app_version' => 'required|string|max:50',
                'offline_app_release_notes' => 'nullable|string|max:5000',
                'offline_app_windows_url' => 'nullable|string|max:500',
                'offline_app_android_url' => 'nullable|string|max:500',
                'exe_file' => 'nullable|file|max:204800',
                'apk_file' => 'nullable|file|max:204800',
            ]);

            $publicDownloads = public_path('downloads');
            $storageDownloads = storage_path('app/public/downloads');

            if (!file_exists($publicDownloads)) {
                @mkdir($publicDownloads, 0775, true);
            }
            if (!file_exists($storageDownloads)) {
                @mkdir($storageDownloads, 0775, true);
            }

            $windowsUrl = $request->offline_app_windows_url;
            if ($request->hasFile('exe_file')) {
                $file = $request->file('exe_file');
                $ext = strtolower($file->getClientOriginalExtension() ?: 'exe');
                $fileName = 'dinedesk-setup-' . time() . '.' . $ext;

                $file->move($publicDownloads, $fileName);

                // Copy to standard aliases in public and storage downloads
                @copy($publicDownloads . '/' . $fileName, $publicDownloads . '/dinedesk-setup.exe');
                @copy($publicDownloads . '/' . $fileName, $publicDownloads . '/DineDesk_Offline_Setup.exe');
                @copy($publicDownloads . '/' . $fileName, $storageDownloads . '/dinedesk-setup.exe');
                @copy($publicDownloads . '/' . $fileName, $storageDownloads . '/DineDesk_Offline_Setup.exe');
                @copy($publicDownloads . '/' . $fileName, $storageDownloads . '/' . $fileName);

                $windowsUrl = url('downloads/' . $fileName);
            }

            $androidUrl = $request->offline_app_android_url;
            if ($request->hasFile('apk_file')) {
                $file = $request->file('apk_file');
                $ext = strtolower($file->getClientOriginalExtension() ?: 'apk');
                $fileName = 'dinedesk-app-' . time() . '.' . $ext;

                $file->move($publicDownloads, $fileName);

                // Copy to standard aliases in public and storage downloads
                @copy($publicDownloads . '/' . $fileName, $publicDownloads . '/dinedesk-app.apk');
                @copy($publicDownloads . '/' . $fileName, $publicDownloads . '/DineDesk_POS.apk');
                @copy($publicDownloads . '/' . $fileName, $storageDownloads . '/dinedesk-app.apk');
                @copy($publicDownloads . '/' . $fileName, $storageDownloads . '/DineDesk_POS.apk');
                @copy($publicDownloads . '/' . $fileName, $storageDownloads . '/' . $fileName);

                $androidUrl = url('downloads/' . $fileName);
            }

            \DB::table('platform_settings')->updateOrInsert(
                ['id' => 1],
                [
                    'offline_app_version' => trim($request->offline_app_version),
                    'offline_app_release_notes' => $request->offline_app_release_notes,
                    'offline_app_windows_url' => $windowsUrl,
                    'offline_app_android_url' => $androidUrl,
                    'updated_at' => now(),
                    'created_at' => now(),
                ]
            );

            return back()->with('success', 'DineDesk Offline App Version & Release files saved successfully!');
        });

        Route::post('/settings/policies', function (\Illuminate\Http\Request $request) {
            $request->validate([
                'privacy_policy' => 'nullable|string',
                'terms_and_conditions' => 'nullable|string',
            ]);

            \DB::table('platform_settings')->updateOrInsert(
                ['id' => 1],
                [
                    'privacy_policy' => $request->privacy_policy,
                    'terms_and_conditions' => $request->terms_and_conditions,
                    'updated_at' => now(),
                    'created_at' => now(),
                ]
            );

            return back()->with('success', 'Privacy Policy and Terms & Conditions saved successfully!');
        });
    });

    // Restaurant Side Subscription Payment Proof Upload Route
    Route::post('/subscription/upload-proof', [\App\Http\Controllers\TenantSubscriptionPaymentController::class, 'store']);

    Route::post('/logout', function (\Illuminate\Http\Request $request) {
        auth()->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        return redirect('/login');
    });
});

// Forgot Password & OTP Routes (Public Guest)
Route::post('/forgot-password/send-otp', [\App\Http\Controllers\Auth\ForgotPasswordController::class, 'sendOtp']);
Route::post('/forgot-password/verify-otp', [\App\Http\Controllers\Auth\ForgotPasswordController::class, 'verifyOtp']);
Route::post('/forgot-password/reset-password', [\App\Http\Controllers\Auth\ForgotPasswordController::class, 'resetPassword']);

