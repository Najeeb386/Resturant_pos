<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    use \App\Traits\BelongsToRestaurant;

    protected $fillable = [
        'order_number', 'restaurant_id', 'table_id', 'user_id', 'order_type', 'customer_name', 
        'customer_phone', 'delivery_address', 'delivery_fee', 'extra_charges', 
        'discount', 'discount_type', 'discount_amount', 'rider_name', 
        'payment_method', 'payment_proof', 'transaction_reference', 'payment_status', 'status', 'is_updated', 'subtotal', 'tax', 'total', 'notes'
    ];

    protected $casts = [
        'is_updated' => 'boolean',
        'subtotal' => 'decimal:2',
        'tax' => 'decimal:2',
        'discount' => 'decimal:2',
        'discount_amount' => 'decimal:2',
        'extra_charges' => 'decimal:2',
        'delivery_fee' => 'decimal:2',
        'total' => 'decimal:2',
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function table()
    {
        return $this->belongsTo(Table::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function orderItems()
    {
        return $this->hasMany(OrderItem::class);
    }
}
