---
name: Modern Hospitality SaaS
colors:
  surface: '#f8f9ff'
  surface-dim: '#cbdbf5'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e5eeff'
  surface-container-high: '#dce9ff'
  surface-container-highest: '#d3e4fe'
  on-surface: '#0b1c30'
  on-surface-variant: '#584237'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#8c7164'
  outline-variant: '#e0c0b1'
  surface-tint: '#9d4300'
  primary: '#9d4300'
  on-primary: '#ffffff'
  primary-container: '#f97316'
  on-primary-container: '#582200'
  inverse-primary: '#ffb690'
  secondary: '#565e74'
  on-secondary: '#ffffff'
  secondary-container: '#dae2fd'
  on-secondary-container: '#5c647a'
  tertiary: '#006c49'
  on-tertiary: '#ffffff'
  tertiary-container: '#00b07a'
  on-tertiary-container: '#003b26'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdbca'
  primary-fixed-dim: '#ffb690'
  on-primary-fixed: '#341100'
  on-primary-fixed-variant: '#783200'
  secondary-fixed: '#dae2fd'
  secondary-fixed-dim: '#bec6e0'
  on-secondary-fixed: '#131b2e'
  on-secondary-fixed-variant: '#3f465c'
  tertiary-fixed: '#6ffbbe'
  tertiary-fixed-dim: '#4edea3'
  on-tertiary-fixed: '#002113'
  on-tertiary-fixed-variant: '#005236'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display-hero:
    fontFamily: Plus Jakarta Sans
    fontSize: 56px
    fontWeight: '800'
    lineHeight: 64px
    letterSpacing: -0.03em
  display-hero-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 36px
    fontWeight: '800'
    lineHeight: 42px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
    letterSpacing: -0.015em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 26px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 20px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  price-val:
    fontFamily: Plus Jakarta Sans
    fontSize: 38px
    fontWeight: '800'
    lineHeight: 44px
    letterSpacing: -0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1.5rem
  margin: 1.5rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2.5rem
---

## Brand & Style

This design system embodies high-reliability restaurant operations combined with modern consumer-grade SaaS polish. It serves fast-paced hospitality environments—restaurateurs, floor managers, baristas, and chefs—who require uninterrupted speed, offline resilience, and immediate visual clarity.

The visual style merges **Corporate / Modern SaaS** precision with **Tactile Warmth**:
- High-efficiency functional clarity: Crisp typographic hierarchy and high-contrast slate surfaces make crucial order and inventory states legible at a glance from across a service counter.
- Welcoming culinary energy: Warm amber and terracotta accents energize action triggers without overwhelming critical POS workflows.
- Ambient lightness: Clean white container surfaces, subtle warm slate micro-borders, and diffused warm shadows create a trustworthy, lightweight cloud-and-desktop hybrid atmosphere.

## Colors

The palette is engineered for durability under high-stress restaurant operations and polished marketing conversions:

- **Primary Brand (Warm Hospitality Orange / Amber):** `#F97316` (Core Brand & High-intent CTAs), `#EA580C` (Hover & Active state), `#FFF7ED` (Warm brand tint for active table selections and banner badges).
- **Secondary (Deep Slate & Midnight Navy):** `#0F172A` (Primary headings, desktop installer buttons, and high-contrast badges), `#1E293B` (Surface text and table headers), `#334155` (Subtext and secondary buttons).
- **Tertiary / Operational Accents (POS Telemetry):**
  - Success / Live Sync: `#10B981` (Online indicators, completed orders, active KOT status).
  - Alert / Kitchen Delay: `#EF4444` (Voided tickets, delayed prep alarms, offline fallback warning).
  - Amber / In-Prep: `#F59E0B` (Kitchen prep in-progress, pending takeaway pickups).
- **Neutrals & Canvases:**
  - Base Background: `#FAFAFA` with subtle `#FFFBEB` warm tint zones for hero areas.
  - Surface Background: Pure `#FFFFFF` for feature cards, table grids, and receipt panels.
  - Subtle Borders: `#E2E8F0` and `#F1F5F9` providing crisp structure without heavy division lines.

## Typography

Typography relies on **Plus Jakarta Sans** across all levels. Its balanced geometric construction delivers both modern startup aesthetics and functional numeric legibility required for billing, POS register quantities, and financial analytics.

- **Hero & Display:** Heavy geometric cuts (`fontWeight: 800`) paired with tight negative letter-spacing (`-0.03em`) establish authority on landing and marketing surfaces.
- **Data & Price Ratios:** Price figures and numeric calculations utilize tabular figures (`font-variant-numeric: tabular-nums`) to prevent jitter across line items and cash drawers.
- **Labels & Microcopy:** Badges, KOT countdown timers, and operational status chips use `fontWeight: 600` in tight 12px or 14px formats with slight positive tracking to ensure instant legibility under bright kitchen or ambient dining lighting.

## Layout & Spacing

The layout is built on a responsive 12-column fluid grid system centered within a maximum container width of `1200px` for marketing and analytics, expanding to edge-to-edge touch panels (`100vw`) for POS register screens.

