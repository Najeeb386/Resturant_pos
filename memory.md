# DineDesk POS & SaaS Management Platform — System Memory & Architecture Document

> **Document Version:** 2.4.0  
> **Last Updated:** October 2026  
> **Platform Stack:** Laravel 11/Inertia.js + React (Web SaaS) | Flutter Desktop & Android (Offline POS Terminal)

---

## 1. Executive Summary & Core System Capabilities

**DineDesk** is a hybrid restaurant management platform combining a cloud-based multi-tenant SaaS architecture with robust offline point-of-sale (POS) desktop and mobile apps. It supports real-time Kitchen Display Systems (KDS), multi-station Kitchen Order Tickets (KOTs), table floor mapping, shift-based sales reporting, self-ordering QR table menus, and offline-to-cloud bidirectional data synchronization.

---

## 2. Comprehensive Requirements & Implemented Features

### 2.1 Hybrid Offline POS & Sync Engine
- **Standalone Windows POS Executable (`DineDesk_Offline_Setup.exe`)**: Built with Flutter Windows Desktop (`sqflite_ffi`) to operate seamlessly without an active internet connection.
- **Offline Shift & Local Sales Tracking**: All order tickets, drafts, open tables, and register shifts are saved to local SQLite storage. Timezone operations enforce local device time (`.toLocal()`) to prevent shift sales calculation mismatches.
- **Dynamic Order Numbers (`order_number`)**: Local tickets generate unique sequential order numbers that seamlessly sync to the cloud database (`orders` table).
- **Auto-Update & Package Distribution**: SaaS Admin can upload new `.exe` and `.apk` installers via the SaaS Admin portal (`/admin/settings/app-release`), served via public download endpoints (`/downloads/{filename}`).

### 2.2 Landing Page & Marketing UI Redesign
- **Full-Width Modern Screen Layout**: Responsive design spanning maximum viewport width (`1400px` container) with CSS modern variables, glassmorphism headers, and vibrant accent highlights (`#F97316` / `#0B1C30`).
- **Single-Page Navigation**: Smooth scroll anchors to key sections:
  - Hero Section & Interactive POS Terminal Preview
  - POS Capabilities & Capabilities Mesh
  - Kitchen Display System (KDS) & Multi-station KOT routing
  - Dynamic Pricing Architecture (Monthly / Annual billing cycle toggle with 20% discount badge)
  - Interactive FAQ Accordions & Customer Stories
- **Interactive POS Terminal Preview Card**: Real-time mock UI demonstrating table floor status (`Occupied`, `Bill Printed`, `Available`, `Ordering Live`), active ticket items, thermal print actions, and bill settlement, styled with `Rs` currency formatting.

### 2.3 Footer Structure & Legal Policies Architecture
- **Unlinked Product & Solutions Lists**: *Product* and *Solutions* column items render as unclickable plain text (`<span>`) to prevent dead anchor clicks.
- **Dedicated Resources Downloads**: Listed exclusively:
  - `Windows App (.exe)` (`/downloads/DineDesk_Offline_Setup.exe`)
  - `Android App (.apk)` (`/downloads/dinedesk-app.apk`)
- **Policies Column**: Replaces generic company links with direct links to `/privacy-policy` and `/terms-and-conditions`.
- **Admin Link Removal**: Removed `Admin Portal` link completely from footer and legal bars.
- **SaaS Admin Controlled Legal Content**:
  - SuperAdmin can directly edit Privacy Policy and Terms & Conditions content in textareas under `SuperAdmin/Settings.jsx` (`/admin/settings/policies`).
  - Stored in database table `platform_settings` (`privacy_policy` and `terms_and_conditions` columns).
- **Public Standalone Policy Pages**:
  - `/privacy-policy` -> Renders `PrivacyPolicy.jsx`
  - `/terms-and-conditions` -> Renders `TermsAndConditions.jsx`

### 2.4 Currency System Standard
- Platform default currency format set to **`Rs`** (PKR / Rupee currency styling).

