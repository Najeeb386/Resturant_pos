import React, { useState, useMemo } from 'react';
import { Search, Plus, SlidersHorizontal } from 'lucide-react';

export default function MenuSection({
    categories = [],
    addToCart,
    currencySymbol = 'Rs',
    primaryColor = '#e11d48',
}) {
    const [selectedCategory, setSelectedCategory] = useState('all');
    const [searchQuery, setSearchQuery] = useState('');
    const [dietaryFilter, setDietaryFilter] = useState('all');
    const [failedImages, setFailedImages] = useState({});

    // Default authentic Pakistani dishes matching Stitch design for fallback
    const defaultDishes = [
        {
            id: 101,
            name: 'Smoked Dum Mutton Karahi',
            category: 'bbq',
            categoryName: 'BBQ & Grills',
            badges: [
                { text: "Chef's Signature", color: 'bg-[#e11d48] text-white' },
                { text: 'Customizable', color: 'bg-white text-slate-900 shadow-xs' },
            ],
            spicyLevel: '🌶️🌶️',
            desc: 'Slow-cooked tender baby mutton in claypot karahi with fresh julienned ginger, coriander, and charred green chilies.',
            portion: 'Portion: Half',
            price: 2150,
            image: null,
            isCustomizable: true,
            isChefSpecial: true,
            isSpicy: true,
        },
        {
            id: 102,
            name: 'Mughlai Chicken Handi',
            category: 'karahi',
            categoryName: 'Karahi & Handi',
            badges: [{ text: 'Boneless', color: 'bg-[#0b1c30] text-white' }],
            spicyLevel: 'Mild',
            isMildText: true,
            desc: 'Velvety saffron cream gravy cooked with tender boneless thigh cuts and crushed almonds.',
            portion: 'Single / Half',
            price: 1480,
            image: null,
            isCustomizable: false,
            isChefSpecial: true,
        },
    ];

    // Dynamic DB Dishes resolution
    const dbDishes = useMemo(() => {
        if (!categories || categories.length === 0) return defaultDishes;

        const items = [];
        categories.forEach(cat => {
            const catItems = cat.menu_items || cat.menuItems || [];
            catItems.forEach(item => {
                items.push({
                    id: item.id,
                    name: item.name,
                    category: cat.id.toString(),
                    categoryName: cat.name,
                    badges: item.badge ? [{ text: item.badge, color: 'bg-[#e11d48] text-white' }] : (item.is_featured ? [{ text: "Chef's Special", color: 'bg-[#e11d48] text-white' }] : []),
                    spicyLevel: item.spicy_level || (item.is_spicy ? '🌶️' : (item.is_veg ? '🌱' : '')),
                    desc: item.description || `Freshly prepared ${item.name} made to order with authentic spices.`,
                    portion: item.portion || item.unit || 'Standard Portion',
                    price: parseFloat(item.price),
                    image: item.image_url || item.image || null,
                    isCustomizable: !!(item.options && item.options.length > 0),
                    isChefSpecial: !!item.is_featured,
                    isSpicy: !!item.is_spicy,
                    isVeg: !!item.is_veg,
                });
            });
        });

        return items.length > 0 ? items : defaultDishes;
    }, [categories]);

    // Dynamic Category Ribbon resolution
    const categoryRibbon = useMemo(() => {
        if (!categories || categories.length === 0) {
            return [
                { id: 'all', name: 'All Categories', icon: '🍽️', count: defaultDishes.length },
                { id: 'bbq', name: 'BBQ & Grills', icon: '🥩', count: 14 },
                { id: 'karahi', name: 'Karahi & Handi', icon: '🍲', count: 10 },
                { id: 'biryani', name: 'Biryani & Rice', icon: '🍚', count: 8 },
                { id: 'starters', name: 'Starters & Wings', icon: '🍢', count: 12 },
                { id: 'breads', name: 'Breads & Naan', icon: '🫓', count: 6 },
                { id: 'desserts', name: 'Desserts', icon: '🍨', count: 5 },
                { id: 'beverages', name: 'Beverages', icon: '🍹', count: 9 },
            ];
        }

        const icons = ['🍲', '🥩', '🍚', '🍢', '🫓', '🍨', '🍹', '🥗', '🍔', '🍕'];
        
        const dbCats = categories.map((cat, idx) => {
            const catItems = cat.menu_items || cat.menuItems || [];
            return {
                id: cat.id.toString(),
                name: cat.name,
                icon: cat.icon || icons[idx % icons.length],
                count: catItems.length,
            };
        });

        const totalCount = dbCats.reduce((sum, c) => sum + c.count, 0);

        return [
            { id: 'all', name: 'All Categories', icon: '🍽️', count: totalCount },
            ...dbCats,
        ];
    }, [categories]);

    // Filter dishes
    const filteredDishes = useMemo(() => {
        return dbDishes.filter(item => {
            const matchesCat = selectedCategory === 'all' || item.category === selectedCategory;
            const matchesSearch = !searchQuery || item.name.toLowerCase().includes(searchQuery.toLowerCase()) || item.desc.toLowerCase().includes(searchQuery.toLowerCase());
            
            let matchesDietary = true;
            if (dietaryFilter === 'special') matchesDietary = item.isChefSpecial;
            if (dietaryFilter === 'spicy') matchesDietary = item.isSpicy;
            if (dietaryFilter === 'veg') matchesDietary = item.isVeg;

            return matchesCat && matchesSearch && matchesDietary;
        });
    }, [dbDishes, selectedCategory, searchQuery, dietaryFilter]);

    return (
        <section className="space-y-6 pt-4" id="menu-catalog">
            {/* Top Search & Dietary Filter Bar */}
            <div className="bg-white p-4 sm:p-5 rounded-3xl border border-slate-200 shadow-sm flex flex-col md:flex-row items-center justify-between gap-4">
                {/* Search Input Box */}
                <div className="relative w-full md:w-96">
                    <Search className="w-4 h-4 absolute left-3.5 top-3.5 text-slate-400" />
                    <input
                        type="text"
                        placeholder="Search karahi, seekh kebabs, biryani..."
                        value={searchQuery}
                        onChange={e => setSearchQuery(e.target.value)}
                        className="w-full bg-[#eff4ff] border border-[#d3e4fe] rounded-2xl pl-10 pr-4 py-2.5 text-xs text-[#0b1c30] font-medium placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-[#e11d48]"
                    />
                </div>

                {/* Quick Dietary Filter Chips Ribbon */}
                <div className="flex items-center gap-2 overflow-x-auto w-full md:w-auto pb-1 sm:pb-0 scrollbar-none">
                    <button
                        onClick={() => setDietaryFilter('all')}
                        className={`px-4 py-2 rounded-xl text-xs font-bold transition-all whitespace-nowrap ${
                            dietaryFilter === 'all'
                                ? 'bg-[#0b1c30] text-white shadow-xs'
                                : 'bg-[#eff4ff] text-[#0b1c30] border border-[#d3e4fe] hover:bg-[#e5eeff]'
                        }`}
                    >
                        All Items
                    </button>

                    <button
                        onClick={() => setDietaryFilter('special')}
                        className={`px-4 py-2 rounded-xl text-xs font-bold transition-all whitespace-nowrap ${
                            dietaryFilter === 'special'
                                ? 'bg-[#0b1c30] text-white shadow-xs'
                                : 'bg-[#eff4ff] text-[#0b1c30] border border-[#d3e4fe] hover:bg-[#e5eeff]'
                        }`}
                    >
                        ★ Chef's Special
                    </button>

                    <button
                        onClick={() => setDietaryFilter('spicy')}
                        className={`px-4 py-2 rounded-xl text-xs font-bold transition-all whitespace-nowrap ${
                            dietaryFilter === 'spicy'
                                ? 'bg-[#e11d48] text-white shadow-xs'
                                : 'bg-rose-50 text-rose-800 border border-rose-200 hover:bg-rose-100'
                        }`}
                    >
                        🌶️ Spicy Pick
                    </button>

                    <button
                        onClick={() => setDietaryFilter('veg')}
                        className={`px-4 py-2 rounded-xl text-xs font-bold transition-all whitespace-nowrap ${
                            dietaryFilter === 'veg'
                                ? 'bg-emerald-700 text-white shadow-xs'
                                : 'bg-emerald-50 text-emerald-800 border border-emerald-200 hover:bg-emerald-100'
                        }`}
                    >
                        🌱 Vegetarian
                    </button>

                    <button
                        onClick={() => setDietaryFilter('all')}
                        className="px-4 py-2 rounded-xl text-xs font-bold bg-[#eff4ff] text-[#0b1c30] border border-[#d3e4fe] hover:bg-[#e5eeff] whitespace-nowrap"
                    >
                        ✓ In Stock Only
                    </button>
                </div>
            </div>

            {/* Category Scroll Ribbon */}
            <div className="sticky top-20 z-30 bg-white/95 backdrop-blur-md py-2.5 border-y border-slate-100">
                <div className="flex items-center gap-2.5 overflow-x-auto scrollbar-none pb-1">
                    {categoryRibbon.map(cat => (
                        <button
                            key={cat.id}
                            onClick={() => setSelectedCategory(cat.id)}
                            className={`flex items-center gap-2 px-5 py-3 rounded-2xl text-xs font-black shrink-0 transition-all ${
                                selectedCategory === cat.id
                                    ? 'bg-[#e11d48] text-white shadow-md'
                                    : 'bg-white text-[#0b1c30] border border-slate-200 hover:bg-slate-50 shadow-2xs'
                            }`}
                        >
                            <span>{cat.icon}</span>
                            <span>{cat.name}</span>
                            <span className={`px-2 py-0.5 rounded-full text-[10px] font-extrabold ${
                                selectedCategory === cat.id ? 'bg-white/20 text-white' : 'bg-slate-100 text-slate-600'
                            }`}>
                                {cat.count}
                            </span>
                        </button>
                    ))}
                </div>
            </div>

            {/* 4-Column Food Items Grid */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
                {filteredDishes.map(item => (
                    <div
                        key={item.id}
                        className="bg-white rounded-3xl p-4 border border-slate-200 shadow-sm hover:shadow-xl transition-all flex flex-col justify-between group"
                    >
                        <div className="space-y-3">
                            {/* Image Container with Badges */}
                            <div className="relative w-full h-44 rounded-2xl overflow-hidden bg-slate-100">
                                {item.badges && item.badges.length > 0 && (
                                    <div className="absolute top-2.5 left-2.5 z-10 flex flex-wrap gap-1">
                                        {item.badges.map((b, idx) => (
                                            <span key={idx} className={`px-2.5 py-0.5 rounded-lg font-black text-[10px] uppercase shadow-2xs ${b.color}`}>
                                                {b.text}
                                            </span>
                                        ))}
                                    </div>
                                )}
                                {item.image && !failedImages[item.id] ? (
                                    <img
                                        src={item.image}
                                        alt={item.name}
                                        className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500"
                                        onError={() => setFailedImages(prev => ({ ...prev, [item.id]: true }))}
                                    />
                                ) : (
                                    <div className="w-full h-full bg-[#eff4ff] border border-[#d3e4fe] flex flex-col items-center justify-center p-4 text-center select-none">
                                        <div className="w-10 h-10 rounded-2xl bg-white text-[#e11d48] flex items-center justify-center font-bold text-lg shadow-2xs mb-1.5">
                                            📷
                                        </div>
                                        <span className="text-[11px] font-extrabold text-[#0b1c30]">No Image Uploaded</span>
                                        <span className="text-[9px] text-[#565e74]">Product Image Pending</span>
                                    </div>
                                )}
                            </div>

                            {/* Title & Description */}
                            <div className="space-y-1">
                                <div className="flex items-center justify-between">
                                    <h4 className="font-extrabold text-sm text-[#0b1c30] tracking-tight">{item.name}</h4>
                                    {item.isMildText ? (
                                        <span className="text-amber-700 text-xs font-bold">{item.spicyLevel}</span>
                                    ) : (
                                        <span className="text-xs">{item.spicyLevel}</span>
                                    )}
                                </div>
                                <p className="text-xs text-[#565e74] leading-relaxed line-clamp-2">{item.desc}</p>
                            </div>
                        </div>

                        {/* Portion, Price & Action Button */}
                        <div className="flex items-center justify-between pt-3 mt-3 border-t border-slate-100">
                            <div className="flex flex-col">
                                <span className="text-[11px] text-slate-400 font-semibold">{item.portion}</span>
                                <span className="text-sm font-black text-[#0b1c30]">{currencySymbol}. {item.price.toLocaleString()}</span>
                            </div>

                            {item.isCustomizable ? (
                                <button
                                    onClick={() => addToCart(item)}
                                    className="bg-[#e11d48] text-white font-extrabold text-xs px-4 py-2.5 rounded-xl shadow-xs hover:bg-[#be0037] transition-all flex items-center gap-1.5 active:scale-95"
                                >
                                    <SlidersHorizontal className="w-3.5 h-3.5" />
                                    <span>Customize</span>
                                </button>
                            ) : (
                                <button
                                    onClick={() => addToCart(item)}
                                    className="bg-[#eff4ff] text-[#0b1c30] font-extrabold text-xs px-4 py-2.5 rounded-xl border border-[#d3e4fe] hover:bg-[#e5eeff] hover:text-[#e11d48] transition-all flex items-center gap-1.5 active:scale-95"
                                >
                                    <Plus className="w-3.5 h-3.5" />
                                    <span>Add</span>
                                </button>
                            )}
                        </div>
                    </div>
                ))}
            </div>
        </section>
    );
}
