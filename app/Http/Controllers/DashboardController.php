<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\MenuItem;
use Inertia\Inertia;
use Illuminate\Support\Carbon;

class DashboardController extends Controller
{
    public function index()
    {
        if (auth()->user()->role_id === 1) {
            return redirect('/admin/dashboard');
        }

        // Smart redirects for staff members who don't have dashboard access
        if (auth()->user()->role_id === 4) { // Waiter
            return redirect('/pos');
        }
        if (auth()->user()->role_id === 5) { // Kitchen
            return redirect('/kitchen');
        }
        if (auth()->user()->role_id === 6) { // Delivery
            return redirect('/orders');
        }

        $restaurantId = auth()->user()->restaurant_id;
        $restaurant = auth()->user()->restaurant;

        // Today's business day metrics based on operating hours
        $businessDate = $restaurant->getBusinessDate();
        $openStr = $restaurant->opening_time ?? '11:00';
        $closeStr = $restaurant->closing_time ?? '04:00';

        try {
            $openDt = Carbon::parse($openStr);
            $openH = $openDt->hour;
            $openM = $openDt->minute;
        } catch (\Throwable $e) {
            $openH = 11;
            $openM = 0;
        }

        try {
            $closeDt = Carbon::parse($closeStr);
            $closeH = $closeDt->hour;
            $closeM = $closeDt->minute;
        } catch (\Throwable $e) {
            $closeH = 4;
            $closeM = 0;
        }

        $shiftStart = $businessDate->copy()->setTime($openH, $openM, 0);
        $shiftEnd = $businessDate->copy()->addDay()->setTime($openH, $openM, 0)->subSecond();

        $todaysOrders = Order::where('restaurant_id', $restaurantId)
            ->whereBetween('created_at', [$shiftStart, $shiftEnd])
            ->where('status', '!=', 'cancelled')
            ->get();

        $totalRevenue = $todaysOrders->sum('total');
        $totalOrders = $todaysOrders->count();
        $activeOrders = Order::where('restaurant_id', $restaurantId)
            ->whereIn('status', ['pending', 'preparing'])
            ->count();
            
        // Low stock items
        $lowStockItems = MenuItem::where('restaurant_id', $restaurantId)
            ->where('stock_quantity', '<=', 10)
            ->count();

        // Calculate real 7-day Sales Revenue chart data using business operating day windows
        $salesChartData = [];
        for ($i = 6; $i >= 0; $i--) {
            $bDate = $businessDate->copy()->subDays($i);

            $dayStart = $bDate->copy()->setTime($openH, $openM, 0);
            $dayEnd = $bDate->copy()->addDay()->setTime($openH, $openM, 0)->subSecond();

            $daySales = Order::where('restaurant_id', $restaurantId)
                ->whereBetween('created_at', [$dayStart, $dayEnd])
                ->where('status', '!=', 'cancelled')
                ->sum('total');

            $salesChartData[] = [
                'name' => $bDate->format('D'), // Day label (e.g. Mon, Tue)
                'sales' => (float) round($daySales, 2),
                'date' => $bDate->format('M d')
            ];
        }

        // Recent Orders
        $recentOrders = Order::with('table')
            ->where('restaurant_id', $restaurantId)
            ->orderBy('created_at', 'desc')
            ->take(5)
            ->get()
            ->map(function ($order) {
                return [
                    'id' => $order->id,
                    'table' => $order->table ? 'Table ' . $order->table->table_number : 'Takeaway',
                    'total' => $order->total,
                    'status' => $order->status,
                    'time' => $order->created_at->diffForHumans()
                ];
            });

        return Inertia::render('Dashboard', [
            'stats' => [
                'revenue' => $totalRevenue,
                'orders' => $totalOrders,
                'active' => $activeOrders,
                'lowStock' => $lowStockItems
            ],
            'salesChartData' => $salesChartData,
            'recentOrders' => $recentOrders,
            'currency' => $restaurant->currency_symbol ?? '$'
        ]);
    }
}
