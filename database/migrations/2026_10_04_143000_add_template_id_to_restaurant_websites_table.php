<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('restaurant_websites', function (Blueprint $table) {
            if (!Schema::hasColumn('restaurant_websites', 'template_id')) {
                $table->string('template_id')->default('modern')->after('is_active');
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('restaurant_websites', function (Blueprint $table) {
            if (Schema::hasColumn('restaurant_websites', 'template_id')) {
                $table->dropColumn('template_id');
            }
        });
    }
};
