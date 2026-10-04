import React, { useState } from 'react';
import { Head, Link } from '@inertiajs/react';

export default function Landing({ plans = [], currencySymbol = '$' }) {
    const [billingCycle, setBillingCycle] = useState('monthly'); // 'monthly' | 'annual'
    const [selectedTable, setSelectedTable] = useState('T-01');
    const [openFaq, setOpenFaq] = useState(0);
    const [showDownloadMenu, setShowDownloadMenu] = useState(false);
    const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

    // Fallback plans if DB plans are empty
    const displayPlans = plans.length > 0 ? plans : [
        {
            id: 1,
            name: 'Starter Plan',
            price_monthly: 2500,
            price_annual: 2000,
            billing_cycle: 'monthly',
            max_users: 2,
            max_branches: 1,
            tag: 'Small Outlets',
            description: 'Ideal for small cafes, takeaway counters, and food trucks looking for quick offline billing.',
            features: [
                'Up to 2 Staff Members',
                '1 Location',
                'Floor & table management',
                'POS billing & receipt printing',
                'Digital menu management',
                'Basic inventory tracking',
                'Daily expenses logging',
                'Standard sales reports'
            ]
        },
        {
            id: 2,
            name: 'Business Plan',
            price_monthly: 5000,
            price_annual: 4000,
            billing_cycle: 'monthly',
            max_users: 10,
            max_branches: 1,
            featured: true,
            tag: 'High Volume',
            description: 'For busy restaurants, bistros, and high-volume dining outlets requiring complete kitchen harmony.',
            features: [
                'Up to 10 Staff Members (Custom Roles)',
                '1 Location (Multi-Terminal Sync)',
                'POS billing & fast split checks',
                'Advanced floor & table maps',
                'Kitchen: KDS System & multi-station KOTs',
                'Real-time order tracking & history',
                'Central menu management & modifiers',
                'Recipe-level inventory & waste logging',
                'Vendor expenses & purchase orders',
                'Automated EOD sales reports',
                'Staff shifts & attendance tracking',
                'QR Contactless Guest Menus'
            ]
        },
        {
            id: 3,
            name: 'Enterprise Plan',
            price_monthly: 7500,
            price_annual: 6000,
            billing_cycle: 'monthly',
            max_users: 'Unlimited',
            max_branches: 'Multi-Location',
            tag: 'Franchises',
            description: 'For multi-outlet franchises, bars, microbreweries, and large enterprise culinary teams.',
            features: [
                'Unlimited Staff Members',
                'Multi-location centralized console',
                'POS billing engine with audit trails',
                'Multi-zone tables & outdoor patio routing',
                'QR ordering with pay-at-table gateways',
                'Kitchen KDS stations with order bumping',
                'Live orders & delivery aggregator sync',
                'Multi-brand dynamic menu sync',
                'Commissary & warehouse inventory',
                'Custom reports & GST filing exports',
                'AI 3D Menu & visual analytics'
            ]
        }
    ];

    const faqs = [
        {
            q: "Does DineDesk really work when the internet goes down?",
            a: "Yes, absolutely. DineDesk stores all active menus, orders, tables, and receipts on your local terminal SQLite engine. You can print KOTs, generate bills, and accept cash/card payments with zero connection. Everything syncs to cloud servers automatically when your link is restored."
        },
        {
            q: "Can I use my existing thermal printers and Windows / Android tablets?",
            a: "DineDesk runs natively on Windows 10/11, macOS, and Android 8+. You do not need to buy proprietary hardware. Connect your existing USB, Ethernet, or Bluetooth 80mm/58mm thermal printers in under 60 seconds."
        },
        {
            q: "How do multi-station Kitchen Order Tickets (KOTs) work?",
            a: "You can map menu categories to designated kitchen stations (e.g., Tandoor, Bar, Desserts, Main Line). When a waiter punches an order, items route automatically to their respective screens or thermal printers simultaneously."
        },
        {
            q: "Can I import my existing menu and customer database?",
            a: "Yes, we provide 1-click Excel/CSV importers. Our onboarding team also provides free concierge menu setup during your 14-day trial period."
        },
        {
            q: "How does local LAN mesh sync work across multiple terminals?",
            a: "When broadband internet disconnects, DineDesk terminals automatically form a peer-to-peer local network mesh. Orders punched on any tablet or POS register sync instantly across kitchen displays and secondary billing counters over local Wi-Fi/Ethernet."
        }
    ];

    return (
        <div className="min-h-screen bg-[#F8F9FF] font-['Plus_Jakarta_Sans',sans-serif] text-[#0B1C30] antialiased selection:bg-[#F97316]/20 selection:text-[#EA580C]">
            <Head title="DineDesk - Modern Restaurant Management Platform & Offline POS" />

            {/* HEADER / NAVIGATION (Single-Page Navigation Anchors) */}
            <header className="fixed top-0 left-0 w-full z-50 bg-[#F8F9FF]/90 backdrop-blur-xl border-b border-[#E2E8F0]/80 shadow-[0_1px_8px_rgba(0,0,0,0.04)]">
                <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8 h-20 flex items-center justify-between gap-4">
                    {/* Brand Logo */}
                    <div className="flex items-center gap-6">
                        <a href="#" className="flex items-center gap-3 group">
                            <div className="w-10 h-10 rounded-xl bg-[#F97316] flex items-center justify-center shadow-md shadow-[#F97316]/25 group-hover:scale-105 transition-transform">
                                <span className="material-symbols-outlined text-white text-[22px]">dinner_dining</span>
                            </div>
                            <div className="flex flex-col">
                                <span className="text-xl font-extrabold text-[#0B1C30] leading-tight tracking-tight">
                                    Dine<span className="text-[#F97316]">Desk</span>
                                </span>
                                <span className="text-[11px] font-semibold text-[#584237] tracking-wider uppercase">POS & Restaurant OS</span>
                            </div>
                        </a>

                        {/* Navigation Links */}
                        <nav className="hidden xl:flex items-center gap-2 ml-4">
                            <a href="#features" className="text-sm font-semibold text-[#565E74] hover:text-[#0B1C30] hover:bg-[#EFF4FF] px-3.5 py-2 rounded-xl transition-all">Features</a>
                            <a href="#pos-and-hardware" className="text-sm font-semibold text-[#565E74] hover:text-[#0B1C30] hover:bg-[#EFF4FF] px-3.5 py-2 rounded-xl transition-all">POS & Hardware</a>
                            <a href="#kds-system" className="text-sm font-semibold text-[#565E74] hover:text-[#0B1C30] hover:bg-[#EFF4FF] px-3.5 py-2 rounded-xl transition-all">KDS System</a>
                            <a href="#pricing" className="text-sm font-semibold text-[#565E74] hover:text-[#0B1C30] hover:bg-[#EFF4FF] px-3.5 py-2 rounded-xl transition-all">Pricing</a>
                            <a href="#testimonials" className="text-sm font-semibold text-[#565E74] hover:text-[#0B1C30] hover:bg-[#EFF4FF] px-3.5 py-2 rounded-xl transition-all">Testimonials</a>
                            <a href="#documentation" className="text-sm font-semibold text-[#565E74] hover:text-[#0B1C30] hover:bg-[#EFF4FF] px-3.5 py-2 rounded-xl transition-all">Documentation</a>
                        </nav>
                    </div>

                    {/* Action Items Right */}
                    <div className="flex items-center gap-3">
                        {/* Download Apps Dropdown Trigger */}
                        <div className="relative">
                            <button
                                type="button"
                                onClick={() => setShowDownloadMenu(!showDownloadMenu)}
                                className="hidden lg:flex items-center gap-2 bg-[#EFF4FF] hover:bg-[#E5EEFF] text-[#0B1C30] font-semibold text-xs px-4 py-2.5 rounded-xl border border-[#DCE9FF] transition-all shadow-sm"
                            >
                                <span className="material-symbols-outlined text-[18px] text-[#F97316]">download</span>
                                <span>Download App</span>
                                <span className="material-symbols-outlined text-[16px] text-[#565E74]">expand_more</span>
                            </button>

                            {showDownloadMenu && (
                                <div className="absolute right-0 mt-2 w-64 bg-white rounded-2xl shadow-2xl border border-[#E2E8F0] p-2 z-50 animate-in fade-in slide-in-from-top-2 duration-150">
                                    <a
                                        href="/downloads/DineDesk_Offline_Setup.exe"
                                        className="flex items-center gap-3 p-3 rounded-xl hover:bg-[#FFF7ED] transition-colors group"
                                        onClick={() => setShowDownloadMenu(false)}
                                    >
                                        <div className="w-9 h-9 rounded-lg bg-[#213145] text-white flex items-center justify-center shrink-0">
                                            <span className="material-symbols-outlined text-[20px]">desktop_windows</span>
                                        </div>
                                        <div>
                                            <div className="text-xs font-bold text-[#0B1C30] group-hover:text-[#F97316]">Windows App (.exe)</div>
                                            <div className="text-[11px] text-[#565E74]">Standalone POS Installer</div>
                                        </div>
                                    </a>
                                    <a
                                        href="/downloads/dinedesk-app.apk"
                                        className="flex items-center gap-3 p-3 rounded-xl hover:bg-[#EFF6FF] transition-colors group"
                                        onClick={() => setShowDownloadMenu(false)}
                                    >
                                        <div className="w-9 h-9 rounded-lg bg-[#00B07A] text-white flex items-center justify-center shrink-0">
                                            <span className="material-symbols-outlined text-[20px]">android</span>
                                        </div>
                                        <div>
                                            <div className="text-xs font-bold text-[#0B1C30] group-hover:text-[#00B07A]">Android APK (.apk)</div>
                                            <div className="text-[11px] text-[#565E74]">Tablet & Handheld POS</div>
                                        </div>
                                    </a>
                                </div>
                            )}
                        </div>

                        {/* Sign In */}
                        <Link href="/login" className="text-xs font-bold text-[#565E74] hover:text-[#0B1C30] px-3 py-2 transition-colors">
                            Sign In
                        </Link>

                        {/* Start Free Trial CTA */}
                        <a href="#pricing" className="bg-[#F97316] hover:bg-[#EA580C] text-white font-bold text-xs px-5 py-2.5 rounded-full transition-all shadow-md shadow-[#F97316]/25 hover:shadow-lg hover:-translate-y-0.5">
                            Start Free Trial
                        </a>

                        {/* Admin Portal Shortcut Badge */}
                        <Link href="/admin/login" title="Admin Portal" className="w-8 h-8 rounded-full bg-[#9D4300] hover:bg-[#783200] text-white flex items-center justify-center shrink-0 transition-transform hover:scale-105">
                            <span className="material-symbols-outlined text-[18px]">person</span>
                        </Link>

                        {/* Mobile Hamburger Toggle */}
                        <button
                            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
                            className="xl:hidden p-2 rounded-xl text-[#0B1C30] hover:bg-[#EFF4FF]"
                        >
                            <span className="material-symbols-outlined text-[24px]">
                                {mobileMenuOpen ? 'close' : 'menu'}
                            </span>
                        </button>
                    </div>
                </div>

                {/* Mobile Drawer */}
                {mobileMenuOpen && (
                    <div className="xl:hidden bg-white border-b border-[#E2E8F0] px-6 py-4 space-y-3">
                        <a href="#features" onClick={() => setMobileMenuOpen(false)} className="block py-2 font-semibold text-[#0B1C30]">Features</a>
                        <a href="#pos-and-hardware" onClick={() => setMobileMenuOpen(false)} className="block py-2 font-semibold text-[#0B1C30]">POS & Hardware</a>
                        <a href="#kds-system" onClick={() => setMobileMenuOpen(false)} className="block py-2 font-semibold text-[#0B1C30]">KDS System</a>
                        <a href="#pricing" onClick={() => setMobileMenuOpen(false)} className="block py-2 font-semibold text-[#0B1C30]">Pricing</a>
                        <a href="#testimonials" onClick={() => setMobileMenuOpen(false)} className="block py-2 font-semibold text-[#0B1C30]">Testimonials</a>
                        <a href="#documentation" onClick={() => setMobileMenuOpen(false)} className="block py-2 font-semibold text-[#0B1C30]">Documentation</a>
                        <div className="pt-3 border-t border-[#E2E8F0] flex flex-col gap-2">
                            <a href="/downloads/DineDesk_Offline_Setup.exe" className="flex items-center justify-center gap-2 bg-[#213145] text-white font-bold text-xs py-3 rounded-xl">
                                <span className="material-symbols-outlined text-[18px]">desktop_windows</span>
                                Download Windows App (.exe)
                            </a>
                            <a href="/downloads/dinedesk-app.apk" className="flex items-center justify-center gap-2 bg-[#00B07A] text-white font-bold text-xs py-3 rounded-xl">
                                <span className="material-symbols-outlined text-[18px]">android</span>
                                Download Android APK (.apk)
                            </a>
                        </div>
                    </div>
                )}
            </header>

            {/* MAIN CONTENT AREA */}
            <main className="w-full pt-20">

                {/* HERO SECTION */}
                <section className="relative w-full overflow-hidden pt-12 pb-24">
                    {/* Ambient Radial Lighting */}
                    <div className="pointer-events-none absolute -top-24 left-1/2 -translate-x-1/2 w-[1000px] h-[550px] bg-gradient-to-b from-[#FFDBCA]/40 via-[#DAE2FD]/20 to-transparent blur-3xl opacity-80 -z-10"></div>
                    <div className="pointer-events-none absolute top-40 -left-20 w-80 h-80 rounded-full bg-[#F97316]/10 blur-3xl -z-10"></div>
                    <div className="pointer-events-none absolute top-60 -right-20 w-96 h-96 rounded-full bg-[#00B07A]/10 blur-3xl -z-10"></div>

                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8 flex flex-col items-center text-center">
                        {/* Pill Badge */}
                        <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-[#FFDBCA] text-[#582200] shadow-sm hover:shadow transition-shadow cursor-default mb-6 border border-[#FFB690]/40">
                            <span className="material-symbols-outlined text-[18px] text-[#F97316]">spark</span>
                            <span className="text-xs font-bold tracking-wide">The ultimate operating system for modern restaurants</span>
                        </div>

                        {/* Main Headline */}
                        <h1 className="text-4xl sm:text-6xl lg:text-7xl font-extrabold text-[#0B1C30] tracking-tight mb-6 max-w-5xl leading-[1.15]">
                            Manage your restaurant <br className="hidden sm:inline" />
                            <span className="relative inline-block text-transparent bg-clip-text bg-gradient-to-r from-[#F97316] via-[#EA580C] to-[#F97316] pb-1">
                                beautifully & offline.
                                <span className="absolute left-0 bottom-0 w-full h-[3px] bg-gradient-to-r from-transparent via-[#F97316] to-transparent rounded-full opacity-60"></span>
                            </span>
                        </h1>

                        {/* Subtitle */}
                        <p className="text-base sm:text-xl text-[#565E74] max-w-3xl mx-auto mb-10 leading-relaxed font-normal">
                            Everything you need to run your restaurant: ultra-fast offline POS terminal, kitchen display system (KDS), multi-station KOTs, and real-time cloud sync.
                        </p>

                        {/* CTA Buttons */}
                        <div className="flex flex-wrap items-center justify-center gap-3 mb-10 w-full sm:w-auto">
                            <a href="#pricing" className="w-full sm:w-auto inline-flex items-center justify-center gap-2 bg-[#F97316] hover:bg-[#EA580C] text-white font-bold text-sm px-8 py-3.5 rounded-full shadow-lg shadow-[#F97316]/30 hover:shadow-[#F97316]/40 hover:-translate-y-0.5 active:translate-y-0 transition-all">
                                <span>Start 14-Day Free Trial</span>
                                <span className="material-symbols-outlined text-[18px]">arrow_forward</span>
                            </a>
                            <a href="/downloads/DineDesk_Offline_Setup.exe" className="w-full sm:w-auto inline-flex items-center justify-center gap-2 bg-[#213145] hover:bg-[#0B1C30] text-white font-bold text-xs px-6 py-3.5 rounded-xl shadow-md transition-all hover:-translate-y-0.5">
                                <span className="material-symbols-outlined text-[20px] text-[#DCE9FF]">desktop_windows</span>
                                <span>Download Windows App (.exe)</span>
                            </a>
                            <a href="/downloads/dinedesk-app.apk" className="w-full sm:w-auto inline-flex items-center justify-center gap-2 bg-white hover:bg-[#EFF4FF] text-[#0B1C30] font-bold text-xs px-6 py-3.5 rounded-xl border border-[#E2E8F0] shadow-sm hover:shadow transition-all hover:-translate-y-0.5">
                                <span className="material-symbols-outlined text-[20px] text-[#00B07A]">android</span>
                                <span>Download Android APK</span>
                            </a>
                        </div>

                        {/* Trust Snippet */}
                        <div className="flex flex-wrap items-center justify-center gap-x-6 gap-y-2 text-[#565E74] text-xs font-semibold mb-12">
                            <span className="inline-flex items-center gap-1.5"><span class="material-symbols-outlined text-[16px] text-[#00B07A]">check_circle</span> No credit card required</span>
                            <span className="text-[#BEC6E0] hidden sm:inline">•</span>
                            <span className="inline-flex items-center gap-1.5"><span class="material-symbols-outlined text-[16px] text-[#00B07A]">check_circle</span> Works 100% offline</span>
                            <span className="text-[#BEC6E0] hidden sm:inline">•</span>
                            <span className="inline-flex items-center gap-1.5"><span class="material-symbols-outlined text-[16px] text-[#00B07A]">check_circle</span> 5-minute setup</span>
                        </div>

                        {/* INTERACTIVE POS TERMINAL SHOWCASE BANNER */}
                        <div className="w-full max-w-[1240px] rounded-3xl bg-white p-3 sm:p-5 shadow-2xl shadow-[#0B1C30]/10 border border-[#E2E8F0]">
                            {/* Terminal Frame Header */}
                            <div className="w-full bg-[#EFF4FF] rounded-2xl p-3 sm:p-4 mb-4 flex flex-wrap items-center justify-between gap-3 border border-[#DCE9FF]">
                                <div className="flex items-center gap-3">
                                    <div className="flex items-center gap-1.5">
                                        <span className="w-3 h-3 rounded-full bg-[#BA1A1A]"></span>
                                        <span className="w-3 h-3 rounded-full bg-[#F97316]"></span>
                                        <span className="w-3 h-3 rounded-full bg-[#00B07A]"></span>
                                    </div>
                                    <span className="text-xs font-bold text-[#0B1C30] pl-2 hidden sm:inline">DineDesk POS Terminal v4.8 • Table Floor View</span>
                                </div>
                                <div className="flex items-center gap-2">
                                    <div className="inline-flex items-center gap-1.5 bg-[#00B07A]/15 text-[#006C49] px-3 py-1 rounded-full text-xs font-bold">
                                        <span className="w-2 h-2 rounded-full bg-[#00B07A] animate-pulse"></span>
                                        <span>Offline Mode Active • 0 Pending Syncs</span>
                                    </div>
                                    <div className="bg-white px-3 py-1 rounded-lg text-[#565E74] text-xs font-semibold flex items-center gap-1.5 border border-[#E2E8F0]">
                                        <span className="material-symbols-outlined text-[16px] text-[#F97316]">wifi_off</span>
                                        <span className="hidden md:inline">LAN Peer-Mesh: 3 Terminals Connected</span>
                                    </div>
                                </div>
                            </div>

                            {/* Terminal Body Split Grid */}
                            <div className="grid grid-cols-1 lg:grid-cols-12 gap-4 text-left">
                                {/* Left: Table Floor Grid & Order Punching */}
                                <div className="lg:col-span-8 flex flex-col gap-4">
                                    {/* Floor Categories */}
                                    <div className="flex items-center gap-2 overflow-x-auto pb-1">
                                        <button className="px-4 py-2 rounded-xl bg-[#0B1C30] text-white font-bold text-xs shrink-0">Main Dining (18)</button>
                                        <button className="px-4 py-2 rounded-xl bg-[#E5EEFF] hover:bg-[#DCE9FF] text-[#565E74] font-semibold text-xs shrink-0 transition-colors">Terrace Bar (8)</button>
                                        <button className="px-4 py-2 rounded-xl bg-[#E5EEFF] hover:bg-[#DCE9FF] text-[#565E74] font-semibold text-xs shrink-0 transition-colors">Private Cabana (4)</button>
                                        <button className="px-4 py-2 rounded-xl bg-[#E5EEFF] hover:bg-[#DCE9FF] text-[#565E74] font-semibold text-xs shrink-0 transition-colors">Takeaway / Delivery (12)</button>
                                    </div>

                                    {/* Table Cards */}
                                    <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
                                        {/* T-01 Occupied */}
                                        <div
                                            onClick={() => setSelectedTable('T-01')}
                                            className={`p-3.5 rounded-2xl flex flex-col justify-between h-32 cursor-pointer transition-all border ${selectedTable === 'T-01' ? 'bg-[#FFF7ED] border-[#F97316] ring-2 ring-[#F97316]/20 shadow-md' : 'bg-[#DCE9FF]/60 border-[#D3E4FE] hover:shadow'}`}
                                        >
                                            <div className="flex items-center justify-between">
                                                <span className="font-bold text-base text-[#0B1C30]">T-01</span>
                                                <span className="w-2.5 h-2.5 rounded-full bg-[#F97316]"></span>
                                            </div>
                                            <div className="flex flex-col">
                                                <span className="text-[11px] text-[#F97316] font-bold">Occupied • 4 Guests</span>
                                                <span className="text-base font-extrabold text-[#0B1C30]">₹ 2,480.00</span>
                                                <span className="text-[#565E74] text-[11px]">KOT #104 sent (8m ago)</span>
                                            </div>
                                        </div>

                                        {/* T-02 Bill Printed */}
                                        <div
                                            onClick={() => setSelectedTable('T-02')}
                                            className={`p-3.5 rounded-2xl flex flex-col justify-between h-32 cursor-pointer transition-all border ${selectedTable === 'T-02' ? 'bg-[#FFF7ED] border-[#F97316] ring-2 ring-[#F97316]/20 shadow-md' : 'bg-[#D3E4FE]/70 border-[#D3E4FE] hover:shadow'}`}
                                        >
                                            <div className="flex items-center justify-between">
                                                <span className="font-bold text-base text-[#0B1C30]">T-02</span>
                                                <span className="w-2.5 h-2.5 rounded-full bg-[#006C49]"></span>
                                            </div>
                                            <div className="flex flex-col">
                                                <span className="text-[11px] text-[#006C49] font-bold">Bill Printed • 2 Guests</span>
                                                <span className="text-base font-extrabold text-[#0B1C30]">₹ 1,120.00</span>
                                                <span className="text-[#565E74] text-[11px]">Split Check (UPI / Cash)</span>
                                            </div>
                                        </div>

                                        {/* T-03 Available */}
                                        <div
                                            onClick={() => setSelectedTable('T-03')}
                                            className={`p-3.5 rounded-2xl flex flex-col justify-between h-32 cursor-pointer transition-all border ${selectedTable === 'T-03' ? 'bg-[#FFF7ED] border-[#F97316] ring-2 ring-[#F97316]/20 shadow-md' : 'bg-white border-[#E2E8F0] hover:bg-[#EFF4FF]'}`}
                                        >
                                            <div className="flex items-center justify-between">
                                                <span className="font-bold text-base text-[#565E74]">T-03</span>
                                                <span className="w-2.5 h-2.5 rounded-full bg-[#BEC6E0]"></span>
                                            </div>
                                            <div className="flex flex-col">
                                                <span className="text-[11px] text-[#565E74] font-semibold">Available</span>
                                                <span className="text-base font-bold text-[#565E74]">Empty</span>
                                                <span className="text-[#565E74] text-[11px]">Capacity: 6 seats</span>
                                            </div>
                                        </div>

                                        {/* T-04 Ordering Live */}
                                        <div
                                            onClick={() => setSelectedTable('T-04')}
                                            className={`p-3.5 rounded-2xl flex flex-col justify-between h-32 cursor-pointer transition-all border ${selectedTable === 'T-04' ? 'bg-[#FFF7ED] border-[#F97316] ring-2 ring-[#F97316]/20 shadow-md' : 'bg-[#FFDBCA]/40 border-[#FFB690] hover:shadow'}`}
                                        >
                                            <div className="flex items-center justify-between">
                                                <span className="font-bold text-base text-[#0B1C30]">T-04</span>
                                                <span className="material-symbols-outlined text-[16px] text-[#F97316] animate-spin">sync</span>
                                            </div>
                                            <div className="flex flex-col">
                                                <span className="text-[11px] text-[#F97316] font-bold">Ordering Live</span>
                                                <span className="text-base font-extrabold text-[#0B1C30]">₹ 3,940.00</span>
                                                <span className="text-[#565E74] text-[11px]">QR Scan Order Added</span>
                                            </div>
                                        </div>
                                    </div>

                                    {/* Quick Action Tile Bar */}
                                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 pt-1">
                                        <div className="bg-[#EFF4FF] p-3.5 rounded-2xl flex items-center gap-3 border border-[#DCE9FF]">
                                            <div className="w-10 h-10 rounded-xl bg-white flex items-center justify-center text-[#F97316] shadow-sm shrink-0">
                                                <span className="material-symbols-outlined text-[22px]">soup_kitchen</span>
                                            </div>
                                            <div className="flex flex-col">
                                                <span className="text-xs font-bold text-[#0B1C30]">Active KOTs</span>
                                                <span className="text-[#565E74] text-[11px]">14 preparing across 3 stations</span>
                                            </div>
                                        </div>
                                        <div className="bg-[#EFF4FF] p-3.5 rounded-2xl flex items-center gap-3 border border-[#DCE9FF]">
                                            <div className="w-10 h-10 rounded-xl bg-white flex items-center justify-center text-[#00B07A] shadow-sm shrink-0">
                                                <span className="material-symbols-outlined text-[22px]">payments</span>
                                            </div>
                                            <div className="flex flex-col">
                                                <span className="text-xs font-bold text-[#0B1C30]">Shift Sales</span>
                                                <span className="text-[#565E74] text-[11px]">₹ 68,450.00 (Cash/UPI/Cards)</span>
                                            </div>
                                        </div>
                                        <div className="bg-[#EFF4FF] p-3.5 rounded-2xl flex items-center gap-3 border border-[#DCE9FF]">
                                            <div className="w-10 h-10 rounded-xl bg-white flex items-center justify-center text-[#9D4300] shadow-sm shrink-0">
                                                <span className="material-symbols-outlined text-[22px]">receipt_long</span>
                                            </div>
                                            <div className="flex flex-col">
                                                <span className="text-xs font-bold text-[#0B1C30]">Thermal Print</span>
                                                <span className="text-[#565E74] text-[11px]">Kitchen 1 + Bar (0ms delay)</span>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                {/* Right: Active Ticket Check Panel */}
                                <div className="lg:col-span-4 bg-[#EFF4FF]/80 p-4 sm:p-5 rounded-2xl flex flex-col justify-between border border-[#DCE9FF]">
                                    <div>
                                        <div className="flex items-center justify-between pb-3 border-b border-[#DCE9FF]">
                                            <div>
                                                <h4 className="text-sm font-extrabold text-[#0B1C30]">Current Ticket: {selectedTable}</h4>
                                                <span className="text-[#565E74] text-[11px]">Server: Rahul M. • Token #42</span>
                                            </div>
                                            <span className="px-2.5 py-1 rounded-lg bg-[#F97316]/15 text-[#F97316] text-[11px] font-bold">Dine In</span>
                                        </div>
                                        {/* Ordered Items List */}
                                        <div className="flex flex-col gap-2 pt-3 text-xs text-[#0B1C30]">
                                            <div className="flex justify-between items-center py-1">
                                                <div className="flex items-center gap-2">
                                                    <span className="font-bold text-[#F97316]">2x</span>
                                                    <span>Truffle Burrata Pizza</span>
                                                </div>
                                                <span className="font-bold">₹ 1,380.00</span>
                                            </div>
                                            <div className="flex justify-between items-center py-1">
                                                <div className="flex items-center gap-2">
                                                    <span className="font-bold text-[#F97316]">1x</span>
                                                    <span>Smoked Garlic Spaghetti</span>
                                                </div>
                                                <span className="font-bold">₹ 590.00</span>
                                            </div>
                                            <div className="flex justify-between items-center py-1">
                                                <div className="flex items-center gap-2">
                                                    <span className="font-bold text-[#F97316]">2x</span>
                                                    <span>Peach Basil Cooler</span>
                                                </div>
                                                <span className="font-bold">₹ 420.00</span>
                                            </div>
                                            <div className="flex justify-between items-center py-2 text-[#565E74] text-[11px] border-t border-[#DCE9FF] mt-1">
                                                <span>Subtotal + Taxes (GST 5%)</span>
                                                <span>₹ 2,390 + ₹ 119.50</span>
                                            </div>
                                        </div>
                                    </div>
                                    {/* Checkout Total & Buttons */}
                                    <div className="pt-3 border-t border-[#DCE9FF]">
                                        <div className="flex items-baseline justify-between py-1">
                                            <span className="text-xs font-semibold text-[#565E74]">Payable Total</span>
                                            <span className="text-xl font-extrabold text-[#0B1C30]">₹ 2,509.50</span>
                                        </div>
                                        <div className="grid grid-cols-2 gap-2 pt-2">
                                            <button type="button" className="bg-[#D3E4FE] hover:bg-[#C2D8FD] text-[#0B1C30] text-xs font-bold py-2.5 rounded-xl flex items-center justify-center gap-1.5 transition-colors">
                                                <span className="material-symbols-outlined text-[16px]">print</span>
                                                <span>Print KOT</span>
                                            </button>
                                            <button type="button" className="bg-[#F97316] hover:bg-[#EA580C] text-white text-xs font-bold py-2.5 rounded-xl flex items-center justify-center gap-1.5 shadow-md shadow-[#F97316]/20 transition-all">
                                                <span className="material-symbols-outlined text-[16px]">credit_card</span>
                                                <span>Settle Bill</span>
                                            </button>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                {/* SOCIAL PROOF / TRUSTED BY STRIP */}
                <section className="w-full bg-white py-12 border-y border-[#E2E8F0] shadow-sm">
                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8 text-center">
                        <p className="text-xs font-bold uppercase tracking-wider text-[#565E74] mb-8">
                            Powering 2,500+ restaurants, cafes, and cloud kitchens across the country
                        </p>
                        <div className="flex flex-wrap items-center justify-center gap-x-12 gap-y-6 opacity-80 hover:opacity-100 transition-opacity">
                            <div className="flex items-center gap-2.5">
                                <span className="material-symbols-outlined text-[#F97316] text-[26px]">local_cafe</span>
                                <span className="text-lg font-bold text-[#0B1C30] tracking-tight">The Roasted Bean</span>
                            </div>
                            <div className="flex items-center gap-2.5">
                                <span className="material-symbols-outlined text-[#EA580C] text-[26px]">ramen_dining</span>
                                <span className="text-lg font-bold text-[#0B1C30] tracking-tight">Spice Symphony</span>
                            </div>
                            <div className="flex items-center gap-2.5">
                                <span className="material-symbols-outlined text-[#00B07A] text-[26px]">local_pizza</span>
                                <span className="text-lg font-bold text-[#0B1C30] tracking-tight">Urban Trattoria</span>
                            </div>
                            <div className="flex items-center gap-2.5">
                                <span className="material-symbols-outlined text-[#F97316] text-[26px]">bakery_dining</span>
                                <span className="text-lg font-bold text-[#0B1C30] tracking-tight">Brew & Crust</span>
                            </div>
                            <div className="flex items-center gap-2.5">
                                <span className="material-symbols-outlined text-[#565E74] text-[26px]">wine_bar</span>
                                <span className="text-lg font-bold text-[#0B1C30] tracking-tight">Saffron Lounge</span>
                            </div>
                            <div className="flex items-center gap-2.5">
                                <span className="material-symbols-outlined text-[#0B1C30] text-[26px]">takeout_dining</span>
                                <span className="text-lg font-bold text-[#0B1C30] tracking-tight">Bao Box Express</span>
                            </div>
                        </div>
                    </div>
                </section>

                {/* FEATURES SHOWCASE SECTION */}
                <section id="features" className="w-full py-24 scroll-mt-20">
                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                        {/* Section Header */}
                        <div className="text-center max-w-3xl mx-auto mb-16">
                            <div className="inline-flex items-center gap-1.5 text-[#F97316] text-xs font-extrabold uppercase tracking-widest bg-[#FFDBCA]/60 px-4 py-1.5 rounded-full mb-4 border border-[#FFB690]/40">
                                <span>Features & Capabilities</span>
                            </div>
                            <h2 className="text-3xl sm:text-5xl font-extrabold text-[#0B1C30] tracking-tight mb-4">
                                Powerful tools for modern restaurants
                            </h2>
                            <p className="text-base sm:text-lg text-[#565E74] leading-relaxed">
                                Stop juggling multiple outdated systems. DineDesk gives you a single, elegant platform to manage every aspect of your business seamlessly.
                            </p>
                        </div>

                        {/* Feature Grid: 3 Elevated Cards */}
                        <div className="grid grid-cols-1 md:grid-cols-3 gap-8 mb-16">
                            {/* Card 1: POS */}
                            <div className="bg-white p-8 rounded-3xl shadow-sm hover:shadow-xl hover:-translate-y-1 transition-all border border-[#E2E8F0] flex flex-col justify-between group">
                                <div>
                                    <div className="w-14 h-14 rounded-2xl bg-[#FFDBCA] flex items-center justify-center mb-6 group-hover:scale-110 transition-transform">
                                        <span className="material-symbols-outlined text-[#F97316] text-[28px]">point_of_sale</span>
                                    </div>
                                    <div className="flex items-center justify-between mb-3">
                                        <h3 className="text-xl font-bold text-[#0B1C30]">Lightning Fast POS</h3>
                                        <span className="bg-[#00B07A]/15 text-[#006C49] text-[11px] px-2.5 py-0.5 rounded-full font-bold">&lt; 0.5s Checkout</span>
                                    </div>
                                    <p className="text-sm text-[#565E74] leading-relaxed mb-6">
                                        Take orders quickly in 3 taps, manage table turnovers, and process payments securely. Designed specifically for sustained speed during high-pressure peak rush hours.
                                    </p>
                                </div>
                                <div className="p-3.5 rounded-xl bg-[#EFF4FF] flex flex-col gap-1.5 border border-[#DCE9FF]">
                                    <div className="flex items-center justify-between text-xs font-semibold">
                                        <span className="text-[#565E74]">Average checkout time</span>
                                        <span className="text-[#00B07A] font-bold">0.42 sec / ticket</span>
                                    </div>
                                    <div className="w-full bg-[#DCE9FF] h-2 rounded-full overflow-hidden">
                                        <div className="bg-[#F97316] h-full rounded-full w-11/12"></div>
                                    </div>
                                </div>
                            </div>

                            {/* Card 2: Kitchen Display */}
                            <div className="bg-white p-8 rounded-3xl shadow-sm hover:shadow-xl hover:-translate-y-1 transition-all border border-[#E2E8F0] flex flex-col justify-between group">
                                <div>
                                    <div className="w-14 h-14 rounded-2xl bg-[#DAE2FD] flex items-center justify-center mb-6 group-hover:scale-110 transition-transform">
                                        <span className="material-symbols-outlined text-[#0B1C30] text-[28px]">soup_kitchen</span>
                                    </div>
                                    <div className="flex items-center justify-between mb-3">
                                        <h3 className="text-xl font-bold text-[#0B1C30]">Kitchen Display (KDS)</h3>
                                        <span className="bg-[#FFDBCA] text-[#9D4300] text-[11px] px-2.5 py-0.5 rounded-full font-bold">Zero Lost KOTs</span>
                                    </div>
                                    <p className="text-sm text-[#565E74] leading-relaxed mb-6">
                                        No more lost paper tickets or messy handwriting. Send orders directly to kitchen preparation stations with color-coded countdown timers and real-time bump bars.
                                    </p>
                                </div>
                                <div className="p-3.5 rounded-xl bg-[#EFF4FF] flex items-center justify-between border border-[#DCE9FF]">
                                    <div className="flex items-center gap-2">
                                        <span className="w-2.5 h-2.5 rounded-full bg-[#F97316] animate-pulse"></span>
                                        <span className="text-xs font-bold text-[#0B1C30]">Station Grill #2</span>
                                    </div>
                                    <span className="text-[11px] font-bold bg-[#00B07A] text-white px-2.5 py-0.5 rounded-lg">Prep: 4m 12s</span>
                                </div>
                            </div>

                            {/* Card 3: Live Analytics */}
                            <div className="bg-white p-8 rounded-3xl shadow-sm hover:shadow-xl hover:-translate-y-1 transition-all border border-[#E2E8F0] flex flex-col justify-between group">
                                <div>
                                    <div className="w-14 h-14 rounded-2xl bg-[#D3E4FE] flex items-center justify-center mb-6 group-hover:scale-110 transition-transform">
                                        <span className="material-symbols-outlined text-[#9D4300] text-[28px]">query_stats</span>
                                    </div>
                                    <div className="flex items-center justify-between mb-3">
                                        <h3 className="text-xl font-bold text-[#0B1C30]">Live Analytics</h3>
                                        <span className="bg-[#00B07A]/15 text-[#006C49] text-[11px] px-2.5 py-0.5 rounded-full font-bold">Real-Time</span>
                                    </div>
                                    <p className="text-sm text-[#565E74] leading-relaxed mb-6">
                                        Make data-driven decisions with real-time insights into your gross margins, best-selling recipes, dead stock alerts, and automated tax reconciliation reports.
                                    </p>
                                </div>
                                <div className="p-3.5 rounded-xl bg-[#EFF4FF] flex items-center justify-between border border-[#DCE9FF]">
                                    <div className="flex flex-col">
                                        <span className="text-[11px] text-[#565E74] font-semibold">Gross Margin Today</span>
                                        <span className="text-lg font-extrabold text-[#0B1C30]">+28.4%</span>
                                    </div>
                                    <svg className="w-24 h-8 text-[#F97316]" fill="none" stroke="currentColor" strokeWidth="2.5" viewBox="0 0 100 32">
                                        <path d="M0 24 Q 25 10, 50 18 T 100 6" strokeLinecap="round" />
                                    </svg>
                                </div>
                            </div>
                        </div>

                        {/* Reliability Metrics Trio Strip */}
                        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 bg-white rounded-3xl p-8 border border-[#E2E8F0] shadow-sm">
                            <div className="flex items-center gap-4">
                                <div className="w-12 h-12 rounded-2xl bg-[#00B07A]/15 flex items-center justify-center text-[#006C49] shrink-0">
                                    <span className="material-symbols-outlined text-[26px]">wifi_off</span>
                                </div>
                                <div>
                                    <span className="text-2xl font-extrabold text-[#0B1C30]">99.99%</span>
                                    <p className="text-xs text-[#565E74] font-medium">Offline reliability even with severed broadband</p>
                                </div>
                            </div>
                            <div className="flex items-center gap-4">
                                <div className="w-12 h-12 rounded-2xl bg-[#FFDBCA] flex items-center justify-center text-[#F97316] shrink-0">
                                    <span className="material-symbols-outlined text-[26px]">bolt</span>
                                </div>
                                <div>
                                    <span className="text-2xl font-extrabold text-[#0B1C30]">3x Faster</span>
                                    <p className="text-xs text-[#565E74] font-medium">Rapid table turns and order punching speed</p>
                                </div>
                            </div>
                            <div className="flex items-center gap-4">
                                <div className="w-12 h-12 rounded-2xl bg-[#DAE2FD] flex items-center justify-center text-[#0B1C30] shrink-0">
                                    <span className="material-symbols-outlined text-[26px]">sync_saved_locally</span>
                                </div>
                                <div>
                                    <span className="text-2xl font-extrabold text-[#0B1C30]">Zero Lost KOTs</span>
                                    <p className="text-xs text-[#565E74] font-medium">Peer-to-peer LAN failover redundancy</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                {/* POS & HARDWARE INTEGRATION SECTION */}
                <section id="pos-and-hardware" className="w-full py-24 bg-[#EFF4FF]/60 border-y border-[#E2E8F0] scroll-mt-20">
                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                        <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 items-center">
                            <div className="lg:col-span-6 space-y-6">
                                <div className="inline-flex items-center gap-1.5 text-[#F97316] text-xs font-extrabold uppercase tracking-widest bg-[#FFDBCA]/70 px-4 py-1.5 rounded-full border border-[#FFB690]/40">
                                    <span>POS & Hardware</span>
                                </div>
                                <h2 className="text-3xl sm:text-5xl font-extrabold text-[#0B1C30] tracking-tight leading-tight">
                                    Hardware-grade POS performance built for high volume
                                </h2>
                                <p className="text-base sm:text-lg text-[#565E74] leading-relaxed">
                                    DineDesk integrates seamlessly with all existing thermal receipt printers, cash drawers, barcode scanners, and secondary customer displays without requiring proprietary hardware lock-in.
                                </p>
                                <div className="space-y-4 pt-2">
                                    <div className="flex items-start gap-3 p-4 bg-white rounded-2xl border border-[#E2E8F0] shadow-sm">
                                        <span className="material-symbols-outlined text-[#F97316] text-[24px] mt-0.5">print</span>
                                        <div>
                                            <h4 className="text-sm font-bold text-[#0B1C30]">ESC/POS Thermal Printers</h4>
                                            <p className="text-xs text-[#565E74]">Instant USB, Ethernet LAN & Bluetooth printing to Epson, Star, TVS, Rongta, and Xprinter devices in under 60 seconds.</p>
                                        </div>
                                    </div>
                                    <div className="flex items-start gap-3 p-4 bg-white rounded-2xl border border-[#E2E8F0] shadow-sm">
                                        <span className="material-symbols-outlined text-[#00B07A] text-[24px] mt-0.5">point_of_sale</span>
                                        <div>
                                            <h4 className="text-sm font-bold text-[#0B1C30]">Cash Drawers & Barcode Scanners</h4>
                                            <p className="text-xs text-[#565E74]">Automatic cash drawer opening on cash settlement and rapid barcode scan for retail counter sales.</p>
                                        </div>
                                    </div>
                                    <div className="flex items-start gap-3 p-4 bg-white rounded-2xl border border-[#E2E8F0] shadow-sm">
                                        <span className="material-symbols-outlined text-[#213145] text-[24px] mt-0.5">devices</span>
                                        <div>
                                            <h4 className="text-sm font-bold text-[#0B1C30]">Native Desktop & Mobile Applications</h4>
                                            <p className="text-xs text-[#565E74]">Run native high-performance apps on Windows 10/11 (.exe), Android tablets (.apk), and macOS with zero browser lag.</p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div className="lg:col-span-6 bg-white p-6 sm:p-8 rounded-3xl border border-[#E2E8F0] shadow-xl relative overflow-hidden">
                                <div className="absolute top-0 right-0 w-64 h-64 bg-[#FFDBCA]/30 rounded-full blur-3xl -z-10"></div>
                                <div className="flex items-center justify-between pb-6 border-b border-[#E2E8F0] mb-6">
                                    <div className="flex items-center gap-3">
                                        <div className="w-10 h-10 rounded-xl bg-[#213145] text-white flex items-center justify-center font-bold">
                                            <span className="material-symbols-outlined text-[20px]">hub</span>
                                        </div>
                                        <div>
                                            <h4 className="text-sm font-extrabold text-[#0B1C30]">Hardware Connectivity Mesh</h4>
                                            <span className="text-[11px] text-[#006C49] font-bold">Status: All Peripheral Devices Connected</span>
                                        </div>
                                    </div>
                                    <span className="px-3 py-1 rounded-full bg-[#00B07A]/15 text-[#006C49] text-xs font-bold">Live 0ms</span>
                                </div>
                                <div className="space-y-4">
                                    <div className="flex justify-between items-center p-3.5 bg-[#EFF4FF] rounded-xl border border-[#DCE9FF]">
                                        <div className="flex items-center gap-2.5">
                                            <span className="material-symbols-outlined text-[#F97316] text-[20px]">print</span>
                                            <span className="text-xs font-bold text-[#0B1C30]">Kitchen Station 1 (Thermal 80mm)</span>
                                        </div>
                                        <span className="text-[11px] font-bold text-[#00B07A] bg-white px-2.5 py-0.5 rounded-md border border-[#E2E8F0]">Ready (LAN 192.168.1.102)</span>
                                    </div>
                                    <div className="flex justify-between items-center p-3.5 bg-[#EFF4FF] rounded-xl border border-[#DCE9FF]">
                                        <div className="flex items-center gap-2.5">
                                            <span className="material-symbols-outlined text-[#F97316] text-[20px]">print</span>
                                            <span className="text-xs font-bold text-[#0B1C30]">Bar Printer (Thermal 58mm)</span>
                                        </div>
                                        <span className="text-[11px] font-bold text-[#00B07A] bg-white px-2.5 py-0.5 rounded-md border border-[#E2E8F0]">Ready (USB COM3)</span>
                                    </div>
                                    <div className="flex justify-between items-center p-3.5 bg-[#EFF4FF] rounded-xl border border-[#DCE9FF]">
                                        <div className="flex items-center gap-2.5">
                                            <span className="material-symbols-outlined text-[#213145] text-[20px]">tablet</span>
                                            <span className="text-xs font-bold text-[#0B1C30]">Waiter Order Tablet #4</span>
                                        </div>
                                        <span className="text-[11px] font-bold text-[#00B07A] bg-white px-2.5 py-0.5 rounded-md border border-[#E2E8F0]">Synced (Android APK)</span>
                                    </div>
                                    <div className="flex justify-between items-center p-3.5 bg-[#EFF4FF] rounded-xl border border-[#DCE9FF]">
                                        <div className="flex items-center gap-2.5">
                                            <span className="material-symbols-outlined text-[#9D4300] text-[20px]">desktop_windows</span>
                                            <span className="text-xs font-bold text-[#0B1C30]">Billing Register 1</span>
                                        </div>
                                        <span className="text-[11px] font-bold text-[#00B07A] bg-white px-2.5 py-0.5 rounded-md border border-[#E2E8F0]">Active (Windows .exe)</span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                {/* KDS KITCHEN DISPLAY SYSTEM SECTION */}
                <section id="kds-system" className="w-full py-24 scroll-mt-20">
                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                        <div className="text-center max-w-3xl mx-auto mb-16">
                            <div className="inline-flex items-center gap-1.5 text-[#006C49] text-xs font-extrabold uppercase tracking-widest bg-[#00B07A]/15 px-4 py-1.5 rounded-full mb-4">
                                <span>KDS Kitchen Display System</span>
                            </div>
                            <h2 className="text-3xl sm:text-5xl font-extrabold text-[#0B1C30] tracking-tight mb-4">
                                Transform kitchen chaos into synchronized precision
                            </h2>
                            <p className="text-base sm:text-lg text-[#565E74] leading-relaxed">
                                Eliminate paper ticket clutter. Route menu items automatically to specialized station screens (Grill, Bar, Tandoor, Desserts) with live prep countdown timers.
                            </p>
                        </div>

                        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                            <div className="bg-white p-6 rounded-3xl border border-[#E2E8F0] shadow-sm hover:shadow-md transition-shadow">
                                <div className="flex items-center justify-between pb-4 border-b border-[#E2E8F0] mb-4">
                                    <span className="font-bold text-sm text-[#0B1C30]">Grill Station</span>
                                    <span className="px-2.5 py-1 rounded-lg bg-[#FFDBCA] text-[#9D4300] text-xs font-bold">3 Active Orders</span>
                                </div>
                                <div className="space-y-3">
                                    <div className="p-3 bg-[#FFF7ED] rounded-xl border border-[#FFB690]/50">
                                        <div className="flex justify-between text-xs font-bold text-[#0B1C30] mb-1">
                                            <span>Ticket #104 (T-01)</span>
                                            <span className="text-[#F97316]">04:12m</span>
                                        </div>
                                        <div className="text-xs text-[#565E74]">2x Truffle Burrata Pizza</div>
                                    </div>
                                    <div className="p-3 bg-[#EFF4FF] rounded-xl border border-[#DCE9FF]">
                                        <div className="flex justify-between text-xs font-bold text-[#0B1C30] mb-1">
                                            <span>Ticket #105 (T-04)</span>
                                            <span className="text-[#00B07A]">01:45m</span>
                                        </div>
                                        <div className="text-xs text-[#565E74]">1x Smoked Garlic Spaghetti</div>
                                    </div>
                                </div>
                            </div>

                            <div className="bg-white p-6 rounded-3xl border border-[#E2E8F0] shadow-sm hover:shadow-md transition-shadow">
                                <div className="flex items-center justify-between pb-4 border-b border-[#E2E8F0] mb-4">
                                    <span className="font-bold text-sm text-[#0B1C30]">Bar & Beverages</span>
                                    <span className="px-2.5 py-1 rounded-lg bg-[#DAE2FD] text-[#0B1C30] text-xs font-bold">2 Active Orders</span>
                                </div>
                                <div className="space-y-3">
                                    <div className="p-3 bg-[#EFF4FF] rounded-xl border border-[#DCE9FF]">
                                        <div className="flex justify-between text-xs font-bold text-[#0B1C30] mb-1">
                                            <span>Ticket #104 (T-01)</span>
                                            <span className="text-[#00B07A]">02:10m</span>
                                        </div>
                                        <div className="text-xs text-[#565E74]">2x Peach Basil Cooler</div>
                                    </div>
                                </div>
                            </div>

                            <div className="bg-white p-6 rounded-3xl border border-[#E2E8F0] shadow-sm hover:shadow-md transition-shadow">
                                <div className="flex items-center justify-between pb-4 border-b border-[#E2E8F0] mb-4">
                                    <span className="font-bold text-sm text-[#0B1C30]">Desserts & Bakery</span>
                                    <span className="px-2.5 py-1 rounded-lg bg-[#00B07A]/15 text-[#006C49] text-xs font-bold">Station Ready</span>
                                </div>
                                <div className="space-y-3">
                                    <div className="p-3 bg-[#EFF4FF] rounded-xl border border-[#DCE9FF]">
                                        <div className="flex justify-between text-xs font-bold text-[#0B1C30] mb-1">
                                            <span>Ticket #102 (T-02)</span>
                                            <span className="text-[#565E74]">Done (Bumped)</span>
                                        </div>
                                        <div className="text-xs text-[#565E74]">1x Tiramisu Slice</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                {/* PRICING ARCHITECTURE SECTION */}
                <section id="pricing" className="w-full py-24 bg-[#EFF4FF]/60 border-t border-[#E2E8F0] scroll-mt-20">
                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                        {/* Pricing Header */}
                        <div className="text-center max-w-3xl mx-auto mb-16">
                            <div className="inline-flex items-center gap-1.5 text-[#F97316] text-xs font-extrabold uppercase tracking-widest bg-[#FFDBCA]/70 px-4 py-1.5 rounded-full mb-4 border border-[#FFB690]/40">
                                <span>Transparent Plans</span>
                            </div>
                            <h2 className="text-3xl sm:text-5xl font-extrabold text-[#0B1C30] tracking-tight mb-4">
                                Simple, transparent pricing
                            </h2>
                            <p className="text-base sm:text-lg text-[#565E74]">
                                Choose the perfect plan for your restaurant's size. No hidden fees or surprises.
                            </p>

                            {/* Billing Cycle Toggle Pill */}
                            <div className="inline-flex items-center gap-2 bg-white p-1.5 rounded-full mt-8 border border-[#E2E8F0] shadow-sm">
                                <button
                                    type="button"
                                    onClick={() => setBillingCycle('monthly')}
                                    className={`px-5 py-2 rounded-full text-xs font-bold transition-all ${
                                        billingCycle === 'monthly'
                                            ? 'bg-[#0B1C30] text-white shadow-sm'
                                            : 'text-[#565E74] hover:text-[#0B1C30]'
                                    }`}
                                >
                                    Monthly billing
                                </button>
                                <button
                                    type="button"
                                    onClick={() => setBillingCycle('annual')}
                                    className={`px-5 py-2 rounded-full text-xs font-bold transition-all flex items-center gap-1.5 ${
                                        billingCycle === 'annual'
                                            ? 'bg-[#0B1C30] text-white shadow-sm'
                                            : 'text-[#565E74] hover:text-[#0B1C30]'
                                    }`}
                                >
                                    <span>Annual billing</span>
                                    <span className="px-2 py-0.5 rounded-full bg-[#F97316] text-white text-[10px] font-extrabold">
                                        Save 20%
                                    </span>
                                </button>
                            </div>
                        </div>

                        {/* 3 Pricing Cards Grid */}
                        <div className="grid grid-cols-1 lg:grid-cols-3 gap-8 items-stretch max-w-6xl mx-auto">
                            {displayPlans.map((plan, index) => {
                                const isFeatured = plan.featured || index === 1;
                                const monthlyVal = plan.price_monthly || plan.price || 2500;
                                const annualVal = plan.price_annual || Math.round(monthlyVal * 0.8);
                                const priceVal = billingCycle === 'annual' ? annualVal : monthlyVal;

                                return (
                                    <div
                                        key={plan.id || index}
                                        className={`relative bg-white rounded-3xl p-8 flex flex-col justify-between border transition-all duration-300 ${
                                            isFeatured
                                                ? 'border-[#F97316] shadow-2xl shadow-[#F97316]/15 lg:-translate-y-2'
                                                : 'border-[#E2E8F0] shadow-sm hover:shadow-lg'
                                        }`}
                                    >
                                        {/* Top Accent Stripe & Badge */}
                                        {isFeatured && (
                                            <>
                                                <div className="absolute top-0 left-0 right-0 h-2 bg-gradient-to-r from-[#9D4300] via-[#F97316] to-[#F97316] rounded-t-3xl"></div>
                                                <div className="absolute -top-3.5 left-1/2 -translate-x-1/2 bg-[#F97316] text-white px-4 py-0.5 rounded-full text-xs font-extrabold tracking-wider uppercase shadow-md">
                                                    Most Popular
                                                </div>
                                            </>
                                        )}

                                        <div>
                                            <div className="flex items-center justify-between mb-2 pt-1">
                                                <h3 className="text-2xl font-bold text-[#0B1C30]">{plan.name}</h3>
                                                <span className={`text-[11px] font-bold px-2.5 py-0.5 rounded-md ${isFeatured ? 'bg-[#FFDBCA] text-[#9D4300]' : 'bg-[#EFF4FF] text-[#565E74]'}`}>
                                                    {plan.tag || (index === 0 ? 'Small Outlets' : index === 1 ? 'High Volume' : 'Franchises')}
                                                </span>
                                            </div>

                                            {/* Price Display */}
                                            <div className="flex items-baseline gap-1 my-6">
                                                <span className="text-2xl font-bold text-[#0B1C30]">{currencySymbol}</span>
                                                <span className="text-4xl sm:text-5xl font-extrabold text-[#0B1C30] tracking-tight">
                                                    {typeof priceVal === 'number' ? priceVal.toLocaleString('en-US') : priceVal}
                                                </span>
                                                <span className="text-sm font-semibold text-[#565E74]">/{billingCycle === 'annual' ? 'month (billed annually)' : 'monthly'}</span>
                                            </div>

                                            <p className="text-xs text-[#565E74] leading-relaxed pb-6 border-b border-[#E2E8F0] mb-6">
                                                {plan.description || 'Complete POS terminal, floor maps, & KDS management.'}
                                            </p>

                                            {/* Features List */}
                                            <ul className="space-y-3 text-xs font-medium text-[#0B1C30] mb-8">
                                                {plan.features ? (
                                                    plan.features.map((feat, i) => (
                                                        <li key={i} className="flex items-center gap-2.5">
                                                            <span className="material-symbols-outlined text-[18px] text-[#00B07A] shrink-0">check_circle</span>
                                                            <span>{feat}</span>
                                                        </li>
                                                    ))
                                                ) : (
                                                    <>
                                                        <li className="flex items-center gap-2.5">
                                                            <span className="material-symbols-outlined text-[18px] text-[#00B07A] shrink-0">check_circle</span>
                                                            <span>Up to {plan.max_users} Staff Members</span>
                                                        </li>
                                                        <li className="flex items-center gap-2.5">
                                                            <span className="material-symbols-outlined text-[18px] text-[#00B07A] shrink-0">check_circle</span>
                                                            <span>{plan.max_branches} Location(s)</span>
                                                        </li>
                                                    </>
                                                )}
                                            </ul>
                                        </div>

                                        <Link
                                            href={`/register?plan=${plan.id}`}
                                            className={`w-full text-center py-3.5 rounded-2xl font-bold text-xs transition-all ${
                                                isFeatured
                                                    ? 'bg-[#F97316] hover:bg-[#EA580C] text-white shadow-lg shadow-[#F97316]/30 hover:shadow-[#F97316]/40'
                                                    : 'bg-[#DCE9FF] hover:bg-[#C2D8FD] text-[#0B1C30]'
                                            }`}
                                        >
                                            Get Started with {plan.name}
                                        </Link>
                                    </div>
                                );
                            })}
                        </div>
                    </div>
                </section>

                {/* TESTIMONIALS SECTION */}
                <section id="testimonials" className="w-full py-24 scroll-mt-20">
                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                        <div className="text-center max-w-3xl mx-auto mb-16">
                            <div className="inline-flex items-center gap-1.5 text-[#F97316] text-xs font-extrabold uppercase tracking-widest bg-[#FFDBCA]/60 px-4 py-1.5 rounded-full mb-4 border border-[#FFB690]/40">
                                <span>Customer Stories</span>
                            </div>
                            <h2 className="text-3xl sm:text-5xl font-extrabold text-[#0B1C30] tracking-tight mb-4">
                                Loved by restaurateurs and chefs nationwide
                            </h2>
                            <p className="text-base sm:text-lg text-[#565E74] leading-relaxed">
                                Here is how top restaurant owners run uninterrupted, high-margin operations with DineDesk POS.
                            </p>
                        </div>

                        <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
                            <div className="bg-white p-8 rounded-3xl border border-[#E2E8F0] shadow-sm hover:shadow-md transition-shadow flex flex-col justify-between">
                                <div>
                                    <div className="flex items-center gap-1 text-[#F97316] mb-4">
                                        {[...Array(5)].map((_, i) => (
                                            <span key={i} className="material-symbols-outlined text-[20px] fill-current">star</span>
                                        ))}
                                    </div>
                                    <p className="text-sm text-[#0B1C30] leading-relaxed italic mb-6">
                                        "During peak weekend rushes when our internet line dropped, DineDesk kept billing without missing a single order. KOTs routed seamlessly over local Wi-Fi!"
                                    </p>
                                </div>
                                <div className="flex items-center gap-3 pt-4 border-t border-[#E2E8F0]">
                                    <div className="w-10 h-10 rounded-full bg-[#F97316] text-white font-bold flex items-center justify-center">
                                        R
                                    </div>
                                    <div>
                                        <div className="text-xs font-bold text-[#0B1C30]">Rajesh Sharma</div>
                                        <div className="text-[11px] text-[#565E74]">Owner, Spice Symphony (3 Outlets)</div>
                                    </div>
                                </div>
                            </div>

                            <div className="bg-white p-8 rounded-3xl border border-[#E2E8F0] shadow-sm hover:shadow-md transition-shadow flex flex-col justify-between">
                                <div>
                                    <div className="flex items-center gap-1 text-[#F97316] mb-4">
                                        {[...Array(5)].map((_, i) => (
                                            <span key={i} className="material-symbols-outlined text-[20px] fill-current">star</span>
                                        ))}
                                    </div>
                                    <p className="text-sm text-[#0B1C30] leading-relaxed italic mb-6">
                                        "The kitchen display system eliminated handwritten paper ticket confusion completely. Prep times dropped from 18 minutes down to 9 minutes."
                                    </p>
                                </div>
                                <div className="flex items-center gap-3 pt-4 border-t border-[#E2E8F0]">
                                    <div className="w-10 h-10 rounded-full bg-[#00B07A] text-white font-bold flex items-center justify-center">
                                        A
                                    </div>
                                    <div>
                                        <div className="text-xs font-bold text-[#0B1C30]">Ananya Verma</div>
                                        <div className="text-[11px] text-[#565E74]">Head Chef, Urban Trattoria</div>
                                    </div>
                                </div>
                            </div>

                            <div className="bg-white p-8 rounded-3xl border border-[#E2E8F0] shadow-sm hover:shadow-md transition-shadow flex flex-col justify-between">
                                <div>
                                    <div className="flex items-center gap-1 text-[#F97316] mb-4">
                                        {[...Array(5)].map((_, i) => (
                                            <span key={i} className="material-symbols-outlined text-[20px] fill-current">star</span>
                                        ))}
                                    </div>
                                    <p className="text-sm text-[#0B1C30] leading-relaxed italic mb-6">
                                        "Setting up our thermal printers and downloading the native Windows app took less than 10 minutes. The shift EOD reports are 100% accurate."
                                    </p>
                                </div>
                                <div className="flex items-center gap-3 pt-4 border-t border-[#E2E8F0]">
                                    <div className="w-10 h-10 rounded-full bg-[#213145] text-white font-bold flex items-center justify-center">
                                        M
                                    </div>
                                    <div>
                                        <div className="text-xs font-bold text-[#0B1C30]">Michael D'Souza</div>
                                        <div className="text-[11px] text-[#565E74]">General Manager, The Roasted Bean</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                {/* FAQ & ARCHITECTURE HIGHLIGHT SECTION */}
                <section id="documentation" className="w-full py-24 bg-[#EFF4FF]/60 border-t border-[#E2E8F0] scroll-mt-20">
                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                        <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 items-start">
                            {/* Left: Guarantee Card */}
                            <div className="lg:col-span-5 flex flex-col gap-6">
                                <div className="w-12 h-12 rounded-2xl bg-[#00B07A]/15 flex items-center justify-center text-[#006C49]">
                                    <span className="material-symbols-outlined text-[28px]">verified_user</span>
                                </div>
                                <h2 className="text-3xl sm:text-4xl font-extrabold text-[#0B1C30] tracking-tight leading-tight">
                                    Built for uninterrupted rush hours.
                                </h2>
                                <p className="text-sm sm:text-base text-[#565E74] leading-relaxed">
                                    Internet failures in busy restaurants cause walkouts and lost revenue. DineDesk executes local database transactions directly on your hardware and auto-reconciles once connectivity restores.
                                </p>
                                <div className="p-5 rounded-2xl bg-white border border-[#E2E8F0] flex flex-col gap-2 shadow-sm">
                                    <div className="flex items-center gap-2.5">
                                        <span className="material-symbols-outlined text-[#006C49] text-[22px]">devices</span>
                                        <span className="text-sm font-bold text-[#0B1C30]">Compatible with all standard hardware</span>
                                    </div>
                                    <p className="text-xs text-[#565E74] leading-relaxed">
                                        Connect any ESC/POS thermal printer (Epson, Star, TVS, Rongta), cash drawer, barcode scanner, or customer-facing secondary display out of the box.
                                    </p>
                                </div>
                            </div>

                            {/* Right: Accordion FAQ List */}
                            <div className="lg:col-span-7 flex flex-col gap-4">
                                {faqs.map((faq, idx) => (
                                    <div key={idx} className="bg-white p-5 rounded-2xl border border-[#E2E8F0] shadow-sm transition-all">
                                        <h3
                                            onClick={() => setOpenFaq(openFaq === idx ? -1 : idx)}
                                            className="text-base font-bold text-[#0B1C30] flex items-center justify-between cursor-pointer"
                                        >
                                            <span>{faq.q}</span>
                                            <span className="material-symbols-outlined text-[#565E74] text-[20px] transition-transform">
                                                {openFaq === idx ? 'expand_less' : 'expand_more'}
                                            </span>
                                        </h3>
                                        {openFaq === idx && (
                                            <p className="text-xs sm:text-sm text-[#565E74] pt-3 leading-relaxed border-t border-[#E2E8F0] mt-3">
                                                {faq.a}
                                            </p>
                                        )}
                                    </div>
                                ))}
                            </div>
                        </div>
                    </div>
                </section>

                {/* BOTTOM CALL-TO-ACTION BANNER */}
                <section className="w-full py-20">
                    <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                        <div className="relative overflow-hidden bg-gradient-to-r from-[#213145] via-[#0B1C30] to-[#213145] rounded-3xl p-10 sm:p-16 text-center text-white flex flex-col items-center shadow-2xl">
                            {/* Ambient decorative shapes */}
                            <div className="pointer-events-none absolute -right-12 -bottom-12 w-80 h-80 bg-[#F97316]/20 rounded-full blur-3xl"></div>
                            <div className="pointer-events-none absolute -left-12 -top-12 w-80 h-80 bg-[#00B07A]/20 rounded-full blur-3xl"></div>

                            <div className="relative z-10 max-w-3xl flex flex-col items-center">
                                <div className="inline-flex items-center gap-2 bg-white/10 text-[#D3E4FE] px-4 py-1.5 rounded-full text-xs font-bold mb-6">
                                    <span className="material-symbols-outlined text-[16px] text-[#F97316]">speed</span>
                                    <span>Switch to DineDesk in 10 minutes</span>
                                </div>
                                <h2 className="text-3xl sm:text-5xl font-extrabold text-white tracking-tight mb-4">
                                    Ready to upgrade your restaurant operations?
                                </h2>
                                <p className="text-base sm:text-lg text-[#D3E4FE] mb-8 leading-relaxed">
                                    Join thousands of smart restaurateurs running fast, resilient offline operations without software headaches.
                                </p>
                                <div className="flex flex-wrap items-center justify-center gap-4 w-full sm:w-auto">
                                    <a href="#pricing" className="w-full sm:w-auto inline-flex items-center justify-center gap-2 bg-[#F97316] hover:bg-[#EA580C] text-white font-bold text-sm px-8 py-3.5 rounded-full shadow-lg transition-all hover:scale-105">
                                        <span>Start Free 14-Day Trial</span>
                                        <span className="material-symbols-outlined text-[18px]">arrow_forward</span>
                                    </a>
                                    <a href="#documentation" className="w-full sm:w-auto inline-flex items-center justify-center gap-2 bg-white/10 hover:bg-white/20 text-white font-bold text-xs px-6 py-3.5 rounded-xl transition-all">
                                        <span className="material-symbols-outlined text-[18px]">support_agent</span>
                                        <span>Schedule 1-on-1 Demo</span>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </section>
            </main>

            {/* COMPREHENSIVE FOOTER STRUCTURE */}
            <footer className="w-full bg-white border-t border-[#E2E8F0] pt-16 pb-12 shadow-[0_-1px_12px_rgba(0,0,0,0.03)]">
                <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-12 gap-8 pb-12">
                        {/* Brand Column */}
                        <div className="lg:col-span-4 flex flex-col gap-4">
                            <div className="flex items-center gap-3">
                                <div className="w-9 h-9 rounded-xl bg-[#F97316] flex items-center justify-center text-white shadow-sm">
                                    <span className="material-symbols-outlined text-[20px]">dinner_dining</span>
                                </div>
                                <span className="text-xl font-extrabold text-[#0B1C30]">
                                    Dine<span className="text-[#F97316]">Desk</span>
                                </span>
                            </div>
                            <p className="text-xs text-[#584237] leading-relaxed max-w-sm">
                                The operating system designed for restaurants, cloud kitchens, and cafes. Supercharged offline POS, real-time KOT syncing, and intelligent menu analytics.
                            </p>
                            <div className="inline-flex items-center gap-2 bg-[#00B07A]/15 px-3 py-1 rounded-full w-fit">
                                <span className="w-2 h-2 rounded-full bg-[#00B07A] animate-pulse"></span>
                                <span className="text-xs text-[#006C49] font-bold">All systems operational</span>
                            </div>
                            <div className="flex items-center gap-3 pt-2 text-[#565E74]">
                                <a aria-label="Community" href="#" className="w-8 h-8 rounded-lg bg-[#EFF4FF] hover:bg-[#E5EEFF] flex items-center justify-center text-[#0B1C30] transition-colors">
                                    <span className="material-symbols-outlined text-[18px]">forum</span>
                                </a>
                                <a aria-label="Network" href="#" className="w-8 h-8 rounded-lg bg-[#EFF4FF] hover:bg-[#E5EEFF] flex items-center justify-center text-[#0B1C30] transition-colors">
                                    <span className="material-symbols-outlined text-[18px]">hub</span>
                                </a>
                                <a aria-label="Videos" href="#" className="w-8 h-8 rounded-lg bg-[#EFF4FF] hover:bg-[#E5EEFF] flex items-center justify-center text-[#0B1C30] transition-colors">
                                    <span className="material-symbols-outlined text-[18px]">smart_display</span>
                                </a>
                                <a aria-label="Source Code" href="#" className="w-8 h-8 rounded-lg bg-[#EFF4FF] hover:bg-[#E5EEFF] flex items-center justify-center text-[#0B1C30] transition-colors">
                                    <span className="material-symbols-outlined text-[18px]">code</span>
                                </a>
                            </div>
                        </div>

                        {/* Link Column 1: Product */}
                        <div className="lg:col-span-2 flex flex-col gap-3">
                            <span className="text-xs font-bold text-[#0B1C30] uppercase tracking-wider">Product</span>
                            <ul className="flex flex-col gap-2 text-xs text-[#565E74]">
                                <li><a href="#pos-and-hardware" className="hover:text-[#0B1C30] transition-colors">Offline POS Terminal</a></li>
                                <li><a href="#kds-system" className="hover:text-[#0B1C30] transition-colors">Kitchen Display (KDS)</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Multi-Station KOTs</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Cloud Inventory & Stock</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">QR Digital Menus</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Table Management</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Billing & Tax Compliance</a></li>
                            </ul>
                        </div>

                        {/* Link Column 2: Solutions */}
                        <div className="lg:col-span-2 flex flex-col gap-3">
                            <span className="text-xs font-bold text-[#0B1C30] uppercase tracking-wider">Solutions</span>
                            <ul className="flex flex-col gap-2 text-xs text-[#565E74]">
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Fine Dine & Casual</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Quick Service (QSR)</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Cafes & Bakeries</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Cloud Kitchens</a></li>
                                <li><a href="#features" className="hover:text-[#0B1C30] transition-colors">Bars & Breweries</a></li>
                                <li><a href="#pos-and-hardware" className="hover:text-[#0B1C30] transition-colors">Hardware Integration</a></li>
                            </ul>
                        </div>

                        {/* Link Column 3: Resources */}
                        <div className="lg:col-span-2 flex flex-col gap-3">
                            <span className="text-xs font-bold text-[#0B1C30] uppercase tracking-wider">Resources</span>
                            <ul className="flex flex-col gap-2 text-xs text-[#565E74]">
                                <li><a href="/downloads/DineDesk_Offline_Setup.exe" className="hover:text-[#0B1C30] transition-colors">Windows App (.exe)</a></li>
                                <li><a href="/downloads/dinedesk-app.apk" className="hover:text-[#0B1C30] transition-colors">Android APK & Tablet</a></li>
                                <li><a href="#documentation" className="hover:text-[#0B1C30] transition-colors">macOS POS Client</a></li>
                                <li><a href="#documentation" className="hover:text-[#0B1C30] transition-colors">API Documentation</a></li>
                                <li><a href="#documentation" className="hover:text-[#0B1C30] transition-colors">Setup Guide & Hardware</a></li>
                            </ul>
                        </div>

                        {/* Link Column 4: Company */}
                        <div className="lg:col-span-2 flex flex-col gap-3">
                            <span className="text-xs font-bold text-[#0B1C30] uppercase tracking-wider">Company</span>
                            <ul className="flex flex-col gap-2 text-xs text-[#565E74]">
                                <li><a href="#testimonials" className="hover:text-[#0B1C30] transition-colors">About Us</a></li>
                                <li><a href="#testimonials" className="hover:text-[#0B1C30] transition-colors">Customers & Case Studies</a></li>
                                <li><a href="#pricing" className="hover:text-[#0B1C30] transition-colors">Partner Program</a></li>
                                <li>
                                    <a href="#" className="hover:text-[#0B1C30] transition-colors inline-flex items-center gap-1.5">
                                        <span>Careers</span>
                                        <span className="text-[10px] font-bold bg-[#FFDBCA] text-[#9D4300] px-1.5 py-0.5 rounded-full">Hiring</span>
                                    </a>
                                </li>
                                <li><a href="#pricing" className="hover:text-[#0B1C30] transition-colors">Contact Sales</a></li>
                            </ul>
                        </div>
                    </div>

                    {/* Bottom Legal & Portal Bar */}
                    <div className="pt-6 border-t border-[#E2E8F0] flex flex-col md:flex-row items-center justify-between gap-4">
                        <div className="flex items-center gap-4 flex-wrap text-xs text-[#565E74]">
                            <span>© {new Date().getFullYear()} DineDesk Technologies Inc. All rights reserved.</span>
                            <div className="flex items-center gap-3">
                                <a href="#" className="hover:text-[#0B1C30] transition-colors">Privacy Policy</a>
                                <span className="text-[#E0C0B1]">•</span>
                                <a href="#" className="hover:text-[#0B1C30] transition-colors">Terms of Service</a>
                                <span className="text-[#E0C0B1]">•</span>
                                <Link href="/admin/login" className="hover:text-[#F97316] font-bold text-[#F97316] transition-colors">Admin Portal</Link>
                            </div>
                        </div>
                        <div className="flex items-center gap-3">
                            <div className="flex items-center gap-1.5 text-xs text-[#565E74] bg-[#EFF4FF] px-3 py-1 rounded-xl border border-[#DCE9FF]">
                                <span className="material-symbols-outlined text-[16px]">public</span>
                                <span>Global (USD $)</span>
                            </div>
                            <div className="flex items-center gap-1.5 text-xs text-[#565E74] bg-[#EFF4FF] px-3 py-1 rounded-xl border border-[#DCE9FF]">
                                <span className="material-symbols-outlined text-[16px]">translate</span>
                                <span>English (US)</span>
                            </div>
                        </div>
                    </div>
                </div>
            </footer>
        </div>
    );
}
