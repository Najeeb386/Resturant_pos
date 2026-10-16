<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\MenuCategory;
use App\Models\MenuItem;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Restaurant;
use App\Models\RestaurantWebsite;
use App\Models\User;
use App\Models\WebsiteContent;
use Illuminate\Http\Request;

class WebStoreApiController extends Controller
{
    /**
     * Helper to resolve website by subdomain slug or API Key.
     */
    private function resolveWebsite(Request $request, string $slug)
    {
        $apiKey = $request->header('X-DineDesk-API-Key') ?: $request->query('api_key');

        if ($apiKey) {
            $website = RestaurantWebsite::where('api_key', $apiKey)->where('is_active', true)->first();
            if ($website) {
                return $website;
            }
        }

        return RestaurantWebsite::where(function ($q) use ($slug) {
            $q->where('subdomain_slug', $slug)
              ->orWhere('custom_domain', $slug);
        })->where('is_active', true)->first();
    }

    /**
     * GET /api/v1/store/{slug}/config
     * Returns restaurant website configuration, branding, contact info, and active sliders.
     */
    public function getConfig(Request $request, string $slug)
    {
        $website = $this->resolveWebsite($request, $slug);

        if (!$website) {
            return response()->json([
                'success' => false,
                'message' => 'Restaurant store website not found or disabled.',
            ], 404);
        }

        $restaurant = Restaurant::find($website->restaurant_id);

        if (!$restaurant || !$restaurant->hasWebsiteBuilder()) {
            return response()->json([
                'success' => false,
                'message' => 'Online web ordering is not active for this restaurant.',
            ], 403);
        }

        $contents = WebsiteContent::where('restaurant_id', $restaurant->id)
            ->where('is_active', true)
            ->orderBy('sort_order')
            ->get();

        return response()->json([
            'success' => true,
            'data' => [
                'restaurant' => [
                    'id' => $restaurant->id,
                    'name' => $restaurant->name,
                    'phone' => $website->phone ?: $restaurant->phone,
                    'email' => $website->email ?: $restaurant->email,
                    'address' => $website->address ?: $restaurant->address,
                    'currency_symbol' => $restaurant->currency_symbol ?? 'Rs',
                    'tax_percentage' => (float)($restaurant->tax_percentage ?? 0),
                    'logo_url' => $website->logo_url ?: asset($restaurant->logo ?: 'images/logo.png'),
                    'banner_url' => $website->banner_url,
                ],
                'website' => [
                    'subdomain_slug' => $website->subdomain_slug,
                    'hero_title' => $website->hero_title,
                    'hero_subtitle' => $website->hero_subtitle,
                    'about_us' => $website->about_us,
                    'business_hours' => $website->business_hours,
                    'primary_color' => $website->primary_color,
                    'secondary_color' => $website->secondary_color,
                    'social_links' => $website->social_links,
                    'delivery_enabled' => $website->delivery_enabled,
                    'pickup_enabled' => $website->pickup_enabled,
                    'delivery_fee' => (float)$website->delivery_fee,
                    'min_order_amount' => (float)$website->min_order_amount,
                ],
                'sliders' => $contents->where('type', 'slider')->values(),
                'banners' => $contents->where('type', 'banner')->values(),
                'offers' => $contents->where('type', 'offer')->values(),
            ]
        ]);
    }

    /**
     * GET /api/v1/store/{slug}/menu
     * Returns dynamic menu categories, available menu items, variants, and stock.
     */
    public function getMenu(Request $request, string $slug)
    {
        $website = $this->resolveWebsite($request, $slug);

        if (!$website) {
            return response()->json(['success' => false, 'message' => 'Store website not found.'], 404);
        }

        $categories = MenuCategory::where('restaurant_id', $website->restaurant_id)
            ->with(['menuItems' => function ($q) {
                $q->where('available', true)
                  ->where(function ($sub) {
                      $sub->whereNull('stock_quantity')
                          ->orWhere('stock_quantity', '>', 0);
                  });
            }])
            ->get();

        return response()->json([
            'success' => true,
            'categories' => $categories,
        ]);
    }

    /**
     * GET /api/v1/store/{slug}/offers
     * Returns active offers & promotional campaigns.
     */
    public function getOffers(Request $request, string $slug)
    {
        $website = $this->resolveWebsite($request, $slug);

        if (!$website) {
            return response()->json(['success' => false, 'message' => 'Store website not found.'], 404);
        }

        $offers = WebsiteContent::where('restaurant_id', $website->restaurant_id)
            ->where('type', 'offer')
            ->where('is_active', true)
            ->orderBy('sort_order')
            ->get();

        return response()->json([
            'success' => true,
            'offers' => $offers,
        ]);
    }