- **Desktop (>= 1024px):** 12 columns, `1.5rem` (24px) gutters, and `2rem` outer page margins. Section vertical spacing follows rhythmic increments of `5rem` (80px) to give breathing space between feature grids, pricing tiers, and proof sections.
- **Tablet / Terminal (768px - 1023px):** 8 columns, `1.25rem` (20px) gutters. Pricing cards and 3-column feature grids wrap cleanly into 2-column or tabbed views.
- **Mobile Handheld (<= 767px):** 4 columns, `1rem` (16px) gutters, `1rem` edge margins. Action buttons and primary tier triggers span full-width for effortless single-hand touch interaction.

## Elevation & Depth

Visual hierarchy uses layered ambient shadows with warm slate undertones to keep white cards distinct against soft neutral backgrounds:

- **Surface Level 0 (Canvas):** Base background `#FAFAFA` with no elevation.
- **Surface Level 1 (Feature & Content Cards):** Pure `#FFFFFF` resting on a low-contrast 1px border (`#F1F5F9`) paired with an ambient drop shadow: `0 4px 20px -2px rgba(15, 23, 42, 0.04), 0 2px 6px -1px rgba(15, 23, 42, 0.02)`.
- **Surface Level 2 (Featured Pricing & Hover Cards):** Highlighted cards feature an accent top border (`3px solid #F97316`) and an expanded warm shadow: `0 12px 32px -4px rgba(249, 115, 22, 0.08), 0 4px 12px -2px rgba(15, 23, 42, 0.06)`.
- **Surface Level 3 (Modals, Overlays & Sticky Nav):** Background of `rgba(255, 255, 255, 0.88)` backed by `backdrop-filter: blur(12px)` and secured with a 1px border `#E2E8F0`. Shadow: `0 20px 40px -8px rgba(15, 23, 42, 0.12)`.

## Shapes

The design uses a balanced **Level 2 (Rounded)** shape scale. Rounded corners provide an approachable, modern feel while keeping structural discipline across dense tabular POS environments:

- **Buttons & Pills:** Full pill radius (`9999px`) for announcement badges, secondary download buttons, and status tags. Standard interactive buttons utilize `0.75rem` (12px) to provide large, tap-friendly targets.
- **Feature Cards & Pricing Containers:** `1.25rem` (20px) outer corner radii with 1px border lines, giving them a softened, hardware-ready appearance.
- **Icon Containers & Micro-elements:** `0.75rem` (12px) to `1rem` (16px) soft rounding for square icon backdrops inside feature grids.

## Components

### Buttons
- **Primary CTA:** Background `#F97316`, text `#FFFFFF`, radius `0.75rem`, padding `0.875rem 1.75rem`. Hover state transitions to `#EA580C` with subtle scale (`translateY(-1px)`).
- **Secondary Dark (Platform App Downloads):** Background `#0F172A`, text `#FFFFFF`, radius `0.75rem`. Contains leading platform icon (e.g., Windows `.exe`, Android `.apk`) in white or slate-300.
- **Tertiary / Outline:** White background with 1px `#E2E8F0` border, text `#0F172A`, pill radius (`9999px`). Hover: `#F8FAFC` background with `#CBD5E1` border.

### Badges & Status Chips
- **Hero Announcement Badge:** Pill shape (`9999px`), background `#FFF7ED`, border 1px solid `#FFEDD5`, text `#EA580C`, font `label-md`. Includes leading spark or info glyph.
- **POS Network Status:** Pill shape, background `#ECFDF5`, text `#065F46`, paired with a pulsating 6px dot `#10B981` indicating offline-ready or live sync state.

### Feature Cards
- Compact white card `#FFFFFF` enclosed by a 1px border `#F1F5F9`.
- Top-left icon holder: 48x48px container with soft `#FFF7ED` or `#EFF6FF` tint, containing rounded micro-icons in brand `#F97316` or accent `#3B82F6`.
- Typography: `headline-sm` title with `space-sm` separation above `body-sm` description in `#64748B`.

### Pricing Tiers
- **Structure:** 3-column card grid with `1.25rem` corner radius, `space-xl` inner padding, and 1px border `#E2E8F0`.
- **Featured / Recommended Plan:** Distinct top accent strip (`3px solid #F97316`), amplified shadow, and primary orange conversion CTA button. Standard tiers use muted slate `#F1F5F9` buttons with dark slate `#0F172A` text.
- **Feature Checklist:** Vertical stack with `space-sm` gap. Each item features a 16px circular green checkmark icon (`#10B981`) followed by `body-sm` text in slate `#334155`.

### Input Fields
- Background `#FFFFFF`, 1px border `#CBD5E1`, radius `0.5rem`, padding `0.75rem 1rem`. Focus state: border `#F97316` accompanied by a 3px ring in `rgba(249, 115, 22, 0.15)`.

### Footer Structure
- Multi-column layout anchored on `#FAFAFA` with top divider `#E2E8F0`. Features brand identity, copyright note, centralized product navigation links, and administrative portal entry points in `#64748B`.