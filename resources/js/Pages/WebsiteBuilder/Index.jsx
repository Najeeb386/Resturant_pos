import React, { useState } from 'react';
import AdminLayout from '../../Layouts/AdminLayout';
import { useForm, usePage, Link } from '@inertiajs/react';
import { 
    Globe, Key, Copy, RefreshCw, ExternalLink, Sliders, Image as ImageIcon, 
    Tag, Palette, CheckCircle2, AlertTriangle, Eye, Upload, Trash2, Plus, Edit3, Lock, ShieldCheck, ShoppingCart, Truck, Clock, LayoutGrid, Check
} from 'lucide-react';

export default function WebsiteBuilderIndex({ restaurant, website, contents = [], apiUrl, publicStoreUrl, hasAccess }) {
    const [activeTab, setActiveTab] = useState('templates');
    const [copiedKey, setCopiedKey] = useState(false);
    const [copiedUrl, setCopiedUrl] = useState(false);
    const [isAddContentOpen, setIsAddContentOpen] = useState(false);
    const [contentModalType, setContentModalType] = useState('slider');

    // Branding & Settings Form
    const settingsForm = useForm({
        id: website?.id || '',
        template_id: website?.template_id || 'modern',
        subdomain_slug: website?.subdomain_slug || '',
        hero_title: website?.hero_title || '',
        hero_subtitle: website?.hero_subtitle || '',
        about_us: website?.about_us || '',
        phone: website?.phone || '',
        email: website?.email || '',
        address: website?.address || '',
        business_hours: website?.business_hours || '',
        primary_color: website?.primary_color || '#f97316',
        secondary_color: website?.secondary_color || '#0b1c30',
        delivery_enabled: website?.delivery_enabled ?? true,
        pickup_enabled: website?.pickup_enabled ?? true,
        delivery_fee: website?.delivery_fee || 0.00,
        min_order_amount: website?.min_order_amount || 0.00,
        custom_domain: website?.custom_domain || '',
        logo_file: null,
        banner_file: null,
    });

    // Content Item Form (Sliders/Banners/Offers)
    const contentForm = useForm({
        type: 'slider',
        title: '',
        subtitle: '',
        link_url: '',
        badge_text: '',
        image_file: null,
    });

    const copyToClipboard = (text, type) => {
        navigator.clipboard.writeText(text);
        if (type === 'key') {
            setCopiedKey(true);
            setTimeout(() => setCopiedKey(false), 2000);
        } else {
            setCopiedUrl(true);
            setTimeout(() => setCopiedUrl(false), 2000);
        }
    };

    const handleSaveSettings = (e) => {
        e.preventDefault();
        settingsForm.post('/website-builder/settings', {
            preserveScroll: true,
            forceFormData: true,
        });
    };

    const handleRegenerateKey = () => {
        if (confirm('Are you sure you want to regenerate your API Key? Websites using the old key will need to be updated with the new key.')) {
            useForm().post('/website-builder/regenerate-key', { preserveScroll: true });
        }
    };

    const handleToggleActive = () => {
        useForm().post('/website-builder/toggle-active', { preserveScroll: true });
    };

    const handleCreateContent = (e) => {
        e.preventDefault();
        contentForm.post('/website-builder/content', {
            preserveScroll: true,
            forceFormData: true,
            onSuccess: () => {
                setIsAddContentOpen(false);
                contentForm.reset();
            }
        });
    };

    const handleDeleteContent = (id) => {
        if (confirm('Delete this website banner/offer item?')) {
            useForm().delete(`/website-builder/content/${id}`, { preserveScroll: true });
        }
    };

    if (!hasAccess) {
        return (
            <AdminLayout>
                <div className="max-w-3xl mx-auto my-12 bg-white border border-amber-200 rounded-3xl p-8 shadow-xl text-center">
                    <div className="w-16 h-16 bg-amber-100 text-amber-600 rounded-2xl flex items-center justify-center mx-auto mb-4 shadow-sm">
                        <Lock className="w-8 h-8" />
                    </div>
                    <h2 className="text-2xl font-bold text-gray-900 mb-2">
                        Website Builder Module Locked 🔒
                    </h2>
                    <p className="text-gray-600 mb-6 max-w-md mx-auto text-sm leading-relaxed">
                        The <strong>DineDesk Website Builder & Multi-Tenant Web Ordering Module</strong> is only available for restaurants subscribed to a <strong>Web Plan</strong> (or higher tier).
                    </p>
                    <div className="flex justify-center gap-4">
                        <Link 
                            href="/dashboard" 
                            className="px-6 py-3 bg-gray-900 text-white font-bold rounded-xl hover:bg-gray-800 transition-colors inline-flex items-center gap-2 text-sm shadow-md"
                        >
                            Return to Dashboard
                        </Link>
                    </div>
                </div>
            </AdminLayout>
        );
    }

    return (
        <AdminLayout>
            <div className="max-w-6xl mx-auto space-y-6 pb-12">
                {/* Header Strip */}
                <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 bg-white p-6 rounded-3xl border border-slate-200 shadow-xs">
                    <div>
                        <div className="flex items-center gap-2">
                            <span className="p-2 rounded-xl bg-orange-100 text-orange-600">
                                <Globe className="w-6 h-6" />
                            </span>
                            <div>
                                <h1 className="text-2xl font-bold text-slate-900">DineDesk Website Builder</h1>
                                <p className="text-xs text-slate-500">Manage your online restaurant storefront, API credentials, banners, and online web orders.</p>
                            </div>
                        </div>
                    </div>

                    <div className="flex items-center gap-3">
                        {website && (
                            <button
                                onClick={handleToggleActive}
                                className={`px-4 py-2 rounded-xl text-xs font-bold transition-all flex items-center gap-1.5 shadow-xs ${
                                    website.is_active 
                                        ? 'bg-emerald-100 text-emerald-800 hover:bg-emerald-200' 
                                        : 'bg-rose-100 text-rose-800 hover:bg-rose-200'
                                }`}
                            >
                                <span className={`w-2 h-2 rounded-full ${website.is_active ? 'bg-emerald-600 animate-pulse' : 'bg-rose-600'}`}></span>
                                {website.is_active ? 'Website Live & Published' : 'Website Disabled'}
                            </button>
                        )}
                        <a
                            href={publicStoreUrl}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="px-4 py-2 bg-orange-600 hover:bg-orange-700 text-white text-xs font-bold rounded-xl shadow-md transition-all flex items-center gap-1.5"
                        >
                            <ExternalLink className="w-4 h-4" />
                            View Public Storefront
                        </a>
                    </div>
                </div>

                {/* Tab Navigation Pill Bar */}
                <div className="flex items-center gap-2 border-b border-slate-200 overflow-x-auto pb-2">
                    {[
                        { id: 'templates', label: 'Website Templates', icon: LayoutGrid },
                        { id: 'credentials', label: 'API Credentials & Provisioning', icon: Key },
                        { id: 'branding', label: 'Branding & Store Info', icon: Palette },
                        { id: 'sliders', label: 'Sliders & Banners', icon: Sliders },
                        { id: 'offers', label: 'Offers & Promotions', icon: Tag },
                        { id: 'preview', label: 'Live Storefront Preview', icon: Eye },
                    ].map(tab => {
                        const Icon = tab.icon;
                        const isActive = activeTab === tab.id;
                        return (
                            <button
                                key={tab.id}
                                onClick={() => setActiveTab(tab.id)}
                                className={`flex items-center gap-2 px-4 py-2.5 rounded-xl text-xs font-bold transition-all whitespace-nowrap ${
                                    isActive
                                        ? 'bg-slate-900 text-white shadow-sm'
                                        : 'bg-white text-slate-600 hover:bg-slate-100 border border-slate-200'
                                }`}
                            >
                                <Icon className="w-4 h-4" />
                                <span>{tab.label}</span>
                            </button>
                        );
                    })}
                </div>

                {/* TAB 0: WEBSITE TEMPLATES SELECTOR */}
                {activeTab === 'templates' && (
                    <div className="space-y-6">
                        <div className="bg-white p-6 sm:p-8 rounded-3xl border border-slate-200 shadow-xs space-y-6">
                            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-slate-100 pb-5">
                                <div>
                                    <h3 className="text-lg font-bold text-slate-900 flex items-center gap-2">
                                        <LayoutGrid className="w-5 h-5 text-orange-600" /> Select Storefront Website Template
                                    </h3>
                                    <p className="text-xs text-slate-500 mt-1">
                                        Choose from 4 professionally crafted web layouts. Your public storefront at <code className="bg-slate-100 px-1 py-0.5 rounded text-orange-600 font-bold">/store/{website?.subdomain_slug}</code> will instantly adapt to your chosen template.
                                    </p>
                                </div>
                                <button
                                    onClick={handleSaveSettings}
                                    disabled={settingsForm.processing}
                                    className="px-6 py-3 bg-orange-600 hover:bg-orange-700 text-white font-bold text-xs rounded-xl shadow-md transition-all shrink-0"
                                >
                                    {settingsForm.processing ? 'Saving Template...' : 'Apply & Save Selected Template'}
                                </button>
                            </div>

                            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                                {[
                                    {
                                        id: 'modern',
                                        name: 'Template 01: Stitch Culinary Vibrant POS & Grill',
                                        badge: 'Recommended / Official Template 01',
                                        description: 'Official DineDesk Template 01 designed with Material Symbols, Outfit & Inter typography, flash promo banners, 3-step checkout stepper, Pakistani payment matrix (JazzCash, EasyPaisa, Raast, COD), and live KDS sync.',
                                        themeBg: 'bg-gradient-to-br from-rose-50 to-amber-50 border-rose-200',
                                        headerBg: 'bg-[#0b1c30] text-white',
                                        accent: 'bg-[#e11d48]',
                                        previewBadges: ['Stitch Design System', 'Pakistani Gateways', 'Live KDS Stepper'],
                                    },
                                    {
                                        id: 'minimal',
                                        name: 'Minimalist Bistro & Fine Dining',
                                        badge: 'Elegant & Clean',
                                        description: 'Serene warm muted backdrop, typography emphasis, compact list-like menu cards, and minimalist bottom action bar. Perfect for cafes, bistros, and high-end dining.',
                                        themeBg: 'bg-gradient-to-br from-stone-50 to-amber-50/40 border-stone-300',
                                        headerBg: 'bg-stone-900 text-stone-100',
                                        accent: 'bg-amber-700',
                                        previewBadges: ['Warm Palette', 'Serif Headings', 'Compact Grid'],
                                    },
                                    {
                                        id: 'dark_luxury',
                                        name: 'Dark Luxury Lounge & Bar',
                                        badge: 'Dark Theme / Neon',
                                        description: 'Sleek obsidian black theme with glowing neon primary accents, glassmorphic translucent card overlays, and premium ambient visuals. Ideal for steak houses, bars, and lounges.',
                                        themeBg: 'bg-gradient-to-br from-slate-950 to-slate-900 border-slate-800 text-white',
                                        headerBg: 'bg-slate-950 border-b border-slate-800 text-white',
                                        accent: 'bg-orange-500 shadow-[0_0_12px_rgba(249,115,22,0.5)]',
                                        previewBadges: ['Obsidian Dark Mode', 'Neon Accents', 'Glassmorphism'],
                                    },
                                    {
                                        id: 'express',
                                        name: 'Express QSR Fast Food',
                                        badge: 'Fast Order / High Volume',
                                        description: 'Ultra-compact fast order interface with quick add-to-cart badges, deals banner carousel, sticky floating bottom cart counter, and high-contrast order buttons.',
                                        themeBg: 'bg-gradient-to-br from-blue-50 to-indigo-50 border-blue-200',
                                        headerBg: 'bg-blue-900 text-white',
                                        accent: 'bg-emerald-600',
                                        previewBadges: ['Quick Add Tiles', 'Top Deals Bar', 'Express Checkout'],
                                    },
                                ].map(template => {
                                    const isSelected = settingsForm.data.template_id === template.id;
                                    return (
                                        <div
                                            key={template.id}
                                            onClick={() => settingsForm.setData('template_id', template.id)}
                                            className={`cursor-pointer rounded-3xl p-6 border-2 transition-all relative flex flex-col justify-between space-y-4 ${
                                                isSelected
                                                    ? 'border-orange-500 shadow-xl ring-2 ring-orange-500/20 bg-white'
                                                    : 'border-slate-200 hover:border-slate-300 bg-slate-50/50 hover:bg-white'
                                            }`}
                                        >
                                            {/* Selection Header */}
                                            <div className="space-y-3">
                                                <div className="flex items-center justify-between">
                                                    <span className={`text-[10px] font-extrabold uppercase tracking-wider px-3 py-1 rounded-full ${
                                                        isSelected ? 'bg-orange-500 text-white' : 'bg-slate-200 text-slate-700'
                                                    }`}>
                                                        {template.badge}
                                                    </span>
                                                    <div className={`w-6 h-6 rounded-full flex items-center justify-center border transition-all ${
                                                        isSelected ? 'bg-orange-500 border-orange-500 text-white' : 'border-slate-300 bg-white text-transparent'
                                                    }`}>
                                                        <Check className="w-4 h-4 stroke-[3]" />
                                                    </div>
                                                </div>

                                                <h4 className="text-lg font-black text-slate-900">{template.name}</h4>
                                                <p className="text-xs text-slate-500 leading-relaxed">{template.description}</p>
                                            </div>

                                            {/* Mini Visual Preview Mockup */}
                                            <div className={`rounded-2xl p-4 border overflow-hidden space-y-3 ${template.themeBg}`}>
                                                {/* Mock Header */}
                                                <div className={`rounded-xl p-2.5 flex items-center justify-between text-xs font-bold ${template.headerBg}`}>
                                                    <div className="flex items-center gap-2">
                                                        <div className={`w-5 h-5 rounded-lg ${template.accent}`}></div>
                                                        <span className="text-[11px]">{restaurant.name}</span>
                                                    </div>
                                                    <span className={`px-2 py-0.5 rounded-lg text-[10px] text-white ${template.accent}`}>
                                                        Cart (2)
                                                    </span>
                                                </div>

                                                {/* Mock Cards */}
                                                <div className="grid grid-cols-2 gap-2">
                                                    <div className="p-2.5 rounded-xl bg-white/80 backdrop-blur-xs border border-black/5 space-y-1.5 shadow-2xs">
                                                        <div className="h-10 bg-slate-200/70 rounded-lg w-full"></div>
                                                        <div className="h-2.5 bg-slate-400/50 rounded-full w-3/4"></div>
                                                        <div className={`h-5 rounded-md ${template.accent} opacity-90`}></div>
                                                    </div>
                                                    <div className="p-2.5 rounded-xl bg-white/80 backdrop-blur-xs border border-black/5 space-y-1.5 shadow-2xs">
                                                        <div className="h-10 bg-slate-200/70 rounded-lg w-full"></div>
                                                        <div className="h-2.5 bg-slate-400/50 rounded-full w-3/4"></div>
                                                        <div className={`h-5 rounded-md ${template.accent} opacity-90`}></div>
                                                    </div>
                                                </div>
                                            </div>

                                            {/* Feature Badges */}
                                            <div className="flex items-center gap-1.5 flex-wrap pt-2">
                                                {template.previewBadges.map((badge, idx) => (
                                                    <span key={idx} className="text-[10px] font-bold text-slate-500 bg-slate-100 px-2.5 py-0.5 rounded-md border border-slate-200">
                                                        {badge}
                                                    </span>
                                                ))}
                                            </div>
                                        </div>
                                    );
                                })}
                            </div>
                        </div>
                    </div>
                )}

                {/* TAB 1: API CREDENTIALS & PROVISIONING */}
                {activeTab === 'credentials' && (
                    <div className="space-y-6">
                        <div className="bg-white p-6 sm:p-8 rounded-3xl border border-slate-200 shadow-xs space-y-6">
                            <div>
                                <h3 className="text-lg font-bold text-slate-900 flex items-center gap-2">
                                    <Key className="w-5 h-5 text-orange-600" /> DineDesk Web API Credentials & Endpoint Config
                                </h3>
                                <p className="text-xs text-slate-500 mt-1">
                                    Use these credentials to connect your custom web storefront or mobile apps to DineDesk's real-time ordering and menu API.
                                </p>
                            </div>

                            {/* Public Storefront URL Card */}
                            <div className="p-4 bg-slate-50 border border-slate-200 rounded-2xl space-y-2">
                                <label className="block text-xs font-bold uppercase tracking-wider text-slate-700">
                                    Public Restaurant Storefront Web URL
                                </label>
                                <div className="flex items-center gap-2">
                                    <input
                                        type="text"
                                        readOnly
                                        value={publicStoreUrl}
                                        className="flex-1 bg-white border border-slate-300 rounded-xl px-4 py-2 text-xs font-mono font-bold text-slate-800"
                                    />
                                    <button
                                        onClick={() => copyToClipboard(publicStoreUrl, 'url')}
                                        className="px-3.5 py-2 bg-slate-200 hover:bg-slate-300 text-slate-800 text-xs font-bold rounded-xl transition-all flex items-center gap-1.5"
                                    >
                                        <Copy className="w-4 h-4" />
                                        {copiedUrl ? 'Copied!' : 'Copy URL'}
                                    </button>
                                </div>
                                <span className="text-[11px] text-slate-400 block">
                                    Customers can visit this link directly to view your menu and place online orders.
                                </span>
                            </div>

                            {/* API Endpoint Base URL */}
                            <div className="p-4 bg-slate-50 border border-slate-200 rounded-2xl space-y-2">
                                <label className="block text-xs font-bold uppercase tracking-wider text-slate-700">
                                    RESTful API Base Endpoint URL
                                </label>
                                <div className="flex items-center gap-2">
                                    <input
                                        type="text"
                                        readOnly
                                        value={apiUrl}
                                        className="flex-1 bg-white border border-slate-300 rounded-xl px-4 py-2 text-xs font-mono font-bold text-slate-800"
                                    />
                                </div>
                                <span className="text-[11px] text-slate-400 block">
                                    Consumable Endpoints: <code className="bg-slate-200 px-1 py-0.5 rounded text-orange-600 font-bold">/config</code>, <code className="bg-slate-200 px-1 py-0.5 rounded text-orange-600 font-bold">/menu</code>, <code className="bg-slate-200 px-1 py-0.5 rounded text-orange-600 font-bold">/offers</code>, <code className="bg-slate-200 px-1 py-0.5 rounded text-orange-600 font-bold">POST /orders</code>
                                </span>
                            </div>

                            {/* Secret API Key */}
                            <div className="p-4 bg-orange-50/50 border border-orange-200 rounded-2xl space-y-2">
                                <label className="block text-xs font-bold uppercase tracking-wider text-orange-950 flex items-center gap-1.5">
                                    <ShieldCheck className="w-4 h-4 text-orange-600" /> Restaurant Secret API Authentication Key
                                </label>
                                <div className="flex items-center gap-2">
                                    <input
                                        type="text"
                                        readOnly
                                        value={website?.api_key || ''}
                                        className="flex-1 bg-white border border-orange-200 rounded-xl px-4 py-2 text-xs font-mono font-bold text-orange-900"
                                    />
                                    <button
                                        onClick={() => copyToClipboard(website?.api_key || '', 'key')}
                                        className="px-3.5 py-2 bg-orange-600 hover:bg-orange-700 text-white text-xs font-bold rounded-xl transition-all flex items-center gap-1.5 shadow-sm"
                                    >
                                        <Copy className="w-4 h-4" />
                                        {copiedKey ? 'Copied!' : 'Copy Key'}
                                    </button>
                                    <button
                                        onClick={handleRegenerateKey}
                                        className="px-3 py-2 bg-white hover:bg-orange-100 text-orange-700 border border-orange-300 text-xs font-bold rounded-xl transition-all flex items-center gap-1"
                                        title="Regenerate API Key"
                                    >
                                        <RefreshCw className="w-4 h-4" />
                                        Regenerate
                                    </button>
                                </div>
                                <span className="text-[11px] text-orange-800/80 block">
                                    Include header <code className="bg-white px-1.5 py-0.5 rounded text-orange-900 font-mono font-bold">X-DineDesk-API-Key: {website?.api_key || ''}</code> when calling API endpoints from custom external websites.
                                </span>
                            </div>
                        </div>
                    </div>
                )}

                {/* TAB 2: BRANDING & STORE INFO */}
                {activeTab === 'branding' && (
                    <form onSubmit={handleSaveSettings} className="bg-white p-6 sm:p-8 rounded-3xl border border-slate-200 shadow-xs space-y-6">
                        <h3 className="text-lg font-bold text-slate-900 flex items-center gap-2">
                            <Palette className="w-5 h-5 text-orange-600" /> Store Branding, Theme Colors & Information
                        </h3>

                        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Subdomain Slug <span className="text-red-500">*</span></label>
                                <input
                                    type="text"
                                    value={settingsForm.data.subdomain_slug}
                                    onChange={e => settingsForm.setData('subdomain_slug', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl px-4 py-2.5 text-xs font-mono font-bold"
                                    placeholder="e.g. tasty-bite-restaurant"
                                    required
                                />
                                <span className="text-[11px] text-slate-400">Determines your URL path: <code className="text-orange-600">/store/{settingsForm.data.subdomain_slug || 'slug'}</code></span>
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Custom Domain Name (Optional)</label>
                                <input
                                    type="text"
                                    value={settingsForm.data.custom_domain}
                                    onChange={e => settingsForm.setData('custom_domain', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl px-4 py-2.5 text-xs font-mono"
                                    placeholder="e.g. order.tastybite.com"
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Hero Title Banner Headline</label>
                                <input
                                    type="text"
                                    value={settingsForm.data.hero_title}
                                    onChange={e => settingsForm.setData('hero_title', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl px-4 py-2.5 text-xs"
                                    placeholder="e.g. Welcome to Tasty Station"
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Hero Subtitle / Tagline</label>
                                <input
                                    type="text"
                                    value={settingsForm.data.hero_subtitle}
                                    onChange={e => settingsForm.setData('hero_subtitle', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl px-4 py-2.5 text-xs"
                                    placeholder="e.g. Order fresh gourmet burgers and artisan pizzas online."
                                />
                            </div>

                            <div className="md:col-span-2">
                                <label className="block text-xs font-bold text-slate-700 mb-1">About Us Description</label>
                                <textarea
                                    rows="3"
                                    value={settingsForm.data.about_us}
                                    onChange={e => settingsForm.setData('about_us', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl p-3 text-xs leading-relaxed"
                                    placeholder="Describe your restaurant history, ingredients quality, and story..."
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Contact Phone</label>
                                <input
                                    type="text"
                                    value={settingsForm.data.phone}
                                    onChange={e => settingsForm.setData('phone', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl px-4 py-2 text-xs"
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Contact Email</label>
                                <input
                                    type="email"
                                    value={settingsForm.data.email}
                                    onChange={e => settingsForm.setData('email', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl px-4 py-2 text-xs"
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Store Address</label>
                                <input
                                    type="text"
                                    value={settingsForm.data.address}
                                    onChange={e => settingsForm.setData('address', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl px-4 py-2 text-xs"
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Operating Business Hours</label>
                                <input
                                    type="text"
                                    value={settingsForm.data.business_hours}
                                    onChange={e => settingsForm.setData('business_hours', e.target.value)}
                                    className="w-full border border-slate-300 rounded-xl px-4 py-2 text-xs"
                                    placeholder="11:00 AM - 11:00 PM"
                                />
                            </div>

                            {/* Color Pickers */}
                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Primary Theme Color</label>
                                <div className="flex items-center gap-3">
                                    <input
                                        type="color"
                                        value={settingsForm.data.primary_color}
                                        onChange={e => settingsForm.setData('primary_color', e.target.value)}
                                        className="w-10 h-10 rounded-xl cursor-pointer border border-slate-300 p-1"
                                    />
                                    <input
                                        type="text"
                                        value={settingsForm.data.primary_color}
                                        onChange={e => settingsForm.setData('primary_color', e.target.value)}
                                        className="w-28 border border-slate-300 rounded-xl px-3 py-2 text-xs font-mono"
                                    />
                                </div>
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Secondary Theme Color</label>
                                <div className="flex items-center gap-3">
                                    <input
                                        type="color"
                                        value={settingsForm.data.secondary_color}
                                        onChange={e => settingsForm.setData('secondary_color', e.target.value)}
                                        className="w-10 h-10 rounded-xl cursor-pointer border border-slate-300 p-1"
                                    />
                                    <input
                                        type="text"
                                        value={settingsForm.data.secondary_color}
                                        onChange={e => settingsForm.setData('secondary_color', e.target.value)}
                                        className="w-28 border border-slate-300 rounded-xl px-3 py-2 text-xs font-mono"
                                    />
                                </div>
                            </div>

                            {/* Delivery Options & Minimums */}
                            <div className="md:col-span-2 p-4 bg-slate-50 border border-slate-200 rounded-2xl grid grid-cols-1 sm:grid-cols-4 gap-4">
                                <div className="flex items-center gap-2">
                                    <input
                                        type="checkbox"
                                        id="delivery_enabled"
                                        checked={settingsForm.data.delivery_enabled}
                                        onChange={e => settingsForm.setData('delivery_enabled', e.target.checked)}
                                        className="w-4 h-4 rounded text-orange-600"
                                    />
                                    <label htmlFor="delivery_enabled" className="text-xs font-bold text-slate-800">Allow Delivery Orders</label>
                                </div>

                                <div className="flex items-center gap-2">
                                    <input
                                        type="checkbox"
                                        id="pickup_enabled"
                                        checked={settingsForm.data.pickup_enabled}
                                        onChange={e => settingsForm.setData('pickup_enabled', e.target.checked)}
                                        className="w-4 h-4 rounded text-orange-600"
                                    />
                                    <label htmlFor="pickup_enabled" className="text-xs font-bold text-slate-800">Allow Pickup Orders</label>
                                </div>

                                <div>
                                    <label className="block text-[11px] font-bold text-slate-600 mb-1">Delivery Fee ({restaurant.currency_symbol || 'Rs'})</label>
                                    <input
                                        type="number"
                                        step="0.01"
                                        value={settingsForm.data.delivery_fee}
                                        onChange={e => settingsForm.setData('delivery_fee', e.target.value)}
                                        className="w-full border border-slate-300 rounded-xl px-3 py-1.5 text-xs font-bold"
                                    />
                                </div>

                                <div>
                                    <label className="block text-[11px] font-bold text-slate-600 mb-1">Min Order Amount ({restaurant.currency_symbol || 'Rs'})</label>
                                    <input
                                        type="number"
                                        step="0.01"
                                        value={settingsForm.data.min_order_amount}
                                        onChange={e => settingsForm.setData('min_order_amount', e.target.value)}
                                        className="w-full border border-slate-300 rounded-xl px-3 py-1.5 text-xs font-bold"
                                    />
                                </div>
                            </div>
                        </div>

                        <div className="pt-2">
                            <button
                                type="submit"
                                disabled={settingsForm.processing}
                                className="px-6 py-3 bg-orange-600 hover:bg-orange-700 text-white font-bold text-xs rounded-xl shadow-md transition-all"
                            >
                                {settingsForm.processing ? 'Saving Branding...' : 'Save Branding & Settings'}
                            </button>
                        </div>
                    </form>
                )}

                {/* TAB 3: SLIDERS & BANNERS */}
                {activeTab === 'sliders' && (
                    <div className="bg-white p-6 sm:p-8 rounded-3xl border border-slate-200 shadow-xs space-y-6">
                        <div className="flex items-center justify-between">
                            <div>
                                <h3 className="text-lg font-bold text-slate-900 flex items-center gap-2">
                                    <Sliders className="w-5 h-5 text-orange-600" /> Hero Sliders & Promotional Banners
                                </h3>
                                <p className="text-xs text-slate-500 mt-0.5">Upload carousel images and visual banners displayed on your storefront homepage.</p>
                            </div>
                            <button
                                onClick={() => {
                                    setContentModalType('slider');
                                    contentForm.setData('type', 'slider');
                                    setIsAddContentOpen(true);
                                }}
                                className="px-4 py-2 bg-orange-600 hover:bg-orange-700 text-white font-bold text-xs rounded-xl shadow-md transition-all flex items-center gap-1.5"
                            >
                                <Plus className="w-4 h-4" /> Add Slider / Banner
                            </button>
                        </div>

                        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                            {contents.filter(c => c.type === 'slider' || c.type === 'banner').map(item => (
                                <div key={item.id} className="border border-slate-200 rounded-2xl overflow-hidden bg-slate-50 flex flex-col justify-between">
                                    <div>
                                        {item.image_url ? (
                                            <img src={item.image_url} alt={item.title} className="w-full h-36 object-cover" />
                                        ) : (
                                            <div className="w-full h-36 bg-slate-200 flex items-center justify-center text-slate-400">
                                                <ImageIcon className="w-8 h-8" />
                                            </div>
                                        )}
                                        <div className="p-4 space-y-1">
                                            <div className="flex items-center justify-between">
                                                <span className="text-[10px] uppercase font-bold bg-orange-100 text-orange-800 px-2 py-0.5 rounded-full">{item.type}</span>
                                                {item.badge_text && (
                                                    <span className="text-[10px] font-bold bg-emerald-100 text-emerald-800 px-2 py-0.5 rounded-full">{item.badge_text}</span>
                                                )}
                                            </div>
                                            <h4 className="font-bold text-sm text-slate-900 line-clamp-1">{item.title || 'Untitled Banner'}</h4>
                                            <p className="text-xs text-slate-500 line-clamp-2">{item.subtitle}</p>
                                        </div>
                                    </div>

                                    <div className="p-3 bg-white border-t border-slate-200 flex items-center justify-between">
                                        <span className="text-[11px] text-slate-400 font-mono">Order #{item.sort_order}</span>
                                        <button
                                            onClick={() => handleDeleteContent(item.id)}
                                            className="text-xs text-red-600 hover:text-red-800 font-bold flex items-center gap-1"
                                        >
                                            <Trash2 className="w-3.5 h-3.5" /> Remove
                                        </button>
                                    </div>
                                </div>
                            ))}

                            {contents.filter(c => c.type === 'slider' || c.type === 'banner').length === 0 && (
                                <div className="col-span-full py-12 text-center text-slate-400 border-2 border-dashed border-slate-200 rounded-2xl">
                                    <ImageIcon className="w-10 h-10 mx-auto mb-2 text-slate-300" />
                                    <p className="text-xs font-bold text-slate-600">No sliders or banners added yet.</p>
                                    <p className="text-[11px] text-slate-400">Click "Add Slider / Banner" above to upload promotional images.</p>
                                </div>
                            )}
                        </div>
                    </div>
                )}

                {/* TAB 4: OFFERS & PROMOTIONS */}
                {activeTab === 'offers' && (
                    <div className="bg-white p-6 sm:p-8 rounded-3xl border border-slate-200 shadow-xs space-y-6">
                        <div className="flex items-center justify-between">
                            <div>
                                <h3 className="text-lg font-bold text-slate-900 flex items-center gap-2">
                                    <Tag className="w-5 h-5 text-orange-600" /> Offers, Deals & Promotions
                                </h3>
                                <p className="text-xs text-slate-500 mt-0.5">Manage special discount campaigns displayed prominently on your web storefront.</p>
                            </div>
                            <button
                                onClick={() => {
                                    setContentModalType('offer');
                                    contentForm.setData('type', 'offer');
                                    setIsAddContentOpen(true);
                                }}
                                className="px-4 py-2 bg-orange-600 hover:bg-orange-700 text-white font-bold text-xs rounded-xl shadow-md transition-all flex items-center gap-1.5"
                            >
                                <Plus className="w-4 h-4" /> Create New Offer
                            </button>
                        </div>

                        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                            {contents.filter(c => c.type === 'offer').map(item => (
                                <div key={item.id} className="border border-orange-200 bg-orange-50/40 rounded-2xl p-5 flex flex-col justify-between space-y-3">
                                    <div>
                                        <div className="flex items-center justify-between mb-2">
                                            <span className="text-xs font-bold bg-orange-600 text-white px-2.5 py-0.5 rounded-full">{item.badge_text || 'SPECIAL OFFER'}</span>
                                            <span className="text-[11px] text-slate-400 font-mono">Order #{item.sort_order}</span>
                                        </div>
                                        <h4 className="font-extrabold text-base text-slate-900">{item.title}</h4>
                                        <p className="text-xs text-slate-600 leading-relaxed mt-1">{item.subtitle}</p>
                                    </div>

                                    <div className="pt-2 border-t border-orange-200/60 flex justify-end">
                                        <button
                                            onClick={() => handleDeleteContent(item.id)}
                                            className="text-xs text-red-600 hover:text-red-800 font-bold flex items-center gap-1"
                                        >
                                            <Trash2 className="w-3.5 h-3.5" /> Delete Deal
                                        </button>
                                    </div>
                                </div>
                            ))}

                            {contents.filter(c => c.type === 'offer').length === 0 && (
                                <div className="col-span-full py-12 text-center text-slate-400 border-2 border-dashed border-slate-200 rounded-2xl">
                                    <Tag className="w-10 h-10 mx-auto mb-2 text-slate-300" />
                                    <p className="text-xs font-bold text-slate-600">No active promotional offers created yet.</p>
                                    <p className="text-[11px] text-slate-400">Click "Create New Offer" to add deal banners.</p>
                                </div>
                            )}
                        </div>
                    </div>
                )}

                {/* TAB 5: LIVE STOREFRONT PREVIEW */}
                {activeTab === 'preview' && (
                    <div className="bg-white p-6 rounded-3xl border border-slate-200 shadow-xs space-y-4">
                        <div className="flex items-center justify-between">
                            <div>
                                <h3 className="text-lg font-bold text-slate-900 flex items-center gap-2">
                                    <Eye className="w-5 h-5 text-orange-600" /> Live Web Storefront Preview
                                </h3>
                                <p className="text-xs text-slate-500">Preview how your storefront looks to online customers in real time.</p>
                            </div>
                            <a
                                href={publicStoreUrl}
                                target="_blank"
                                rel="noopener noreferrer"
                                className="px-4 py-2 bg-slate-900 hover:bg-slate-800 text-white text-xs font-bold rounded-xl shadow-md transition-all flex items-center gap-1.5"
                            >
                                <ExternalLink className="w-4 h-4" /> Open Full Screen Storefront
                            </a>
                        </div>

                        <div className="border border-slate-300 rounded-2xl overflow-hidden shadow-inner bg-slate-100 h-[650px]">
                            <iframe
                                src={publicStoreUrl}
                                className="w-full h-full border-none"
                                title="Storefront Live Preview"
                            />
                        </div>
                    </div>
                )}

                {/* ADD SLIDER / OFFER MODAL */}
                {isAddContentOpen && (
                    <div className="fixed inset-0 z-50 bg-slate-950/60 backdrop-blur-xs flex items-center justify-center p-4">
                        <div className="bg-white rounded-3xl max-w-lg w-full p-6 space-y-4 shadow-2xl border border-slate-100">
                            <div className="flex items-center justify-between border-b border-slate-100 pb-3">
                                <h3 className="font-bold text-base text-slate-900 capitalize">
                                    Add New {contentForm.data.type}
                                </h3>
                                <button onClick={() => setIsAddContentOpen(false)} className="text-slate-400 hover:text-slate-600">✕</button>
                            </div>

                            <form onSubmit={handleCreateContent} className="space-y-4">
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 mb-1">Title / Headline</label>
                                    <input
                                        type="text"
                                        value={contentForm.data.title}
                                        onChange={e => contentForm.setData('title', e.target.value)}
                                        className="w-full border border-slate-300 rounded-xl px-3 py-2 text-xs"
                                        placeholder="e.g. Flat 20% Off Weekend Deal"
                                        required
                                    />
                                </div>

                                <div>
                                    <label className="block text-xs font-bold text-slate-700 mb-1">Subtitle / Details</label>
                                    <input
                                        type="text"
                                        value={contentForm.data.subtitle}
                                        onChange={e => contentForm.setData('subtitle', e.target.value)}
                                        className="w-full border border-slate-300 rounded-xl px-3 py-2 text-xs"
                                        placeholder="e.g. Valid on all orders above Rs 1,500"
                                    />
                                </div>

                                <div>
                                    <label className="block text-xs font-bold text-slate-700 mb-1">Badge Text (Optional)</label>
                                    <input
                                        type="text"
                                        value={contentForm.data.badge_text}
                                        onChange={e => contentForm.setData('badge_text', e.target.value)}
                                        className="w-full border border-slate-300 rounded-xl px-3 py-2 text-xs"
                                        placeholder="e.g. HOT DEAL / LIMITED TIME"
                                    />
                                </div>

                                {contentForm.data.type !== 'offer' && (
                                    <div>
                                        <label className="block text-xs font-bold text-slate-700 mb-1">Image File Upload</label>
                                        <input
                                            type="file"
                                            accept="image/*"
                                            onChange={e => contentForm.setData('image_file', e.target.files[0])}
                                            className="w-full text-xs text-slate-600 border border-slate-300 rounded-xl px-3 py-2 bg-slate-50"
                                        />
                                    </div>
                                )}

                                <div className="pt-2 flex justify-end gap-2">
                                    <button
                                        type="button"
                                        onClick={() => setIsAddContentOpen(false)}
                                        className="px-4 py-2 text-xs font-bold text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl"
                                    >
                                        Cancel
                                    </button>
                                    <button
                                        type="submit"
                                        disabled={contentForm.processing}
                                        className="px-5 py-2 text-xs font-bold text-white bg-orange-600 hover:bg-orange-700 rounded-xl shadow-md"
                                    >
                                        {contentForm.processing ? 'Saving...' : 'Add Item'}
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                )}
            </div>
        </AdminLayout>
    );
}