    /**
     * POST /api/v1/store/{slug}/orders
     * Submit customer online web order directly into DineDesk ecosystem.
     */
    public function createOrder(Request $request, string $slug)
    {
        $website = $this->resolveWebsite($request, $slug);

        if (!$website) {
            return response()->json(['success' => false, 'message' => 'Store website not found or inactive.'], 404);
        }

        $restaurant = Restaurant::find($website->restaurant_id);
        if (!$restaurant || !$restaurant->hasWebsiteBuilder()) {
            return response()->json(['success' => false, 'message' => 'Online web ordering is not active.'], 403);
        }

        $request->validate([
            'order_type' => 'required|in:delivery,takeaway',
            'customer_name' => 'required|string|max:255',
            'customer_phone' => 'required|string|max:50',
            'delivery_address' => 'required_if:order_type,delivery|nullable|string|max:500',
            'payment_method' => 'nullable|string|max:50',
            'transaction_reference' => 'nullable|string|max:255',
            'payment_proof' => 'nullable',
            'notes' => 'nullable|string|max:500',
            'items' => 'required|array|min:1',
            'items.*.menu_item_id' => 'required|exists:menu_items,id',
            'items.*.quantity' => 'required|integer|min:1',
            'items.*.unit_price' => 'required|numeric|min:0',
            'items.*.variant_name' => 'nullable|string',
            'items.*.notes' => 'nullable|string',
        ]);

        if ($request->order_type === 'delivery' && !$website->delivery_enabled) {
            return response()->json(['success' => false, 'message' => 'Delivery orders are currently disabled for this restaurant.'], 422);
        }

        if ($request->order_type === 'takeaway' && !$website->pickup_enabled) {
            return response()->json(['success' => false, 'message' => 'Pickup orders are currently disabled for this restaurant.'], 422);
        }

        $proofPath = null;
        if ($request->hasFile('payment_proof')) {
            $proofPath = $request->file('payment_proof')->store("restaurants/{$restaurant->id}/payment_proofs", 'public');
        } elseif (is_string($request->payment_proof)) {
            $proofPath = $request->payment_proof;
        }

        $subtotal = 0;
        foreach ($request->items as $item) {
            $subtotal += ($item['unit_price'] * $item['quantity']);
        }

        if ($website->min_order_amount > 0 && $subtotal < $website->min_order_amount) {
            return response()->json([
                'success' => false,
                'message' => 'Minimum order amount is ' . ($restaurant->currency_symbol ?? 'Rs') . ' ' . number_format($website->min_order_amount, 2),
            ], 422);
        }

        $deliveryFee = ($request->order_type === 'delivery') ? (float)$website->delivery_fee : 0.00;
        $taxPercentage = (float)($restaurant->tax_percentage ?? 0);
        $taxAmount = round(($subtotal * $taxPercentage) / 100, 2);
        $totalAmount = $subtotal + $taxAmount + $deliveryFee;

        // Generate next order number
        $maxOrderNum = Order::where('restaurant_id', $restaurant->id)->max('order_number');
        if (!$maxOrderNum) {
            $maxOrderNum = Order::where('restaurant_id', $restaurant->id)->count();
        }
        $nextOrderNum = $maxOrderNum + 1;

        $staffUserId = User::where('restaurant_id', $restaurant->id)->value('id');

        $order = Order::create([
            'restaurant_id' => $restaurant->id,
            'table_id' => null,
            'user_id' => $staffUserId,
            'order_type' => $request->order_type === 'delivery' ? 'delivery' : 'takeaway',
            'order_number' => $nextOrderNum,
            'customer_name' => trim($request->customer_name),
            'customer_phone' => trim($request->customer_phone),
            'delivery_address' => $request->delivery_address,
            'subtotal' => $subtotal,
            'tax' => $taxAmount,
            'delivery_fee' => $deliveryFee,
            'total' => $totalAmount,
            'status' => 'pending',
            'payment_status' => $request->payment_method && strtolower($request->payment_method) !== 'cod' && strtolower($request->payment_method) !== 'cash' ? 'paid_pending_verification' : 'unpaid',
            'payment_method' => $request->payment_method ?: 'cash',
            'payment_proof' => $proofPath,
            'transaction_reference' => $request->transaction_reference,
            'notes' => $request->notes ? ('[Online Web Order] ' . $request->notes) : '[Online Web Order]',
            'is_updated' => true,
            'synced' => false,
        ]);

        $createdItems = [];
        foreach ($request->items as $item) {
            $menuItem = MenuItem::find($item['menu_item_id']);

            $orderItem = OrderItem::create([
                'order_id' => $order->id,
                'menu_item_id' => $item['menu_item_id'],
                'quantity' => $item['quantity'],
                'is_new' => true,
                'price' => $item['unit_price'],
                'cost_price' => $menuItem ? $menuItem->cost_price : 0,
                'notes' => $item['notes'] ?? ($item['variant_name'] ?? null),
            ]);

            if ($menuItem && $menuItem->stock_quantity > 0) {
                $decrementAmount = min($item['quantity'], $menuItem->stock_quantity);
                $menuItem->decrement('stock_quantity', $decrementAmount);
            }

            $createdItems[] = [
                'name' => $menuItem ? $menuItem->name : 'Item',
                'quantity' => $item['quantity'],
                'price' => $item['unit_price'],
                'variant' => $item['variant_name'] ?? null,
            ];
        }

        return response()->json([
            'success' => true,
            'message' => 'Online order placed successfully!',
            'order' => [
                'id' => $order->id,
                'order_number' => $order->order_number,
                'order_type' => $order->order_type,
                'customer_name' => $order->customer_name,
                'customer_phone' => $order->customer_phone,
                'delivery_address' => $order->delivery_address,
                'subtotal' => (float)$order->subtotal,
                'tax' => (float)$order->tax,
                'delivery_fee' => (float)$order->delivery_fee,
                'total' => (float)$order->total,
                'status' => $order->status,
                'created_at' => $order->created_at->format('h:i A, d M Y'),
                'items' => $createdItems,
            ]
        ], 201);
    }
}
