<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;
use App\Models\Order;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (!Schema::hasColumn('orders', 'order_number')) {
            Schema::table('orders', function (Blueprint $table) {
                $table->unsignedBigInteger('order_number')->nullable()->after('id');
            });
        }

        // Backfill existing orders with sequential numbers 1, 2, 3... per restaurant
        try {
            $restaurantIds = DB::table('orders')->distinct()->pluck('restaurant_id');
            foreach ($restaurantIds as $rId) {
                if (!$rId) continue;
                $orders = Order::where('restaurant_id', $rId)->orderBy('id', 'asc')->get();
                $num = 1;
                foreach ($orders as $o) {
                    if (!$o->order_number) {
                        $o->update(['order_number' => $num]);
                    } else {
                        $num = max($num, $o->order_number);
                    }
                    $num++;
                }
            }
        } catch (\Exception $e) {
            \Log::error('Order number backfill error: ' . $e->getMessage());
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        if (Schema::hasColumn('orders', 'order_number')) {
            Schema::table('orders', function (Blueprint $table) {
                $table->dropColumn('order_number');
            });
        }
    }
};
