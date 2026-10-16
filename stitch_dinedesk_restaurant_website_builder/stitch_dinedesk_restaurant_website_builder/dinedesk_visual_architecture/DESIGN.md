---
name: DineDesk Visual Architecture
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
  on-surface-variant: '#5c3f40'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#906f70'
  outline-variant: '#e5bdbe'
  surface-tint: '#be0037'
  primary: '#b80035'
  on-primary: '#ffffff'
  primary-container: '#e11d48'
  on-primary-container: '#fffaf9'
  inverse-primary: '#ffb3b6'
  secondary: '#565e74'
  on-secondary: '#ffffff'
  secondary-container: '#dae2fd'
  on-secondary-container: '#5c647a'
  tertiary: '#a23800'
  on-tertiary: '#ffffff'
  tertiary-container: '#cb4800'
  on-tertiary-container: '#fffaf9'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdada'
  primary-fixed-dim: '#ffb3b6'
  on-primary-fixed: '#40000c'
  on-primary-fixed-variant: '#920028'
  secondary-fixed: '#dae2fd'
  secondary-fixed-dim: '#bec6e0'
  on-secondary-fixed: '#131b2e'
  on-secondary-fixed-variant: '#3f465c'
  tertiary-fixed: '#ffdbce'
  tertiary-fixed-dim: '#ffb599'
  on-tertiary-fixed: '#370e00'
  on-tertiary-fixed-variant: '#7f2b00'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display-lg:
    fontFamily: Outfit
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
  display-lg-mobile:
    fontFamily: Outfit
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 44px
  headline-xl:
    fontFamily: Outfit
    fontSize: 36px
    fontWeight: '600'
    lineHeight: 44px
  headline-xl-mobile:
    fontFamily: Outfit
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  headline-lg:
    fontFamily: Outfit
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  headline-md:
    fontFamily: Outfit
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
  headline-sm:
    fontFamily: Outfit
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
  label-sm:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '600'
    lineHeight: 14px
  price-lg:
    fontFamily: Outfit
    fontSize: 22px
    fontWeight: '700'
    lineHeight: 28px
  price-md:
    fontFamily: Outfit
    fontSize: 16px
    fontWeight: '700'
    lineHeight: 22px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1.5rem
  gutter-mobile: 1rem
  margin: 2rem
  margin-mobile: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

The design system delivers an appetizing, high-conversion culinary commerce and restaurant management environment. It bridges two distinct operational modes: an engaging, sensory-rich guest ordering experience and an efficient, structured SaaS management surface for multi-tenant operators.

The visual style blends **Modern SaaS Precision** with **Warm Epicurean Editorial**. Surfaces are grounded in warm cream and clean neutral tones rather than sterile blue-whites, evoking hospitality, artisanal care, and appetizing warmth. Crisp micro-borders, purposeful crimson accents, and restrained ambient elevation combine to produce clarity across busy menus, dynamic modifier pickers, and dense administrative tables.

Key emotional goals:
- **Appetizing & Vital:** Strategic use of warm crimson and gourmet amber sparks craving and guides rapid purchase decisions without overwhelming the interface.
- **Trustworthy & Robust:** High-clarity tabular layouts, transparent pricing breakdowns in PKR / Rs., and real-time status indicators instil customer confidence during checkout and order tracking.
- **Operator Efficiency:** Calm, low-clutter admin workspaces streamline kitchen display systems (KDS), menu configuration, and multi-location tenant governance.

## Colors

The color architecture utilizes a structured hierarchy tailored to appetite appeal, transactional urgency, and operational clarity.

### Primary, Secondary & Accent Roles
- **Primary (`#E11D48` Crimson Rose):** Reserved for primary interactive touchpoints: "Add to Cart", "Checkout Now", active order status steps, and critical promotional hooks.
- **Secondary (`#0F172A` Slate Charcoal):** Provides deep, authoritative grounding. Used for top navigation headers, primary typographic hierarchy, high-contrast modal backdrops, and active admin sidebar states.
- **Tertiary (`#EA580C` Gourmet Amber):** Accent color for culinary highlights, spicy flavor indicators, combo savings callouts, and secondary promotional banners.
- **Neutral (`#64748B` Slate Gray):** Handles structural borders, secondary labels, metadata, and breadcrumbs.

