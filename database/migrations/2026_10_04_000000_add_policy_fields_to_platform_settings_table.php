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
        Schema::table('platform_settings', function (Blueprint $table) {
            if (!Schema::hasColumn('platform_settings', 'privacy_policy')) {
                $table->longText('privacy_policy')->nullable();
            }
            if (!Schema::hasColumn('platform_settings', 'terms_and_conditions')) {
                $table->longText('terms_and_conditions')->nullable();
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('platform_settings', function (Blueprint $table) {
            if (Schema::hasColumn('platform_settings', 'privacy_policy')) {
                $table->dropColumn('privacy_policy');
            }
            if (Schema::hasColumn('platform_settings', 'terms_and_conditions')) {
                $table->dropColumn('terms_and_conditions');
            }
        });
    }
};
