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
        Schema::table('subscriptions', function (Blueprint $table) {
            $table->string('payment_status')->default('paid')->after('is_trial'); // paid, unpaid, partial
            $table->decimal('amount_due', 10, 2)->default(0)->after('payment_status');
            $table->decimal('amount_paid', 10, 2)->default(0)->after('amount_due');
            $table->date('payment_due_date')->nullable()->after('amount_paid');
            $table->timestamp('last_payment_at')->nullable()->after('payment_due_date');
            $table->string('payment_method')->nullable()->after('last_payment_at');
            $table->text('payment_notes')->nullable()->after('payment_method');
            $table->integer('last_billed_months')->default(1)->after('payment_notes');
            $table->string('invoice_number')->nullable()->after('last_billed_months');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('subscriptions', function (Blueprint $table) {
            $table->dropColumn([
                'payment_status',
                'amount_due',
                'amount_paid',
                'payment_due_date',
                'last_payment_at',
                'payment_method',
                'payment_notes',
                'last_billed_months',
                'invoice_number',
            ]);
        });
    }
};
