<?php

namespace App\Http\Controllers\SuperAdmin;

use App\Http\Controllers\Controller;
use App\Models\Restaurant;
use App\Models\Subscription;
use App\Models\SubscriptionPlan;
use App\Models\User;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Expense;
use App\Models\MenuItem;
use App\Models\MenuCategory;
use App\Models\Inventory;
use App\Models\Table;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Inertia\Inertia;

class RestaurantController extends Controller
{
    public function index()
    {
        $restaurants = Restaurant::with('subscription.plan')->get();
        $plans = SubscriptionPlan::all();
        
        return Inertia::render('SuperAdmin/Restaurants', [
            'tenants' => $restaurants,
            'plans' => $plans
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'restaurant_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'nullable|string',
            'plan_id' => 'required|exists:subscription_plans,id',
            'duration_months' => 'required|integer|min:1',
            'is_trial' => 'nullable|boolean',
        ]);

        \DB::transaction(function () use ($validated, $request) {
            // 1. Create Restaurant
            $restaurant = Restaurant::create([
                'name' => $validated['restaurant_name'],
                'email' => $validated['email'],
                'phone' => $validated['phone'] ?? null,
                'address' => 'N/A',
            ]);

            // 2. Create Owner User
            $user = User::create([
                'name' => 'Owner',
                'email' => $validated['email'],
                'password' => Hash::make('password'),
                'role_id' => 2, // 2 = Restaurant Owner
                'restaurant_id' => $restaurant->id,
            ]);

            // 3. Create Subscription
            $plan = SubscriptionPlan::find($validated['plan_id']);
            Subscription::create([
                'restaurant_id' => $restaurant->id,
                'subscription_plan_id' => $plan->id,
                'status' => 'active',
                'is_trial' => $request->boolean('is_trial'),
                'starts_at' => now(),
                'ends_at' => now()->addMonths((int)$validated['duration_months']),
            ]);
        });

        return back()->with('success', 'Tenant registered successfully');
    }

    public function update(Request $request, Restaurant $restaurant)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:restaurants,email,' . $restaurant->id,
            'phone' => 'nullable|string',
            'plan_id' => 'nullable|exists:subscription_plans,id',
            'status' => 'nullable|string|in:active,expired,cancelled,no_sub',
            'is_trial' => 'nullable|boolean',
        ]);

        $restaurant->update([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'phone' => $validated['phone'] ?? null,
        ]);

        if (!empty($validated['plan_id'])) {
            $sub = Subscription::where('restaurant_id', $restaurant->id)->first();
            $isTrial = $request->has('is_trial') ? $request->boolean('is_trial') : ($sub ? $sub->is_trial : false);

            if ($sub) {
                $sub->update([
                    'subscription_plan_id' => $validated['plan_id'],
                    'status' => $validated['status'] ?? $sub->status,
                    'is_trial' => $isTrial,
                ]);
            } else {
                Subscription::create([
                    'restaurant_id' => $restaurant->id,
                    'subscription_plan_id' => $validated['plan_id'],
                    'status' => $validated['status'] ?? 'active',
                    'is_trial' => $isTrial,
                    'starts_at' => now(),
                    'ends_at' => now()->addMonth(),
                ]);
            }
        }

        return back()->with('success', 'Restaurant updated successfully');
    }

    public function destroy(Restaurant $restaurant)
    {
        \DB::transaction(function () use ($restaurant) {
            Subscription::where('restaurant_id', $restaurant->id)->delete();
            User::where('restaurant_id', $restaurant->id)->delete();
            $restaurant->delete();
        });

        return back()->with('success', 'Restaurant deleted successfully');
    }

    /**
     * Clean specific module data for a tenant while preserving users, settings & logo.
     */
    public function cleanData(Request $request, Restaurant $restaurant)
    {
        $request->validate([
            'clean_orders' => 'nullable|boolean',
            'clean_reports' => 'nullable|boolean',
            'clean_menu' => 'nullable|boolean',
            'clean_inventory' => 'nullable|boolean',
            'clean_tables' => 'nullable|boolean',
        ]);

        $cleanOrders = $request->boolean('clean_orders');
        $cleanReports = $request->boolean('clean_reports');
        $cleanMenu = $request->boolean('clean_menu');
        $cleanInventory = $request->boolean('clean_inventory');
        $cleanTables = $request->boolean('clean_tables');

        \DB::transaction(function () use ($restaurant, $cleanOrders, $cleanReports, $cleanMenu, $cleanInventory, $cleanTables) {
            // 1. Clean Orders & Order Items
            if ($cleanOrders) {
                $orderIds = Order::where('restaurant_id', $restaurant->id)->pluck('id');
                if ($orderIds->isNotEmpty()) {
                    OrderItem::whereIn('order_id', $orderIds)->delete();
                    Order::where('restaurant_id', $restaurant->id)->delete();
                }
            }

            // 2. Clean Expenses / Reports
            if ($cleanReports) {
                Expense::where('restaurant_id', $restaurant->id)->delete();
            }

            // 3. Clean Menu & Menu Images
            if ($cleanMenu) {
                $menuItems = MenuItem::where('restaurant_id', $restaurant->id)->get();
                $menuItemIds = $menuItems->pluck('id');

                // Delete physical image & 3d model files from disk
                foreach ($menuItems as $item) {
                    if (!empty($item->image)) {
                        Storage::disk('public')->delete($item->image);
                    }
                    if (!empty($item->model_3d)) {
                        Storage::disk('public')->delete($item->model_3d);
                    }
                }
                
                // Delete menu storage directory for this restaurant if present
                Storage::disk('public')->deleteDirectory("restaurants/{$restaurant->id}/menu");

                if ($menuItemIds->isNotEmpty()) {
                    \DB::table('menu_item_ingredients')->whereIn('menu_item_id', $menuItemIds)->delete();
                    \DB::table('deal_items')->whereIn('deal_id', $menuItemIds)->orWhereIn('menu_item_id', $menuItemIds)->delete();
                    \DB::table('menu_item_variants')->whereIn('menu_item_id', $menuItemIds)->delete();
                    MenuItem::where('restaurant_id', $restaurant->id)->delete();
                }

                MenuCategory::where('restaurant_id', $restaurant->id)->delete();
            }

            // 4. Clean Inventory
            if ($cleanInventory) {
                $inventoryIds = Inventory::where('restaurant_id', $restaurant->id)->pluck('id');
                if ($inventoryIds->isNotEmpty()) {
                    \DB::table('menu_item_ingredients')->whereIn('inventory_id', $inventoryIds)->delete();
                    Inventory::where('restaurant_id', $restaurant->id)->delete();
                }
            }

            // 5. Clean Tables
            if ($cleanTables) {
                Table::where('restaurant_id', $restaurant->id)->delete();
            }
        });

        // NOT TOUCHED: User accounts, Restaurant entity, Currency settings, Tax settings, Address, and Restaurant Logo!
        return back()->with('success', "Data cleaned successfully for restaurant '{$restaurant->name}'");
    }
}
