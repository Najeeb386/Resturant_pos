import React from 'react';
import { Head, Link } from '@inertiajs/react';

export default function PrivacyPolicy({ content }) {
    return (
        <div className="min-h-screen bg-[#F8FAFC] text-[#0B1C30] font-sans flex flex-col justify-between selection:bg-[#F97316] selection:text-white">
            <Head title="Privacy Policy - DineDesk Restaurant POS" />

            {/* TOP NAVIGATION BAR */}
            <header className="sticky top-0 z-50 w-full bg-white/95 backdrop-blur-md border-b border-[#E2E8F0] shadow-xs">
                <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8 h-20 flex items-center justify-between">
                    <Link href="/" className="flex items-center gap-3 group">
                        <div className="w-10 h-10 rounded-2xl bg-[#F97316] flex items-center justify-center text-white shadow-md shadow-[#F97316]/20 group-hover:scale-105 transition-transform">
                            <span className="material-symbols-outlined text-[22px]">dinner_dining</span>
                        </div>
                        <span className="text-2xl font-extrabold text-[#0B1C30] tracking-tight">
                            Dine<span className="text-[#F97316]">Desk</span>
                        </span>
                    </Link>

                    <div className="flex items-center gap-4">
                        <Link href="/" className="inline-flex items-center gap-1.5 text-xs font-bold text-[#565E74] hover:text-[#0B1C30] bg-[#EFF4FF] hover:bg-[#DCE9FF] px-4 py-2.5 rounded-xl transition-all">
                            <span className="material-symbols-outlined text-[16px]">arrow_back</span>
                            <span>Back to Home</span>
                        </Link>
                        <Link href="/login" className="hidden sm:inline-flex items-center gap-1.5 bg-[#F97316] hover:bg-[#EA580C] text-white text-xs font-bold px-5 py-2.5 rounded-xl shadow-md shadow-[#F97316]/20 transition-all">
                            <span>Sign In</span>
                        </Link>
                    </div>
                </div>
            </header>

            {/* HERO & CONTENT AREA */}
            <main className="grow py-12 px-4 sm:px-6 lg:px-8 w-full max-w-[1200px] mx-auto">
                {/* Page Title */}
                <div className="text-center max-w-3xl mx-auto mb-12">
                    <div className="inline-flex items-center gap-1.5 text-[#F97316] text-xs font-extrabold uppercase tracking-widest bg-[#FFDBCA]/60 px-4 py-1.5 rounded-full mb-4 border border-[#FFB690]/40">
                        <span className="material-symbols-outlined text-[16px]">shield</span>
                        <span>Legal Documentation</span>
                    </div>
                    <h1 className="text-3xl sm:text-5xl font-extrabold text-[#0B1C30] tracking-tight mb-3">
                        Privacy Policy
                    </h1>
                    <p className="text-sm text-[#565E74]">
                        Last updated: October 2026 | DineDesk Technologies Inc.
                    </p>
                </div>

                {/* Main Article Container */}
                <div className="bg-white p-8 sm:p-12 rounded-3xl shadow-sm border border-[#E2E8F0] space-y-6 text-sm text-[#565E74] leading-relaxed">
                    {content ? (
                        <div className="whitespace-pre-wrap font-sans text-base leading-relaxed text-[#0B1C30]">
                            {content}
                        </div>
                    ) : (
                        <>
                            <section>
                                <h2 className="text-xl font-bold text-[#0B1C30] mb-3">1. Information We Collect</h2>
                                <p>
                                    At DineDesk Technologies Inc., accessible from DineDesk POS platforms and applications, one of our main priorities is the privacy of our restaurant partners and users. This Privacy Policy document outlines the types of information collected and how we use it.
                                </p>
                                <ul className="list-disc pl-5 mt-2 space-y-1">
                                    <li>Account setup details: Restaurant name, owner contact, email address, billing information.</li>
                                    <li>Operational transactional metadata: Menu items, KOT routing parameters, register shifts, and billing records.</li>
                                    <li>Device diagnostic telemetry for DineDesk Offline POS and sync nodes.</li>
                                </ul>
                            </section>

                            <section>
                                <h2 className="text-xl font-bold text-[#0B1C30] mb-3">2. How We Use Your Information</h2>
                                <p>
                                    We use collected information to provide, maintain, and optimize our restaurant point of sale ecosystem, including:
                                </p>
                                <ul className="list-disc pl-5 mt-2 space-y-1">
                                    <li>Ensuring uninterrupted offline-to-cloud data synchronization.</li>
                                    <li>Generating real-time menu analytics, inventory usage forecasts, and sales reporting.</li>
                                    <li>Delivering critical security patches, firmware updates, and license verification.</li>
                                </ul>
                            </section>

                            <section>
                                <h2 className="text-xl font-bold text-[#0B1C30] mb-3">3. Data Ownership & Storage</h2>
                                <p>
                                    All menu data, inventory records, and financial transactions belong strictly to your restaurant entity. DineDesk processes this data in encrypted form and does not sell or share customer data with third-party advertisers.
                                </p>
                            </section>

                            <section>
                                <h2 className="text-xl font-bold text-[#0B1C30] mb-3">4. Security</h2>
                                <p>
                                    We employ bank-grade SSL/TLS encryption for cloud transit and SQLite file encryption for offline terminal databases. 
                                </p>
                            </section>

                            <section>
                                <h2 className="text-xl font-bold text-[#0B1C30] mb-3">5. Contact Us</h2>
                                <p>
                                    If you have questions or concerns regarding our Privacy Policy, please reach out to our legal compliance team at <span className="font-semibold text-[#F97316]">support@dinedesk.com</span>.
                                </p>
                            </section>
                        </>
                    )}
                </div>
            </main>

            {/* COMPREHENSIVE FOOTER */}
            <footer className="w-full bg-white border-t border-[#E2E8F0] pt-12 pb-10 shadow-xs mt-16">
                <div className="w-full max-w-[1400px] mx-auto px-4 sm:px-6 lg:px-8">
                    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-12 gap-8 pb-8">
                        {/* Brand Column */}
                        <div className="lg:col-span-4 flex flex-col gap-3">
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
                        </div>

                        {/* Product Column */}
                        <div className="lg:col-span-2 flex flex-col gap-3">
                            <span className="text-xs font-bold text-[#0B1C30] uppercase tracking-wider">Product</span>
                            <ul className="flex flex-col gap-2 text-xs text-[#565E74]">
                                <li><span className="cursor-default select-none">Offline POS Terminal</span></li>
                                <li><span className="cursor-default select-none">Kitchen Display (KDS)</span></li>
                                <li><span className="cursor-default select-none">Multi-Station KOTs</span></li>
                                <li><span className="cursor-default select-none">Cloud Inventory & Stock</span></li>
                                <li><span className="cursor-default select-none">QR Digital Menus</span></li>
                            </ul>
                        </div>

                        {/* Solutions Column */}
                        <div className="lg:col-span-2 flex flex-col gap-3">
                            <span className="text-xs font-bold text-[#0B1C30] uppercase tracking-wider">Solutions</span>
                            <ul className="flex flex-col gap-2 text-xs text-[#565E74]">
                                <li><span className="cursor-default select-none">Fine Dine & Casual</span></li>
                                <li><span className="cursor-default select-none">Quick Service (QSR)</span></li>
                                <li><span className="cursor-default select-none">Cafes & Bakeries</span></li>
                                <li><span className="cursor-default select-none">Cloud Kitchens</span></li>
                            </ul>
                        </div>

                        {/* Resources Column */}
                        <div className="lg:col-span-2 flex flex-col gap-3">
                            <span className="text-xs font-bold text-[#0B1C30] uppercase tracking-wider">Resources</span>
                            <ul className="flex flex-col gap-2 text-xs text-[#565E74]">
                                <li><a href="/downloads/DineDesk_Offline_Setup.exe" className="hover:text-[#F97316] font-semibold transition-colors flex items-center gap-1.5"><span className="material-symbols-outlined text-[15px]">desktop_windows</span><span>Windows App (.exe)</span></a></li>
                                <li><a href="/downloads/dinedesk-app.apk" className="hover:text-[#F97316] font-semibold transition-colors flex items-center gap-1.5"><span className="material-symbols-outlined text-[15px]">android</span><span>Android App (.apk)</span></a></li>
                            </ul>
                        </div>

                        {/* Policies Column */}
                        <div className="lg:col-span-2 flex flex-col gap-3">
                            <span className="text-xs font-bold text-[#0B1C30] uppercase tracking-wider">Policies</span>
                            <ul className="flex flex-col gap-2 text-xs text-[#565E74]">
                                <li><Link href="/privacy-policy" className="hover:text-[#F97316] font-bold text-[#F97316] transition-colors">Privacy Policy</Link></li>
                                <li><Link href="/terms-and-conditions" className="hover:text-[#F97316] transition-colors">Terms & Conditions</Link></li>
                            </ul>
                        </div>
                    </div>

                    {/* Bottom Legal Bar */}
                    <div className="pt-6 border-t border-[#E2E8F0] flex flex-col md:flex-row items-center justify-between gap-4">
                        <div className="flex items-center gap-4 flex-wrap text-xs text-[#565E74]">
                            <span>© {new Date().getFullYear()} DineDesk Technologies Inc. All rights reserved.</span>
                            <div className="flex items-center gap-3">
                                <Link href="/privacy-policy" className="hover:text-[#F97316] transition-colors">Privacy Policy</Link>
                                <span className="text-[#E0C0B1]">•</span>
                                <Link href="/terms-and-conditions" className="hover:text-[#F97316] transition-colors">Terms & Conditions</Link>
                            </div>
                        </div>
                    </div>
                </div>
            </footer>
        </div>
    );
}
