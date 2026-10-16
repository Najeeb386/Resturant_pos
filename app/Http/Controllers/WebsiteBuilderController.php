<?php

namespace App\Http\Controllers;

use App\Models\MenuCategory;
use App\Models\MenuItem;
use App\Models\Restaurant;
use App\Models\RestaurantWebsite;
use App\Models\WebsiteContent;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Inertia\Inertia;

class WebsiteBuilderController extends Controller
{
    /**
     * Display the Website Builder dashboard for the logged-in restaurant.
     */
    public function index()
    {
        $user = auth()->user();
        $restaurant = Restaurant::findOrFail($user->restaurant_id);

        $hasAccess = $restaurant->hasWebsiteBuilder();

        // Get or provision website configuration
        $website = RestaurantWebsite::where('restaurant_id', $restaurant->id)->first();
        if (!$website && $hasAccess) {
            $slug = Str::slug($restaurant->name) ?: ('restaurant-' . $restaurant->id);
            // Ensure unique slug
            $baseSlug = $slug;
            $count = 1;
            while (RestaurantWebsite::where('subdomain_slug', $slug)->exists()) {
                $slug = $baseSlug . '-' . $count++;
            }

            $website = RestaurantWebsite::create([
                'restaurant_id' => $restaurant->id,
                'subdomain_slug' => $slug,
                'api_key' => RestaurantWebsite::generateApiKey(),
                'is_active' => true,
                'hero_title' => 'Welcome to ' . $restaurant->name,
                'hero_subtitle' => 'Order fresh, delicious food directly to your doorstep or for pickup.',
                'about_us' => 'At ' . $restaurant->name . ', we prepare gourmet dishes with the finest locally sourced ingredients.',
                'phone' => $restaurant->phone,
                'email' => $restaurant->email,
                'address' => $restaurant->address,
                'business_hours' => ($restaurant->opening_time && $restaurant->closing_time) 
                    ? ($restaurant->opening_time . ' - ' . $restaurant->closing_time) 
                    : '11:00 AM - 11:00 PM',
                'primary_color' => $restaurant->primary_color ?? '#f97316',
                'secondary_color' => '#0b1c30',
                'delivery_enabled' => true,
                'pickup_enabled' => true,
                'delivery_fee' => 0.00,
                'min_order_amount' => 0.00,
            ]);
        }

        $contents = $website ? WebsiteContent::where('restaurant_id', $restaurant->id)->orderBy('sort_order')->get() : [];

        $apiUrl = url('/api/v1/store/' . ($website->subdomain_slug ?? 'demo'));
        $publicStoreUrl = url('/store/' . ($website->subdomain_slug ?? 'demo'));

        return Inertia::render('WebsiteBuilder/Index', [
            'restaurant' => [
                'id' => $restaurant->id,
                'name' => $restaurant->name,
                'logo' => $restaurant->logo,
                'currency_symbol' => $restaurant->currency_symbol ?? 'Rs',
            ],
            'website' => $website,
            'contents' => $contents,
            'apiUrl' => $apiUrl,
            'publicStoreUrl' => $publicStoreUrl,
            'hasAccess' => $hasAccess,
        ]);
    }

    /**
     * Update website branding, content settings, and configuration.
     */
    public function updateSettings(Request $request)
    {
        $user = auth()->user();
        $restaurant = Restaurant::findOrFail($user->restaurant_id);

        if (!$restaurant->hasWebsiteBuilder()) {
            return back()->withErrors(['message' => 'Website Builder is not available on your current subscription plan. Please upgrade your plan.']);
        }

        $request->validate([
            'subdomain_slug' => 'required|string|max:100|alpha_dash|unique:restaurant_websites,subdomain_slug,' . $request->id,
            'template_id' => 'nullable|string|max:50',
            'hero_title' => 'nullable|string|max:255',
            'hero_subtitle' => 'nullable|string|max:500',
            'about_us' => 'nullable|string|max:5000',
            'phone' => 'nullable|string|max:50',
            'email' => 'nullable|email|max:255',
            'address' => 'nullable|string|max:500',
            'business_hours' => 'nullable|string|max:255',
            'primary_color' => 'required|string|max:20',
            'secondary_color' => 'required|string|max:20',
            'delivery_enabled' => 'boolean',
            'pickup_enabled' => 'boolean',
            'delivery_fee' => 'numeric|min:0',
            'min_order_amount' => 'numeric|min:0',
            'custom_domain' => 'nullable|string|max:255',
            'logo_file' => 'nullable|image|max:5120',
            'banner_file' => 'nullable|image|max:10240',
        ]);

        $website = RestaurantWebsite::where('restaurant_id', $restaurant->id)->firstOrFail();

        $logoUrl = $website->logo_url;
        if ($request->hasFile('logo_file')) {
            $path = $request->file('logo_file')->store('website_logos', 'public');
            $logoUrl = asset('storage/' . $path);
        }

        $bannerUrl = $website->banner_url;
        if ($request->hasFile('banner_file')) {
            $path = $request->file('banner_file')->store('website_banners', 'public');
            $bannerUrl = asset('storage/' . $path);
        }

        $website->update([
            'subdomain_slug' => Str::slug($request->subdomain_slug),
            'template_id' => $request->template_id ?? 'modern',
            'hero_title' => $request->hero_title,
            'hero_subtitle' => $request->hero_subtitle,
            'about_us' => $request->about_us,
            'phone' => $request->phone,
            'email' => $request->email,
            'address' => $request->address,
            'business_hours' => $request->business_hours,
            'primary_color' => $request->primary_color,
            'secondary_color' => $request->secondary_color,
            'logo_url' => $logoUrl,
            'banner_url' => $bannerUrl,
            'delivery_enabled' => $request->delivery_enabled ?? true,
            'pickup_enabled' => $request->pickup_enabled ?? true,
            'delivery_fee' => $request->delivery_fee ?? 0.00,
            'min_order_amount' => $request->min_order_amount ?? 0.00,
            'custom_domain' => $request->custom_domain,
        ]);

        return back()->with('success', 'Website settings and branding saved successfully!');
    }

