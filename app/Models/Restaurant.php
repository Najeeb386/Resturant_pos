<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Restaurant extends Model
{
    protected $fillable = [
        'name', 'address', 'phone', 'email', 'gst_number', 'currency', 
        'currency_symbol', 'tax_percentage', 'primary_color', 'logo', 'receipt_header', 
        'receipt_footer', 'kitchen_bypass', 'payment_methods', 'web_payment_details', 'kot_settings',
        'opening_time', 'closing_time', 'opening_cash'
    ];

    protected $casts = [
        'kot_settings' => 'array',
        'web_payment_details' => 'array',
        'kitchen_bypass' => 'boolean',
        'tax_percentage' => 'decimal:2',
        'opening_cash' => 'decimal:2',
    ];

    public function users()
    {
        return $this->hasMany(User::class);
    }

    public function tables()
    {
        return $this->hasMany(Table::class);
    }

    public function menuCategories()
    {
        return $this->hasMany(MenuCategory::class);
    }

    public function menuItems()
    {
        return $this->hasMany(MenuItem::class);
    }

    public function orders()
    {
        return $this->hasMany(Order::class);
    }

    public function dayClosings()
    {
        return $this->hasMany(DayClosing::class);
    }

    public function inventory()
    {
        return $this->hasMany(Inventory::class);
    }

    public function subscription()
    {
        return $this->hasOne(Subscription::class);
    }

    public function website()
    {
        return $this->hasOne(RestaurantWebsite::class);
    }

    public function websiteContents()
    {
        return $this->hasMany(WebsiteContent::class);
    }

    public function hasWebsiteBuilder(): bool
    {
        $subscription = $this->subscription()->with('plan')->first();
        if (!$subscription) {
            return true; // Default fallback if no subscription record
        }
        if ($subscription->status !== 'active') {
            return false;
        }

        $plan = $subscription->plan;
        if (!$plan) {
            return false;
        }

        return (bool)($plan->has_website_builder || $plan->hasFeature('website_builder') || $plan->hasFeature('web_plan'));
    }

    public function getBusinessDate($timestamp = null): \Illuminate\Support\Carbon
    {
        $time = $timestamp ? \Illuminate\Support\Carbon::parse($timestamp) : \Illuminate\Support\Carbon::now();
        
        $openStr = $this->opening_time ?? '11:00';
        $closeStr = $this->closing_time ?? '04:00';

        try {
            $openDt = \Illuminate\Support\Carbon::parse($openStr);
            $openHour = $openDt->hour;
            $openMin = $openDt->minute;
        } catch (\Throwable $e) {
            $openHour = 11;
            $openMin = 0;
        }

        try {
            $closeDt = \Illuminate\Support\Carbon::parse($closeStr);
            $closeHour = $closeDt->hour;
            $closeMin = $closeDt->minute;
        } catch (\Throwable $e) {
            $closeHour = 4;
            $closeMin = 0;
        }

        // Any timestamp before today's opening time belongs to the previous day's operational shift.
        // Once the store's opening time arrives, it switches to the new business date.
        if ($time->hour < $openHour || ($time->hour == $openHour && $time->minute < $openMin)) {
            return $time->copy()->subDay()->startOfDay();
        }

        return $time->copy()->startOfDay();
    }

    public function hasFeature(string $feature): bool
    {
        $subscription = $this->subscription()->with('plan')->first();
        if (!$subscription) {
            return true; // Default fallback if no subscription record
        }
        if ($subscription->status !== 'active') {
            return false;
        }
        
        $plan = $subscription->plan;
        return $plan ? $plan->hasFeature($feature) : false;
    }
}
