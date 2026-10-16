import React, { useRef, useState } from 'react';
import AdminLayout from '../../Layouts/AdminLayout';
import { Card, CardContent } from '../../Components/ui/Card';
import { Button } from '../../Components/ui/Button';
import { useForm, usePage } from '@inertiajs/react';
import { Store, CreditCard, Lock, UtensilsCrossed, Settings, Save, Upload, Loader2, Plus, X, Palette, Layers, Clock, Eye, EyeOff, KeyRound, Receipt, ShieldCheck, Globe, Building2, Wallet } from 'lucide-react';

export default function Profile({ restaurant, categories = [] }) {
    const fileInputRef = useRef(null);
    const { flash } = usePage().props;
    const [newMethodName, setNewMethodName] = useState('');

    const initialKotSettings = restaurant.kot_settings || {
        enabled: false,
        stations: [
            { id: 'kot_1', name: 'KOT 1 - Fast Food', is_all: true, category_ids: [] },
            { id: 'kot_2', name: 'KOT 2 - BBQ Kitchen', is_all: false, category_ids: [] }
        ]
    };

    const { data, setData, post, processing, errors, progress } = useForm({
        name: restaurant.name || '',
        phone: restaurant.phone || '',
        address: restaurant.address || '',
        email: restaurant.email || '',
        gst_number: restaurant.gst_number || '',
        currency: restaurant.currency || 'USD',
        currency_symbol: restaurant.currency_symbol || '$',
        tax_percentage: restaurant.tax_percentage || 10,
        primary_color: restaurant.primary_color || '#f97316',
        receipt_header: restaurant.receipt_header || '',
        receipt_footer: restaurant.receipt_footer || '',
        kitchen_bypass: Boolean(restaurant.kitchen_bypass),
        payment_methods: restaurant.payment_methods || 'Cash,Card',
        web_payment_details: restaurant.web_payment_details || {},
        kot_settings: initialKotSettings,
        opening_time: restaurant.opening_time || '11:00',
        closing_time: restaurant.closing_time || '04:00',
        opening_cash: restaurant.opening_cash || 0,
        logo: null,
        _method: 'post',
    });

    const passForm = useForm({
        current_password: '',
        password: '',
        password_confirmation: '',
    });

    const [showCurrentPass, setShowCurrentPass] = useState(false);
    const [showNewPass, setShowNewPass] = useState(false);
    const [showConfirmPass, setShowConfirmPass] = useState(false);

    const handlePasswordSubmit = (e) => {
        e.preventDefault();
        passForm.post('/settings/password', {
            preserveScroll: true,
            onSuccess: () => {
                passForm.reset();
            }
        });
    };

    const methodsList = data.payment_methods 
        ? data.payment_methods.split(',').map(m => m.trim()).filter(Boolean)
        : ['Cash', 'Card'];

    const handleAddPaymentMethod = (e) => {
        e.preventDefault();
        if (!newMethodName.trim()) return;
        const trimmed = newMethodName.trim();
        if (methodsList.includes(trimmed)) {
            setNewMethodName('');
            return;
        }
        const updated = [...methodsList, trimmed].join(',');
        setData('payment_methods', updated);
        setNewMethodName('');
    };

    const handleRemovePaymentMethod = (methodToRemove) => {
        if (methodsList.length <= 1) {
            alert("At least one payment method is required.");
            return;
        }
        const updated = methodsList.filter(m => m !== methodToRemove).join(',');
        setData('payment_methods', updated);
    };

    const isCodOrCash = (methodName) => {
        if (!methodName) return false;
        const name = methodName.trim().toLowerCase();
        return name === 'cod' || name === 'cash' || name.includes('cash on delivery') || name.includes('cash on pickup');
    };

    const handleToggleWebPayment = (method, enabled) => {
        const current = data.web_payment_details || {};
        const methodData = current[method] || {};
        setData('web_payment_details', {
            ...current,
            [method]: {
                ...methodData,
                enabled_web: enabled
            }
        });
    };

    const handleWebPaymentDetailChange = (method, field, val) => {
        const current = data.web_payment_details || {};
        const methodData = current[method] || { enabled_web: true };
        setData('web_payment_details', {
            ...current,
            [method]: {
                ...methodData,
                [field]: val
            }
        });
    };

    // KOT Station Routing Helpers
    const handleToggleKotSettings = (enabled) => {
        setData('kot_settings', {
            ...data.kot_settings,
            enabled: enabled,
        });
    };

    const handleAddKotStation = () => {
        const nextNum = (data.kot_settings.stations || []).length + 1;
        const newStation = {
            id: `kot_${Date.now()}`,
            name: `KOT ${nextNum} - Kitchen Station`,
            is_all: false,
            category_ids: []
        };
        setData('kot_settings', {
            ...data.kot_settings,
            stations: [...(data.kot_settings.stations || []), newStation]
        });
    };

    const handleUpdateKotStation = (index, field, value) => {
        const updatedStations = [...(data.kot_settings.stations || [])];
        updatedStations[index] = {
            ...updatedStations[index],
            [field]: value
        };
        setData('kot_settings', {
            ...data.kot_settings,
            stations: updatedStations
        });
    };

    const handleToggleStationCategory = (index, categoryId) => {
        const updatedStations = [...(data.kot_settings.stations || [])];
        const currentCatIds = updatedStations[index].category_ids || [];
        const isSelected = currentCatIds.includes(categoryId);

        let newCatIds = [];
        if (isSelected) {
            newCatIds = currentCatIds.filter(id => id !== categoryId);
        } else {
            newCatIds = [...currentCatIds, categoryId];
        }

        updatedStations[index] = {
            ...updatedStations[index],
            category_ids: newCatIds
        };
        setData('kot_settings', {
            ...data.kot_settings,
            stations: updatedStations
        });
    };

    const handleRemoveKotStation = (index) => {
        const updatedStations = (data.kot_settings.stations || []).filter((_, i) => i !== index);
        setData('kot_settings', {
            ...data.kot_settings,
            stations: updatedStations
        });
    };

    const handleSubmit = (e) => {
        e.preventDefault();
        post('/settings/profile', {
            preserveScroll: true,
            onSuccess: () => {
                if (fileInputRef.current) {
                    fileInputRef.current.value = '';
                }
                setData('logo', null);
            }
        });
    };

    return (
        <AdminLayout>
            <div className="max-w-4xl mx-auto space-y-6 pb-12">
                <div className="mb-2">
                    <h1 className="text-2xl font-bold text-gray-900 mb-1">System Settings</h1>
                    <p className="text-gray-500">Configure store profile, financial options, security, kitchen workflow, and store operating hours.</p>
                </div>

                {flash?.message && (
                    <div className="p-4 bg-emerald-50 text-emerald-700 rounded-xl border border-emerald-200 font-medium flex items-center gap-2">
                        <ShieldCheck className="w-5 h-5 text-emerald-600" />
                        {flash.message}
                    </div>
                )}

                <form onSubmit={handleSubmit} className="space-y-6">
                    {/* CARD 1: RESTAURANT SETTINGS */}
                    <Card className="shadow-xs border-gray-200">
                        <CardContent className="p-6">
                            <div className="flex items-center gap-3 border-b border-gray-100 pb-4 mb-6">
                                <div className="p-2.5 bg-orange-50 rounded-xl">
                                    <Store className="w-6 h-6 text-orange-600" />
                                </div>
                                <div>
                                    <h2 className="text-lg font-bold text-gray-900">1. Restaurant Settings</h2>
                                    <p className="text-xs text-gray-500">Basic business details, branding logo, and customer receipt messages.</p>
                                </div>
                            </div>

                            <div className="space-y-6">
                                {/* Logo Upload */}
                                <div className="flex flex-col sm:flex-row gap-6 items-start sm:items-center bg-gray-50/60 p-4 rounded-2xl border border-gray-100">
                                    <div className="w-24 h-24 rounded-2xl border-2 border-dashed border-gray-300 flex items-center justify-center bg-white overflow-hidden relative group">
                                        {data.logo ? (
                                            <img src={URL.createObjectURL(data.logo)} alt="Preview" className="w-full h-full object-cover" />
                                        ) : restaurant.logo ? (
                                            <img src={`/storage/${restaurant.logo}`} alt="Logo" className="w-full h-full object-cover" />
                                        ) : (
                                            <span className="text-gray-400 font-medium text-xs">Logo</span>
                                        )}
                                        <div 
                                            className="absolute inset-0 bg-black/50 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity cursor-pointer"
                                            onClick={() => fileInputRef.current?.click()}
                                        >
                                            <Upload className="w-6 h-6 text-white" />
                                        </div>
                                    </div>
                                    <div>
                                        <h3 className="font-semibold text-gray-900 mb-1 text-sm">Restaurant Logo</h3>
                                        <p className="text-xs text-gray-500 mb-3">Upload a square image (PNG, JPG) up to 2MB.</p>
                                        <input 
                                            type="file" 
                                            ref={fileInputRef}
                                            className="hidden" 
                                            accept="image/*"
                                            onChange={e => setData('logo', e.target.files[0])}
                                        />
                                        <Button type="button" variant="outline" size="sm" onClick={() => fileInputRef.current?.click()}>
                                            Choose File
                                        </Button>
                                        {progress && (
                                            <progress value={progress.percentage} max="100" className="ml-3">
                                                {progress.percentage}%
                                            </progress>
                                        )}
                                        {errors.logo && <p className="text-red-500 text-xs mt-1">{errors.logo}</p>}
                                    </div>
                                </div>

                                {/* Restaurant Info Grid */}
                                <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
                                    <div>
                                        <label className="block text-xs font-semibold text-gray-700 mb-1">Restaurant Name</label>
                                        <input
                                            type="text"
                                            value={data.name}
                                            onChange={e => setData('name', e.target.value)}
                                            className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                            required
                                        />
                                        {errors.name && <p className="text-red-500 text-xs mt-1">{errors.name}</p>}
                                    </div>
                                    <div>
                                        <label className="block text-xs font-semibold text-gray-700 mb-1">Phone Number</label>
                                        <input
                                            type="text"
                                            value={data.phone}
                                            onChange={e => setData('phone', e.target.value)}
                                            className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        />
                                        {errors.phone && <p className="text-red-500 text-xs mt-1">{errors.phone}</p>}
                                    </div>
                                    <div>
                                        <label className="block text-xs font-semibold text-gray-700 mb-1">Email Address</label>
                                        <input
                                            type="email"
                                            value={data.email}
                                            onChange={e => setData('email', e.target.value)}
                                            className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        />
                                        {errors.email && <p className="text-red-500 text-xs mt-1">{errors.email}</p>}
                                    </div>
                                    <div>
                                        <label className="block text-xs font-semibold text-gray-700 mb-1">GST / Tax Number</label>
                                        <input
                                            type="text"
                                            value={data.gst_number}
                                            onChange={e => setData('gst_number', e.target.value)}
                                            className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        />
                                        {errors.gst_number && <p className="text-red-500 text-xs mt-1">{errors.gst_number}</p>}
                                    </div>
                                    <div className="md:col-span-2">
                                        <label className="block text-xs font-semibold text-gray-700 mb-1">Complete Address</label>
                                        <textarea
                                            value={data.address}
                                            onChange={e => setData('address', e.target.value)}
                                            rows="2"
                                            className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                            required
                                        ></textarea>
                                        {errors.address && <p className="text-red-500 text-xs mt-1">{errors.address}</p>}
                                    </div>
                                </div>

                                {/* Receipt Header & Footer */}
                                <div className="pt-4 border-t border-gray-100">
                                    <h4 className="text-xs font-bold text-gray-800 uppercase tracking-wider mb-3 flex items-center gap-1.5">
                                        <Receipt className="w-4 h-4 text-orange-500" /> Receipt Messages
                                    </h4>
                                    <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
                                        <div>
                                            <label className="block text-xs font-semibold text-gray-700 mb-1">Receipt Header Message</label>
                                            <textarea
                                                value={data.receipt_header}
                                                onChange={e => setData('receipt_header', e.target.value)}
                                                rows="2"
                                                placeholder="e.g. Welcome to our Restaurant!"
                                                className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                            ></textarea>
                                            {errors.receipt_header && <p className="text-red-500 text-xs mt-1">{errors.receipt_header}</p>}
                                        </div>
                                        <div>
                                            <label className="block text-xs font-semibold text-gray-700 mb-1">Receipt Footer Message</label>
                                            <textarea
                                                value={data.receipt_footer}
                                                onChange={e => setData('receipt_footer', e.target.value)}
                                                rows="2"
                                                placeholder="e.g. Thank you for dining with us!"
                                                className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                            ></textarea>
                                            {errors.receipt_footer && <p className="text-red-500 text-xs mt-1">{errors.receipt_footer}</p>}
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div className="pt-5 mt-6 border-t border-gray-100 flex justify-end">
                                <Button type="submit" disabled={processing} className="flex items-center gap-2 bg-orange-600 hover:bg-orange-700 text-white">
                                    {processing ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />} 
                                    {processing ? 'Saving...' : 'Save Restaurant Settings'}
                                </Button>
                            </div>
                        </CardContent>
                    </Card>

                    {/* CARD 2: FINANCIAL SETTINGS */}
                    <Card className="shadow-xs border-gray-200">
                        <CardContent className="p-6">
                            <div className="flex items-center gap-3 border-b border-gray-100 pb-4 mb-6">
                                <div className="p-2.5 bg-blue-50 rounded-xl">
                                    <CreditCard className="w-6 h-6 text-blue-600" />
                                </div>
                                <div>
                                    <h2 className="text-lg font-bold text-gray-900">2. Financial Settings</h2>
                                    <p className="text-xs text-gray-500">Configure currency codes, tax rates, and POS payment methods.</p>
                                </div>
                            </div>

                            <div className="space-y-6">
                                <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
                                    <div>
                                        <label className="block text-xs font-semibold text-gray-700 mb-1">Currency Code</label>
                                        <input
                                            type="text"
                                            value={data.currency}
                                            onChange={e => setData('currency', e.target.value)}
                                            placeholder="e.g. USD, PKR, EUR"
                                            className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 outline-none transition-all"
                                        />
                                        {errors.currency && <p className="text-red-500 text-xs mt-1">{errors.currency}</p>}
                                    </div>
                                    <div>
                                        <label className="block text-xs font-semibold text-gray-700 mb-1">Currency Symbol</label>
                                        <input
                                            type="text"
                                            value={data.currency_symbol}
                                            onChange={e => setData('currency_symbol', e.target.value)}
                                            placeholder="e.g. $, Rs, €"
                                            className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 outline-none transition-all"
                                        />
                                        {errors.currency_symbol && <p className="text-red-500 text-xs mt-1">{errors.currency_symbol}</p>}
                                    </div>
                                    <div>
                                        <label className="block text-xs font-semibold text-gray-700 mb-1">Tax Percentage (%)</label>
                                        <input
                                            type="number"
                                            step="0.01"
                                            value={data.tax_percentage}
                                            onChange={e => setData('tax_percentage', e.target.value)}
                                            className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 outline-none transition-all"
                                        />
                                        {errors.tax_percentage && <p className="text-red-500 text-xs mt-1">{errors.tax_percentage}</p>}
                                    </div>
                                </div>

                                {/* Payment Methods Options */}
                                <div className="pt-4 border-t border-gray-100">
                                    <h3 className="font-semibold text-gray-900 text-sm mb-1">POS Checkout Payment Methods</h3>
                                    <p className="text-xs text-gray-500 mb-3">Add or remove custom payment methods available on your terminal checkout screen.</p>

                                    <div className="space-y-4 bg-blue-50/40 p-4 rounded-xl border border-blue-100">
                                        <div className="flex flex-wrap gap-2">
                                            {methodsList.map((method) => (
                                                <span 
                                                    key={method} 
                                                    className="inline-flex items-center gap-1.5 px-3 py-1.5 bg-white border border-blue-200 rounded-xl text-xs font-semibold text-gray-800 shadow-2xs"
                                                >
                                                    {method}
                                                    <button
                                                        type="button"
                                                        onClick={() => handleRemovePaymentMethod(method)}
                                                        className="p-0.5 rounded-full hover:bg-red-50 hover:text-red-600 text-gray-400 transition-colors"
                                                        title="Remove method"
                                                    >
                                                        <X className="w-3.5 h-3.5" />
                                                    </button>
                                                </span>
                                            ))}
                                        </div>

                                        <div className="flex gap-2 items-center">
                                            <input
                                                type="text"
                                                value={newMethodName}
                                                onChange={(e) => setNewMethodName(e.target.value)}
                                                placeholder="Add method (e.g. EasyPaisa, JazzCash, Online)"
                                                className="flex-1 px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 outline-none transition-all bg-white"
                                                onKeyDown={(e) => {
                                                    if (e.key === 'Enter') {
                                                        e.preventDefault();
                                                        handleAddPaymentMethod(e);
                                                    }
                                                }}
                                            />
                                            <Button 
                                                type="button" 
                                                onClick={handleAddPaymentMethod} 
                                                className="px-4 py-2 text-xs font-bold flex items-center gap-1 bg-blue-600 text-white"
                                            >
                                                <Plus className="w-4 h-4" /> Add Method
                                            </Button>
                                        </div>
                                        {errors.payment_methods && <p className="text-red-500 text-xs">{errors.payment_methods}</p>}
                                    </div>
                                </div>

                                {/* Web Storefront Online Payment Channels */}
                                {restaurant.has_website_builder && (
                                    <div className="pt-6 border-t border-gray-100">
                                        <div className="flex items-center gap-2 mb-1">
                                            <Globe className="w-4 h-4 text-blue-600" />
                                            <h3 className="font-semibold text-gray-900 text-sm">Web Storefront Online Payment Channels</h3>
                                            <span className="text-[10px] px-2 py-0.5 bg-blue-100 text-blue-700 font-bold rounded-full uppercase tracking-wider">Subscribed Plan Enabled</span>
                                        </div>
                                        <p className="text-xs text-gray-500 mb-4">
                                            Toggle which payment methods are accepted on your Web Storefront checkout. For digital payment methods, specify bank/account details for customer payment transfers.
                                        </p>

                                        <div className="space-y-4">
                                            {methodsList.map((method) => {
                                                const methodWebDetails = (data.web_payment_details && data.web_payment_details[method]) || {};
                                                const isEnabledOnWeb = Boolean(methodWebDetails.enabled_web);
                                                const isCod = isCodOrCash(method);

                                                return (
                                                    <div key={`web-payment-${method}`} className={`p-4 rounded-xl border transition-all ${isEnabledOnWeb ? 'bg-white border-blue-200 shadow-xs' : 'bg-gray-50/70 border-gray-200 opacity-75'}`}>
                                                        <div className="flex items-center justify-between">
                                                            <div className="flex items-center gap-2.5">
                                                                <div className={`p-2 rounded-lg ${isEnabledOnWeb ? 'bg-blue-50 text-blue-600' : 'bg-gray-200 text-gray-500'}`}>
                                                                    {isCod ? <Wallet className="w-4 h-4" /> : <Building2 className="w-4 h-4" />}
                                                                </div>
                                                                <div>
                                                                    <h4 className="text-sm font-bold text-gray-900">{method}</h4>
                                                                    <span className="text-xs text-gray-500">
                                                                        {isCod ? 'Cash Payment (COD / Cash on Pickup)' : 'Digital / Direct Transfer Payment'}
                                                                    </span>
                                                                </div>
                                                            </div>

                                                            <label className="relative inline-flex items-center cursor-pointer">
                                                                <input
                                                                    type="checkbox"
                                                                    checked={isEnabledOnWeb}
                                                                    onChange={(e) => handleToggleWebPayment(method, e.target.checked)}
                                                                    className="sr-only peer"
                                                                />
                                                                <div className="w-11 h-6 bg-gray-200 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-blue-600"></div>
                                                                <span className="ml-2.5 text-xs font-semibold text-gray-700">
                                                                    {isEnabledOnWeb ? 'Allowed on Web' : 'Disabled on Web'}
                                                                </span>
                                                            </label>
                                                        </div>

                                                        {isEnabledOnWeb && (
                                                            <div className="mt-4 pt-3 border-t border-gray-100">
                                                                {isCod ? (
                                                                    <p className="text-xs text-emerald-600 bg-emerald-50/70 p-2.5 rounded-lg border border-emerald-100 font-medium flex items-center gap-2">
                                                                        ✓ Cash on Delivery (COD) will be listed on Checkout. No bank details needed.
                                                                    </p>
                                                                ) : (
                                                                    <div className="space-y-3 bg-blue-50/30 p-3.5 rounded-xl border border-blue-100">
                                                                        <p className="text-xs font-bold text-blue-900 flex items-center gap-1.5">
                                                                            <Building2 className="w-3.5 h-3.5 text-blue-600" />
                                                                            Bank & Account Transfer Details (Shown to Customers on Checkout)
                                                                        </p>
                                                                        <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
                                                                            <div>
                                                                                <label className="block text-[11px] font-semibold text-gray-700 mb-1">Bank / Wallet Provider Name *</label>
                                                                                <input
                                                                                    type="text"
                                                                                    value={methodWebDetails.bank_name || ''}
                                                                                    onChange={(e) => handleWebPaymentDetailChange(method, 'bank_name', e.target.value)}
                                                                                    placeholder="e.g. Meezan Bank / EasyPaisa"
                                                                                    className="w-full px-3 py-1.5 text-xs border border-gray-200 rounded-lg focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 outline-none bg-white"
                                                                                    required={isEnabledOnWeb}
                                                                                />
                                                                            </div>
                                                                            <div>
                                                                                <label className="block text-[11px] font-semibold text-gray-700 mb-1">Account Number / IBAN *</label>
                                                                                <input
                                                                                    type="text"
                                                                                    value={methodWebDetails.account_number || ''}
                                                                                    onChange={(e) => handleWebPaymentDetailChange(method, 'account_number', e.target.value)}
                                                                                    placeholder="e.g. 03001234567 or PK36MEZN..."
                                                                                    className="w-full px-3 py-1.5 text-xs border border-gray-200 rounded-lg focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 outline-none bg-white"
                                                                                    required={isEnabledOnWeb}
                                                                                />
                                                                            </div>
                                                                            <div>
                                                                                <label className="block text-[11px] font-semibold text-gray-700 mb-1">Account Title / Holder Name *</label>
                                                                                <input
                                                                                    type="text"
                                                                                    value={methodWebDetails.account_holder || ''}
                                                                                    onChange={(e) => handleWebPaymentDetailChange(method, 'account_holder', e.target.value)}
                                                                                    placeholder="e.g. John Doe / Restaurant Name"
                                                                                    className="w-full px-3 py-1.5 text-xs border border-gray-200 rounded-lg focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 outline-none bg-white"
                                                                                    required={isEnabledOnWeb}
                                                                                />
                                                                            </div>
                                                                        </div>
                                                                    </div>
                                                                )}
                                                            </div>
                                                        )}
                                                    </div>
                                                );
                                            })}
                                        </div>
                                    </div>
                                )}
                            </div>

                            <div className="pt-5 mt-6 border-t border-gray-100 flex justify-end">
                                <Button type="submit" disabled={processing} className="flex items-center gap-2 bg-blue-600 hover:bg-blue-700 text-white">
                                    {processing ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />} 
                                    {processing ? 'Saving...' : 'Save Financial Settings'}
                                </Button>
                            </div>
                        </CardContent>
                    </Card>

                    {/* CARD 4: KITCHEN SETTINGS */}
                    <Card className="shadow-xs border-gray-200">
                        <CardContent className="p-6">
                            <div className="flex items-center gap-3 border-b border-gray-100 pb-4 mb-6">
                                <div className="p-2.5 bg-amber-50 rounded-xl">
                                    <UtensilsCrossed className="w-6 h-6 text-amber-600" />
                                </div>
                                <div>
                                    <h2 className="text-lg font-bold text-gray-900">4. Kitchen Settings</h2>
                                    <p className="text-xs text-gray-500">Kitchen Display System (KDS) bypass and KOT kitchen station routing.</p>
                                </div>
                            </div>

                            <div className="space-y-6">
                                {/* Kitchen Bypass Option */}
                                <div className="bg-orange-50/70 border border-orange-200/60 p-4 rounded-xl">
                                    <label className="flex items-start gap-3 cursor-pointer">
                                        <div className="flex items-center h-5 mt-0.5">
                                            <input
                                                type="checkbox"
                                                checked={data.kitchen_bypass}
                                                onChange={e => setData('kitchen_bypass', e.target.checked)}
                                                className="w-4 h-4 text-orange-600 border-gray-300 rounded focus:ring-orange-500"
                                            />
                                        </div>
                                        <div>
                                            <span className="block text-sm font-bold text-orange-950">Bypass Kitchen Display Module</span>
                                            <span className="block text-xs text-orange-800 mt-1">If enabled, cashiers can mark order status directly from POS/Orders screen without needing a separate kitchen display monitor.</span>
                                        </div>
                                    </label>
                                </div>

                                {/* KOT Kitchen Station Routing */}
                                <div className="pt-4 border-t border-gray-100">
                                    <div className="flex items-center justify-between mb-3">
                                        <div>
                                            <h3 className="font-semibold text-gray-900 text-sm flex items-center gap-2">
                                                <Layers className="w-4 h-4 text-amber-600" />
                                                KOT Kitchen Station Routing (Split KOTs)
                                            </h3>
                                            <p className="text-xs text-gray-500 mt-0.5">
                                                Route items into separate KOT tickets (e.g. Fast Food Kitchen, BBQ Kitchen, Bar) based on food categories.
                                            </p>
                                        </div>
                                        <Button
                                            type="button"
                                            variant="outline"
                                            onClick={() => handleToggleKotSettings(!data.kot_settings?.enabled)}
                                            className={`text-xs font-bold px-3 py-1.5 rounded-xl border transition-all ${
                                                data.kot_settings?.enabled 
                                                    ? 'bg-emerald-50 text-emerald-700 border-emerald-300' 
                                                    : 'bg-gray-50 text-gray-600 border-gray-200'
                                            }`}
                                        >
                                            {data.kot_settings?.enabled ? '✓ Split KOT Active' : 'Enable Split KOTs'}
                                        </Button>
                                    </div>

                                    {data.kot_settings?.enabled && (
                                        <div className="space-y-4 bg-amber-50/40 p-4 rounded-2xl border border-amber-200/60 mt-3">
                                            <div className="flex items-center justify-between">
                                                <span className="text-xs font-extrabold text-amber-900 uppercase tracking-wider">
                                                    Configured KOT Tickets / Kitchen Stations ({(data.kot_settings.stations || []).length})
                                                </span>
                                                <button
                                                    type="button"
                                                    onClick={handleAddKotStation}
                                                    className="px-3 py-1.5 bg-amber-500 hover:bg-amber-600 text-white rounded-xl text-xs font-bold flex items-center gap-1.5 shadow-2xs transition-colors"
                                                >
                                                    <Plus className="w-3.5 h-3.5" /> Add KOT Station
                                                </button>
                                            </div>

                                            {(data.kot_settings.stations || []).map((station, sIdx) => (
                                                <div key={station.id || sIdx} className="bg-white p-4 rounded-xl border border-amber-200 shadow-2xs space-y-3">
                                                    <div className="flex items-center justify-between gap-3">
                                                        <input
                                                            type="text"
                                                            value={station.name}
                                                            onChange={e => handleUpdateKotStation(sIdx, 'name', e.target.value)}
                                                            placeholder="Station Name (e.g. KOT 1 - Fast Food)"
                                                            className="flex-1 px-3 py-1.5 text-xs font-bold border border-gray-200 rounded-lg outline-none focus:ring-2 focus:ring-amber-500/20"
                                                            required
                                                        />
                                                        {(data.kot_settings.stations || []).length > 1 && (
                                                            <button
                                                                type="button"
                                                                onClick={() => handleRemoveKotStation(sIdx)}
                                                                className="text-red-500 hover:text-red-700 p-1 rounded-lg hover:bg-red-50"
                                                                title="Delete KOT station"
                                                            >
                                                                <X className="w-4 h-4" />
                                                            </button>
                                                        )}
                                                    </div>

                                                    <div>
                                                        <div className="flex items-center justify-between mb-2">
                                                            <label className="text-xs font-semibold text-gray-700">Assigned Food Categories for this KOT:</label>
                                                            <label className="inline-flex items-center gap-1.5 text-xs text-amber-900 font-bold cursor-pointer">
                                                                <input
                                                                    type="checkbox"
                                                                    checked={Boolean(station.is_all)}
                                                                    onChange={e => handleUpdateKotStation(sIdx, 'is_all', e.target.checked)}
                                                                    className="w-3.5 h-3.5 text-amber-600 rounded border-gray-300"
                                                                />
                                                                All Categories
                                                            </label>
                                                        </div>

                                                        {!station.is_all && (
                                                            <div className="grid grid-cols-2 sm:grid-cols-3 gap-2 pt-1 bg-gray-50/80 p-3 rounded-lg border border-gray-100 max-h-40 overflow-y-auto">
                                                                {categories.map(cat => {
                                                                    const isChecked = (station.category_ids || []).includes(cat.id);
                                                                    return (
                                                                        <label key={cat.id} className="flex items-center gap-2 text-xs font-medium text-gray-800 cursor-pointer select-none">
                                                                            <input
                                                                                type="checkbox"
                                                                                checked={isChecked}
                                                                                onChange={() => handleToggleStationCategory(sIdx, cat.id)}
                                                                                className="w-3.5 h-3.5 text-amber-600 rounded border-gray-300"
                                                                            />
                                                                            <span className="truncate">{cat.name}</span>
                                                                        </label>
                                                                    );
                                                                })}

                                                                {categories.length === 0 && (
                                                                    <span className="text-[11px] text-gray-400 col-span-3">No categories found for this restaurant.</span>
                                                                )}
                                                            </div>
                                                        )}
                                                    </div>
                                                </div>
                                            ))}
                                        </div>
                                    )}
                                </div>
                            </div>

                            <div className="pt-5 mt-6 border-t border-gray-100 flex justify-end">
                                <Button type="submit" disabled={processing} className="flex items-center gap-2 bg-amber-600 hover:bg-amber-700 text-white">
                                    {processing ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />} 
                                    {processing ? 'Saving...' : 'Save Kitchen Settings'}
                                </Button>
                            </div>
                        </CardContent>
                    </Card>

                    {/* CARD 5: OPERATIONAL SETTINGS */}
                    <Card className="shadow-xs border-gray-200">
                        <CardContent className="p-6">
                            <div className="flex items-center gap-3 border-b border-gray-100 pb-4 mb-6">
                                <div className="p-2.5 bg-teal-50 rounded-xl">
                                    <Clock className="w-6 h-6 text-teal-600" />
                                </div>
                                <div>
                                    <h2 className="text-lg font-bold text-gray-900">5. Operational & Branding Settings</h2>
                                    <p className="text-xs text-gray-500">Store shift hours, cash drawer defaults, and QR menu color theme.</p>
                                </div>
                            </div>

                            <div className="space-y-6">
                                {/* Shift Cutoff Times */}
                                <div>
                                    <h3 className="font-semibold text-gray-900 text-sm mb-1">Operating Hours & Daily Shift Cutoff</h3>
                                    <p className="text-xs text-gray-500 mb-3">
                                        For late-night operating stores (e.g. 11:00 AM to 04:00 AM), sales after 12:00 AM midnight belong to the current operational shift date.
                                    </p>

                                    <div className="grid grid-cols-1 md:grid-cols-3 gap-5 bg-teal-50/40 p-4 rounded-xl border border-teal-100">
                                        <div>
                                            <label className="block text-xs font-semibold text-gray-700 mb-1">Opening Time (24h or AM/PM)</label>
                                            <input
                                                type="text"
                                                value={data.opening_time}
                                                onChange={e => setData('opening_time', e.target.value)}
                                                placeholder="e.g. 16:00 or 4:00 PM"
                                                className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500/20 focus:border-teal-500 outline-none transition-all bg-white"
                                            />
                                            <span className="text-[10px] text-gray-400 mt-1 block">e.g. 16:00 or 4:00 PM</span>
                                            {errors.opening_time && <p className="text-red-500 text-xs mt-1">{errors.opening_time}</p>}
                                        </div>
                                        <div>
                                            <label className="block text-xs font-semibold text-gray-700 mb-1">Closing / Shift Cutoff Time</label>
                                            <input
                                                type="text"
                                                value={data.closing_time}
                                                onChange={e => setData('closing_time', e.target.value)}
                                                placeholder="e.g. 03:00 or 3:00 AM"
                                                className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500/20 focus:border-teal-500 outline-none transition-all bg-white"
                                            />
                                            <span className="text-[10px] text-gray-400 mt-1 block">e.g. 03:00 or 3:00 AM</span>
                                            {errors.closing_time && <p className="text-red-500 text-xs mt-1">{errors.closing_time}</p>}
                                        </div>
                                        <div>
                                            <label className="block text-xs font-semibold text-gray-700 mb-1">Default Cash Float (Drawer)</label>
                                            <input
                                                type="number"
                                                step="0.01"
                                                value={data.opening_cash}
                                                onChange={e => setData('opening_cash', e.target.value)}
                                                placeholder="0"
                                                className="w-full px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500/20 focus:border-teal-500 outline-none transition-all bg-white"
                                            />
                                            {errors.opening_cash && <p className="text-red-500 text-xs mt-1">{errors.opening_cash}</p>}
                                        </div>
                                    </div>
                                </div>

                                {/* QR Digital Menu Branding */}
                                <div className="pt-4 border-t border-gray-100">
                                    <h3 className="font-semibold text-gray-900 text-sm mb-1 flex items-center gap-2">
                                        <Palette className="w-4 h-4 text-teal-600" />
                                        QR Digital Menu Theme Color
                                    </h3>
                                    <p className="text-xs text-gray-500 mb-4">Choose a primary brand color theme for your table QR ordering web page.</p>

                                    <div className="space-y-4 bg-gray-50/70 p-4 rounded-xl border border-gray-100">
                                        <div className="flex flex-wrap items-center gap-3">
                                            {[
                                                { name: 'Sunset Orange', hex: '#f97316' },
                                                { name: 'Crimson Red', hex: '#dc2626' },
                                                { name: 'Emerald Green', hex: '#059669' },
                                                { name: 'Royal Blue', hex: '#2563eb' },
                                                { name: 'Deep Purple', hex: '#7c3aed' },
                                                { name: 'Rose Pink', hex: '#db2777' },
                                                { name: 'Charcoal Dark', hex: '#0f172a' },
                                            ].map((preset) => (
                                                <button
                                                    key={preset.hex}
                                                    type="button"
                                                    onClick={() => setData('primary_color', preset.hex)}
                                                    className={`flex items-center gap-2 px-3 py-1.5 rounded-xl border text-xs font-bold transition-all ${
                                                        data.primary_color?.toLowerCase() === preset.hex.toLowerCase()
                                                            ? 'bg-white border-gray-900 shadow-xs ring-2 ring-gray-900/20 scale-105'
                                                            : 'bg-white border-gray-200 text-gray-600 hover:bg-gray-50'
                                                    }`}
                                                >
                                                    <span className="w-4 h-4 rounded-full border border-black/10 shrink-0" style={{ backgroundColor: preset.hex }}></span>
                                                    {preset.name}
                                                </button>
                                            ))}
                                        </div>

                                        <div className="flex items-center gap-3 pt-2">
                                            <label className="text-xs font-medium text-gray-700">Custom Color Picker:</label>
                                            <div className="flex items-center gap-2">
                                                <input 
                                                    type="color" 
                                                    value={data.primary_color || '#f97316'}
                                                    onChange={e => setData('primary_color', e.target.value)}
                                                    className="w-9 h-9 rounded-lg border border-gray-200 cursor-pointer p-0.5 bg-white"
                                                />
                                                <input 
                                                    type="text"
                                                    value={data.primary_color || '#f97316'}
                                                    onChange={e => setData('primary_color', e.target.value)}
                                                    placeholder="#f97316"
                                                    className="w-28 px-3 py-1.5 text-xs font-mono border border-gray-200 rounded-lg outline-none focus:ring-2 focus:ring-teal-500/20"
                                                />
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div className="pt-5 mt-6 border-t border-gray-100 flex justify-end">
                                <Button type="submit" disabled={processing} className="flex items-center gap-2 bg-teal-600 hover:bg-teal-700 text-white">
                                    {processing ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />} 
                                    {processing ? 'Saving...' : 'Save Operational Settings'}
                                </Button>
                            </div>
                        </CardContent>
                    </Card>
                </form>

                {/* CARD 3: CHANGE PASSWORD & SECURITY */}
                <Card className="shadow-xs border-gray-200">
                    <CardContent className="p-6">
                        <div className="flex items-center gap-3 border-b border-gray-100 pb-4 mb-6">
                            <div className="p-2.5 bg-purple-50 rounded-xl">
                                <Lock className="w-6 h-6 text-purple-600" />
                            </div>
                            <div>
                                <h2 className="text-lg font-bold text-gray-900">3. Change Password & Security</h2>
                                <p className="text-xs text-gray-500">Update your account login password for web and terminal access.</p>
                            </div>
                        </div>

                        <form onSubmit={handlePasswordSubmit} className="space-y-4 max-w-md">
                            <div>
                                <label className="block text-xs font-semibold text-gray-700 mb-1">Current Password</label>
                                <div className="relative">
                                    <input
                                        type={showCurrentPass ? 'text' : 'password'}
                                        value={passForm.data.current_password}
                                        onChange={e => passForm.setData('current_password', e.target.value)}
                                        className="w-full px-4 py-2 pr-10 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-purple-500/20 focus:border-purple-500 outline-none transition-all"
                                        required
                                    />
                                    <button
                                        type="button"
                                        onClick={() => setShowCurrentPass(!showCurrentPass)}
                                        className="absolute right-3 top-2.5 text-gray-400 hover:text-gray-600"
                                    >
                                        {showCurrentPass ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                                    </button>
                                </div>
                                {passForm.errors.current_password && <p className="text-red-500 text-xs mt-1">{passForm.errors.current_password}</p>}
                            </div>

                            <div>
                                <label className="block text-xs font-semibold text-gray-700 mb-1">New Password</label>
                                <div className="relative">
                                    <input
                                        type={showNewPass ? 'text' : 'password'}
                                        value={passForm.data.password}
                                        onChange={e => passForm.setData('password', e.target.value)}
                                        className="w-full px-4 py-2 pr-10 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-purple-500/20 focus:border-purple-500 outline-none transition-all"
                                        required
                                    />
                                    <button
                                        type="button"
                                        onClick={() => setShowNewPass(!showNewPass)}
                                        className="absolute right-3 top-2.5 text-gray-400 hover:text-gray-600"
                                    >
                                        {showNewPass ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                                    </button>
                                </div>
                                {passForm.errors.password && <p className="text-red-500 text-xs mt-1">{passForm.errors.password}</p>}
                            </div>

                            <div>
                                <label className="block text-xs font-semibold text-gray-700 mb-1">Confirm New Password</label>
                                <div className="relative">
                                    <input
                                        type={showConfirmPass ? 'text' : 'password'}
                                        value={passForm.data.password_confirmation}
                                        onChange={e => passForm.setData('password_confirmation', e.target.value)}
                                        className="w-full px-4 py-2 pr-10 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-purple-500/20 focus:border-purple-500 outline-none transition-all"
                                        required
                                    />
                                    <button
                                        type="button"
                                        onClick={() => setShowConfirmPass(!showConfirmPass)}
                                        className="absolute right-3 top-2.5 text-gray-400 hover:text-gray-600"
                                    >
                                        {showConfirmPass ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                                    </button>
                                </div>
                            </div>

                            <Button type="submit" disabled={passForm.processing} className="flex items-center gap-2 bg-purple-600 hover:bg-purple-700 text-white mt-2">
                                {passForm.processing ? <Loader2 className="w-4 h-4 animate-spin" /> : <KeyRound className="w-4 h-4" />}
                                {passForm.processing ? 'Updating Password...' : 'Update Password'}
                            </Button>
                        </form>
                    </CardContent>
                </Card>
            </div>
        </AdminLayout>
    );
}
