import React, { useState, useMemo } from 'react';
import { Head } from '@inertiajs/react';
import { 
    ShoppingBag, Phone, MapPin, Clock, Search, Plus, Minus, X, Truck, 
    ShoppingBag as BagIcon, CheckCircle2, ChevronRight, Tag, Info, AlertCircle, ArrowLeft, Star, ShieldCheck, Utensils, Building2, Wallet, Upload
} from 'lucide-react';
import StoreHero from '@/Components/WebStore/StoreHero';
import DealsSection from '@/Components/WebStore/DealsSection';
import MenuSection from '@/Components/WebStore/MenuSection';

export default function WebStoreFront({ restaurant, website, sliders = [], banners = [], offers = [], categories = [] }) {
    const [activePage, setActivePage] = useState('home');
    const [selectedCategory, setSelectedCategory] = useState('all');
    const [searchQuery, setSearchQuery] = useState('');
    const [trackSearchInput, setTrackSearchInput] = useState('');
    const [orderType, setOrderType] = useState(website.delivery_enabled ? 'delivery' : 'takeaway');
    const [cart, setCart] = useState([]);
    const [isCartOpen, setIsCartOpen] = useState(false);
    const [isCheckoutOpen, setIsCheckoutOpen] = useState(false);
    const [paymentMethod, setPaymentMethod] = useState('cod');
    const [promoCodeInput, setPromoCodeInput] = useState('');
    const [appliedDiscount, setAppliedDiscount] = useState(0);
    const [promoSuccessMsg, setPromoSuccessMsg] = useState('');
    const [checkoutForm, setCheckoutForm] = useState({
        customer_name: '',
        customer_phone: '',
        delivery_address: '',
        notes: '',
        transaction_reference: '',
        payment_proof_file: null,
    });
    const [placingOrder, setPlacingOrder] = useState(false);
    const [placedOrderResult, setPlacedOrderResult] = useState(null);
    const [errorMessage, setErrorMessage] = useState(null);

    const currencySymbol = restaurant.currency_symbol || 'Rs';
    const primaryColor = website.primary_color || '#f97316';
    const templateId = website?.template_id || 'modern';

    const isCodOrCashName = (methodName) => {
        if (!methodName) return false;
        const name = String(methodName).trim().toLowerCase();
        return name === 'cod' || name === 'cash' || name.includes('cash on delivery') || name.includes('cash on pickup');
    };

    // Parse enabled payment methods for this restaurant web storefront
    const availablePaymentMethods = useMemo(() => {
        const webDetails = restaurant?.web_payment_details;
        const rawPosMethods = restaurant?.payment_methods;

        let posList = [];
        if (typeof rawPosMethods === 'string') {
            posList = rawPosMethods.split(',').map(m => m.trim()).filter(Boolean);
        } else if (Array.isArray(rawPosMethods)) {
            posList = rawPosMethods.map(m => String(m).trim()).filter(Boolean);
        }

        if (webDetails && typeof webDetails === 'object' && Object.keys(webDetails).length > 0) {
            const enabledOnWeb = [];
            for (const [mName, mConfig] of Object.entries(webDetails)) {
                if (mConfig && mConfig.enabled_web) {
                    const isCod = isCodOrCashName(mName);
                    enabledOnWeb.push({
                        id: mName,
                        name: mName,
                        label: isCod ? '💵 ' + mName : '🏦 ' + mName,
                        desc: isCod ? 'Pay cash on delivery/pickup' : (mConfig.bank_name || 'Bank / Wallet Pay'),
                        is_cod: isCod,
                        bank_name: mConfig.bank_name || '',
                        account_number: mConfig.account_number || '',
                        account_holder: mConfig.account_holder || '',
                    });
                }
            }
            if (enabledOnWeb.length > 0) {
                return enabledOnWeb;
            }
        }

        // Default fallback if web_payment_details not explicitly configured yet
        if (posList.length === 0) posList = ['COD', 'Card'];
        return posList.map(mName => {
            const isCod = isCodOrCashName(mName);
            return {
                id: mName,
                name: mName,
                label: isCod ? '💵 ' + mName : '💳 ' + mName,
                desc: isCod ? 'Pay cash to rider' : 'Digital / Bank Pay',
                is_cod: isCod,
                bank_name: '',
                account_number: '',
                account_holder: '',
            };
        });
    }, [restaurant?.web_payment_details, restaurant?.payment_methods]);

    // Auto-select valid payment method from available set
    React.useEffect(() => {
        if (availablePaymentMethods.length > 0 && !availablePaymentMethods.some(m => m.id === paymentMethod)) {
            setPaymentMethod(availablePaymentMethods[0].id);
        }
    }, [availablePaymentMethods, paymentMethod]);

    // Theme Config based on selected website template
    const theme = useMemo(() => {
        switch (templateId) {
            case 'minimal':
                return {
                    wrapper: 'min-h-screen bg-[#FAF9F5] text-[#292524] font-sans selection:bg-amber-700 selection:text-white flex flex-col justify-between',
                    header: 'bg-[#FAF9F5]/90 border-b border-stone-300 backdrop-blur-md sticky top-0 z-40',
                    headerTitle: 'text-stone-900 font-serif font-extrabold',
                    hero: 'bg-stone-900 text-stone-100 rounded-2xl p-8 sm:p-12 shadow-md border border-stone-800',
                    card: 'bg-white rounded-2xl p-5 border border-stone-200 shadow-2xs hover:border-amber-700/50 transition-all flex flex-col justify-between group',
                    cardTitle: 'text-stone-900 font-serif font-bold text-base',
                    cardPrice: 'text-amber-800 font-bold text-sm',
                    pillActive: 'bg-stone-900 text-white shadow-xs',
                    pillInactive: 'bg-white text-stone-600 border border-stone-200 hover:bg-stone-100',
                    badge: 'bg-stone-800 text-amber-400 font-serif border border-stone-700',
                    cartDrawer: 'bg-[#FAF9F5] text-stone-900',
                    searchBg: 'bg-white border-stone-300 text-stone-800 focus:ring-amber-700',
                    subText: 'text-stone-500',
                    footerBg: 'bg-[#FAF9F5] border-t border-stone-300 text-stone-500',
                };
            case 'dark_luxury':
                return {
                    wrapper: 'min-h-screen bg-[#0B0F19] text-[#F1F5F9] font-sans selection:bg-orange-500 selection:text-white flex flex-col justify-between',
                    header: 'bg-[#0B0F19]/90 border-b border-slate-800/80 backdrop-blur-md sticky top-0 z-40',
                    headerTitle: 'text-white font-extrabold',
                    hero: 'bg-gradient-to-r from-slate-950 via-slate-900 to-amber-950/40 border border-amber-500/20 text-white rounded-3xl p-8 sm:p-12 shadow-[0_0_30px_rgba(0,0,0,0.8)]',
                    card: 'bg-slate-900/80 backdrop-blur-md rounded-3xl p-5 border border-slate-800 shadow-lg hover:border-orange-500/50 transition-all flex flex-col justify-between group hover:shadow-[0_0_25px_rgba(249,115,22,0.15)]',
                    cardTitle: 'text-white font-extrabold text-base',
                    cardPrice: 'text-orange-400 font-black text-sm',
                    pillActive: 'bg-orange-500 text-white shadow-[0_0_15px_rgba(249,115,22,0.4)]',
                    pillInactive: 'bg-slate-900 text-slate-400 border border-slate-800 hover:text-white',
                    badge: 'bg-orange-500/20 text-orange-400 border border-orange-500/30',
                    cartDrawer: 'bg-slate-950 text-white border-l border-slate-800',
                    searchBg: 'bg-slate-900 border-slate-800 text-white focus:ring-orange-500',
                    subText: 'text-slate-400',
                    footerBg: 'bg-[#080B12] border-t border-slate-800 text-slate-400',
                };
            case 'express':
                return {
                    wrapper: 'min-h-screen bg-[#F1F5F9] text-[#0F172A] font-sans selection:bg-orange-600 selection:text-white flex flex-col justify-between',
                    header: 'bg-slate-900 border-b-2 border-orange-500 text-white sticky top-0 z-40',
                    headerTitle: 'text-white font-black uppercase tracking-wider',
                    hero: 'bg-gradient-to-r from-orange-600 to-amber-500 text-white rounded-2xl p-6 sm:p-10 shadow-lg',
                    card: 'bg-white rounded-2xl p-4 border border-slate-200 shadow-xs hover:border-orange-500 transition-all flex flex-col justify-between group',
                    cardTitle: 'text-slate-900 font-extrabold text-sm uppercase',
                    cardPrice: 'text-orange-600 font-black text-sm',
                    pillActive: 'bg-orange-600 text-white font-black uppercase shadow-xs',
                    pillInactive: 'bg-white text-slate-700 border border-slate-300 font-bold hover:bg-slate-100',
                    badge: 'bg-emerald-600 text-white font-black uppercase',
                    cartDrawer: 'bg-white text-slate-900',
                    searchBg: 'bg-white border-slate-300 text-slate-900 focus:ring-orange-600',
                    subText: 'text-slate-500',
                    footerBg: 'bg-slate-900 border-t border-slate-800 text-slate-400',
                };
            case 'modern':
            default:
                return {
                    wrapper: 'min-h-screen bg-[#f8f9ff] text-[#0b1c30] font-sans selection:bg-[#e11d48] selection:text-white flex flex-col justify-between',
                    header: 'bg-white/95 border-b border-[#e5eeff] backdrop-blur-md shadow-xs sticky top-0 z-40',
                    headerTitle: 'text-[#0b1c30] font-extrabold',
                    hero: 'bg-gradient-to-br from-[#0b1c30] via-[#1e293b] to-[#881337] text-white rounded-3xl p-8 sm:p-12 shadow-xl relative overflow-hidden border border-[#1e293b]',
                    card: 'bg-white rounded-2xl p-5 border border-[#e5eeff] shadow-xs hover:shadow-lg hover:border-[#e11d48]/40 transition-all flex flex-col justify-between group',
                    cardTitle: 'text-[#0b1c30] font-bold text-base',
                    cardPrice: 'text-[#e11d48] font-extrabold text-sm',
                    pillActive: 'bg-[#e11d48] text-white shadow-sm font-bold',
                    pillInactive: 'bg-white text-[#565e74] border border-[#e5eeff] hover:bg-[#eff4ff]',
                    badge: 'bg-[#e11d48] text-white font-bold shadow-xs',
                    cartDrawer: 'bg-white text-[#0b1c30]',
                    searchBg: 'bg-white border-[#e5eeff] text-[#0b1c30] focus:ring-[#e11d48]',
                    subText: 'text-[#565e74]',
                    footerBg: 'bg-[#eff4ff] border-t border-[#e5eeff] text-[#565e74]',
                };
        }
    }, [templateId]);

    // Add item to cart
    const addToCart = (item) => {
        setCart(prev => {
            const existingIndex = prev.findIndex(i => i.id === item.id);
            if (existingIndex > -1) {
                const updated = [...prev];
                updated[existingIndex].quantity += 1;
                return updated;
            }
            return [...prev, {
                id: item.id,
                name: item.name,
                price: parseFloat(item.price),
                quantity: 1,
                image: item.image,
            }];
        });
    };

    // Adjust quantity
    const updateQuantity = (id, delta) => {
        setCart(prev => {
            return prev.map(item => {
                if (item.id === id) {
                    const newQty = item.quantity + delta;
                    return newQty > 0 ? { ...item, quantity: newQty } : null;
                }
                return item;
            }).filter(Boolean);
        });
    };

    // Calculate totals
    const cartSubtotal = useMemo(() => {
        return cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);
    }, [cart]);

    const discountAmount = useMemo(() => {
        return Math.round((cartSubtotal * appliedDiscount) / 100 * 100) / 100;
    }, [cartSubtotal, appliedDiscount]);

    const taxAmount = useMemo(() => {
        const taxable = Math.max(0, cartSubtotal - discountAmount);
        return Math.round((taxable * (restaurant.tax_percentage || 0)) / 100 * 100) / 100;
    }, [cartSubtotal, discountAmount, restaurant.tax_percentage]);

    const deliveryFee = orderType === 'delivery' ? (website.delivery_fee || 0) : 0;
    const grandTotal = Math.max(0, cartSubtotal - discountAmount + taxAmount + deliveryFee);

    const handleApplyPromo = (e) => {
        e.preventDefault();
        setPromoSuccessMsg('');
        setErrorMessage('');

        const code = promoCodeInput.trim().toUpperCase();
        if (!code) return;

        if (code === 'DINE20' || code === 'WELCOME20') {
            setAppliedDiscount(20);
            setPromoSuccessMsg('Promo Code DINE20 applied! 20% discount added.');
        } else if (code === 'FLAT10') {
            setAppliedDiscount(10);
            setPromoSuccessMsg('Promo Code FLAT10 applied! 10% discount added.');
        } else {
            setErrorMessage('Invalid Promo Code. Try "DINE20" for 20% off!');
        }
    };

    // Filter menu items
    const filteredCategories = useMemo(() => {
        return categories.map(cat => {
            const items = (cat.menu_items || []).filter(item => {
                const matchesCat = selectedCategory === 'all' || cat.id.toString() === selectedCategory.toString();
                const matchesSearch = !searchQuery || item.name.toLowerCase().includes(searchQuery.toLowerCase()) || (item.description && item.description.toLowerCase().includes(searchQuery.toLowerCase()));
                return matchesCat && matchesSearch;
            });
            return { ...cat, filteredItems: items };
        }).filter(cat => cat.filteredItems.length > 0);
    }, [categories, selectedCategory, searchQuery]);

    // Handle Order Submission
    const handleCheckoutSubmit = async (e) => {
        e.preventDefault();
        setErrorMessage(null);

        if (cart.length === 0) {
            setErrorMessage('Your cart is empty.');
            return;
        }

        if (website.min_order_amount > 0 && cartSubtotal < website.min_order_amount) {
            setErrorMessage(`Minimum order amount is ${currencySymbol} ${website.min_order_amount.toFixed(2)}`);
            return;
        }

        setPlacingOrder(true);

        try {
            const formData = new FormData();
            formData.append('order_type', orderType);
            formData.append('customer_name', checkoutForm.customer_name);
            formData.append('customer_phone', checkoutForm.customer_phone);
            formData.append('delivery_address', checkoutForm.delivery_address || '');
            formData.append('payment_method', paymentMethod || 'cod');
            formData.append('transaction_reference', checkoutForm.transaction_reference || '');
            formData.append('notes', checkoutForm.notes || '');

            if (checkoutForm.payment_proof_file) {
                formData.append('payment_proof', checkoutForm.payment_proof_file);
            }

            cart.forEach((item, idx) => {
                formData.append(`items[${idx}][menu_item_id]`, item.id);
                formData.append(`items[${idx}][quantity]`, item.quantity);
                formData.append(`items[${idx}][unit_price]`, item.price);
            });

            const csrfMeta = document.querySelector('meta[name="csrf-token"]')?.getAttribute('content');
            if (csrfMeta) {
                formData.append('_token', csrfMeta);
            }

            const headers = {
                'Accept': 'application/json',
            };
            if (csrfMeta) {
                headers['X-CSRF-TOKEN'] = csrfMeta;
            }

            const response = await fetch(`/api/v1/store/${website.subdomain_slug}/orders`, {
                method: 'POST',
                headers: headers,
                body: formData,
            });

            const data = await response.json();

            if (!response.ok || !data.success) {
                throw new Error(data.message || 'Failed to place order.');
            }

            setPlacedOrderResult(data.order);
            setCart([]);
            setIsCheckoutOpen(false);
            setIsCartOpen(false);
        } catch (err) {
            setErrorMessage(err.message || 'An error occurred while placing your order.');
        } finally {
            setPlacingOrder(false);
        }
    };

    return (
        <div className={theme.wrapper}>
            <Head title={`${restaurant.name} - Online Menu & Ordering`} />

            {/* TOP HEADER */}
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
                                {checkoutForm.delivery_address || restaurant.address || 'Main Boulevard, Gulb...'}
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
                                onClick={() => {
                                    setActivePage(nav.id);
                                    if (nav.id === 'menu' || nav.id === 'deals') {
                                        const el = document.getElementById(nav.id === 'menu' ? 'menu-catalog' : 'deals-section');
                                        if (el) el.scrollIntoView({ behavior: 'smooth' });
                                    }
                                }}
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
                                {cart.reduce((s, i) => s + i.quantity, 0)} items • {currencySymbol}. {grandTotal > 0 ? grandTotal.toFixed(0) : '2,850'}
                            </span>
                        </button>
                    </div>
                </div>
            </header>

            {/* ORDER CONFIRMATION SCREEN */}
            {placedOrderResult ? (
                <main className="grow py-12 px-4 max-w-3xl mx-auto w-full">
                    <div className="bg-white rounded-3xl p-8 shadow-xl border border-slate-200 text-center space-y-6">
                        <div className="w-16 h-16 bg-emerald-100 text-emerald-600 rounded-full flex items-center justify-center mx-auto shadow-sm">
                            <CheckCircle2 className="w-10 h-10" />
                        </div>
                        <div>
                            <span className="text-xs uppercase font-extrabold tracking-widest text-emerald-700 bg-emerald-100 px-3.5 py-1.5 rounded-full border border-emerald-200">
                                Order Placed Successfully! 🎉
                            </span>
                            <h2 className="text-3xl font-extrabold text-slate-900 mt-3">
                                Ticket #{placedOrderResult.order_number}
                            </h2>
                            <p className="text-xs text-slate-500 mt-1">Thank you, <strong>{placedOrderResult.customer_name}</strong>! Your order has been transmitted directly to {restaurant.name}'s kitchen display system.</p>
                        </div>

                        {/* 5-Stage Visual Order Stepper */}
                        <div className="bg-slate-50 p-6 rounded-2xl border border-slate-200 text-left space-y-4">
                            <h4 className="text-xs uppercase tracking-wider font-extrabold text-slate-700">Live Kitchen & Delivery Status</h4>
                            <div className="grid grid-cols-5 gap-2 text-center text-[10px] font-bold">
                                {[
                                    { label: 'Order Placed', active: true, icon: '📋' },
                                    { label: 'KOT Dispatched', active: true, icon: '🖨️' },
                                    { label: 'Chef Cooking', active: true, icon: '👨‍🍳' },
                                    { label: 'Rider Dispatched', active: false, icon: '🛵' },
                                    { label: 'Delivered', active: false, icon: '✅' },
                                ].map((step, idx) => (
                                    <div key={idx} className="flex flex-col items-center gap-1.5">
                                        <div className={`w-8 h-8 rounded-full flex items-center justify-center text-sm ${
                                            step.active ? 'bg-orange-500 text-white shadow-xs' : 'bg-slate-200 text-slate-400'
                                        }`}>
                                            {step.icon}
                                        </div>
                                        <span className={step.active ? 'text-slate-900 font-black' : 'text-slate-400'}>{step.label}</span>
                                    </div>
                                ))}
                            </div>
                        </div>

                        {/* Summary Details */}
                        <div className="bg-slate-50 p-5 rounded-2xl border border-slate-200 text-left text-xs space-y-2.5">
                            <div className="flex justify-between font-bold text-slate-800 pb-2 border-b border-slate-200">
                                <span>Fulfillment Type:</span>
                                <span className="uppercase text-orange-600 font-extrabold">{placedOrderResult.order_type}</span>
                            </div>
                            <div className="flex justify-between text-slate-600">
                                <span>Customer Phone:</span>
                                <span className="font-semibold text-slate-800">{placedOrderResult.customer_phone}</span>
                            </div>
                            {placedOrderResult.delivery_address && (
                                <div className="flex justify-between text-slate-600">
                                    <span>Delivery Address:</span>
                                    <span className="font-semibold text-slate-800 text-right max-w-xs">{placedOrderResult.delivery_address}</span>
                                </div>
                            )}
                            <div className="flex justify-between text-slate-600 pt-2 border-t border-slate-200">
                                <span>Total Payable:</span>
                                <span className="font-extrabold text-slate-900 text-sm">{currencySymbol} {placedOrderResult.total.toFixed(2)}</span>
                            </div>
                        </div>

                        <div className="flex flex-col sm:flex-row items-center justify-center gap-3 pt-2">
                            <a
                                href={`https://wa.me/${placedOrderResult.customer_phone.replace(/\D/g, '')}?text=Hi%20${encodeURIComponent(restaurant.name)},%20I%20am%20checking%20status%20for%20Order%20%23${placedOrderResult.order_number}`}
                                target="_blank"
                                rel="noopener noreferrer"
                                className="w-full sm:w-auto px-6 py-3 bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-xs rounded-xl shadow-md transition-all inline-flex items-center justify-center gap-2"
                            >
                                💬 Get Live WhatsApp Status Updates
                            </a>
                            <button
                                onClick={() => setPlacedOrderResult(null)}
                                className="w-full sm:w-auto px-6 py-3 bg-slate-900 hover:bg-slate-800 text-white font-bold text-xs rounded-xl shadow-md transition-all inline-flex items-center justify-center gap-1.5"
                            >
                                <ArrowLeft className="w-4 h-4" /> Back to Store Menu
                            </button>
                        </div>
                    </div>
                </main>
            ) : (
                <main className="grow max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 w-full space-y-8">
                    {/* PAGE 1: TRACK ORDER PAGE */}
                    {activePage === 'track' && (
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
                    )}

                    {/* PAGE 2: DEALS & OFFERS PAGE */}
                    {activePage === 'deals' && (
                        <div className="space-y-8 animate-fadeIn" id="deals-section">
                            <DealsSection
                                offers={offers}
                                currencySymbol={currencySymbol}
                                addToCart={addToCart}
                            />
                        </div>
                    )}

                    {/* PAGE 3: MENU CATALOG PAGE */}
                    {activePage === 'menu' && (
                        <div className="space-y-8 animate-fadeIn" id="menu-catalog">
                            <MenuSection
                                categories={categories}
                                addToCart={addToCart}
                                currencySymbol={currencySymbol}
                            />
                        </div>
                    )}

                    {/* PAGE 4: HOME PAGE (DEFAULT) */}
                    {activePage === 'home' && (
                        <div className="space-y-8 animate-fadeIn">
                            {/* CULINARY HERO SECTION */}
                            <StoreHero
                                website={website}
                                restaurant={restaurant}
                                currencySymbol={currencySymbol}
                                onOrderDeliveryClick={() => {
                                    setOrderType('delivery');
                                    const el = document.getElementById('menu-catalog');
                                    if (el) el.scrollIntoView({ behavior: 'smooth' });
                                }}
                                onTakeawayClick={() => {
                                    setOrderType('takeaway');
                                    const el = document.getElementById('menu-catalog');
                                    if (el) el.scrollIntoView({ behavior: 'smooth' });
                                }}
                            />

                            {/* DEALS & FLASH OFFERS SECTION */}
                            <DealsSection
                                offers={offers}
                                currencySymbol={currencySymbol}
                                addToCart={addToCart}
                            />

                            {/* INTERACTIVE MENU CATALOG SECTION */}
                            <MenuSection
                                categories={categories}
                                addToCart={addToCart}
                                currencySymbol={currencySymbol}
                            />

                            {/* HERITAGE STORY & BRANCH LOCATION SECTION */}
                            <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 pt-8 border-t border-slate-200/60">
                                {/* Left Column: Story & DineDesk KDS Auto-Sync */}
                                <div className="lg:col-span-7 space-y-6">
                                    <div className="space-y-2">
                                        <span className="text-xs uppercase tracking-widest font-extrabold text-[#e11d48]">ABOUT {restaurant.name.toUpperCase()}</span>
                                        <h3 className="text-2xl sm:text-3xl font-black text-slate-900 tracking-tight">Freshly Prepared Culinary Experience</h3>
                                        <p className="text-xs sm:text-sm text-slate-600 leading-relaxed max-w-xl">
                                            {website.about_us || `Welcome to ${restaurant.name}! We prepare authentic recipes made with fresh, high-quality ingredients, prepared daily in our live kitchen for instant delivery and pickup.`}
                                        </p>
                                    </div>

                                    {/* DineDesk KDS Integration Card */}
                                    <div className="p-4 rounded-2xl bg-rose-50/70 border border-rose-200 flex items-start gap-3">
                                        <div className="p-2 bg-rose-600 text-white rounded-xl shrink-0">
                                            <Clock className="w-5 h-5" />
                                        </div>
                                        <div className="space-y-1">
                                            <h4 className="font-extrabold text-xs text-rose-950 flex items-center gap-2">
                                                <span>DineDesk Live KDS Auto-Sync</span>
                                                <span className="w-2 h-2 rounded-full bg-rose-600 animate-pulse"></span>
                                            </h4>
                                            <p className="text-[11px] text-rose-800/90 leading-relaxed">
                                                Every online order placed through this web portal prints automatically to our kitchen line KDS and billing terminal within 2.4 seconds, guaranteeing faster pickup and zero missed orders.
                                            </p>
                                        </div>
                                    </div>

                                    {/* 3 Quality Badges */}
                                    <div className="grid grid-cols-3 gap-3 pt-2">
                                        <div className="p-3 bg-white border border-slate-200 rounded-xl text-center space-y-1 shadow-2xs">
                                            <span className="text-base">🥩</span>
                                            <h5 className="font-bold text-[11px] text-slate-900">100% Halal</h5>
                                            <p className="text-[10px] text-slate-500">Daily Fresh Meat</p>
                                        </div>
                                        <div className="p-3 bg-white border border-slate-200 rounded-xl text-center space-y-1 shadow-2xs">
                                            <span className="text-base">🏅</span>
                                            <h5 className="font-bold text-[11px] text-slate-900">HACCP Hygiene</h5>
                                            <p className="text-[10px] text-slate-500">Food Safety Grade A</p>
                                        </div>
                                        <div className="p-3 bg-white border border-slate-200 rounded-xl text-center space-y-1 shadow-2xs">
                                            <span className="text-base">🛍️</span>
                                            <h5 className="font-bold text-[11px] text-slate-900">Insulated Bags</h5>
                                            <p className="text-[10px] text-slate-500">Piping Hot Delivery</p>
                                        </div>
                                    </div>
                                </div>

                                {/* Right Column: Branch Location & Operating Hours */}
                                <div className="lg:col-span-5 bg-white p-6 rounded-3xl border border-slate-200 shadow-sm space-y-5">
                                    <div className="flex items-center justify-between">
                                        <div>
                                            <h4 className="font-extrabold text-base text-slate-900">Branch Location</h4>
                                            <p className="text-xs text-slate-500">{restaurant.address || 'Main Boulevard, Gulberg III, Lahore'}</p>
                                        </div>
                                        <span className="text-[10px] font-extrabold bg-blue-100 text-blue-800 px-2.5 py-1 rounded-full">
                                            Dine-in & Drive-thru
                                        </span>
                                    </div>

                                    {/* Map Box */}
                                    <div className="relative rounded-2xl overflow-hidden border border-slate-200 bg-slate-100 h-36 flex items-center justify-center">
                                        <img
                                            src="https://maps.googleapis.com/maps/api/staticmap?center=Lahore,Pakistan&zoom=14&size=600x300&sensor=false&key=mock"
                                            alt="Branch Map Location"
                                            className="w-full h-full object-cover opacity-80"
                                            onError={(e) => {
                                                e.target.style.display = 'none';
                                            }}
                                        />
                                        <div className="absolute inset-0 bg-slate-900/10 flex items-center justify-center">
                                            <a
                                                href={`https://maps.google.com/?q=${encodeURIComponent(restaurant.address || 'Lahore')}`}
                                                target="_blank"
                                                rel="noopener noreferrer"
                                                className="px-4 py-2 bg-white text-slate-900 font-bold text-xs rounded-xl shadow-md hover:bg-slate-50 transition-all flex items-center gap-1.5"
                                            >
                                                <MapPin className="w-4 h-4 text-[#e11d48]" /> Get Driving Directions
                                            </a>
                                        </div>
                                    </div>

                                    {/* Hours & Contact */}
                                    <div className="space-y-2 text-xs border-t border-slate-100 pt-3">
                                        <div className="flex justify-between font-bold text-slate-800">
                                            <span>OPERATING HOURS</span>
                                            <span className="text-slate-500 font-normal">{website.business_hours || '12:00 PM - 12:30 AM'}</span>
                                        </div>
                                        {website.phone && (
                                            <div className="flex items-center justify-between pt-2 border-t border-slate-100">
                                                <div>
                                                    <span className="text-[11px] text-slate-400 block">Direct Kitchen Phone</span>
                                                    <span className="font-mono font-bold text-slate-900">{website.phone}</span>
                                                </div>
                                                <a
                                                    href={`tel:${website.phone}`}
                                                    className="px-3.5 py-1.5 bg-slate-100 hover:bg-slate-200 text-slate-800 font-bold text-xs rounded-xl transition-all flex items-center gap-1"
                                                >
                                                    <Phone className="w-3.5 h-3.5" /> Call Store
                                                </a>
                                            </div>
                                        )}
                                    </div>
                                </div>
                            </div>
                        </div>
                    )}
                </main>
            )}

            {/* SLIDE-OVER CART DRAWER */}
            {isCartOpen && (
                <div className="fixed inset-0 z-50 bg-slate-950/60 backdrop-blur-xs flex justify-end">
                    <div className="bg-white w-full max-w-md h-full shadow-2xl flex flex-col justify-between">
                        {/* Cart Header */}
                        <div className="p-6 border-b border-slate-200 flex items-center justify-between bg-slate-50">
                            <div className="flex items-center gap-2">
                                <BagIcon className="w-5 h-5 text-orange-600" />
                                <h3 className="font-bold text-base text-slate-900">Your Shopping Cart</h3>
                            </div>
                            <button onClick={() => setIsCartOpen(false)} className="p-1 rounded-lg text-slate-400 hover:text-slate-600">
                                <X className="w-5 h-5" />
                            </button>
                        </div>

                        {/* Order Type Toggle */}
                        <div className="p-4 bg-slate-100 border-b border-slate-200">
                            <div className="grid grid-cols-2 gap-2 bg-white p-1 rounded-xl border border-slate-200">
                                <button
                                    onClick={() => setOrderType('delivery')}
                                    disabled={!website.delivery_enabled}
                                    className={`py-2 rounded-lg text-xs font-bold transition-all ${
                                        orderType === 'delivery' ? 'bg-slate-900 text-white shadow-xs' : 'text-slate-600'
                                    } ${!website.delivery_enabled && 'opacity-40 cursor-not-allowed'}`}
                                >
                                    🚚 Delivery
                                </button>
                                <button
                                    onClick={() => setOrderType('takeaway')}
                                    disabled={!website.pickup_enabled}
                                    className={`py-2 rounded-lg text-xs font-bold transition-all ${
                                        orderType === 'takeaway' ? 'bg-slate-900 text-white shadow-xs' : 'text-slate-600'
                                    } ${!website.pickup_enabled && 'opacity-40 cursor-not-allowed'}`}
                                >
                                    🛍️ Pickup
                                </button>
                            </div>
                        </div>

                        {/* Cart Items List */}
                        <div className="grow overflow-y-auto p-6 space-y-4">
                            {cart.map(item => (
                                <div key={item.id} className="flex items-center justify-between gap-3 pb-3 border-b border-slate-100">
                                    <div>
                                        <h4 className="font-bold text-xs text-slate-900">{item.name}</h4>
                                        <span className="text-xs text-slate-500 font-semibold">{currencySymbol} {item.price.toFixed(2)}</span>
                                    </div>

                                    <div className="flex items-center gap-2">
                                        <button
                                            onClick={() => updateQuantity(item.id, -1)}
                                            className="w-7 h-7 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700 flex items-center justify-center font-bold text-xs"
                                        >
                                            <Minus className="w-3 h-3" />
                                        </button>
                                        <span className="font-bold text-xs w-4 text-center">{item.quantity}</span>
                                        <button
                                            onClick={() => updateQuantity(item.id, 1)}
                                            className="w-7 h-7 rounded-lg bg-slate-100 hover:bg-slate-200 text-slate-700 flex items-center justify-center font-bold text-xs"
                                        >
                                            <Plus className="w-3 h-3" />
                                        </button>
                                    </div>
                                </div>
                            ))}

                            {cart.length === 0 && (
                                <div className="text-center py-16 text-slate-400 space-y-2">
                                    <ShoppingBag className="w-12 h-12 mx-auto text-slate-300" />
                                    <p className="text-xs font-bold text-slate-600">Your cart is empty</p>
                                    <p className="text-[11px] text-slate-400">Add delicious items from the menu to get started.</p>
                                </div>
                            )}
                        </div>

                        {/* Cart Summary & Checkout Button */}
                        {cart.length > 0 && (
                            <div className="p-6 border-t border-slate-200 bg-slate-50 space-y-3">
                                <div className="space-y-1.5 text-xs text-slate-600">
                                    <div className="flex justify-between">
                                        <span>Subtotal</span>
                                        <span className="font-bold text-slate-900">{currencySymbol} {cartSubtotal.toFixed(2)}</span>
                                    </div>
                                    {appliedDiscount > 0 && (
                                        <div className="flex justify-between text-emerald-600 font-bold">
                                            <span>Promo Discount ({appliedDiscount}%)</span>
                                            <span>-{currencySymbol} {discountAmount.toFixed(2)}</span>
                                        </div>
                                    )}
                                    <div className="flex justify-between">
                                        <span>Tax ({restaurant.tax_percentage || 0}%)</span>
                                        <span>{currencySymbol} {taxAmount.toFixed(2)}</span>
                                    </div>
                                    {orderType === 'delivery' && (
                                        <div className="flex justify-between">
                                            <span>Delivery Fee</span>
                                            <span>{currencySymbol} {deliveryFee.toFixed(2)}</span>
                                        </div>
                                    )}
                                    <div className="flex justify-between pt-2 border-t border-slate-200 font-extrabold text-slate-900 text-sm">
                                        <span>Grand Total</span>
                                        <span>{currencySymbol} {grandTotal.toFixed(2)}</span>
                                    </div>
                                </div>

                                {/* Promo Code Form */}
                                <form onSubmit={handleApplyPromo} className="pt-2 flex gap-2">
                                    <input
                                        type="text"
                                        placeholder="Promo Code (e.g. DINE20)"
                                        value={promoCodeInput}
                                        onChange={e => setPromoCodeInput(e.target.value)}
                                        className="flex-1 bg-white border border-slate-300 rounded-xl px-3 py-1.5 text-xs font-mono font-bold"
                                    />
                                    <button
                                        type="submit"
                                        className="px-3.5 py-1.5 bg-slate-900 hover:bg-slate-800 text-white font-bold text-xs rounded-xl transition-all"
                                    >
                                        Apply
                                    </button>
                                </form>
                                {promoSuccessMsg && (
                                    <span className="text-[11px] text-emerald-600 font-bold block">{promoSuccessMsg}</span>
                                )}

                                <button
                                    onClick={() => {
                                        setIsCartOpen(false);
                                        setIsCheckoutOpen(true);
                                    }}
                                    style={{ backgroundColor: primaryColor }}
                                    className="w-full py-3 text-white font-bold text-xs rounded-xl shadow-md hover:opacity-90 transition-all flex items-center justify-center gap-1.5 mt-2"
                                >
                                    Proceed to Checkout <ChevronRight className="w-4 h-4" />
                                </button>
                            </div>
                        )}
                    </div>
                </div>
            )}

            {/* CHECKOUT MODAL */}
            {isCheckoutOpen && (
                <div className="fixed inset-0 z-50 bg-slate-950/60 backdrop-blur-xs flex items-center justify-center p-4">
                    <div className="bg-white rounded-3xl max-w-lg w-full p-6 space-y-4 shadow-2xl border border-slate-100 max-h-[90vh] overflow-y-auto">
                        <div className="flex items-center justify-between border-b border-slate-100 pb-3">
                            <h3 className="font-bold text-base text-slate-900">Enter Checkout & Payment Details</h3>
                            <button onClick={() => setIsCheckoutOpen(false)} className="text-slate-400 hover:text-slate-600">✕</button>
                        </div>

                        {errorMessage && (
                            <div className="bg-rose-50 border border-rose-200 text-rose-800 p-3 rounded-xl text-xs font-semibold flex items-center gap-2">
                                <AlertCircle className="w-4 h-4 shrink-0 text-rose-600" />
                                <span>{errorMessage}</span>
                            </div>
                        )}

                        <form onSubmit={handleCheckoutSubmit} className="space-y-4">
                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Your Full Name <span className="text-red-500">*</span></label>
                                <input
                                    type="text"
                                    value={checkoutForm.customer_name}
                                    onChange={e => setCheckoutForm({ ...checkoutForm, customer_name: e.target.value })}
                                    className="w-full border border-slate-300 rounded-xl px-3 py-2 text-xs"
                                    placeholder="e.g. Ali Ahmed"
                                    required
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Phone Number (Pakistani Mobile) <span className="text-red-500">*</span></label>
                                <input
                                    type="text"
                                    value={checkoutForm.customer_phone}
                                    onChange={e => setCheckoutForm({ ...checkoutForm, customer_phone: e.target.value })}
                                    className="w-full border border-slate-300 rounded-xl px-3 py-2 text-xs font-mono font-bold"
                                    placeholder="e.g. 0300 1234567"
                                    required
                                />
                            </div>

                            {orderType === 'delivery' && (
                                <div>
                                    <label className="block text-xs font-bold text-slate-700 mb-1">Delivery Address & Landmark <span className="text-red-500">*</span></label>
                                    <textarea
                                        rows="2"
                                        value={checkoutForm.delivery_address}
                                        onChange={e => setCheckoutForm({ ...checkoutForm, delivery_address: e.target.value })}
                                        className="w-full border border-slate-300 rounded-xl p-3 text-xs"
                                        placeholder="House #, Street, Block, Area..."
                                        required={orderType === 'delivery'}
                                    />
                                </div>
                            )}

                            {/* Payment Method Selector */}
                            <div className="space-y-2">
                                <label className="block text-xs font-bold text-slate-700">Select Payment Method</label>
                                <div className="grid grid-cols-2 sm:grid-cols-3 gap-2">
                                    {availablePaymentMethods.map(pm => (
                                        <button
                                            key={pm.id}
                                            type="button"
                                            onClick={() => setPaymentMethod(pm.id)}
                                            className={`p-2.5 rounded-xl border text-left transition-all ${
                                                paymentMethod === pm.id 
                                                    ? 'border-orange-500 bg-orange-50/60 ring-1 ring-orange-500/20' 
                                                    : 'border-slate-200 bg-white hover:bg-slate-50'
                                            }`}
                                        >
                                            <span className="block font-bold text-xs text-slate-900">{pm.label}</span>
                                            <span className="text-[10px] text-slate-400 block">{pm.desc}</span>
                                        </button>
                                    ))}
                                </div>
                            </div>

                            {/* Digital Payment Details & Proof Upload */}
                            {(() => {
                                const selectedPM = availablePaymentMethods.find(m => m.id === paymentMethod);
                                if (!selectedPM || selectedPM.is_cod) return null;

                                return (
                                    <div className="bg-blue-50/70 p-4 rounded-2xl border border-blue-200 space-y-3">
                                        <div className="flex items-center gap-2 text-blue-900 font-bold text-xs">
                                            <Building2 className="w-4 h-4 text-blue-600" />
                                            <span>Bank & Account Transfer Details</span>
                                        </div>

                                        <div className="bg-white p-3 rounded-xl border border-blue-100 space-y-1.5 text-xs">
                                            <div className="flex justify-between text-slate-700">
                                                <span className="text-slate-500 font-medium">Bank / Provider:</span>
                                                <span className="font-extrabold text-slate-900">{selectedPM.bank_name || selectedPM.name}</span>
                                            </div>
                                            <div className="flex justify-between text-slate-700">
                                                <span className="text-slate-500 font-medium">Account Number / IBAN:</span>
                                                <span className="font-mono font-extrabold text-blue-700">{selectedPM.account_number || 'N/A'}</span>
                                            </div>
                                            <div className="flex justify-between text-slate-700">
                                                <span className="text-slate-500 font-medium">Account Title / Holder:</span>
                                                <span className="font-bold text-slate-900">{selectedPM.account_holder || restaurant.name}</span>
                                            </div>
                                        </div>

                                        <div className="space-y-2 pt-1">
                                            <div>
                                                <label className="block text-xs font-bold text-slate-800 mb-1 flex items-center justify-between">
                                                    <span>Upload Payment Proof (Screenshot / Receipt)</span>
                                                    <span className="text-[10px] text-rose-500 font-semibold">* Required</span>
                                                </label>
                                                <input
                                                    type="file"
                                                    accept="image/*"
                                                    onChange={e => setCheckoutForm({ ...checkoutForm, payment_proof_file: e.target.files[0] })}
                                                    className="w-full text-xs text-slate-600 file:mr-3 file:py-1.5 file:px-3 file:rounded-xl file:border-0 file:text-xs file:font-bold file:bg-blue-600 file:text-white hover:file:bg-blue-700 cursor-pointer"
                                                    required={!checkoutForm.transaction_reference}
                                                />
                                            </div>

                                            <div>
                                                <label className="block text-[11px] font-semibold text-slate-700 mb-1">
                                                    Transaction Reference # / Txn ID
                                                </label>
                                                <input
                                                    type="text"
                                                    value={checkoutForm.transaction_reference || ''}
                                                    onChange={e => setCheckoutForm({ ...checkoutForm, transaction_reference: e.target.value })}
                                                    className="w-full border border-slate-300 rounded-xl px-3 py-2 text-xs font-mono font-bold bg-white"
                                                    placeholder="e.g. TRX-98765432 or 20261004123"
                                                />
                                            </div>
                                        </div>
                                    </div>
                                );
                            })()}

                            <div>
                                <label className="block text-xs font-bold text-slate-700 mb-1">Special Order Notes (Optional)</label>
                                <input
                                    type="text"
                                    value={checkoutForm.notes}
                                    onChange={e => setCheckoutForm({ ...checkoutForm, notes: e.target.value })}
                                    className="w-full border border-slate-300 rounded-xl px-3 py-2 text-xs"
                                    placeholder="e.g. Extra spicy, separate sauce..."
                                />
                            </div>

                            <div className="bg-slate-50 p-3 rounded-xl border border-slate-200 text-xs space-y-1">
                                <div className="flex justify-between font-extrabold text-slate-900">
                                    <span>Total Payable ({orderType.toUpperCase()}):</span>
                                    <span>{currencySymbol} {grandTotal.toFixed(2)}</span>
                                </div>
                                <span className="text-[10px] text-slate-400 block">Payment Method: <strong className="text-orange-600 uppercase">{paymentMethod}</strong></span>
                            </div>

                            <div className="pt-2 flex justify-end gap-2">
                                <button
                                    type="button"
                                    onClick={() => setIsCheckoutOpen(false)}
                                    className="px-4 py-2 text-xs font-bold text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl"
                                >
                                    Cancel
                                </button>
                                <button
                                    type="submit"
                                    disabled={placingOrder}
                                    style={{ backgroundColor: primaryColor }}
                                    className="px-6 py-2.5 text-xs font-bold text-white rounded-xl shadow-md hover:opacity-90 disabled:opacity-50"
                                >
                                    {placingOrder ? 'Submitting Order...' : 'Confirm & Place Order'}
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            )}

            {/* FOOTER */}
            <footer className={`py-8 mt-12 text-center text-xs ${theme.footerBg}`}>
                <div className="max-w-7xl mx-auto px-4 space-y-2">
                    <p className="font-bold opacity-90">© {new Date().getFullYear()} {restaurant.name}. Powered by DineDesk POS Platform.</p>
                    <p className="text-[11px] opacity-70">All prices subject to store taxes. Online ordering powered by DineDesk SaaS Engine.</p>
                </div>
            </footer>
        </div>
    );
}
