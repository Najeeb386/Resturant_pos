<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('restaurants', function (Blueprint $table) {
            if (!Schema::hasColumn('restaurants', 'opening_time')) {
                $table->string('opening_time')->nullable()->default('11:00');
            }
            if (!Schema::hasColumn('restaurants', 'closing_time')) {
                $table->string('closing_time')->nullable()->default('04:00');
            }
            if (!Schema::hasColumn('restaurants', 'opening_cash')) {
                $table->decimal('opening_cash', 10, 2)->default(0.00);
            }
        });

        if (!Schema::hasTable('day_closings')) {
            Schema::create('day_closings', function (Blueprint $table) {
                $table->id();
                $table->foreignId('restaurant_id')->constrained('restaurants')->onDelete('cascade');
                $table->foreignId('user_id')->nullable()->constrained('users')->onDelete('set null');
                $table->date('business_date');
                $table->timestamp('opened_at')->nullable();
                $table->timestamp('closed_at')->nullable();
                $table->decimal('opening_cash', 10, 2)->default(0.00);
                $table->decimal('expected_cash', 10, 2)->default(0.00);
                $table->decimal('actual_cash', 10, 2)->default(0.00);
                $table->decimal('cash_difference', 10, 2)->default(0.00);
                $table->decimal('total_sales', 10, 2)->default(0.00);
                $table->decimal('cash_sales', 10, 2)->default(0.00);
                $table->decimal('card_sales', 10, 2)->default(0.00);
                $table->decimal('online_sales', 10, 2)->default(0.00);
                $table->decimal('total_expenses', 10, 2)->default(0.00);
                $table->text('notes')->nullable();
                $table->string('status')->default('closed');
                $table->timestamps();
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('day_closings');

        Schema::table('restaurants', function (Blueprint $table) {
            if (Schema::hasColumn('restaurants', 'opening_time')) {
                $table->dropColumn('opening_time');
            }
            if (Schema::hasColumn('restaurants', 'closing_time')) {
                $table->dropColumn('closing_time');
            }
            if (Schema::hasColumn('restaurants', 'opening_cash')) {
                $table->dropColumn('opening_cash');
            }
        });
    }
};