### 2.5 DineDesk Website Builder & Multi-Tenant Web Ordering Module
- **Per-Restaurant Multi-Tenant Storefront (`/store/{slug}`)**: Each restaurant tenant gets a dynamic online ordering website instance rendering custom branding, hero sliders, categories, search, cart, and checkout flow.
- **RESTful API Credentials & Provisioning**:
  - Unique 64-character API Key (`dk_web_...`) and base endpoint generated per restaurant.
  - Endpoints: `GET /config`, `GET /menu`, `GET /offers`, `POST /orders`.
- **Tenant Portal Manager (`/website-builder`)**:
  - **Website Templates**: DineDesk subscribers can select from 4 pre-built templates:
    1. `modern` — **Template 01: Stitch Culinary Vibrant POS & Grill**: Exact match of the Stitch visual mockup (Outfit & Inter typography, `#e11d48` primary accent, `#0b1c30` midnight navy, flash promo `DINE20` header badge, order mode buttons, limited time combo deals with live countdown timer, sticky category ribbon, 4-column dish grid with badges (*Chef's Signature*, *Customizable*, *Boneless*, *Bestseller*, *Clay Dum*, *Tandoor Fresh*, *Artisanal*, *Signature Drink*, *Sold Out*), Saffron Heritage story, branch location map preview, Pakistani payment matrix (JazzCash, EasyPaisa, Raast, COD, Cards), and 5-stage live KDS status stepper).
    2. `minimal` — **Minimalist Bistro & Fine Dining**: Serene warm backdrop, serif typography emphasis, compact list cards.
    3. `dark_luxury` — **Dark Luxury Lounge & Bar**: Obsidian dark layout (`#0B0F19`), glowing neon accents, glassmorphism overlays.
    4. `express` — **Express QSR Fast Food**: Ultra-compact fast order interface, high-density item tiles, deals carousel.
  - **Credentials**: View/copy/regenerate API Key, store URL, publish/disable toggle.
  - **Branding**: Hero headline, tagline, about us, phone, email, address, operating hours, primary & secondary theme color pickers, logo & banner uploads, delivery fee, min order amount.
  - **Sliders & Banners**: Image carousel & promo badge builder.
  - **Offers & Deals**: Special campaign manager.
  - **Live Storefront Preview**: Interactive iframe & external link preview.
- **Plan-Based Feature Gating**: Access restricted to plans with `has_website_builder == true`. SuperAdmin can configure this per plan in `SuperAdmin/Plans.jsx`.
- **Seamless POS & KDS Integration**: Web orders (`delivery` / `takeaway`) generate sequential order numbers, decrement item stock, appear in cloud KDS, and automatically sync to offline POS terminals during sync runs.

### 2.6 Financial & Operational Reports Category Analytics & Dedicated Tab
- **Dedicated "Category Sales" Tab**: Added a dedicated top navigation tab alongside *Cash Flow*, *Product Sales*, and *Delivery Charges* displaying the complete Category-wise Sales Breakdown with Cards & Table view toggles, top KPI metric summary cards, and quick drill-downs to individual menu items.
- **Product Sales Tab Category Filtering**: Inside the *Product Sales* tab, managers can filter by "All Categories" or any individual category via dropdown and quick-select pill chips, keeping the page layout clean and focused on item-level margin analysis.
- **Dynamic Category Aggregations**: Computes total units sold, gross sales, cost, net profit, margin %, and % contribution to overall restaurant sales.

---

## 3. Database Architecture & Schema Overview

```mermaid
erDiagram
    PLATFORM_SETTINGS ||--o{ SUBSCRIPTION_PLANS : configures
    RESTAURANTS ||--o{ ORDERS : contains
    RESTAURANTS ||--o{ TABLES : manages
    ORDERS ||--o{ ORDER_ITEMS : includes
    RESTAURANTS ||--o{ PAYMENT_PROOFS : submits

    PLATFORM_SETTINGS {
        bigint id PK
        string currency
        string currency_symbol
        string offline_app_version
        string offline_app_windows_url
        string offline_app_android_url
        longtext privacy_policy
        longtext terms_and_conditions
        timestamps created_at_updated_at
    }

    ORDERS {
        bigint id PK
        string local_id
        string server_id
        string order_number
        bigint restaurant_id FK
        bigint table_id FK
        string order_type
        decimal total
        string status
        boolean synced
        json items_json
    }
```

### 3.1 Migration Manifest
1. `2026_05_20_183148_create_platform_settings_table.php`
2. `2026_08_30_000000_add_smtp_settings_to_platform_settings_table.php`
3. `2026_09_04_000001_add_bank_settings_and_create_payment_proofs_table.php`
4. `2026_09_21_000000_add_app_release_fields_to_platform_settings_table.php`
5. `2026_09_22_000000_add_order_number_to_orders_table.php`
6. `2026_10_04_000000_add_policy_fields_to_platform_settings_table.php`
7. `2026_10_04_120000_create_restaurant_websites_and_content_tables.php`
8. `2026_10_04_120001_add_has_website_builder_to_subscription_plans.php`

---

## 4. Key File Inventory & Responsibilities

| File Path | Description |
| :--- | :--- |
| [routes/web.php](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/routes/web.php) | Web application routes, public downloads, policy routes, website builder, public storefront & REST API endpoints. |
| [app/Models/RestaurantWebsite.php](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/app/Models/RestaurantWebsite.php) | Eloquent Model for per-restaurant website config & API keys. |
| [app/Models/WebsiteContent.php](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/app/Models/WebsiteContent.php) | Eloquent Model for website hero sliders, promo banners & deal offers. |
| [app/Http/Controllers/WebsiteBuilderController.php](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/app/Http/Controllers/WebsiteBuilderController.php) | Tenant Dashboard Controller for Website Builder management & API key provisioning. |
| [app/Http/Controllers/API/WebStoreApiController.php](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/app/Http/Controllers/API/WebStoreApiController.php) | Public RESTful API endpoints (`/config`, `/menu`, `/offers`, `POST /orders`). |
| [app/Http/Controllers/WebStoreFrontController.php](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/app/Http/Controllers/WebStoreFrontController.php) | Controller rendering public multi-tenant storefront page (`/store/{slug}`). |
| [resources/js/Pages/WebsiteBuilder/Index.jsx](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/resources/js/Pages/WebsiteBuilder/Index.jsx) | React/Inertia dashboard component for website management, API keys, and content sliders. |
| [resources/js/Pages/WebStore/Store.jsx](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/resources/js/Pages/WebStore/Store.jsx) | Public multi-tenant online web store component with shopping cart drawer & checkout. |
| [resources/js/Pages/SuperAdmin/Plans.jsx](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/resources/js/Pages/SuperAdmin/Plans.jsx) | SuperAdmin Subscription Plan manager supporting `website_builder` feature gating. |

---

## 5. Server Deployment Guide

When deploying updates to production, ensure the following files and folders are synced:

### 5.1 Files to Sync to Server
```text
routes/web.php
resources/views/app.blade.php
app/Models/Restaurant.php
app/Models/SubscriptionPlan.php
app/Models/RestaurantWebsite.php
app/Models/WebsiteContent.php
app/Http/Controllers/WebsiteBuilderController.php
app/Http/Controllers/WebStoreFrontController.php
app/Http/Controllers/API/WebStoreApiController.php
database/migrations/2026_10_04_000000_add_policy_fields_to_platform_settings_table.php
database/migrations/2026_10_04_120000_create_restaurant_websites_and_content_tables.php
database/migrations/2026_10_04_120001_add_has_website_builder_to_subscription_plans.php
resources/js/Layouts/AdminLayout.jsx
resources/js/Pages/Landing.jsx
resources/js/Pages/WebsiteBuilder/Index.jsx
resources/js/Pages/WebStore/Store.jsx
resources/js/Pages/SuperAdmin/Settings.jsx
resources/js/Pages/SuperAdmin/Plans.jsx
resources/js/Pages/PrivacyPolicy.jsx
resources/js/Pages/TermsAndConditions.jsx
public/build/ (Entire directory containing manifest.json & assets)
```

### 5.2 Terminal Commands
```bash
# 1. Run latest migrations
php artisan migrate

# 2. (Optional) Rebuild frontend assets on server if running Node on host
npm run build
```

---

## 6. Default Admin Credentials

- **URL**: `/login` or `/admin/dashboard`
- **SaaS Admin Email**: `admin@tastystation.com`
- **Default Password**: `password`
