<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class RestaurantWebsite extends Model
{
    use HasFactory;

    protected $fillable = [
        'restaurant_id',
        'subdomain_slug',
        'api_key',
        'is_active',
        'template_id',
        'hero_title',
        'hero_subtitle',
        'about_us',
        'phone',
        'email',
        'address',
        'business_hours',
        'primary_color',
        'secondary_color',
        'logo_url',
        'banner_url',
        'social_links',
        'delivery_enabled',
        'pickup_enabled',
        'delivery_fee',
        'min_order_amount',
        'custom_domain',
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'delivery_enabled' => 'boolean',
        'pickup_enabled' => 'boolean',
        'social_links' => 'array',
        'delivery_fee' => 'decimal:2',
        'min_order_amount' => 'decimal:2',
    ];

    public function restaurant()
    {
        return $this->belongsTo(Restaurant::class);
    }

    public function contents()
    {
        return $this->hasMany(WebsiteContent::class, 'restaurant_id', 'restaurant_id');
    }

    /**
     * Generate a unique 64-character API key for website authentication.
     */
    public static function generateApiKey(): string
    {
        return 'dk_web_' . Str::random(56);
    }
}
