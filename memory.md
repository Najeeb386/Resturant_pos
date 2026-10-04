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

---

## 4. Key File Inventory & Responsibilities

| File Path | Description |
| :--- | :--- |
| [routes/web.php](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/routes/web.php) | Web application routes, public downloads, policy routes, and SaaS admin endpoints. |
| [resources/views/app.blade.php](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/resources/views/app.blade.php) | Main HTML layout loading Google Fonts (`Plus Jakarta Sans`) & Material Symbols Outlined icons. |
| [resources/js/Pages/Landing.jsx](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/resources/js/Pages/Landing.jsx) | Full-width single page landing page UI with interactive POS preview and footer. |
| [resources/js/Pages/PrivacyPolicy.jsx](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/resources/js/Pages/PrivacyPolicy.jsx) | Standalone public Privacy Policy view. |
| [resources/js/Pages/TermsAndConditions.jsx](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/resources/js/Pages/TermsAndConditions.jsx) | Standalone public Terms & Conditions view. |
| [resources/js/Pages/SuperAdmin/Settings.jsx](file:///d:/Softwares/Xampp/htdocs/Resturant_pos/resources/js/Pages/SuperAdmin/Settings.jsx) | SaaS Admin settings page including package upload and Legal Policy content management. |

---

## 5. Server Deployment Guide

When deploying updates to production, ensure the following files and folders are synced:

### 5.1 Files to Sync to Server
```text
routes/web.php
resources/views/app.blade.php
database/migrations/2026_10_04_000000_add_policy_fields_to_platform_settings_table.php
resources/js/Pages/Landing.jsx
resources/js/Pages/SuperAdmin/Settings.jsx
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
