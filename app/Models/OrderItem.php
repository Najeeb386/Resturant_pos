<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class OrderItem extends Model
{
    protected $fillable = ['order_id', 'menu_item_id', 'quantity', 'is_new', 'price', 'cost_price', 'notes'];

    protected $casts = [
        'quantity' => 'integer',
        'is_new' => 'boolean',
        'price' => 'decimal:2',
        'cost_price' => 'decimal:2',
    ];

    public function order()
    {
        return $this->belongsTo(Order::class);
    }

    public function menuItem()
    {
        return $this->belongsTo(MenuItem::class);
    }

    /**
     * Get the variant name or item notes for receipt & KOT printing.
     */
    public function getVariantNameAttribute()
    {
        if (!empty($this->notes)) {
            return $this->notes;
        }

        if ($this->relationLoaded('menuItem') && $this->menuItem) {
            if ($this->menuItem->relationLoaded('variants') && $this->menuItem->variants && $this->menuItem->variants->count() > 0) {
                $matched = $this->menuItem->variants->firstWhere('price', (float)$this->price);
                if ($matched) {
                    return $matched->name;
                }
            }
        }

        return null;
    }
}
