import React from 'react';
import { Search, MapPin, Truck, Phone } from 'lucide-react';

export default function TrackOrderSection({
    restaurant,
    trackSearchInput,
    setTrackSearchInput,
    currencySymbol,
}) {
    return (
        <div className="space-y-8 animate-fadeIn">
            {/* Order Lookup Search Header */}
            <div className="bg-white p-6 rounded-3xl border border-slate-200 shadow-sm flex flex-col md:flex-row items-center justify-between gap-4">
                <div>
                    <span className="text-xs uppercase font-extrabold tracking-widest text-[#e11d48] bg-rose-50 px-3 py-1 rounded-full border border-rose-200">
                        ⚡ Live KDS Track Engine
                    </span>
                    <h2 className="text-2xl font-black text-slate-900 mt-2">Track Order & Kitchen Preparation</h2>
                    <p className="text-xs text-slate-500">Enter your order ticket number or phone to check live status.</p>
                </div>

                <div className="flex items-center gap-2 w-full md:w-auto">
                    <div className="relative flex-1 md:w-72">
                        <Search className="w-4 h-4 absolute left-3.5 top-3 text-slate-400" />
                        <input
                            type="text"
                            placeholder="e.g. DD-84920 or 03001234567"
                            value={trackSearchInput}
                            onChange={e => setTrackSearchInput(e.target.value)}
                            className="w-full border border-slate-300 rounded-xl pl-9 pr-4 py-2 text-xs font-mono font-bold focus:outline-none focus:ring-2 focus:ring-[#e11d48]"
                        />
                    </div>
                    <button
                        onClick={() => {
                            if (trackSearchInput.trim()) {
                                alert(`Searching live status for ticket: ${trackSearchInput}`);
                            }
                        }}
                        className="px-5 py-2 bg-slate-900 hover:bg-slate-800 text-white font-bold text-xs rounded-xl shadow-sm transition-all"
                    >
                        Lookup
                    </button>
                </div>
            </div>

            {/* Operational Meta Strip */}
            <div className="bg-slate-900 text-white p-4 rounded-2xl shadow-md flex flex-wrap items-center justify-between gap-3 text-xs">
                <div className="flex flex-wrap items-center gap-3">
                    <span className="inline-flex items-center gap-1.5 bg-[#e11d48] text-white px-3 py-1 rounded-full font-extrabold uppercase text-[10px]">
                        <span className="w-2 h-2 rounded-full bg-white animate-ping"></span>
                        Live Cloud Ticket
                    </span>
                    <span className="font-mono font-extrabold text-sm">Order #{trackSearchInput || 'DD-84920'}</span>
                    <span className="text-slate-400">•</span>
                    <span className="text-slate-300">Placed at 8:12 PM</span>
                    <span className="text-slate-400">•</span>
                    <span className="text-rose-400 font-bold flex items-center gap-1">
                        <MapPin className="w-3.5 h-3.5" /> {restaurant.name} (Gulberg III)
                    </span>
                </div>

                <div className="flex items-center gap-2">
                    <span className="bg-slate-800 text-slate-300 px-3 py-1 rounded-lg text-[11px] font-mono">
                        Synced to DineDesk KDS v4.2
                    </span>
                </div>
            </div>

            {/* Main Live Status Banner */}
            <div className="relative overflow-hidden rounded-3xl bg-gradient-to-r from-slate-900 via-slate-800 to-rose-950 text-white shadow-xl p-8 border border-slate-700">
                <div className="relative z-10 flex flex-col lg:flex-row lg:items-center justify-between gap-6">
                    <div className="space-y-3 max-w-2xl">
                        <div className="flex items-center gap-2">
                            <span className="w-3 h-3 rounded-full bg-emerald-500 animate-pulse"></span>
                            <span className="text-xs uppercase font-extrabold text-emerald-400 tracking-wider">Kitchen Display Active</span>
                        </div>
                        <h3 className="text-2xl sm:text-4xl font-black">Order Confirmed & Fired to Kitchen!</h3>
                        <p className="text-xs sm:text-sm opacity-90 leading-relaxed">
                            Chef Asim is personally orchestrating your slow-simmered karahi. Your items are locked on the kitchen line with priority dispatch.
                        </p>
                    </div>

                    <div className="bg-white/10 backdrop-blur-md p-5 rounded-2xl border border-white/10 flex items-center gap-4 shrink-0">
                        <div className="w-12 h-12 rounded-xl bg-[#e11d48] text-white flex items-center justify-center font-bold text-xl shadow-md">
                            ⏱️
                        </div>
                        <div>
                            <span className="text-[10px] uppercase tracking-wider text-slate-300 block font-bold">Estimated Arrival</span>
                            <span className="text-2xl font-black">8:45 PM</span>
                            <span className="text-xs text-rose-300 font-bold block">In approx. 28 mins</span>
                        </div>
                    </div>
                </div>

                {/* 5-Stage Timeline Stepper */}
                <div className="mt-8 pt-6 border-t border-white/10">
                    <div className="grid grid-cols-1 sm:grid-cols-5 gap-3">
                        {[
                            { step: 'Step 1', title: 'Order Placed', desc: 'Cloud POS (8:12 PM)', done: true },
                            { step: 'Step 2', title: 'KOT Fired', desc: 'BBQ & Handi (8:13 PM)', done: true },
                            { step: 'Step 3', title: 'Chef Cooking', desc: 'Active Hot Pans', done: true, current: true },
                            { step: 'Step 4', title: 'Rider Dispatch', desc: 'Rider Tariq Assigned', done: false },
                            { step: 'Step 5', title: 'Delivered', desc: 'Gulberg III Block C', done: false },
                        ].map((st, i) => (
                            <div
                                key={i}
                                className={`p-3.5 rounded-2xl border transition-all ${
                                    st.current
                                        ? 'bg-[#e11d48] border-rose-400 text-white shadow-lg'
                                        : st.done
                                        ? 'bg-white/10 border-white/15 text-white'
                                        : 'bg-white/5 border-white/5 text-slate-400'
                                }`}
                            >
                                <div className="flex items-center gap-1.5 mb-1">
                                    <span className={`w-5 h-5 rounded-full flex items-center justify-center text-[10px] font-bold ${
                                        st.done ? 'bg-emerald-500 text-white' : 'bg-slate-700 text-slate-300'
                                    }`}>
                                        {st.done ? '✓' : i + 1}
                                    </span>
                                    <span className="text-[10px] font-extrabold uppercase opacity-80">{st.step}</span>
                                </div>
                                <h4 className="font-extrabold text-xs">{st.title}</h4>
                                <p className="text-[11px] opacity-75">{st.desc}</p>
                            </div>
                        ))}
                    </div>
                </div>
            </div>

            {/* Dual Column Details Section */}
            <div className="grid grid-cols-1 lg:grid-cols-12 gap-8">
                {/* Left: Map & Courier Rider Info */}
                <div className="lg:col-span-7 space-y-6">
                    <div className="bg-white p-6 rounded-3xl border border-slate-200 shadow-sm space-y-4">
                        <div className="flex items-center justify-between">
                            <h4 className="font-extrabold text-base text-slate-900 flex items-center gap-2">
                                <span>Transit Route & Rider Info</span>
                                <span className="text-[10px] font-mono bg-emerald-100 text-emerald-800 px-2 py-0.5 rounded-full">GPS Active: 2s ago</span>
                            </h4>
                        </div>

                        <div className="relative rounded-2xl overflow-hidden border border-slate-200 h-48 bg-slate-100">
                            <img
                                src="https://maps.googleapis.com/maps/api/staticmap?center=Gulberg+3+Lahore&zoom=14&size=600x300&sensor=false&key=mock"
                                alt="Delivery Map"
                                className="w-full h-full object-cover opacity-80"
                                onError={(e) => { e.target.style.display = 'none'; }}
                            />
                            <div className="absolute inset-0 bg-slate-900/10 flex items-center justify-center">
                                <div className="bg-white/90 backdrop-blur-md px-4 py-2 rounded-xl text-xs font-bold text-slate-900 shadow-md flex items-center gap-2">
                                    <Truck className="w-4 h-4 text-[#e11d48]" /> Rider 1.4 km away from your address
                                </div>
                            </div>
                        </div>

                        {/* Rider Details Card */}
                        <div className="p-4 rounded-2xl bg-slate-50 border border-slate-200 flex items-center justify-between">
                            <div className="flex items-center gap-3">
                                <div className="w-12 h-12 rounded-full bg-slate-900 text-white font-extrabold flex items-center justify-center text-base">
                                    TM
                                </div>
                                <div>
                                    <h5 className="font-extrabold text-sm text-slate-900">Tariq Mahmood</h5>
                                    <p className="text-xs text-slate-500">DineDesk Express Rider • Insulated Bag (68°C)</p>
                                </div>
                            </div>

                            <a
                                href="tel:03009876543"
                                className="px-4 py-2 bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-bold rounded-xl transition-all flex items-center gap-1.5 shadow-sm"
                            >
                                <Phone className="w-3.5 h-3.5" /> Call Rider
                            </a>
                        </div>
                    </div>

                    {/* Kitchen KDS Audit Log */}
                    <div className="bg-white p-6 rounded-3xl border border-slate-200 shadow-sm space-y-3">
                        <h4 className="font-extrabold text-sm text-slate-900">KDS Audit & Firing Log</h4>
                        <div className="space-y-2 text-xs font-mono">
                            <div className="p-2.5 rounded-xl bg-slate-50 border border-slate-100 flex justify-between">
                                <span className="text-slate-600">8:12:04 PM — Order Received from Web Storefront</span>
                                <span className="text-emerald-600 font-bold">STATUS: OK</span>
                            </div>
                            <div className="p-2.5 rounded-xl bg-slate-50 border border-slate-100 flex justify-between">
                                <span className="text-slate-600">8:13:10 PM — KOT #14 Auto-Printed to BBQ Station</span>
                                <span className="text-emerald-600 font-bold">STATUS: FIRED</span>
                            </div>
                            <div className="p-2.5 rounded-xl bg-slate-50 border border-slate-100 flex justify-between">
                                <span className="text-slate-600">8:14:22 PM — Chef Asim marked prep in-progress</span>
                                <span className="text-rose-600 font-bold">STATUS: COOKING</span>
                            </div>
                        </div>
                    </div>
                </div>

                {/* Right: Itemized Summary & WhatsApp Link */}
                <div className="lg:col-span-5 bg-white p-6 rounded-3xl border border-slate-200 shadow-sm space-y-5">
                    <div className="border-b border-slate-100 pb-3">
                        <h4 className="font-extrabold text-base text-slate-900">Itemized Receipt</h4>
                        <p className="text-xs text-slate-500">Subtotal & Delivery breakdown for order</p>
                    </div>

                    <div className="space-y-3 text-xs">
                        <div className="flex justify-between items-center pb-2 border-b border-slate-100">
                            <div>
                                <span className="font-bold text-slate-900">1x Special Chicken Karahi (Full)</span>
                                <span className="text-[11px] text-slate-400 block">Single Karahi • Mild Spicy</span>
                            </div>
                            <span className="font-extrabold text-slate-900">{currencySymbol} 1,850.00</span>
                        </div>

                        <div className="flex justify-between items-center pb-2 border-b border-slate-100">
                            <div>
                                <span className="font-bold text-slate-900">4x Roghani Naan</span>
                                <span className="text-[11px] text-slate-400 block">Fresh Tandoor</span>
                            </div>
                            <span className="font-extrabold text-slate-900">{currencySymbol} 400.00</span>
                        </div>

                        <div className="flex justify-between items-center pb-2 border-b border-slate-100">
                            <div>
                                <span className="font-bold text-slate-900">1x Zafrani Kheer</span>
                                <span className="text-[11px] text-slate-400 block">Chilled Clay Bowl</span>
                            </div>
                            <span className="font-extrabold text-slate-900">{currencySymbol} 350.00</span>
                        </div>
                    </div>

                    <div className="bg-slate-50 p-4 rounded-2xl border border-slate-200 space-y-2 text-xs">
                        <div className="flex justify-between text-slate-600">
                            <span>Subtotal</span>
                            <span className="font-bold text-slate-900">{currencySymbol} 2,600.00</span>
                        </div>
                        <div className="flex justify-between text-slate-600">
                            <span>Tax (16% Sales Tax)</span>
                            <span>{currencySymbol} 416.00</span>
                        </div>
                        <div className="flex justify-between text-slate-600">
                            <span>Delivery Fee</span>
                            <span>{currencySymbol} 150.00</span>
                        </div>
                        <div className="flex justify-between text-emerald-600 font-bold">
                            <span>Promo DINE20 Discount</span>
                            <span>-{currencySymbol} 520.00</span>
                        </div>
                        <div className="flex justify-between pt-2 border-t border-slate-200 font-black text-sm text-slate-900">
                            <span>Total Amount</span>
                            <span>{currencySymbol} 2,646.00</span>
                        </div>
                    </div>

                    <a
                        href={`https://wa.me/923001234567?text=Hi%20${encodeURIComponent(restaurant.name)},%20I%20am%20tracking%20Order%20%23${trackSearchInput || 'DD-84920'}`}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="w-full py-3 bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-xs rounded-xl shadow-md transition-all flex items-center justify-center gap-2"
                    >
                        💬 Get Live Status on WhatsApp
                    </a>
                </div>
            </div>
        </div>
    );
}
