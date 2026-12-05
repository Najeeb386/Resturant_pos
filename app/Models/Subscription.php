<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Subscription extends Model
{
    use HasFactory;

    protected $fillable = [
        'restaurant_id',
        'subscription_plan_id',
        'status',
        'is_trial',
        'starts_at',
        'ends_at',
        'payment_status',
        'amount_due',
        'amount_paid',
        'payment_due_date',
        'last_payment_at',
        'payment_method',
        'payment_notes',
        'last_billed_months',
        'invoice_number',
    ];

    protected $casts = [
        'is_trial' => 'boolean',
        'starts_at' => 'datetime',
        'ends_at' => 'datetime',
        'payment_due_date' => 'date',
        'last_payment_at' => 'datetime',
        'amount_due' => 'decimal:2',
        'amount_paid' => 'decimal:2',
        'last_billed_months' => 'integer',
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function plan()
    {
        return $this->belongsTo(SubscriptionPlan::class, 'subscription_plan_id');
    }
}