    /**
     * Regenerate API Key for the restaurant's website.
     */
    public function regenerateApiKey()
    {
        $user = auth()->user();
        $website = RestaurantWebsite::where('restaurant_id', $user->restaurant_id)->firstOrFail();

        $website->update([
            'api_key' => RestaurantWebsite::generateApiKey(),
        ]);

        return back()->with('success', 'New API Key generated successfully!');
    }

    /**
     * Toggle website published/active state.
     */
    public function toggleActive()
    {
        $user = auth()->user();
        $website = RestaurantWebsite::where('restaurant_id', $user->restaurant_id)->firstOrFail();

        $website->update([
            'is_active' => !$website->is_active,
        ]);

        $status = $website->is_active ? 'published' : 'disabled';
        return back()->with('success', "Website is now {$status}.");
    }

    /**
     * Store new slider, banner, or promotional offer item.
     */
    public function storeContent(Request $request)
    {
        $user = auth()->user();
        $request->validate([
            'type' => 'required|in:slider,banner,offer',
            'title' => 'nullable|string|max:255',
            'subtitle' => 'nullable|string|max:500',
            'link_url' => 'nullable|string|max:500',
            'badge_text' => 'nullable|string|max:100',
            'image_file' => 'nullable|image|max:10240',
        ]);

        $imageUrl = null;
        if ($request->hasFile('image_file')) {
            $path = $request->file('image_file')->store('website_contents', 'public');
            $imageUrl = asset('storage/' . $path);
        }

        $maxSort = WebsiteContent::where('restaurant_id', $user->restaurant_id)->max('sort_order') ?? 0;

        WebsiteContent::create([
            'restaurant_id' => $user->restaurant_id,
            'type' => $request->type,
            'title' => $request->title,
            'subtitle' => $request->subtitle,
            'image_url' => $imageUrl,
            'link_url' => $request->link_url,
            'badge_text' => $request->badge_text,
            'is_active' => true,
            'sort_order' => $maxSort + 1,
        ]);

        return back()->with('success', 'Website banner/offer item created successfully!');
    }

    /**
     * Update website content item.
     */
    public function updateContent(Request $request, $id)
    {
        $user = auth()->user();
        $content = WebsiteContent::where('restaurant_id', $user->restaurant_id)->where('id', $id)->firstOrFail();

        $request->validate([
            'title' => 'nullable|string|max:255',
            'subtitle' => 'nullable|string|max:500',
            'link_url' => 'nullable|string|max:500',
            'badge_text' => 'nullable|string|max:100',
            'is_active' => 'boolean',
            'image_file' => 'nullable|image|max:10240',
        ]);

        $imageUrl = $content->image_url;
        if ($request->hasFile('image_file')) {
            $path = $request->file('image_file')->store('website_contents', 'public');
            $imageUrl = asset('storage/' . $path);
        }

        $content->update([
            'title' => $request->title,
            'subtitle' => $request->subtitle,
            'image_url' => $imageUrl,
            'link_url' => $request->link_url,
            'badge_text' => $request->badge_text,
            'is_active' => $request->has('is_active') ? (bool)$request->is_active : $content->is_active,
        ]);

        return back()->with('success', 'Website banner/offer item updated!');
    }

    /**
     * Delete website content item.
     */
    public function destroyContent($id)
    {
        $user = auth()->user();
        $content = WebsiteContent::where('restaurant_id', $user->restaurant_id)->where('id', $id)->firstOrFail();
        $content->delete();

        return back()->with('success', 'Banner/offer item removed.');
    }
}