### Culinary Badges & Operational Semantic States
- **Status Open / Active:** Background `#ECFDF5`, text/border `#059669`.
- **Status Closed / Sold Out:** Background `#F1F5F9`, text/border `#64748B`.
- **Best Seller / Featured:** Background `#FFF1F2`, text/border `#E11D48`.
- **100% Halal Certified:** Background `#F0FDF4`, text/border `#16A34A`.
- **Spicy Indicator:** Background `#FFF7ED`, text/border `#EA580C`.

### Surface & Canvas Tokens
- **Canvas Base:** `#FDFBF7` (warm alabaster cream) for customer-facing storefronts; `#F8FAFC` for high-density SaaS tenant consoles.
- **Surface Layer 1 (Card/Container):** `#FFFFFF` with `#F1EFE9` hairline borders.
- **Surface Layer 2 (Elevated Panels):** `#FFFFFF` with warm-tinted diffused shadows.
- **Muted Fill:** `#F5F3ED` for modifier pickers, disabled states, and quantity toggle wells.

## Typography

The typographic hierarchy pairs the modern geometry of **Outfit** for headlines and commercial figures with the systematic utility of **Inter** for descriptions, tabular data, and admin interfaces.

### Typographic Rules
- **Currency & Pricing:** Always formatted using tabular numbers. The currency prefix "Rs." sits at normal weight or 1 size unit smaller than the numeric amount, with a non-breaking space (e.g., `Rs. 1,450`).
- **Menu Titles vs. Body:** Menu item names use `headline-sm` in `#0F172A`. Descriptions rely on `body-md` in `#475569` to maintain comfortable readability against lighter backgrounds.
- **Categorization & Headers:** Section dividers, sticky food category headers, and table head labels utilize `label-md` uppercase with a `+0.04em` tracking adjustment.
- **Admin Data Density:** Admin screens prioritize `body-md` and `body-sm` with strict line-height discipline to ensure compact line counts inside kitchen order lines and transaction ledgers.

## Layout & Spacing

The layout is built upon an 8px spatial grid with 4px sub-increments for compact interactive elements (e.g., counter increments, badge paddings).

### Layout Models
- **Customer Storefront Grid:** 12-column fluid grid with maximum container width of `1280px`. Breakpoints: Mobile (`<640px`), Tablet (`640px - 1023px`), Desktop (`1024px+`).
- **Menu Catalog Layout:** Mobile adapts to a single-column listing or 2-column compact grid; Desktop adopts a 3-column card grid alongside an optional sticky order cart summary column (`360px` fixed).
- **Tenant Admin Workspace:** Responsive layout utilizing a collapsible left navigation bar (`260px` expanded, `72px` compact), a fluid data work canvas, and contextual right-side drawer panels for rapid item editing.
- **Rhythm & Padding:** Food card internal padding is standardized at `space-md` (`16px`). Section vertical spacing utilizes `space-xl` (`32px`) on desktop and `space-lg` (`24px`) on mobile to maintain vertical momentum.

## Elevation & Depth

Visual depth is communicated through crisp surface contrast and subtle, tinted ambient shadows rather than heavy drop shadows. This preserves a lightweight, fresh aesthetic.

