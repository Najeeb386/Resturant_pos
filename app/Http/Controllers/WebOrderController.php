<?php

namespace App\Http\Controllers;

use App\Models\Order;
use Illuminate\Http\Request;
use Inertia\Inertia;

class WebOrderController extends Controller
{
    /**
     * Display all online web store orders for the active restaurant.
     */
    public function index(Request $request)
    {
        $restaurant = auth()->user()->restaurant;

        if (!$restaurant) {
            abort(403, 'No restaurant assigned.');
        }

        $orders = Order::where('restaurant_id', $restaurant->id)
            ->where(function ($q) {
                $q->whereIn('order_type', ['delivery', 'takeaway'])
                  ->orWhere('notes', 'LIKE', '%[Online Web Order]%');
            })
            ->with(['orderItems.menuItem'])
            ->orderBy('id', 'desc')
            ->paginate(20);

        return Inertia::render('Orders/WebOrders', [
            'orders' => $orders,
            'restaurant' => [
                'id' => $restaurant->id,
                'name' => $restaurant->name,
                'currency_symbol' => $restaurant->currency_symbol ?? 'Rs',
                'has_website_builder' => $restaurant->hasWebsiteBuilder(),
            ]
        ]);
    }

    /**
     * Update status & payment status for web store orders.
     */
    public function updateStatus(Request $request, Order $order)
    {
        $restaurant = auth()->user()->restaurant;

        if ($order->restaurant_id !== $restaurant->id) {
            abort(403);
        }

        $request->validate([
            'status' => 'nullable|string|in:pending,kot_fired,preparing,dispatched,completed,delivered,cancelled',
            'payment_status' => 'nullable|string|in:unpaid,paid,paid_pending_verification,failed',
        ]);

        $data = [];
        if ($request->filled('status')) {
            $data['status'] = $request->status;
        }
        if ($request->filled('payment_status')) {
            $data['payment_status'] = $request->payment_status;
        }
        $data['is_updated'] = true;

        $order->update($data);

        return redirect()->back()->with('message', "Order #{$order->order_number} status updated successfully.");
    }
}
