import React, { useRef, useState } from 'react';
import AdminLayout from '../../Layouts/AdminLayout';
import { Card, CardContent } from '../../Components/ui/Card';
import { Button } from '../../Components/ui/Button';
import { useForm, usePage } from '@inertiajs/react';
import { Save, Upload, Loader2, Plus, X, CreditCard, Banknote, Palette, Layers } from 'lucide-react';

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
        kot_settings: initialKotSettings,
        logo: null,
        _method: 'post',
    });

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
            <div className="max-w-4xl mx-auto">
                <div className="mb-6">
                    <h1 className="text-2xl font-bold text-gray-900 mb-1">Restaurant Profile</h1>
                    <p className="text-gray-500">Manage your restaurant details, branding, payment methods, and receipt settings.</p>
                </div>

                {flash?.message && (
                    <div className="mb-6 p-4 bg-green-50 text-green-600 rounded-xl border border-green-200 font-medium">
                        {flash.message}
                    </div>
                )}

                <Card>
                    <CardContent className="p-6">
                        <form onSubmit={handleSubmit} className="space-y-6">
                            {/* Logo Upload Section */}
                            <div className="flex flex-col sm:flex-row gap-6 items-start sm:items-center border-b border-gray-100 pb-6">
                                <div className="w-24 h-24 rounded-2xl border-2 border-dashed border-gray-300 flex items-center justify-center bg-gray-50 overflow-hidden relative group">
                                    {data.logo ? (
                                        <img src={URL.createObjectURL(data.logo)} alt="Preview" className="w-full h-full object-cover" />
                                    ) : restaurant.logo ? (
                                        <img src={`/storage/${restaurant.logo}`} alt="Logo" className="w-full h-full object-cover" />
                                    ) : (
                                        <span className="text-gray-400 font-medium">Logo</span>
                                    )}
                                    <div 
                                        className="absolute inset-0 bg-black/50 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity cursor-pointer"
                                        onClick={() => fileInputRef.current?.click()}
                                    >
                                        <Upload className="w-6 h-6 text-white" />
                                    </div>
                                </div>
                                <div>
                                    <h3 className="font-semibold text-gray-900 mb-1">Restaurant Logo</h3>
                                    <p className="text-sm text-gray-500 mb-3">Upload a square image (PNG, JPG) up to 2MB.</p>
                                    <input 
                                        type="file" 
                                        ref={fileInputRef}
                                        className="hidden" 
                                        accept="image/*"
                                        onChange={e => setData('logo', e.target.files[0])}
                                    />
                                    <Button type="button" variant="outline" onClick={() => fileInputRef.current?.click()}>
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

                            {/* Basic Details */}
                            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                                <div>
                                    <label className="block text-sm font-medium text-gray-700 mb-1">Restaurant Name</label>
                                    <input
                                        type="text"
                                        value={data.name}
                                        onChange={e => setData('name', e.target.value)}
                                        className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        required
                                    />
                                    {errors.name && <p className="text-red-500 text-xs mt-1">{errors.name}</p>}
                                </div>
                                <div>
                                    <label className="block text-sm font-medium text-gray-700 mb-1">Phone Number</label>
                                    <input
                                        type="text"
                                        value={data.phone}
                                        onChange={e => setData('phone', e.target.value)}
                                        className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                    />
                                    {errors.phone && <p className="text-red-500 text-xs mt-1">{errors.phone}</p>}
                                </div>
                                <div>
                                    <label className="block text-sm font-medium text-gray-700 mb-1">Email Address</label>
                                    <input
                                        type="email"
                                        value={data.email}
                                        onChange={e => setData('email', e.target.value)}
                                        className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                    />
                                    {errors.email && <p className="text-red-500 text-xs mt-1">{errors.email}</p>}
                                </div>
                                <div>
                                    <label className="block text-sm font-medium text-gray-700 mb-1">GST / Tax Number</label>
                                    <input
                                        type="text"
                                        value={data.gst_number}
                                        onChange={e => setData('gst_number', e.target.value)}
                                        className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                    />
                                    {errors.gst_number && <p className="text-red-500 text-xs mt-1">{errors.gst_number}</p>}
                                </div>
                                <div className="md:col-span-2">
                                    <label className="block text-sm font-medium text-gray-700 mb-1">Complete Address</label>
                                    <textarea
                                        value={data.address}
                                        onChange={e => setData('address', e.target.value)}
                                        rows="3"
                                        className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        required
                                    ></textarea>
                                    {errors.address && <p className="text-red-500 text-xs mt-1">{errors.address}</p>}
                                </div>
                            </div>

                            {/* Financial Settings */}
                            <div className="pt-6 border-t border-gray-100">
                                <h3 className="font-semibold text-gray-900 mb-4">Financial Settings</h3>
                                <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                                    <div>
                                        <label className="block text-sm font-medium text-gray-700 mb-1">Currency Code</label>
                                        <input
                                            type="text"
                                            value={data.currency}
                                            onChange={e => setData('currency', e.target.value)}
                                            placeholder="e.g. USD, EUR, INR"
                                            className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        />
                                        {errors.currency && <p className="text-red-500 text-xs mt-1">{errors.currency}</p>}
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-gray-700 mb-1">Currency Symbol</label>
                                        <input
                                            type="text"
                                            value={data.currency_symbol}
                                            onChange={e => setData('currency_symbol', e.target.value)}
                                            placeholder="e.g. $, €, ₹"
                                            className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        />
                                        {errors.currency_symbol && <p className="text-red-500 text-xs mt-1">{errors.currency_symbol}</p>}
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-gray-700 mb-1">Tax Percentage (%)</label>
                                        <input
                                            type="number"
                                            step="0.01"
                                            value={data.tax_percentage}
                                            onChange={e => setData('tax_percentage', e.target.value)}
                                            className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        />
                                        {errors.tax_percentage && <p className="text-red-500 text-xs mt-1">{errors.tax_percentage}</p>}
                                    </div>
                                </div>
                            </div>

                            {/* QR Digital Menu Branding & Color Theme */}
                            <div className="pt-6 border-t border-gray-100">
                                <h3 className="font-semibold text-gray-900 mb-1 flex items-center gap-2">
                                    <Palette className="w-5 h-5 text-primary" />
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
                                                        ? 'bg-white border-gray-900 shadow-sm ring-2 ring-gray-900/20 scale-105'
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
                                                className="w-28 px-3 py-1.5 text-xs font-mono border border-gray-200 rounded-lg outline-none focus:ring-2 focus:ring-primary/20"
                                            />
                                        </div>
                                    </div>
                                </div>
                            </div>

                            {/* Payment Methods Section */}
                            <div className="pt-6 border-t border-gray-100">
                                <div className="flex items-center justify-between mb-4">
                                    <div>
                                        <h3 className="font-semibold text-gray-900 flex items-center gap-2">
                                            <CreditCard className="w-5 h-5 text-primary" />
                                            Payment Methods (POS Terminal)
                                        </h3>
                                        <p className="text-xs text-gray-500 mt-1">Configure available payment options for cashiers on the POS checkout screen.</p>
                                    </div>
                                </div>

                                <div className="space-y-4 bg-gray-50/70 p-4 rounded-xl border border-gray-100">
                                    <div className="flex flex-wrap gap-2">
                                        {methodsList.map((method) => (
                                            <span 
                                                key={method} 
                                                className="inline-flex items-center gap-1.5 px-3 py-1.5 bg-white border border-gray-200 rounded-xl text-sm font-semibold text-gray-800 shadow-xs group"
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
                                            placeholder="Add payment method (e.g. EasyPaisa, JazzCash, Online)"
                                            className="flex-1 px-4 py-2 text-sm border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all bg-white"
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
                                            className="px-4 py-2 text-sm font-semibold flex items-center gap-1 bg-primary text-white"
                                        >
                                            <Plus className="w-4 h-4" /> Add Method
                                        </Button>
                                    </div>
                                    {errors.payment_methods && <p className="text-red-500 text-xs">{errors.payment_methods}</p>}
                                </div>
                            </div>

                            {/* Kitchen Settings */}
                            <div className="pt-6 border-t border-gray-100">
                                <h3 className="font-semibold text-gray-900 mb-4">Kitchen Workflow</h3>
                                <div className="bg-orange-50 border border-orange-100 p-4 rounded-xl">
                                    <label className="flex items-start gap-3 cursor-pointer">
                                        <div className="flex items-center h-5 mt-0.5">
                                            <input
                                                type="checkbox"
                                                checked={data.kitchen_bypass}
                                                onChange={e => setData('kitchen_bypass', e.target.checked)}
                                                className="w-4 h-4 text-primary border-gray-300 rounded focus:ring-primary"
                                            />
                                        </div>
                                        <div>
                                            <span className="block text-sm font-medium text-orange-900">Bypass Kitchen Module</span>
                                            <span className="block text-sm text-orange-700 mt-1">If enabled, the cashier/owner can manually mark orders as Preparing, Ready, and Completed directly from the POS or Orders screen. Useful if you don't have a separate kitchen display.</span>
                                        </div>
                                    </label>
                                </div>
                            </div>

                            {/* KOT Kitchen Station Settings */}
                            <div className="pt-6 border-t border-gray-100">
                                <div className="flex items-center justify-between mb-3">
                                    <div>
                                        <h3 className="font-semibold text-gray-900 flex items-center gap-2">
                                            <Layers className="w-5 h-5 text-amber-600" />
                                            KOT Kitchen Station Routing (Split KOTs)
                                        </h3>
                                        <p className="text-xs text-gray-500 mt-0.5">
                                            Route items into separate KOT tickets (e.g. Fast Food Kitchen, BBQ Kitchen, Bar) based on selected menu categories.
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
                                                className="px-3 py-1.5 bg-amber-500 hover:bg-amber-600 text-white rounded-xl text-xs font-bold flex items-center gap-1.5 shadow-xs transition-colors"
                                            >
                                                <Plus className="w-3.5 h-3.5" /> Add KOT Station
                                            </button>
                                        </div>

                                        {(data.kot_settings.stations || []).map((station, sIdx) => (
                                            <div key={station.id || sIdx} className="bg-white p-4 rounded-xl border border-amber-200 shadow-xs space-y-3">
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

                            {/* Receipt Settings */}
                            <div className="pt-6 border-t border-gray-100">
                                <h3 className="font-semibold text-gray-900 mb-4">Receipt Settings</h3>
                                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                                    <div>
                                        <label className="block text-sm font-medium text-gray-700 mb-1">Receipt Header Message</label>
                                        <textarea
                                            value={data.receipt_header}
                                            onChange={e => setData('receipt_header', e.target.value)}
                                            rows="2"
                                            placeholder="e.g. Welcome to our Restaurant!"
                                            className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        ></textarea>
                                        {errors.receipt_header && <p className="text-red-500 text-xs mt-1">{errors.receipt_header}</p>}
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-gray-700 mb-1">Receipt Footer Message</label>
                                        <textarea
                                            value={data.receipt_footer}
                                            onChange={e => setData('receipt_footer', e.target.value)}
                                            rows="2"
                                            placeholder="e.g. Thank you for dining with us!"
                                            className="w-full px-4 py-2 border border-gray-200 rounded-xl focus:ring-2 focus:ring-primary/20 focus:border-primary outline-none transition-all"
                                        ></textarea>
                                        {errors.receipt_footer && <p className="text-red-500 text-xs mt-1">{errors.receipt_footer}</p>}
                                    </div>
                                </div>
                            </div>

                            <div className="pt-6 border-t border-gray-100 flex justify-end">
                                <Button type="submit" disabled={processing} className="flex items-center gap-2">
                                    {processing ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />} 
                                    {processing ? 'Saving...' : 'Save Changes'}
                                </Button>
                            </div>
                        </form>
                    </CardContent>
                </Card>
            </div>
        </AdminLayout>
    );
}
