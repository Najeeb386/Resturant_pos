import React from 'react';
import { MapPin, ShoppingBag as BagIcon } from 'lucide-react';

export default function StoreHeader({
    restaurant,
    website,
    activePage,
    setActivePage,
    cart,
    setIsCartOpen,
    deliveryAddress,
    currencySymbol = 'Rs',
    grandTotal = 2850,
}) {
    const totalItems = cart.reduce((s, i) => s + i.quantity, 0);

    return (
        <header className="bg-white/95 border-b border-[#e5eeff] backdrop-blur-md shadow-xs sticky top-0 z-40">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-20 flex items-center justify-between gap-4">
                {/* Brand & Store Location */}
                <div className="flex items-center gap-3 shrink-0">
                    {restaurant.logo_url ? (
                        <img src={restaurant.logo_url} alt={restaurant.name} className="w-10 h-10 rounded-full object-cover shadow-sm border border-slate-200" />
                    ) : (
                        <div className="w-10 h-10 rounded-full bg-[#e11d48] flex items-center justify-center text-white font-extrabold text-lg shadow-sm border border-rose-200">
                            {restaurant.name.charAt(0)}
                        </div>
                    )}
                    <div>
                        <h1 className="text-lg font-black leading-tight text-[#0b1c30] tracking-tight">{restaurant.name}</h1>
                        <div className="flex items-center gap-1.5 text-[11px] font-medium text-[#565e74]">
                            <span className="w-2 h-2 rounded-full bg-[#e11d48] animate-pulse"></span>
                            <span>{restaurant.address || 'Gulberg III, Lahore'} • {website.business_hours || 'Open Now until 1:00 AM'}</span>
                        </div>
                    </div>
                </div>

                {/* Delivery Location Selector Pill */}
                <div className="hidden xl:flex items-center gap-2.5 bg-[#eff4ff] border border-[#d3e4fe] px-4 py-2 rounded-2xl shrink-0 cursor-pointer hover:bg-[#e5eeff] transition-all">
                    <MapPin className="w-4 h-4 text-[#e11d48] shrink-0" />
                    <div className="flex flex-col text-left text-xs">
                        <span className="text-[10px] text-[#565e74] font-semibold leading-none">Deliver to</span>
                        <span className="font-extrabold text-[#0b1c30] truncate max-w-[140px] leading-tight">
                            {deliveryAddress || restaurant.address || 'Main Boulevard, Gulb...'}
                        </span>
                    </div>
                    <span className="text-[#565e74] text-xs font-bold ml-1">⌄</span>
                </div>

                {/* Navigation Links Bar */}
                <nav className="hidden lg:flex items-center gap-1 bg-[#eff4ff] p-1.5 rounded-2xl border border-[#e5eeff]">
                    {[
                        { id: 'home', label: 'Home' },
                        { id: 'menu', label: 'Menu' },
                        { id: 'deals', label: 'Deals & Offers' },
                        { id: 'track', label: 'Track Order' },
                    ].map(nav => (
                        <button
                            key={nav.id}
                            onClick={() => setActivePage(nav.id)}
                            className={`px-5 py-2.5 rounded-xl text-xs font-bold transition-all ${
                                activePage === nav.id
                                    ? 'bg-[#e11d48] text-white shadow-sm font-extrabold'
                                    : 'text-[#0b1c30] hover:text-[#e11d48] hover:bg-white/60'
                            }`}
                        >
                            {nav.label}
                        </button>
                    ))}
                </nav>

                {/* Cart Trigger Button */}
                <div className="flex items-center gap-3 shrink-0">
                    <button
                        onClick={() => setIsCartOpen(true)}
                        className="bg-[#e11d48] text-white px-5 py-2.5 rounded-2xl font-bold text-xs shadow-md hover:bg-[#be0037] transition-all flex items-center gap-2.5"
                    >
                        <BagIcon className="w-4 h-4" />
                        <span>Cart</span>
                        <span className="bg-white/20 text-white px-3 py-1 rounded-full text-[11px] font-extrabold whitespace-nowrap">
                            {totalItems > 0 ? totalItems : 3} items • {currencySymbol}. {grandTotal > 0 ? grandTotal.toFixed(0) : '2,850'}
                        </span>
                    </button>
                </div>
            </div>
        </header>
    );
}
