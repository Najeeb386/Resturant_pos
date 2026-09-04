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
        // 1. Add bank and WhatsApp settings to platform_settings table
        Schema::table('platform_settings', function (Blueprint $table) {
            if (!Schema::hasColumn('platform_settings', 'bank_name')) {
                $table->string('bank_name')->nullable()->after('currency_symbol');
            }
            if (!Schema::hasColumn('platform_settings', 'bank_account_number')) {
                $table->string('bank_account_number')->nullable()->after('bank_name');
            }
            if (!Schema::hasColumn('platform_settings', 'bank_account_name')) {
                $table->string('bank_account_name')->nullable()->after('bank_account_number');
            }
            if (!Schema::hasColumn('platform_settings', 'bank_instructions')) {
                $table->text('bank_instructions')->nullable()->after('bank_account_name');
            }
            if (!Schema::hasColumn('platform_settings', 'saas_whatsapp_number')) {
                $table->string('saas_whatsapp_number')->nullable()->after('bank_instructions');
            }
        });

        // 2. Create payment_proofs table
        if (!Schema::hasTable('payment_proofs')) {
            Schema::create('payment_proofs', function (Blueprint $table) {
                $table->id();
                $table->foreignId('restaurant_id')->constrained()->cascadeOnDelete();
                $table->foreignId('subscription_plan_id')->nullable()->constrained('subscription_plans')->nullOnDelete();
                $table->integer('months')->default(1);
                $table->decimal('total_amount', 10, 2)->default(0.00);
                $table->string('proof_image');
                $table->string('status')->default('pending'); // pending, approved, rejected
                $table->text('notes')->nullable();
                $table->timestamp('submitted_at')->useCurrent();
                $table->timestamp('actioned_at')->nullable();
                $table->timestamps();
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('payment_proofs');

        Schema::table('platform_settings', function (Blueprint $table) {
            $table->dropColumn([
                'bank_name',
                'bank_account_number',
                'bank_account_name',
                'bank_instructions',
                'saas_whatsapp_number',
            ]);
        });
    }
};