### Elevation Levels
- **Level 0 (Flat):** Menu item rows and default table cells. Background `#FFFFFF` or `#FDFBF7`, framed by a 1px border of `#E2E8F0` or `#F1EFE9`.
- **Level 1 (Card Resting):** Food catalog items and dashboard widget cards. Shadow: `0 1px 3px 0 rgba(15, 23, 42, 0.05), 0 1px 2px -1px rgba(15, 23, 42, 0.03)`, border `1px solid #E2E8F0`.
- **Level 2 (Hover & Active Surfaces):** Hovered food cards, active filter pills, and focused form groups. Shadow: `0 8px 16px -4px rgba(225, 29, 72, 0.08), 0 4px 6px -2px rgba(15, 23, 42, 0.04)`.
- **Level 3 (Floating Cart & Drawers):** Sticky bottom mobile checkout bar, flyout order bags, and tenant configuration drawers. Shadow: `0 20px 25px -5px rgba(15, 23, 42, 0.12), 0 8px 10px -6px rgba(15, 23, 42, 0.06)`.
- **Level 4 (Modal & Critical Overlays):** Modal dialogs, modifier selection sheets, and confirmation dialogs. Supported by a 40% opacity `#0F172A` backdrop blur (`backdrop-blur-sm`).

## Shapes

The system implements `roundedness: 2`, establishing an intentional balance between consumer friendliness and structural SaaS cleanliness.

### Corner Radius Allocation
- **Standard UI Elements (`0.5rem` / `8px`):** Input fields, standard buttons, tabular data rows, image containers within listing rows, and dropdown panels.
- **Container Elements (`1rem` / `16px`):** Food cards, modifier choice groups, modal boxes, and summary checkout blocks.
- **Hero & Promotional Units (`1.5rem` / `24px`):** Brand banners, hero cards, and promotional deal modules.
- **Pill Shape (`9999px`):** Status badges (Open, Sold Out, Halal), category pill navigators, quantity increment/decrement controls, and chip selectors.

## Components

### Buttons
- **Primary:** Background `#E11D48`, text `#FFFFFF`, font `label-lg`, height `44px` (touch-target friendly `48px` on mobile), border radius `8px`. Active state shifts to `#BE123C`. Focus ring: 3px `#FDA4AF` outline.
- **Secondary / Admin Action:** Background `#FFFFFF`, border `1px solid #CBD5E1`, text `#0F172A`. Hover: background `#F8FAFC`.
- **Destructive:** Background `#FFF1F2`, text `#E11D48`, border `1px solid #FECDD3`. Hover: background `#FEE2E2`.

### Chips & Badges
- **Status Badges:** Height `24px`, padding `2px 10px`, typography `label-sm`, rounded-full. Semantic styling adheres to section 2.
- **Category Filter Chips:** Horizontal scrolling ribbon. Default: `#FFFFFF` border `1px solid #E2E8F0`, text `#475569`. Selected: `#0F172A` fill with `#FFFFFF` text.

### Food & Menu Cards
- Vertical layout on desktop, horizontal option on mobile.
- Clean image aspect ratio of `4:3` with subtle overflow clipping (`radius: 12px` inside card).
- Card structure: Badge stack at top-left of image; title and spicy/dietary icons in primary text row; truncated 2-line description; footer with prominent price (`Rs. X,XXX`) and an intuitive "+" or "Add" micro-button.

### Quantity Stepper & Modifier Picker
- Stepper: Compact horizontal container with `#F1F5F9` background, housing minus, count (`label-md`), and plus triggers.
- Modifiers (Add-ons, Size selection): Displayed as radio/checkbox rows with clear secondary labels showing additional cost (`+ Rs. 150`). Selected options gain `#FFF1F2` tint with `#E11D48` border.

### Inputs & Form Fields
- Height `44px`, background `#FFFFFF`, border `1px solid #CBD5E1`, radius `8px`. Text color `#0F172A`, placeholder `#94A3B8`.
- Focus state: Border color `#E11D48`, box-shadow `0 0 0 3px rgba(225, 29, 72, 0.15)`.

### Order Tracking & Timeline
- Stepped horizontal progression indicator on desktop, vertical progression on mobile.
- Completed and active steps utilize `#E11D48` circular icon markers with animated pulse for "In the Kitchen" and "Out for Delivery". Inactive steps use `#CBD5E1`.

### Tenant Admin Console Elements
- **Data Tables:** Striped-free, white background with subtle horizontal borders (`#F1F5F9`). Numeric columns right-aligned. Status badges vertically centered.
- **Branch/Tenant Switcher:** Fixed header component with store logo, branch name, active status dot, and chevron trigger.