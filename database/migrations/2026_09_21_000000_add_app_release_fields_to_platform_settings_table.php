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
            if (!Schema::hasColumn('platform_settings', 'offline_app_version')) {
                $table->string('offline_app_version')->default('1.0.0')->after('currency_symbol');
            }
            if (!Schema::hasColumn('platform_settings', 'offline_app_release_notes')) {
                $table->text('offline_app_release_notes')->nullable()->after('offline_app_version');
            }
            if (!Schema::hasColumn('platform_settings', 'offline_app_windows_url')) {
                $table->string('offline_app_windows_url')->nullable()->after('offline_app_release_notes');
            }
            if (!Schema::hasColumn('platform_settings', 'offline_app_android_url')) {
                $table->string('offline_app_android_url')->nullable()->after('offline_app_windows_url');
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('platform_settings', function (Blueprint $table) {
            $columns = ['offline_app_version', 'offline_app_release_notes', 'offline_app_windows_url', 'offline_app_android_url'];
            foreach ($columns as $col) {
                if (Schema::hasColumn('platform_settings', $col)) {
                    $table->dropColumn($col);
                }
            }
        });
    }
};
