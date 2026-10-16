import React, { useState, useEffect } from 'react';
import { ShoppingBag as BagIcon, Clock, Plus } from 'lucide-react';

export default function DealsSection({
    offers = [],
    currencySymbol = 'Rs',
    addToCart,
    primaryColor = '#e11d48',
}) {
    // Countdown timer state
    const [timer, setTimer] = useState({ hours: 4, minutes: 17, seconds: 16 });
    const [failedImages, setFailedImages] = useState({});

    useEffect(() => {
        const interval = setInterval(() => {
            setTimer(prev => {
                if (prev.seconds > 0) {
                    return { ...prev, seconds: prev.seconds - 1 };
                } else if (prev.minutes > 0) {
                    return { ...prev, minutes: prev.minutes - 1, seconds: 59 };
                } else if (prev.hours > 0) {
                    return { ...prev, hours: prev.hours - 1, minutes: 59, seconds: 59 };
                }
                return prev;
            });
        }, 1000);

        return () => clearInterval(interval);
    }, []);

    const formatNum = (num) => String(num).padStart(2, '0');

    const mappedOffers = (offers || []).map((off, idx) => ({
        id: off.id || (910 + idx),
        name: off.title || `Special Offer #${idx + 1}`,
        badge: off.badge || 'LIMITED OFFER',
        badgeColor: 'bg-[#e11d48] text-white',
        categoryLabel: off.category || 'Featured Promotion',
        categoryColor: 'text-[#e11d48]',
        desc: off.content || 'Exclusive promotional combo meal package available for online ordering.',
        origPrice: off.original_price ? parseFloat(off.original_price) : 2500,
        price: off.price ? parseFloat(off.price) : 1990,
        image: off.image_url || off.image || null,
    }));

    const deals = mappedOffers;

    return (
        <section className="space-y-6 pt-4">
            {/* Header with Title & Live Countdown Timer */}
            <div className="flex flex-col sm:flex-row sm:items-end justify-between gap-4">
                <div className="space-y-1">
                    <span className="text-xs uppercase tracking-widest font-black text-[#e11d48]">
                        LIMITED TIME PROMOTIONS
                    </span>
                    <h2 className="text-3xl font-black text-[#0b1c30] tracking-tight">
                        Deals & Flash Offers
                    </h2>
                </div>

                <div className="inline-flex items-center gap-2 bg-[#eff4ff] border border-[#d3e4fe] px-4 py-2 rounded-2xl text-[#0b1c30] text-xs font-extrabold shadow-2xs">
                    <Clock className="w-4 h-4 text-[#e11d48] animate-spin" />
                    <span>
                        Deal timer: {formatNum(timer.hours)}h : {formatNum(timer.minutes)}m : {formatNum(timer.seconds)}s remaining
                    </span>
                </div>
            </div>

            {/* Empty State or 2-Column Combo Cards Grid */}
            {deals.length === 0 ? (
                <div className="bg-white rounded-3xl p-8 border border-slate-200 text-center space-y-3 shadow-xs">
                    <div className="w-12 h-12 bg-rose-50 text-[#e11d48] rounded-2xl flex items-center justify-center mx-auto text-xl shadow-2xs">
                        🏷️
                    </div>
                    <h3 className="font-extrabold text-base text-[#0b1c30]">No Active Deals Currently Uploaded</h3>
                    <p className="text-xs text-[#565e74] max-w-md mx-auto">
                        This restaurant hasn't published any special combo deals or flash promotions yet. Explore our full menu catalog below!
                    </p>
                </div>
            ) : (
                <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                    {deals.map(deal => (
                        <div
                            key={deal.id}
                            className="bg-white rounded-3xl p-5 border border-slate-200 shadow-sm hover:shadow-lg transition-all flex flex-col sm:flex-row gap-5 overflow-hidden group"
                        >
                            {/* Image Container with Badge */}
                            <div className="relative w-full sm:w-48 h-48 rounded-2xl overflow-hidden shrink-0 bg-slate-100">
                                <span className={`absolute top-3 left-3 z-10 px-3 py-1 rounded-xl text-xs font-black shadow-xs uppercase ${deal.badgeColor}`}>
                                    {deal.badge}
                                </span>
                                {deal.image && !failedImages[deal.id] ? (
                                    <img
                                        src={deal.image}
                                        alt={deal.name}
                                        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                                        onError={() => setFailedImages(prev => ({ ...prev, [deal.id]: true }))}
                                    />
                                ) : (
                                    <div className="w-full h-full bg-[#eff4ff] border border-[#d3e4fe] flex flex-col items-center justify-center p-4 text-center select-none">
                                        <div className="w-10 h-10 rounded-2xl bg-white text-[#e11d48] flex items-center justify-center font-bold text-lg shadow-2xs mb-1.5">
                                            📷
                                        </div>
                                        <span className="text-[11px] font-extrabold text-[#0b1c30]">No Deal Image</span>
                                        <span className="text-[9px] text-[#565e74]">Image Not Uploaded</span>
                                    </div>
                                )}
                            </div>

                            {/* Card Content & Action Button */}
                            <div className="flex flex-col justify-between grow space-y-3">
                                <div className="space-y-1.5">
                                    <span className={`text-[11px] font-black uppercase tracking-wider ${deal.categoryColor}`}>
                                        {deal.categoryLabel}
                                    </span>
                                    <h3 className="text-xl font-black text-[#0b1c30] tracking-tight leading-snug">
                                        {deal.name}
                                    </h3>
                                    <p className="text-xs text-[#565e74] leading-relaxed line-clamp-3">
                                        {deal.desc}
                                    </p>
                                </div>

                                <div className="flex items-center justify-between pt-2 border-t border-slate-100">
                                    <div className="flex flex-col">
                                        <span className="text-xs text-slate-400 line-through font-semibold">
                                            {currencySymbol}. {deal.origPrice.toLocaleString()}
                                        </span>
                                        <span className="text-xl font-black text-[#e11d48]">
                                            {currencySymbol}. {deal.price.toLocaleString()}
                                        </span>
                                    </div>

                                    <button
                                        onClick={() => addToCart({ id: deal.id, name: deal.name, price: deal.price, image: deal.image })}
                                        className="bg-[#e11d48] text-white font-extrabold text-xs px-5 py-3 rounded-2xl shadow-md hover:bg-[#be0037] transition-all flex items-center gap-2 active:scale-95"
                                    >
                                        <BagIcon className="w-4 h-4" />
                                        <span>Add Combo</span>
                                    </button>
                                </div>
                            </div>
                        </div>
                    ))}
                </div>
            )}
        </section>
    );
}
