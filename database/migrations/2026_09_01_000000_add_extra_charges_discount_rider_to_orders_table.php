<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('orders', function (Blueprint $table) {
            if (!Schema::hasColumn('orders', 'extra_charges')) {
                $table->decimal('extra_charges', 10, 2)->default(0.00)->after('delivery_fee');
            }
            if (!Schema::hasColumn('orders', 'discount_type')) {
                $table->string('discount_type', 20)->default('fixed')->after('discount');
            }
            if (!Schema::hasColumn('orders', 'discount_amount')) {
                $table->decimal('discount_amount', 10, 2)->default(0.00)->after('discount_type');
            }
            if (!Schema::hasColumn('orders', 'rider_name')) {
                $table->string('rider_name')->nullable()->after('delivery_address');
            }
        });
    }

    public function down(): void
    {
        Schema::table('orders', function (Blueprint $table) {
            $table->dropColumn(['extra_charges', 'discount_type', 'discount_amount', 'rider_name']);
        });
    }
};
