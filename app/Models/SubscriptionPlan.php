<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class SubscriptionPlan extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'price',
        'billing_cycle',
        'features',
        'max_users',
        'max_branches',
        'has_website_builder',
    ];

    protected $casts = [
        'features' => 'array',
        'price' => 'decimal:2',
        'has_website_builder' => 'boolean',
    ];

    public function hasFeature(string $feature): bool
    {
        if (empty($this->features) || !is_array($this->features)) {
            return false;
        }
        return in_array($feature, $this->features);
    }
}
