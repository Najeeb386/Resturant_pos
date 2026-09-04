<?php

namespace App\Http\Controllers;

use App\Models\MenuItem;
use App\Models\Restaurant;
use Illuminate\Http\Request;
use Inertia\Inertia;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class ThreedStudioController extends Controller
{
    /**
     * Display the AI 3D Menu Creator Studio.
     */
    public function index()
    {
        $restaurant = auth()->user()->restaurant;
        $hasFeature = $restaurant ? $restaurant->hasFeature('ai_3d_scanner') : true;

        $menuItems = MenuItem::where('restaurant_id', $restaurant->id)
            ->with('category')
            ->orderBy('name')
            ->get();

        return Inertia::render('Menu/ThreedStudio', [
            'menuItems' => $menuItems,
            'hasFeature' => $hasFeature,
        ]);
    }

    /**
     * Process uploaded multi-angle dish photos or direct 3D file (.glb/.gltf) to map to menu item.
     */
    public function generate3dModel(Request $request)
    {
        $request->validate([
            'menu_item_id' => 'required|exists:menu_items,id',
            'photos' => 'nullable|array',
            'photos.*' => 'nullable',
            'model_file' => 'nullable|file|max:51200', // 50MB max 3D model
            'dish_shape' => 'nullable|string',
        ]);

        $restaurant = auth()->user()->restaurant;
        $menuItem = MenuItem::where('restaurant_id', $restaurant->id)
            ->where('id', $request->menu_item_id)
            ->firstOrFail();

        // Option B: Direct 3D Model File Upload (.glb or .gltf)
        if ($request->hasFile('model_file')) {
            $file = $request->file('model_file');
            $ext = strtolower($file->getClientOriginalExtension());
            $gltfFileName = "restaurants/{$restaurant->id}/models/dish_{$menuItem->id}_" . time() . '.' . ($ext === 'glb' ? 'glb' : 'gltf');
            
            $fileContent = file_get_contents($file->getRealPath());
            Storage::disk('public')->put($gltfFileName, $fileContent);
            
            $destPublicPath = public_path('storage/' . $gltfFileName);
            @mkdir(dirname($destPublicPath), 0777, true);
            @file_put_contents($destPublicPath, $fileContent);

            $menuItem->update(['model_3d' => $gltfFileName]);

            return redirect()->back()->with([
                'message' => "Custom 3D Model file successfully uploaded and mapped to '{$menuItem->name}'!",
                'model_3d' => $gltfFileName
            ]);
        }

        // Option A: Save multi-angle source photos & synthesize dynamic 3D GLTF model
        $primaryPhotoPath = null;

        if ($request->hasFile('photos')) {
            foreach ($request->file('photos') as $index => $photo) {
                if ($photo) {
                    $savedPath = $photo->store("restaurants/{$restaurant->id}/3d-scans/{$menuItem->id}", 'public');
                    if ($index === 0 || !$primaryPhotoPath) {
                        $primaryPhotoPath = storage_path('app/public/' . $savedPath);
                    }
                }
            }
        }

        // Fallback to menu item's primary dish image if no photo uploaded in studio
        if (!$primaryPhotoPath && $menuItem->image) {
            $existingImagePath = public_path('storage/' . $menuItem->image);
            if (file_exists($existingImagePath)) {
                $primaryPhotoPath = $existingImagePath;
            }
        }

        // Determine 3D Food Shape Preset
        $requestedShape = strtolower($request->input('dish_shape', 'auto'));
        if ($requestedShape === 'auto' || empty($requestedShape)) {
            $requestedShape = $this->detectDishShape($menuItem);
        }

        // Generate customized 3D glTF model asset with dish texture
        $gltfFileName = "restaurants/{$restaurant->id}/models/dish_{$menuItem->id}_" . time() . ".gltf";
        $gltfContent = \App\Services\Gltf3dGenerator::generate($primaryPhotoPath, $requestedShape);

        Storage::disk('public')->put($gltfFileName, $gltfContent);

        // Direct public fallback write for dev environment
        $destPublicPath = public_path('storage/' . $gltfFileName);
        @mkdir(dirname($destPublicPath), 0777, true);
        @file_put_contents($destPublicPath, $gltfContent);

        // Map generated 3D model to menu item record
        $menuItem->update([
            'model_3d' => $gltfFileName
        ]);

        return redirect()->back()->with([
            'message' => "AI 3D Model ('" . ucfirst($requestedShape) . "') successfully generated with dish photo texture for '{$menuItem->name}'!",
            'model_3d' => $gltfFileName
        ]);
    }

    /**
     * Auto detect best 3D Dish Shape from item name or category.
     */
    private function detectDishShape(MenuItem $menuItem): string
    {
        $text = strtolower($menuItem->name . ' ' . ($menuItem->category ? $menuItem->category->name : ''));

        if (preg_match('/(pizza|pie|naan|roti|flatbread|quesadilla)/i', $text)) {
            return 'pizza';
        }
        if (preg_match('/(burger|sandwich|slider|bun|stack|club)/i', $text)) {
            return 'burger';
        }
        if (preg_match('/(soup|bowl|salad|ramen|curry|noodle|stew|pasta|rice|chowder)/i', $text)) {
            return 'bowl';
        }
        if (preg_match('/(coffee|tea|drink|juice|shake|soda|cocktail|water|beverage|beer|wine|latte|smoothie)/i', $text)) {
            return 'drink';
        }
        if (preg_match('/(cake|tart|pastry|donut|doughnut|brownie|dessert|ice cream|waffle|pancake|muffin)/i', $text)) {
            return 'cake';
        }

        return 'plate';
    }

    /**
     * Remove generated 3D model from menu item.
     */
    public function destroy3dModel(MenuItem $menuItem)
    {
        $restaurant = auth()->user()->restaurant;
        if ($menuItem->restaurant_id !== $restaurant->id) {
            abort(403);
        }

        $menuItem->update(['model_3d' => null]);

        return redirect()->back()->with([
            'message' => "3D Model unlinked from '{$menuItem->name}'.",
        ]);
    }
}
