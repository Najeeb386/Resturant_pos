<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\MenuCategory;
use App\Models\MenuItem;
use App\Models\Table;
use App\Models\Inventory;
use App\Models\Expense;
use App\Models\Order;
use App\Models\OrderItem;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;

class MobileSyncController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required',
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json(['message' => 'Invalid credentials'], 401);
        }

        if ($user->role_id === 1) {
            return response()->json(['message' => 'Super Admins must use the Admin Portal.'], 403);
        }

        $token = $user->createToken('DineDeskMobileToken')->plainTextToken;

        return response()->json([
            'success' => true,
            'token' => $token,
            'user' => $user->load('restaurant'),
        ]);
    }

    public function bootstrap(Request $request)
    {
        $user = $request->user();
        $restaurant = $user->restaurant;
        $restaurantId = $user->restaurant_id;

        $categories = MenuCategory::where('restaurant_id', $restaurantId)->get();
        $menuItems = MenuItem::with(['category', 'ingredients', 'variants'])
            ->where('restaurant_id', $restaurantId)
            ->get();
        $tables = Table::where('restaurant_id', $restaurantId)->get();
        $inventory = Inventory::where('restaurant_id', $restaurantId)->get();
        $expenses = Expense::where('restaurant_id', $restaurantId)->latest()->limit(50)->get();
        $orders = Order::with(['orderItems.menuItem', 'table'])
            ->where('restaurant_id', $restaurantId)
            ->latest()
            ->limit(50)
            ->get();

        // Get tenant active subscription plan & enabled features
        $subscription = $restaurant ? $restaurant->subscription()->with('plan')->first() : null;
        $features = [];
        $status = 'active';
        $isSuperAdmin = ($user->role_id === 1 || $user->role_id === '1');

        if ($isSuperAdmin) {
            $features = ['pos_billing', 'tables', 'kitchen', 'orders', 'menu', 'inventory', 'expenses', 'reports', 'staff', '3d_studio', 'ai_3d_scanner', 'qr_ordering'];
        } else if ($subscription && $subscription->plan) {
            $status = $subscription->status;
            $features = $subscription->plan->features ?? [];
        } else {
            // Default unlock all features if no subscription record assigned yet
            $features = ['pos_billing', 'tables', 'kitchen', 'orders', 'menu', 'inventory', 'expenses', 'reports', 'staff', '3d_studio', 'ai_3d_scanner', 'qr_ordering'];
        }

        return response()->json([
            'success' => true,
            'restaurant' => $restaurant,
            'tenant_subscription' => [
                'status' => $status,
                'isSuperAdmin' => $isSuperAdmin,
                'features' => $features,
            ],
            'categories' => $categories,
            'menu_items' => $menuItems,
            'tables' => $tables,
            'inventory' => $inventory,
            'expenses' => $expenses,
            'orders' => $orders,
        ]);
    }

    public function syncOrders(Request $request)
    {
        $user = $request->user();
        $restaurantId = $user->restaurant_id;
        $offlineOrders = $request->input('orders', []);

        $syncedResults = [];

        DB::beginTransaction();
        try {
            foreach ($offlineOrders as $offlineOrder) {
                $localId = $offlineOrder['local_id'] ?? null;
                $serverId = $offlineOrder['server_id'] ?? $offlineOrder['id'] ?? null;
                $tableId = $offlineOrder['table_id'] ?? null;

                $existingOrder = null;
                if ($serverId) {
                    $existingOrder = Order::where('restaurant_id', $restaurantId)->find($serverId);
                }

                // If not found by server_id, check if there is an active unpaid open order for this table_id
                if (!$existingOrder && $tableId) {
                    $existingOrder = Order::where('restaurant_id', $restaurantId)
                        ->where('table_id', $tableId)
                        ->where('payment_status', 'unpaid')
                        ->whereIn('status', ['pending', 'preparing', 'draft'])
                        ->first();
                }

                // If not found, check by local_id in notes tag
                if (!$existingOrder && $localId) {
                    $existingOrder = Order::where('restaurant_id', $restaurantId)
                        ->where('notes', 'LIKE', "%[LOCAL_ID:{$localId}]%")
                        ->first();
                }

                if ($existingOrder) {
                    $subtotal = $offlineOrder['subtotal'] ?? $existingOrder->subtotal;
                    $tax = $offlineOrder['tax'] ?? $existingOrder->tax;
                    $total = $offlineOrder['total'] ?? $existingOrder->total;

                    $existingOrder->update([
                        'subtotal' => $subtotal,
                        'tax' => $tax,
                        'delivery_fee' => $offlineOrder['delivery_fee'] ?? $existingOrder->delivery_fee,
                        'extra_charges' => $offlineOrder['extra_charges'] ?? $existingOrder->extra_charges,
                        'discount' => $offlineOrder['discount'] ?? $existingOrder->discount,
                        'discount_type' => $offlineOrder['discount_type'] ?? $existingOrder->discount_type,
                        'discount_amount' => $offlineOrder['discount_amount'] ?? $existingOrder->discount_amount,
                        'total' => $total,
                        'status' => $offlineOrder['status'] ?? $existingOrder->status,
                        'payment_status' => $offlineOrder['payment_status'] ?? $existingOrder->payment_status,
                        'rider_name' => $offlineOrder['rider_name'] ?? $existingOrder->rider_name,
                        'is_updated' => true,
                    ]);

                    if (isset($offlineOrder['items']) && is_array($offlineOrder['items'])) {
                        $existingItemIds = $existingOrder->orderItems->pluck('menu_item_id')->toArray();
                        $existingOrder->orderItems()->delete();

                        foreach ($offlineOrder['items'] as $item) {
                            $menuItemId = $item['menu_item_id'] ?? $item['id'];
                            $qty = $item['quantity'] ?? $item['qty'] ?? 1;
                            $price = $item['price'] ?? 0;
                            $isNewItem = !in_array($menuItemId, $existingItemIds) || ($item['is_new'] ?? false);

                            OrderItem::create([
                                'order_id' => $existingOrder->id,
                                'menu_item_id' => $menuItemId,
                                'quantity' => $qty,
                                'price' => $price,
                                'is_new' => $isNewItem,
                                'notes' => $item['name'] ?? null,
                            ]);
                        }
                    }

                    $syncedResults[] = [
                        'local_id' => $localId,
                        'server_id' => $existingOrder->id,
                        'created_at' => $existingOrder->created_at,
                    ];
                    continue;
                }

                $notes = trim(($offlineOrder['notes'] ?? '') . ($localId ? " [LOCAL_ID:{$localId}]" : ''));

                $order = Order::create([
                    'restaurant_id' => $restaurantId,
                    'user_id' => $user->id,
                    'table_id' => $offlineOrder['table_id'] ?? null,
                    'order_type' => $offlineOrder['order_type'] ?? 'takeaway',
                    'customer_name' => $offlineOrder['customer_name'] ?? 'Walk-in',
                    'customer_phone' => $offlineOrder['customer_phone'] ?? null,
                    'delivery_address' => $offlineOrder['delivery_address'] ?? null,
                    'rider_name' => $offlineOrder['rider_name'] ?? null,
                    'subtotal' => $offlineOrder['subtotal'] ?? 0,
                    'tax' => $offlineOrder['tax'] ?? 0,
                    'delivery_fee' => $offlineOrder['delivery_fee'] ?? 0,
                    'extra_charges' => $offlineOrder['extra_charges'] ?? 0,
                    'discount' => $offlineOrder['discount'] ?? $offlineOrder['discount_amount'] ?? 0,
                    'discount_type' => $offlineOrder['discount_type'] ?? 'fixed',
                    'discount_amount' => $offlineOrder['discount_amount'] ?? $offlineOrder['discount'] ?? 0,
                    'total' => $offlineOrder['total'] ?? 0,
                    'payment_method' => $offlineOrder['payment_method'] ?? 'Cash',
                    'payment_status' => $offlineOrder['payment_status'] ?? 'paid',
                    'status' => $offlineOrder['status'] ?? ($restaurant->kitchen_bypass ? 'completed' : 'pending'),
                    'notes' => $notes,
                ]);

                if (isset($offlineOrder['items']) && is_array($offlineOrder['items'])) {
                    foreach ($offlineOrder['items'] as $item) {
                        $menuItemId = $item['menu_item_id'] ?? $item['id'];
                        $qty = $item['quantity'] ?? $item['qty'] ?? 1;
                        $price = $item['price'] ?? 0;

                        OrderItem::create([
                            'order_id' => $order->id,
                            'menu_item_id' => $menuItemId,
                            'quantity' => $qty,
                            'price' => $price,
                            'notes' => $item['name'] ?? null,
                        ]);

                        // Deduct stock if tracked
                        $menuItem = MenuItem::find($menuItemId);
                        if ($menuItem && $menuItem->stock_quantity !== null) {
                            $menuItem->decrement('stock_quantity', $qty);
                        }
                    }
                }

                $syncedResults[] = [
                    'local_id' => $offlineOrder['local_id'] ?? null,
                    'server_id' => $order->id,
                    'created_at' => $order->created_at,
                ];
            }

            DB::commit();

            return response()->json([
                'success' => true,
                'message' => 'Offline orders synced successfully.',
                'synced' => $syncedResults,
            ]);
        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Sync failed: ' . $e->getMessage(),
            ], 500);
        }
    }

    public function updateOrderStatus(Request $request, $id)
    {
        $user = $request->user();
        $order = Order::where('restaurant_id', $user->restaurant_id)->findOrFail($id);

        $status = $request->input('status');
        $paymentStatus = $request->input('payment_status');

        $updateData = [];
        if ($status) $updateData['status'] = $status;
        if ($paymentStatus) $updateData['payment_status'] = $paymentStatus;

        if (!empty($updateData)) {
            $order->update($updateData);
        }

        return response()->json([
            'success' => true,
            'message' => 'Order status updated successfully.',
            'order' => $order,
        ]);
    }

    public function confirmOrderUpdate(Request $request, $id)
    {
        $user = $request->user();
        $order = Order::where('restaurant_id', $user->restaurant_id)->findOrFail($id);

        $order->update(['is_updated' => false]);
        $order->orderItems()->update(['is_new' => false]);

        return response()->json([
            'success' => true,
            'message' => 'Order update confirmed successfully.',
            'order' => $order->fresh(['orderItems.menuItem']),
        ]);
    }

    public function createTable(Request $request)
    {
        $request->validate([
            'table_number' => 'required|string',
            'capacity' => 'nullable|integer|min:1',
        ]);

        $user = $request->user();
        $table = \App\Models\Table::create([
            'restaurant_id' => $user->restaurant_id,
            'table_number' => $request->table_number,
            'capacity' => $request->capacity ?? 4,
            'status' => 'available',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Table created successfully.',
            'table' => $table,
        ]);
    }

    public function updateTable(Request $request, $id)
    {
        $user = $request->user();
        $table = \App\Models\Table::where('restaurant_id', $user->restaurant_id)->findOrFail($id);

        $request->validate([
            'table_number' => 'nullable|string',
            'capacity' => 'nullable|integer|min:1',
            'status' => 'nullable|string|in:available,occupied,reserved',
        ]);

        $updateData = [];
        if ($request->has('table_number')) $updateData['table_number'] = $request->table_number;
        if ($request->has('capacity')) $updateData['capacity'] = $request->capacity;
        if ($request->has('status')) $updateData['status'] = $request->status;

        if (!empty($updateData)) {
            $table->update($updateData);
        }

        return response()->json([
            'success' => true,
            'message' => 'Table updated successfully.',
            'table' => $table,
        ]);
    }

    public function deleteTable(Request $request, $id)
    {
        $user = $request->user();
        $table = \App\Models\Table::where('restaurant_id', $user->restaurant_id)->findOrFail($id);
        $table->delete();

        return response()->json([
            'success' => true,
            'message' => 'Table deleted successfully.',
        ]);
    }

    public function saveMenuItem(Request $request)
    {
        $user = $request->user();
        $restaurantId = $user->restaurant_id;

        $request->validate([
            'id' => 'nullable',
            'name' => 'required|string',
            'category_id' => 'required|integer',
            'price' => 'required|numeric',
            'stock_quantity' => 'nullable|integer',
            'description' => 'nullable|string',
        ]);

        $item = null;
        if ($request->filled('id')) {
            $item = MenuItem::where('restaurant_id', $restaurantId)->find($request->id);
        }

        $data = [
            'restaurant_id' => $restaurantId,
            'category_id' => $request->category_id,
            'name' => $request->name,
            'price' => $request->price,
            'stock_quantity' => $request->input('stock_quantity', 50),
            'description' => $request->description,
            'available' => true,
        ];

        if ($request->hasFile('image')) {
            $data['image'] = $request->file('image')->store("restaurants/{$restaurantId}/menu", 'public');
        } else if ($request->filled('image_url')) {
            $data['image'] = $request->image_url;
        }

        if ($item) {
            $item->update($data);
        } else {
            $item = MenuItem::create($data);
        }

        return response()->json([
            'success' => true,
            'message' => 'Menu item saved successfully.',
            'menu_item' => $item->load(['category', 'variants']),
        ]);
    }

    public function updateSettings(Request $request)
    {
        $user = $request->user();
        $restaurant = $user->restaurant;

        if (!$restaurant) {
            return response()->json(['message' => 'Restaurant profile not found'], 404);
        }

        $request->validate([
            'name' => 'nullable|string',
            'phone' => 'nullable|string',
            'email' => 'nullable|email',
            'gst_number' => 'nullable|string',
            'address' => 'nullable|string',
            'currency' => 'nullable|string',
            'currency_symbol' => 'nullable|string',
            'tax_percentage' => 'nullable|numeric',
            'primary_color' => 'nullable|string',
            'payment_methods' => 'nullable',
            'kitchen_bypass' => 'nullable|boolean',
            'receipt_header' => 'nullable|string',
            'receipt_footer' => 'nullable|string',
        ]);

        $data = [];
        if ($request->has('name')) $data['name'] = $request->name;
        if ($request->has('phone')) $data['phone'] = $request->phone;
        if ($request->has('email')) $data['email'] = $request->email;
        if ($request->has('gst_number')) $data['gst_number'] = $request->gst_number;
        if ($request->has('address')) $data['address'] = $request->address;
        if ($request->has('currency')) $data['currency'] = $request->currency;
        if ($request->has('currency_symbol')) $data['currency_symbol'] = $request->currency_symbol;
        if ($request->has('tax_percentage')) $data['tax_percentage'] = $request->tax_percentage;
        if ($request->has('primary_color')) $data['primary_color'] = $request->primary_color;
        if ($request->has('payment_methods')) {
            $pm = $request->payment_methods;
            $data['payment_methods'] = is_array($pm) ? implode(',', $pm) : $pm;
        }
        if ($request->has('kitchen_bypass')) $data['kitchen_bypass'] = $request->kitchen_bypass;
        if ($request->has('receipt_header')) $data['receipt_header'] = $request->receipt_header;
        if ($request->has('receipt_footer')) $data['receipt_footer'] = $request->receipt_footer;

        if (!empty($data)) {
            $restaurant->update($data);
        }

        return response()->json([
            'success' => true,
            'message' => 'Restaurant settings updated successfully.',
            'restaurant' => $restaurant->fresh(),
        ]);
    }
}
