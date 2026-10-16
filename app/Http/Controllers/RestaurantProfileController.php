<?php

namespace App\Http\Controllers;

use App\Models\Restaurant;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Illuminate\Support\Facades\Storage;

class RestaurantProfileController extends Controller
{
    public function edit()
    {
        if (auth()->user()->role_id !== 2) {
            abort(403);
        }

        $restaurant = auth()->user()->restaurant;
        $categories = \App\Models\MenuCategory::where('restaurant_id', $restaurant->id)->get();

        return Inertia::render('Settings/Profile', [
            'restaurant' => array_merge($restaurant->toArray(), [
                'has_website_builder' => $restaurant->hasWebsiteBuilder(),
            ]),
            'categories' => $categories,
        ]);
    }

    public function update(Request $request)
    {
        if (auth()->user()->role_id !== 2) {
            abort(403);
        }

        $restaurant = auth()->user()->restaurant;

        $request->validate([
            'name' => 'required|string|max:255',
            'phone' => 'nullable|string|max:20',
            'address' => 'required|string',
            'email' => 'nullable|email|max:255',
            'gst_number' => 'nullable|string|max:50',
            'currency' => 'nullable|string|max:3',
            'currency_symbol' => 'nullable|string|max:10',
            'tax_percentage' => 'nullable|numeric|min:0|max:100',
            'primary_color' => 'nullable|string|max:20',
            'logo' => 'nullable|image|max:2048', // 2MB max
            'receipt_header' => 'nullable|string',
            'receipt_footer' => 'nullable|string',
            'kitchen_bypass' => 'boolean',
            'payment_methods' => 'nullable|string|max:500',
            'web_payment_details' => 'nullable',
            'kot_settings' => 'nullable',
            'opening_time' => 'nullable|string|max:10',
            'closing_time' => 'nullable|string|max:10',
            'opening_cash' => 'nullable|numeric|min:0',
        ]);

        $data = $request->only('name', 'phone', 'address', 'email', 'gst_number', 'currency', 'currency_symbol', 'tax_percentage', 'primary_color', 'receipt_header', 'receipt_footer', 'kitchen_bypass', 'payment_methods', 'web_payment_details', 'kot_settings', 'opening_time', 'closing_time', 'opening_cash');

        if ($request->hasFile('logo')) {
            if ($restaurant->logo) {
                Storage::disk('public')->delete($restaurant->logo);
            }
            $path = $request->file('logo')->store("restaurants/{$restaurant->id}/logo", 'public');
            $fullPath = storage_path('app/public/' . $path);
            @chmod($fullPath, 0644);
            @chmod(dirname($fullPath), 0755);
            $data['logo'] = $path;
        }

        $restaurant->update($data);

        return redirect()->back()->with('message', 'Profile updated successfully.');
    }

    public function changePassword(Request $request)
    {
        $request->validate([
            'current_password' => 'required',
            'password' => 'required|min:6|confirmed',
        ]);

        if (!\Illuminate\Support\Facades\Hash::check($request->current_password, auth()->user()->password)) {
            return back()->withErrors(['current_password' => 'Current password is incorrect.']);
        }

        auth()->user()->update([
            'password' => \Illuminate\Support\Facades\Hash::make($request->password),
        ]);

        return redirect()->back()->with('message', 'Password updated successfully!');
    }
}
