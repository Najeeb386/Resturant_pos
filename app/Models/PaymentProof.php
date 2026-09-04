<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class PaymentProof extends Model
{
    use HasFactory;

    protected $fillable = [
        'restaurant_id',
        'subscription_plan_id',
        'months',
        'total_amount',
        'proof_image',
        'status',
        'notes',
        'submitted_at',
        'actioned_at',
    ];

    protected $casts = [
        'months' => 'integer',
        'total_amount' => 'decimal:2',
        'submitted_at' => 'datetime',
        'actioned_at' => 'datetime',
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
