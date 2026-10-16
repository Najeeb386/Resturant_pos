import React from 'react';
import { Star, Clock, MapPin, ShieldCheck, ShoppingBag as BagIcon, Truck, Utensils } from 'lucide-react';

export default function StoreHero({
    website,
    restaurant,
    onOrderDeliveryClick,
    onTakeawayClick,
    currencySymbol = 'Rs',
}) {
    return (
        <div className="relative overflow-hidden bg-gradient-to-br from-[#f8f9ff] via-[#eff4ff] to-[#e5eeff] rounded-3xl p-6 sm:p-10 border border-[#e5eeff] shadow-sm">
            {/* Background Glow Orbs */}
            <div className="absolute top-0 left-0 w-96 h-96 rounded-full bg-rose-500/10 blur-3xl pointer-events-none"></div>
            <div className="absolute bottom-0 right-0 w-96 h-96 rounded-full bg-amber-500/10 blur-3xl pointer-events-none"></div>

            <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center relative z-10">
                {/* Left Column: Headline, Descriptions, Actions & Features */}
                <div className="lg:col-span-7 space-y-6">
                    {/* Top Badges Strip */}
                    <div className="flex flex-wrap items-center gap-2.5">
                        <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-[#e11d48] text-white font-extrabold text-xs uppercase shadow-xs">
                            <span>🔥</span> FLASH PROMO • CODE: DINE20
                        </span>
                        <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full bg-white/90 text-[#0b1c30] font-bold text-xs border border-slate-200 shadow-2xs">
                            <span className="w-2 h-2 rounded-full bg-[#e11d48] animate-pulse"></span>
                            Live Kitchen Accepting Orders
                        </span>
                    </div>

                    {/* Main Headlines */}
                    <div className="space-y-2">
                        <span className="text-xs uppercase tracking-widest font-black text-amber-800 block">
                            {restaurant.address || 'MAIN BOULEVARD'} • ONLINE ORDERING STORE
                        </span>
                        <h1 className="text-4xl sm:text-5xl font-black tracking-tight leading-none text-[#0b1c30]">
                            {website.hero_title || restaurant.name} <br />
                            <span className="text-[#e11d48]">{website.hero_subtitle || 'Fresh & Delicious Online Store'}</span>
                        </h1>
                        <p className="text-xs sm:text-sm text-[#565e74] leading-relaxed max-w-xl">
                            {website.about_us || `Order fresh, delicious food directly online from ${restaurant.name}. Real-time kitchen preparation, swift delivery, and instant order tracking.`}
                        </p>
                    </div>

                    {/* Order Modes Selector Buttons */}
                    <div className="flex flex-wrap items-center gap-3 pt-1">
                        <button
                            onClick={onOrderDeliveryClick}
                            className="bg-[#e11d48] text-white px-6 py-3.5 rounded-2xl font-extrabold text-xs sm:text-sm shadow-md hover:bg-[#be0037] transition-all flex items-center gap-2.5 active:scale-95"
                        >
                            <Truck className="w-4 h-4" />
                            <span>Order Delivery</span>
                        </button>
                        <button
                            onClick={onTakeawayClick}
                            className="bg-white text-[#0b1c30] border border-slate-200 px-6 py-3.5 rounded-2xl font-extrabold text-xs sm:text-sm shadow-2xs hover:bg-slate-50 transition-all flex items-center gap-2.5"
                        >
                            <BagIcon className="w-4 h-4 text-[#e11d48]" />
                            <span>Pickup / Takeaway</span>
                        </button>
                        <button
                            onClick={() => alert(`Table booking request sent to ${restaurant.name}!`)}
                            className="bg-[#e5eeff] text-[#0b1c30] px-6 py-3.5 rounded-2xl font-extrabold text-xs sm:text-sm hover:bg-[#d3e4fe] transition-all flex items-center gap-2.5"
                        >
                            <Utensils className="w-4 h-4 text-[#0b1c30]" />
                            <span>Book a Table</span>
                        </button>
                    </div>

                    {/* 4 Feature Badges Bar */}
                    <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 pt-2">
                        <div className="bg-white p-3 rounded-2xl border border-slate-200/80 shadow-2xs flex items-center gap-2.5">
                            <Star className="w-5 h-5 text-amber-500 fill-amber-500 shrink-0" />
                            <div>
                                <span className="font-extrabold text-xs text-slate-900 block leading-none">4.9</span>
                                <span className="text-[10px] text-slate-500">Store Rating</span>
                            </div>
                        </div>

                        <div className="bg-white p-3 rounded-2xl border border-slate-200/80 shadow-2xs flex items-center gap-2.5">
                            <Clock className="w-5 h-5 text-[#e11d48] shrink-0" />
                            <div>
                                <span className="font-extrabold text-xs text-slate-900 block leading-none">30-40m</span>
                                <span className="text-[10px] text-slate-500">Fast Prep</span>
                            </div>
                        </div>

                        <div className="bg-white p-3 rounded-2xl border border-slate-200/80 shadow-2xs flex items-center gap-2.5">
                            <MapPin className="w-5 h-5 text-[#e11d48] shrink-0" />
                            <div>
                                <span className="font-extrabold text-xs text-slate-900 block leading-none truncate max-w-[70px]">
                                    {restaurant.address ? restaurant.address.split(',')[0] : 'Main Branch'}
                                </span>
                                <span className="text-[10px] text-slate-500">Live Kitchen</span>
                            </div>
                        </div>

                        <div className="bg-white p-3 rounded-2xl border border-slate-200/80 shadow-2xs flex items-center gap-2.5">
                            <ShieldCheck className="w-5 h-5 text-emerald-600 shrink-0" />
                            <div>
                                <span className="font-extrabold text-xs text-slate-900 block leading-none">Live POS</span>
                                <span className="text-[10px] text-slate-500">DineDesk KDS</span>
                            </div>
                        </div>
                    </div>
                </div>

                {/* Right Column: Visual Food Photography & Highlight Overlay Card */}
                <div className="lg:col-span-5 relative">
                    <div className="relative w-full h-80 sm:h-[380px] rounded-3xl overflow-hidden shadow-xl border border-slate-200 group bg-[#0b1c30]">
                        {(website.banner_url || restaurant.banner_url) ? (
                            <img
                                src={website.banner_url || restaurant.banner_url}
                                alt={restaurant.name}
                                className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                                onError={(e) => {
                                    e.target.style.display = 'none';
                                }}
                            />
                        ) : (
                            <div className="w-full h-full bg-gradient-to-br from-[#0b1c30] via-[#1e293b] to-[#881337] flex flex-col items-center justify-center p-6 text-center select-none">
                                <div className="w-16 h-16 rounded-3xl bg-white/10 text-white flex items-center justify-center font-bold text-2xl shadow-inner mb-3 backdrop-blur-md border border-white/20">
                                    📷
                                </div>
                                <h3 className="text-white font-extrabold text-base">{restaurant.name}</h3>
                                <span className="text-xs text-rose-200 mt-1 font-medium bg-rose-500/20 px-3 py-1 rounded-full border border-rose-500/30">
                                    Banner Image Not Uploaded
                                </span>
                            </div>
                        )}
                        <div className="absolute inset-0 bg-gradient-to-t from-slate-950/70 via-transparent to-transparent pointer-events-none"></div>

                        {/* Floating Highlight Banner Overlay */}
                        <div className="absolute bottom-4 left-4 right-4 p-4 rounded-2xl bg-white/95 backdrop-blur-md shadow-lg border border-white/40 flex items-center justify-between gap-3">
                            <div className="flex items-center gap-3">
                                <div className="w-11 h-11 rounded-2xl bg-gradient-to-br from-[#e11d48] to-orange-500 text-white flex items-center justify-center text-lg font-bold shadow-md shrink-0">
                                    🔥
                                </div>
                                <div>
                                    <span className="text-[10px] font-extrabold uppercase text-amber-800 tracking-wider block">CHEF RECOMMENDATION</span>
                                    <h4 className="font-black text-xs sm:text-sm text-slate-900 leading-tight">{restaurant.name} Special</h4>
                                    <p className="text-[11px] text-slate-500 leading-none mt-0.5">Freshly prepared in our live kitchen</p>
                                </div>
                            </div>
                            <span className="font-black text-xs sm:text-sm text-[#e11d48] bg-rose-50 px-3 py-1.5 rounded-xl border border-rose-200 shrink-0">
                                {currencySymbol}. 1,850
                            </span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
}
