<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('restaurant_websites', function (Blueprint $table) {
            $table->id();
            $table->foreignId('restaurant_id')->constrained('restaurants')->onDelete('cascade');
            $table->string('subdomain_slug')->unique();
            $table->string('api_key', 64)->unique();
            $table->boolean('is_active')->default(true);
            $table->string('hero_title')->nullable();
            $table->string('hero_subtitle')->nullable();
            $table->text('about_us')->nullable();
            $table->string('phone')->nullable();
            $table->string('email')->nullable();
            $table->string('address')->nullable();
            $table->string('business_hours')->nullable();
            $table->string('primary_color')->default('#f97316');
            $table->string('secondary_color')->default('#0b1c30');
            $table->string('logo_url')->nullable();
            $table->string('banner_url')->nullable();
            $table->json('social_links')->nullable();
            $table->boolean('delivery_enabled')->default(true);
            $table->boolean('pickup_enabled')->default(true);
            $table->decimal('delivery_fee', 8, 2)->default(0.00);
            $table->decimal('min_order_amount', 8, 2)->default(0.00);
            $table->string('custom_domain')->nullable();
            $table->timestamps();
        });

        Schema::create('website_contents', function (Blueprint $table) {
            $table->id();
            $table->foreignId('restaurant_id')->constrained('restaurants')->onDelete('cascade');
            $table->enum('type', ['slider', 'banner', 'offer'])->default('slider');
            $table->string('title')->nullable();
            $table->string('subtitle')->nullable();
            $table->string('image_url')->nullable();
            $table->string('link_url')->nullable();
            $table->string('badge_text')->nullable();
            $table->boolean('is_active')->default(true);
            $table->integer('sort_order')->default(0);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('website_contents');
        Schema::dropIfExists('restaurant_websites');
    }
};
