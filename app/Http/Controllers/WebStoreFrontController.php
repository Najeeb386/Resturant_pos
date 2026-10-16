<?php

namespace App\Http\Controllers;

use App\Models\MenuCategory;
use App\Models\Restaurant;
use App\Models\RestaurantWebsite;
use App\Models\WebsiteContent;
use Illuminate\Http\Request;
use Inertia\Inertia;

class WebStoreFrontController extends Controller
{
    /**
     * Serve the public multi-tenant storefront page for a specific restaurant slug.
     */
    public function showStore($slug)
    {
        $website = RestaurantWebsite::where(function ($q) use ($slug) {
            $q->where('subdomain_slug', $slug)
              ->orWhere('custom_domain', $slug);
        })->where('is_active', true)->firstOrFail();

        $restaurant = Restaurant::findOrFail($website->restaurant_id);

        if (!$restaurant->hasWebsiteBuilder()) {
            return response()->make('Online Web Ordering is currently unavailable for this restaurant.', 403);
        }

        $categories = MenuCategory::where('restaurant_id', $restaurant->id)
            ->with(['menuItems' => function ($q) {
                $q->where('available', true)
                  ->where(function ($sub) {
                      $sub->whereNull('stock_quantity')
                          ->orWhere('stock_quantity', '>', 0);
                  });
            }])
            ->get();

        $contents = WebsiteContent::where('restaurant_id', $restaurant->id)
            ->where('is_active', true)
            ->orderBy('sort_order')
            ->get();

        return Inertia::render('WebStore/Store', [
            'restaurant' => [
                'id' => $restaurant->id,
                'name' => $restaurant->name,
                'phone' => $website->phone ?: $restaurant->phone,
                'email' => $website->email ?: $restaurant->email,
                'address' => $website->address ?: $restaurant->address,
                'currency_symbol' => $restaurant->currency_symbol ?? 'Rs',
                'tax_percentage' => (float)($restaurant->tax_percentage ?? 0),
                'logo_url' => $website->logo_url ?: asset($restaurant->logo ?: 'images/logo.png'),
                'banner_url' => $website->banner_url,
                'payment_methods' => $restaurant->payment_methods,
                'web_payment_details' => $restaurant->web_payment_details,
            ],
            'website' => [
                'subdomain_slug' => $website->subdomain_slug,
                'hero_title' => $website->hero_title ?: ('Welcome to ' . $restaurant->name),
                'hero_subtitle' => $website->hero_subtitle ?: 'Order fresh, delicious food directly online.',
                'about_us' => $website->about_us,
                'business_hours' => $website->business_hours ?: '11:00 AM - 11:00 PM',
                'primary_color' => $website->primary_color ?: '#f97316',
                'secondary_color' => $website->secondary_color ?: '#0b1c30',
                'social_links' => $website->social_links,
                'delivery_enabled' => (bool)$website->delivery_enabled,
                'pickup_enabled' => (bool)$website->pickup_enabled,
                'delivery_fee' => (float)$website->delivery_fee,
                'min_order_amount' => (float)$website->min_order_amount,
            ],
            'sliders' => $contents->where('type', 'slider')->values(),
            'banners' => $contents->where('type', 'banner')->values(),
            'offers' => $contents->where('type', 'offer')->values(),
            'categories' => $categories,
        ]);
    }
}
