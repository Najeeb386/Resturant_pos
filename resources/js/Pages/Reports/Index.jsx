import React, { useState, useMemo } from 'react';
import AdminLayout from '../../Layouts/AdminLayout';
import { Card, CardContent, CardHeader, CardTitle } from '../../Components/ui/Card';
import { Badge } from '../../Components/ui/Badge';
import { Button } from '../../Components/ui/Button';
import { router } from '@inertiajs/react';
import { 
    TrendingUp, TrendingDown, DollarSign, Receipt, PieChart, Activity, 
    Truck, ShoppingBag, Search, CreditCard, Wallet, QrCode, Calendar, Filter,
    Layers, Tag, Check, X, LayoutGrid, List, ArrowUpDown, ChevronRight
} from 'lucide-react';

export default function ReportsIndex({ 
    range = 'today', 
    startDate = '', 
    endDate = '', 
    currencySymbol, 
    cashFlowSummary = {}, 
    productSales = [], 
    categories = [],
    deliverySummary = {} 
}) {
    const [activeTab, setActiveTab] = useState('cash_flow'); // 'cash_flow' | 'product_sales' | 'delivery_charges'
    const [productSearch, setProductSearch] = useState('');
    const [selectedCategory, setSelectedCategory] = useState('all');
    const [categoryViewMode, setCategoryViewMode] = useState('cards'); // 'cards' | 'table'
    const [deliverySearch, setDeliverySearch] = useState('');

    const todayStr = new Date().toISOString().split('T')[0];
    const [customStartDate, setCustomStartDate] = useState(startDate || todayStr);
    const [customEndDate, setCustomEndDate] = useState(endDate || todayStr);

    const currency = currencySymbol || '$';

    const handleRangeSelect = (e) => {
        const selectedRange = e.target.value;
        if (selectedRange === 'custom') {
            router.get('/reports', { range: 'custom', start_date: customStartDate, end_date: customEndDate }, { preserveState: true });
        } else {
            router.get('/reports', { range: selectedRange }, { preserveState: true });
        }
    };

    const handleApplyCustomDates = (e) => {
        e.preventDefault();
        router.get('/reports', { range: 'custom', start_date: customStartDate, end_date: customEndDate }, { preserveState: true });
    };

    // Master list of available categories combining DB categories & any present in sales
    const allAvailableCategories = useMemo(() => {
        const catMap = new Map();
        if (Array.isArray(categories)) {
            categories.forEach(c => {
                if (c && typeof c === 'string' && c.trim()) {
                    catMap.set(c.trim(), c.trim());
                }
            });
        }
        productSales.forEach(item => {
            const cat = item.category ? item.category.trim() : 'Uncategorized';
            catMap.set(cat, cat);
        });
        return Array.from(catMap.values());
    }, [categories, productSales]);

    // Compute Category-wise Sales Breakdown
    const categoryStats = useMemo(() => {
        const map = {};
        let grandRevenue = 0;
        let grandSold = 0;
        let grandCost = 0;
        let grandProfit = 0;

        // Tally from productSales
        productSales.forEach(item => {
            const cat = item.category ? item.category.trim() : 'Uncategorized';
            if (!map[cat]) {
                map[cat] = {
                    category: cat,
                    itemCount: 0,
                    totalSold: 0,
                    revenue: 0,
                    cost: 0,
                    profit: 0
                };
            }
            map[cat].itemCount += 1;
            map[cat].totalSold += Number(item.total_sold || 0);
            map[cat].revenue += Number(item.revenue || 0);
            map[cat].cost += Number(item.cost || 0);
            map[cat].profit += Number(item.profit || 0);

            grandRevenue += Number(item.revenue || 0);
            grandSold += Number(item.total_sold || 0);
            grandCost += Number(item.cost || 0);
            grandProfit += Number(item.profit || 0);
        });

        // Add zero-sales categories so they appear in category filter lists
        allAvailableCategories.forEach(cat => {
            if (!map[cat]) {
                map[cat] = {
                    category: cat,
                    itemCount: 0,
                    totalSold: 0,
                    revenue: 0,
                    cost: 0,
                    profit: 0
                };
            }
        });

        const list = Object.values(map).map(entry => {
            const margin = entry.revenue > 0 ? (entry.profit / entry.revenue) * 100 : 0;
            const percentage = grandRevenue > 0 ? (entry.revenue / grandRevenue) * 100 : 0;
            return {
                ...entry,
                margin: Number(margin.toFixed(2)),
                percentage: Number(percentage.toFixed(1))
            };
        });

        // Sort: highest revenue first, then alphabetical
        list.sort((a, b) => {
            if (b.revenue !== a.revenue) return b.revenue - a.revenue;
            return a.category.localeCompare(b.category);
        });

        return {
            list,
            grandRevenue,
            grandSold,
            grandCost,
            grandProfit,
            grandMargin: grandRevenue > 0 ? Number(((grandProfit / grandRevenue) * 100).toFixed(2)) : 0
        };
    }, [productSales, allAvailableCategories]);

    // Filter Product Sales in real-time by both selectedCategory and productSearch
    const filteredProducts = useMemo(() => {
        return productSales.filter(item => {
            const itemCat = item.category ? item.category.trim() : 'Uncategorized';
            if (selectedCategory !== 'all' && itemCat !== selectedCategory) {
                return false;
            }
            const query = productSearch.toLowerCase().trim();
            if (!query) return true;
            return item.name.toLowerCase().includes(query) || itemCat.toLowerCase().includes(query);
        });
    }, [productSales, selectedCategory, productSearch]);

    // Filtered totals
    const filteredTotalSold = useMemo(() => {
        return filteredProducts.reduce((sum, p) => sum + Number(p.total_sold || 0), 0);
    }, [filteredProducts]);

    const filteredTotalRevenue = useMemo(() => {
        return filteredProducts.reduce((sum, p) => sum + Number(p.revenue || 0), 0);
    }, [filteredProducts]);

    const filteredTotalCost = useMemo(() => {
        return filteredProducts.reduce((sum, p) => sum + Number(p.cost || 0), 0);
    }, [filteredProducts]);

    const filteredTotalProfit = useMemo(() => {
        return filteredProducts.reduce((sum, p) => sum + Number(p.profit || 0), 0);
    }, [filteredProducts]);

    // Filter Delivery Orders in real-time
    const deliveryOrdersList = deliverySummary.orders || [];
    const filteredDeliveryOrders = deliveryOrdersList.filter(order => {
        const query = deliverySearch.toLowerCase().trim();
        if (!query) return true;
        return order.id.toString().includes(query) ||
            (`#${order.id}`).includes(query) ||
            order.customer_name.toLowerCase().includes(query) ||
            order.customer_phone.toLowerCase().includes(query) ||
            order.delivery_address.toLowerCase().includes(query);
    });

    return (
        <AdminLayout>
            {/* Header & Date Range Filter Bar */}
            <div className="mb-6 bg-white p-5 rounded-2xl border border-gray-100 shadow-xs flex flex-col lg:flex-row justify-between items-start lg:items-center gap-4">
                <div>
                    <h1 className="text-2xl font-bold text-gray-900 mb-1">Financial & Operational Reports</h1>
                    <p className="text-sm text-gray-500">Track Cash Flow, Product Sales Margins, and Delivery Fees.</p>
                </div>

                <div className="flex flex-wrap items-center gap-3 w-full lg:w-auto">
                    <div className="flex items-center gap-2 w-full sm:w-auto">
                        <Calendar className="w-4 h-4 text-gray-400 shrink-0" />
                        <select 
                            value={range}
                            onChange={handleRangeSelect}
                            className="w-full sm:w-auto bg-white border border-gray-200 text-gray-800 text-sm font-semibold py-2 px-3.5 rounded-xl shadow-xs focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition-all cursor-pointer"
                        >
                            <option value="today">Today (Cashier Report)</option>
                            <option value="week">This Week</option>
                            <option value="month">This Month</option>
                            <option value="year">This Year</option>
                            <option value="all">All Time</option>
                            <option value="custom">📅 Custom Date Range</option>
                        </select>
                    </div>

                    {/* Custom Date Range Inputs */}
                    {range === 'custom' && (
                        <form onSubmit={handleApplyCustomDates} className="flex flex-wrap items-center gap-2 bg-gray-50 p-2 rounded-xl border border-gray-200 w-full sm:w-auto">
                            <div className="flex items-center gap-1.5 text-xs font-semibold text-gray-600">
                                <span>From:</span>
                                <input 
                                    type="date"
                                    value={customStartDate}
                                    onChange={(e) => setCustomStartDate(e.target.value)}
                                    className="bg-white border border-gray-200 text-gray-800 text-xs py-1.5 px-2 rounded-lg focus:outline-none focus:ring-1 focus:ring-primary"
                                    required
                                />
                            </div>

                            <div className="flex items-center gap-1.5 text-xs font-semibold text-gray-600">
                                <span>To:</span>
                                <input 
                                    type="date"
                                    value={customEndDate}
                                    onChange={(e) => setCustomEndDate(e.target.value)}
                                    className="bg-white border border-gray-200 text-gray-800 text-xs py-1.5 px-2 rounded-lg focus:outline-none focus:ring-1 focus:ring-primary"
                                    required
                                />
                            </div>

                            <Button type="submit" size="sm" className="bg-primary hover:bg-primary/90 text-white text-xs px-3 py-1.5 rounded-lg shadow-xs font-bold">
                                Apply Filter
                            </Button>
                        </form>
                    )}
                </div>
            </div>

            {/* Tab Navigation */}
            <div className="mb-6 flex flex-wrap gap-2 border-b border-gray-200 pb-px">
                <button 
                    onClick={() => setActiveTab('cash_flow')}
                    className={`flex items-center gap-2 px-5 py-3 font-bold text-sm transition-all rounded-t-xl relative ${
                        activeTab === 'cash_flow' 
                            ? 'bg-white text-primary border-t-2 border-x border-gray-200 -mb-px shadow-2xs' 
                            : 'text-gray-500 hover:text-gray-700 bg-gray-50/50'
                    }`}
                >
                    <Wallet className="w-4 h-4 text-primary" />
                    Cash Flow
                </button>

                <button 
                    onClick={() => setActiveTab('product_sales')}
                    className={`flex items-center gap-2 px-5 py-3 font-bold text-sm transition-all rounded-t-xl relative ${
                        activeTab === 'product_sales' 
                            ? 'bg-white text-primary border-t-2 border-x border-gray-200 -mb-px shadow-2xs' 
                            : 'text-gray-500 hover:text-gray-700 bg-gray-50/50'
                    }`}
                >
                    <ShoppingBag className="w-4 h-4 text-purple-600" />
                    Product Sales ({productSales.length})
                </button>

                <button 
                    onClick={() => setActiveTab('category_sales')}
                    className={`flex items-center gap-2 px-5 py-3 font-bold text-sm transition-all rounded-t-xl relative ${
                        activeTab === 'category_sales' 
                            ? 'bg-white text-primary border-t-2 border-x border-gray-200 -mb-px shadow-2xs' 
                            : 'text-gray-500 hover:text-gray-700 bg-gray-50/50'
                    }`}
                >
                    <Layers className="w-4 h-4 text-primary" />
                    Category Sales ({categoryStats.list.length})
                </button>

                <button 
                    onClick={() => setActiveTab('delivery_charges')}
                    className={`flex items-center gap-2 px-5 py-3 font-bold text-sm transition-all rounded-t-xl relative ${
                        activeTab === 'delivery_charges' 
                            ? 'bg-white text-primary border-t-2 border-x border-gray-200 -mb-px shadow-2xs' 
                            : 'text-gray-500 hover:text-gray-700 bg-gray-50/50'
                    }`}
                >
                    <Truck className="w-4 h-4 text-emerald-600" />
                    Delivery Charges ({deliverySummary.totalDeliveredOrders || 0})
                </button>
            </div>

            {/* ==================== TAB 1: CASH FLOW ==================== */}
            {activeTab === 'cash_flow' && (
                <div className="space-y-6">
                    {/* Profit & Loss Summary Cards */}
                    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
                        <Card className="bg-white border-0 shadow-sm relative overflow-hidden">
                            <div className="absolute top-0 left-0 w-1.5 h-full bg-blue-500"></div>
                            <CardContent className="p-6">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">Gross Sales</p>
                                        <h3 className="text-2xl font-black text-gray-900">{currency}{(cashFlowSummary.grossSales || 0).toFixed(2)}</h3>
                                    </div>
                                    <div className="w-11 h-11 rounded-xl bg-blue-50 flex items-center justify-center text-blue-600">
                                        <DollarSign className="w-5 h-5" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>

                        <Card className="bg-white border-0 shadow-sm relative overflow-hidden">
                            <div className="absolute top-0 left-0 w-1.5 h-full bg-amber-500"></div>
                            <CardContent className="p-6">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">Cost of Goods (COGS)</p>
                                        <h3 className="text-2xl font-black text-gray-900">{currency}{(cashFlowSummary.cogs || 0).toFixed(2)}</h3>
                                    </div>
                                    <div className="w-11 h-11 rounded-xl bg-amber-50 flex items-center justify-center text-amber-600">
                                        <PieChart className="w-5 h-5" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>

                        <Card className="bg-white border-0 shadow-sm relative overflow-hidden">
                            <div className="absolute top-0 left-0 w-1.5 h-full bg-red-500"></div>
                            <CardContent className="p-6">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-1">Operating Expenses</p>
                                        <h3 className="text-2xl font-black text-gray-900">{currency}{(cashFlowSummary.expenses || 0).toFixed(2)}</h3>
                                    </div>
                                    <div className="w-11 h-11 rounded-xl bg-red-50 flex items-center justify-center text-red-600">
                                        <Receipt className="w-5 h-5" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>

                        <Card className={`bg-gradient-to-br ${(cashFlowSummary.netProfit || 0) >= 0 ? 'from-green-600 to-emerald-700' : 'from-red-600 to-rose-700'} text-white border-0 shadow-md relative overflow-hidden`}>
                            <CardContent className="p-6">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-bold text-white/80 uppercase tracking-wider mb-1">Net Profit</p>
                                        <h3 className="text-2xl font-black">{currency}{(cashFlowSummary.netProfit || 0).toFixed(2)}</h3>
                                    </div>
                                    <div className="w-11 h-11 rounded-xl bg-white/20 flex items-center justify-center text-white backdrop-blur-xs">
                                        {(cashFlowSummary.netProfit || 0) >= 0 ? <TrendingUp className="w-5 h-5" /> : <TrendingDown className="w-5 h-5" />}
                                    </div>
                                </div>
                            </CardContent>
                        </Card>
                    </div>

                    {/* Cashier & Payment Methods Summary */}
                    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                        <Card className="shadow-xs border-gray-100">
                            <CardHeader className="bg-gray-50/60 border-b border-gray-100 py-4">
                                <CardTitle className="text-base font-bold text-gray-800 flex items-center gap-2">
                                    <Activity className="w-5 h-5 text-primary" />
                                    Sales Overview & Orders
                                </CardTitle>
                            </CardHeader>
                            <CardContent className="p-0">
                                <div className="divide-y divide-gray-100">
                                    <div className="p-4 flex justify-between items-center hover:bg-gray-50/50 transition-colors">
                                        <span className="text-gray-600 font-semibold text-sm">Total Paid Orders</span>
                                        <span className="font-extrabold text-base text-gray-900">{cashFlowSummary.orderCount || 0} Orders</span>
                                    </div>
                                    <div className="p-4 flex justify-between items-center hover:bg-gray-50/50 transition-colors">
                                        <span className="text-gray-600 font-semibold text-sm">Total Gross Revenue</span>
                                        <span className="font-black text-base text-blue-600">{currency}{(cashFlowSummary.grossSales || 0).toFixed(2)}</span>
                                    </div>
                                    <div className="p-4 flex justify-between items-center hover:bg-gray-50/50 transition-colors">
                                        <span className="text-gray-600 font-semibold text-sm">Total Expenses Logged</span>
                                        <span className="font-bold text-base text-red-600">{currency}{(cashFlowSummary.expenses || 0).toFixed(2)}</span>
                                    </div>
                                </div>
                            </CardContent>
                        </Card>

                        <Card className="shadow-xs border-gray-100">
                            <CardHeader className="bg-gray-50/60 border-b border-gray-100 py-4">
                                <CardTitle className="text-base font-bold text-gray-800 flex items-center gap-2">
                                    <CreditCard className="w-5 h-5 text-emerald-600" />
                                    Payment Method Breakdown
                                </CardTitle>
                            </CardHeader>
                            <CardContent className="p-0">
                                <div className="divide-y divide-gray-100">
                                    <div className="p-4 flex justify-between items-center hover:bg-gray-50/50 transition-colors">
                                        <div className="flex items-center gap-3">
                                            <div className="w-9 h-9 rounded-lg bg-green-50 flex items-center justify-center text-green-600">
                                                <Wallet className="w-4 h-4" />
                                            </div>
                                            <span className="text-gray-700 font-semibold text-sm">Cash Collected</span>
                                        </div>
                                        <span className="font-extrabold text-base text-green-700">{currency}{(cashFlowSummary.cashSales || 0).toFixed(2)}</span>
                                    </div>

                                    <div className="p-4 flex justify-between items-center hover:bg-gray-50/50 transition-colors">
                                        <div className="flex items-center gap-3">
                                            <div className="w-9 h-9 rounded-lg bg-blue-50 flex items-center justify-center text-blue-600">
                                                <CreditCard className="w-4 h-4" />
                                            </div>
                                            <span className="text-gray-700 font-semibold text-sm">Card Payments</span>
                                        </div>
                                        <span className="font-extrabold text-base text-blue-600">{currency}{(cashFlowSummary.cardSales || 0).toFixed(2)}</span>
                                    </div>

                                    <div className="p-4 flex justify-between items-center hover:bg-gray-50/50 transition-colors">
                                        <div className="flex items-center gap-3">
                                            <div className="w-9 h-9 rounded-lg bg-purple-50 flex items-center justify-center text-purple-600">
                                                <QrCode className="w-4 h-4" />
                                            </div>
                                            <span className="text-gray-700 font-semibold text-sm">QR Code Payments</span>
                                        </div>
                                        <span className="font-extrabold text-base text-purple-600">{currency}{(cashFlowSummary.qrSales || 0).toFixed(2)}</span>
                                    </div>
                                </div>
                            </CardContent>
                        </Card>
                    </div>
                </div>
            )}

            {/* ==================== TAB 2: PRODUCT SALES ==================== */}
            {activeTab === 'product_sales' && (
                <div className="space-y-6">
                    {/* ================= SEARCH & CATEGORY FILTER CONTROLS ================= */}
                    <div className="bg-white p-4 rounded-2xl shadow-xs border border-gray-100 space-y-4">
                        <div className="flex flex-col lg:flex-row gap-3 items-stretch lg:items-center justify-between">
                            {/* Search and Category Select */}
                            <div className="flex flex-col sm:flex-row gap-3 items-stretch sm:items-center flex-1">
                                {/* Search Input */}
                                <div className="relative flex-1 sm:max-w-xs">
                                    <Search className="w-4 h-4 absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
                                    <input 
                                        type="text"
                                        placeholder="Search product by name or category..."
                                        value={productSearch}
                                        onChange={(e) => setProductSearch(e.target.value)}
                                        className="w-full pl-9 pr-4 py-2 rounded-xl border border-gray-200 focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary text-sm transition-all"
                                    />
                                    {productSearch && (
                                        <button 
                                            type="button"
                                            onClick={() => setProductSearch('')}
                                            className="absolute right-2.5 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                                        >
                                            <X className="w-3.5 h-3.5" />
                                        </button>
                                    )}
                                </div>

                                {/* Category Dropdown Filter */}
                                <div className="flex items-center gap-2">
                                    <div className="relative">
                                        <div className="absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none text-gray-400">
                                            <Filter className="w-4 h-4" />
                                        </div>
                                        <select
                                            value={selectedCategory}
                                            onChange={(e) => setSelectedCategory(e.target.value)}
                                            className="pl-9 pr-8 py-2 bg-gray-50 hover:bg-white border border-gray-200 text-gray-800 text-sm font-semibold rounded-xl focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary transition-all cursor-pointer shadow-2xs"
                                        >
                                            <option value="all">
                                                All Categories ({currency}{categoryStats.grandRevenue.toFixed(0)})
                                            </option>
                                            {categoryStats.list.map((cat) => (
                                                <option key={cat.category} value={cat.category}>
                                                    {cat.category} ({currency}{cat.revenue.toFixed(0)} · {cat.totalSold} sold)
                                                </option>
                                            ))}
                                        </select>
                                    </div>

                                    {selectedCategory !== 'all' && (
                                        <button
                                            type="button"
                                            onClick={() => setSelectedCategory('all')}
                                            className="p-2 text-gray-400 hover:text-gray-700 bg-gray-100 hover:bg-gray-200 rounded-xl transition-colors"
                                            title="Clear Category Filter"
                                        >
                                            <X className="w-4 h-4" />
                                        </button>
                                    )}
                                </div>
                            </div>

                            {/* Summary Metrics on Right */}
                            <div className="flex flex-wrap items-center gap-3 text-xs font-semibold text-gray-600 bg-gray-50/70 py-2 px-3.5 rounded-xl border border-gray-200/70">
                                <div>
                                    Products Sold: <strong className="text-gray-900 text-sm">{filteredTotalSold} units</strong>
                                </div>
                                <div className="h-3 w-px bg-gray-300 hidden sm:block" />
                                <div>
                                    Total Sale: <strong className="text-blue-600 text-sm">{currency}{filteredTotalRevenue.toFixed(2)}</strong>
                                </div>
                                <div className="h-3 w-px bg-gray-300 hidden sm:block" />
                                <div>
                                    Profit: <strong className="text-green-600 text-sm">{currency}{filteredTotalProfit.toFixed(2)}</strong>
                                </div>
                            </div>
                        </div>

                        {/* Quick Category Chips / Pills */}
                        <div className="flex items-center gap-1.5 overflow-x-auto pb-1 pt-0.5 text-xs no-scrollbar">
                            <span className="text-[11px] font-bold text-gray-400 uppercase tracking-wider shrink-0 mr-1 flex items-center gap-1">
                                <Tag className="w-3 h-3" /> Categories:
                            </span>

                            <button
                                type="button"
                                onClick={() => setSelectedCategory('all')}
                                className={`px-3 py-1.5 rounded-full font-bold whitespace-nowrap transition-all flex items-center gap-1.5 shrink-0 ${
                                    selectedCategory === 'all'
                                        ? 'bg-primary text-white shadow-2xs'
                                        : 'bg-gray-100 text-gray-600 hover:bg-gray-200'
                                }`}
                            >
                                All Categories
                                <span className={`text-[10px] px-1.5 py-0.2 rounded-full font-black ${
                                    selectedCategory === 'all' ? 'bg-white/25 text-white' : 'bg-gray-200 text-gray-700'
                                }`}>
                                    {categoryStats.grandSold}
                                </span>
                            </button>

                            {categoryStats.list.map((cat) => {
                                const isSelected = selectedCategory === cat.category;
                                return (
                                    <button
                                        key={cat.category}
                                        type="button"
                                        onClick={() => setSelectedCategory(isSelected ? 'all' : cat.category)}
                                        className={`px-3 py-1.5 rounded-full font-bold whitespace-nowrap transition-all flex items-center gap-1.5 shrink-0 ${
                                            isSelected
                                                ? 'bg-primary text-white shadow-2xs'
                                                : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
                                        }`}
                                    >
                                        <span>{cat.category}</span>
                                        <span className={`text-[10px] px-1.5 py-0.2 rounded-full font-black ${
                                            isSelected ? 'bg-white/25 text-white' : 'bg-gray-200 text-gray-700'
                                        }`}>
                                            {currency}{cat.revenue.toFixed(0)}
                                        </span>
                                    </button>
                                );
                            })}
                        </div>
                    </div>

                    {/* ================= PRODUCT SALES & MARGIN ANALYSIS TABLE ================= */}
                    <Card className="shadow-xs border-gray-100">
                        <CardHeader className="bg-gray-50/60 border-b border-gray-100 py-4 px-5">
                            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2">
                                <CardTitle className="text-base font-bold text-gray-800 flex items-center gap-2">
                                    <ShoppingBag className="w-5 h-5 text-purple-600" />
                                    Product Sales & Margin Analysis
                                </CardTitle>

                                <div className="flex items-center gap-2">
                                    {selectedCategory !== 'all' ? (
                                        <Badge variant="default" className="bg-orange-100 text-orange-800 border border-orange-200 font-bold text-xs flex items-center gap-1">
                                            <span>Filtered by: <strong>{selectedCategory}</strong> ({filteredProducts.length} items)</span>
                                            <button 
                                                type="button" 
                                                onClick={() => setSelectedCategory('all')} 
                                                className="ml-1 hover:text-orange-950 font-black"
                                            >
                                                ×
                                            </button>
                                        </Badge>
                                    ) : (
                                        <span className="text-xs font-semibold text-gray-500">
                                            Showing all {filteredProducts.length} products
                                        </span>
                                    )}
                                </div>
                            </div>
                        </CardHeader>

                        <CardContent className="p-0">
                            <div className="overflow-x-auto">
                                <table className="w-full text-left border-collapse">
                                    <thead>
                                        <tr className="bg-gray-50 text-xs text-gray-500 uppercase tracking-wider border-b border-gray-100">
                                            <th className="py-3.5 px-5 font-bold">Menu Item</th>
                                            <th className="py-3.5 px-5 font-bold">Category</th>
                                            <th className="py-3.5 px-5 font-bold text-right">Qty Sold</th>
                                            <th className="py-3.5 px-5 font-bold text-right">Total Revenue</th>
                                            <th className="py-3.5 px-5 font-bold text-right">Total Cost</th>
                                            <th className="py-3.5 px-5 font-bold text-right">Net Profit</th>
                                            <th className="py-3.5 px-5 font-bold text-right">Margin %</th>
                                        </tr>
                                    </thead>
                                    <tbody className="divide-y divide-gray-100 text-sm">
                                        {filteredProducts.map((item, index) => (
                                            <tr key={index} className="hover:bg-gray-50/60 transition-colors">
                                                <td className="py-3.5 px-5 font-bold text-gray-900">{item.name}</td>
                                                <td className="py-3.5 px-5 text-gray-500 font-medium">
                                                    <button
                                                        type="button"
                                                        onClick={() => setSelectedCategory(item.category)}
                                                        className="hover:text-primary hover:underline transition-colors font-semibold"
                                                        title={`Click to filter by ${item.category}`}
                                                    >
                                                        {item.category}
                                                    </button>
                                                </td>
                                                <td className="py-3.5 px-5 text-right font-black text-gray-800">
                                                    <span className="bg-gray-100 px-2.5 py-1 rounded-md">{item.total_sold}x</span>
                                                </td>
                                                <td className="py-3.5 px-5 text-right font-bold text-blue-600">{currency}{item.revenue.toFixed(2)}</td>
                                                <td className="py-3.5 px-5 text-right font-semibold text-amber-600">{currency}{item.cost.toFixed(2)}</td>
                                                <td className="py-3.5 px-5 text-right font-extrabold text-green-600">{currency}{item.profit.toFixed(2)}</td>
                                                <td className="py-3.5 px-5 text-right">
                                                    <span className={`inline-flex px-2.5 py-0.5 rounded-full text-xs font-extrabold ${
                                                        item.margin >= 50 ? 'bg-green-100 text-green-800 border border-green-200' :
                                                        item.margin >= 20 ? 'bg-amber-100 text-amber-800 border border-amber-200' :
                                                        'bg-red-100 text-red-800 border border-red-200'
                                                    }`}>
                                                        {item.margin}%
                                                    </span>
                                                </td>
                                            </tr>
                                        ))}

                                        {filteredProducts.length === 0 && (
                                            <tr>
                                                <td colSpan="7" className="py-12 text-center text-gray-400">
                                                    <div className="max-w-sm mx-auto text-center space-y-2">
                                                        <Search className="w-8 h-8 text-gray-300 mx-auto" />
                                                        <p className="text-sm font-semibold text-gray-600">No products match your filter criteria.</p>
                                                        {(selectedCategory !== 'all' || productSearch) && (
                                                            <button
                                                                type="button"
                                                                onClick={() => {
                                                                    setSelectedCategory('all');
                                                                    setProductSearch('');
                                                                }}
                                                                className="text-xs text-primary font-bold hover:underline"
                                                            >
                                                                Reset all filters
                                                            </button>
                                                        )}
                                                    </div>
                                                </td>
                                            </tr>
                                        )}
                                    </tbody>
                                    {filteredProducts.length > 0 && (
                                        <tfoot>
                                            <tr className="bg-gray-50/90 font-black text-sm border-t-2 border-gray-200">
                                                <td className="py-3.5 px-5 text-gray-900" colSpan="2">
                                                    {selectedCategory !== 'all' ? `Total (${selectedCategory})` : 'Total Products Summary'}
                                                </td>
                                                <td className="py-3.5 px-5 text-right text-gray-900">{filteredTotalSold}x</td>
                                                <td className="py-3.5 px-5 text-right text-blue-700">{currency}{filteredTotalRevenue.toFixed(2)}</td>
                                                <td className="py-3.5 px-5 text-right text-amber-700">{currency}{filteredTotalCost.toFixed(2)}</td>
                                                <td className="py-3.5 px-5 text-right text-green-700">{currency}{filteredTotalProfit.toFixed(2)}</td>
                                                <td className="py-3.5 px-5 text-right text-gray-800">
                                                    {filteredTotalRevenue > 0 ? ((filteredTotalProfit / filteredTotalRevenue) * 100).toFixed(1) : 0}%
                                                </td>
                                            </tr>
                                        </tfoot>
                                    )}
                                </table>
                            </div>
                        </CardContent>
                    </Card>
                </div>
            )}

            {/* ==================== TAB 3: CATEGORY SALES ==================== */}
            {activeTab === 'category_sales' && (
                <div className="space-y-6">
                    {/* Top KPI Cards for Categories */}
                    <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                        <Card className="bg-white border-0 shadow-xs relative overflow-hidden border-l-4 border-l-primary">
                            <CardContent className="p-5">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-bold text-gray-500 uppercase tracking-wider mb-1">Total Category Sales</p>
                                        <h3 className="text-2xl font-black text-gray-900">{currency}{categoryStats.grandRevenue.toFixed(2)}</h3>
                                        <p className="text-xs text-gray-400 mt-1">Across all menu categories</p>
                                    </div>
                                    <div className="w-10 h-10 rounded-xl bg-orange-50 flex items-center justify-center text-primary">
                                        <Layers className="w-5 h-5" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>

                        <Card className="bg-white border-0 shadow-xs relative overflow-hidden border-l-4 border-l-blue-600">
                            <CardContent className="p-5">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-bold text-gray-500 uppercase tracking-wider mb-1">Total Units Sold</p>
                                        <h3 className="text-2xl font-black text-blue-600">{categoryStats.grandSold} units</h3>
                                        <p className="text-xs text-gray-400 mt-1">Total volume ordered</p>
                                    </div>
                                    <div className="w-10 h-10 rounded-xl bg-blue-50 flex items-center justify-center text-blue-600">
                                        <ShoppingBag className="w-5 h-5" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>

                        <Card className="bg-white border-0 shadow-xs relative overflow-hidden border-l-4 border-l-green-600">
                            <CardContent className="p-5">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-bold text-gray-500 uppercase tracking-wider mb-1">Net Category Profit</p>
                                        <h3 className="text-2xl font-black text-green-600">{currency}{categoryStats.grandProfit.toFixed(2)}</h3>
                                        <p className="text-xs text-green-700 font-bold mt-1">{categoryStats.grandMargin}% Profit Margin</p>
                                    </div>
                                    <div className="w-10 h-10 rounded-xl bg-green-50 flex items-center justify-center text-green-600">
                                        <DollarSign className="w-5 h-5" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>

                        <Card className="bg-white border-0 shadow-xs relative overflow-hidden border-l-4 border-l-purple-600">
                            <CardContent className="p-5">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-bold text-gray-500 uppercase tracking-wider mb-1">Tracked Categories</p>
                                        <h3 className="text-2xl font-black text-purple-600">{categoryStats.list.length}</h3>
                                        <p className="text-xs text-gray-400 mt-1">Menu categories in system</p>
                                    </div>
                                    <div className="w-10 h-10 rounded-xl bg-purple-50 flex items-center justify-center text-purple-600">
                                        <Tag className="w-5 h-5" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>
                    </div>

                    {/* Category-wise Sales Breakdown Card */}
                    <Card className="shadow-xs border-gray-100 overflow-hidden">
                        <CardHeader className="bg-gradient-to-r from-gray-50 to-orange-50/40 border-b border-gray-100 py-4 px-5">
                            <div className="flex flex-col md:flex-row md:items-center justify-between gap-3">
                                <div>
                                    <CardTitle className="text-base font-bold text-gray-900 flex items-center gap-2">
                                        <Layers className="w-5 h-5 text-primary" />
                                        Category-wise Sales Breakdown
                                    </CardTitle>
                                    <p className="text-xs text-gray-500 mt-0.5">
                                        Total sales revenue, volume, and profitability by category. Click any category to inspect its products.
                                    </p>
                                </div>

                                <div className="flex items-center gap-2 self-start md:self-auto">
                                    {/* View Mode Toggle */}
                                    <div className="flex items-center bg-white p-1 rounded-lg border border-gray-200 shadow-2xs">
                                        <button
                                            type="button"
                                            onClick={() => setCategoryViewMode('cards')}
                                            className={`flex items-center gap-1 px-2.5 py-1 text-xs font-bold rounded-md transition-all ${
                                                categoryViewMode === 'cards'
                                                    ? 'bg-primary text-white shadow-xs'
                                                    : 'text-gray-500 hover:text-gray-900'
                                            }`}
                                            title="Cards Grid View"
                                        >
                                            <LayoutGrid className="w-3.5 h-3.5" />
                                            <span>Cards</span>
                                        </button>
                                        <button
                                            type="button"
                                            onClick={() => setCategoryViewMode('table')}
                                            className={`flex items-center gap-1 px-2.5 py-1 text-xs font-bold rounded-md transition-all ${
                                                categoryViewMode === 'table'
                                                    ? 'bg-primary text-white shadow-xs'
                                                    : 'text-gray-500 hover:text-gray-900'
                                            }`}
                                            title="Table Breakdown View"
                                        >
                                            <List className="w-3.5 h-3.5" />
                                            <span>Table</span>
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </CardHeader>

                        <CardContent className="p-5">
                            {/* Cards View */}
                            {categoryViewMode === 'cards' && (
                                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-4">
                                    {/* All Categories Overview Card */}
                                    <div
                                        onClick={() => {
                                            setSelectedCategory('all');
                                            setActiveTab('product_sales');
                                        }}
                                        className="p-4 rounded-xl border border-gray-200 hover:border-primary hover:shadow-xs transition-all cursor-pointer relative overflow-hidden group bg-white"
                                    >
                                        <div className="flex items-start justify-between mb-2">
                                            <span className="text-xs font-black uppercase tracking-wider text-primary flex items-center gap-1.5">
                                                <PieChart className="w-3.5 h-3.5" />
                                                All Categories
                                            </span>
                                            <span className="text-[10px] text-gray-400 font-semibold group-hover:text-primary transition-colors flex items-center gap-0.5">
                                                View Items <ChevronRight className="w-3 h-3" />
                                            </span>
                                        </div>

                                        <div className="mt-1">
                                            <div className="text-xs text-gray-500 font-medium">Total Category Sales</div>
                                            <div className="text-2xl font-black text-gray-900 tracking-tight">
                                                {currency}{categoryStats.grandRevenue.toFixed(2)}
                                            </div>
                                        </div>

                                        <div className="mt-3 pt-3 border-t border-gray-100 flex items-center justify-between text-xs">
                                            <span className="text-gray-500 font-medium">
                                                Qty Sold: <strong className="text-gray-800">{categoryStats.grandSold} units</strong>
                                            </span>
                                            <span className="text-emerald-700 font-bold bg-emerald-50 px-2 py-0.5 rounded-md">
                                                {categoryStats.grandMargin}% Margin
                                            </span>
                                        </div>
                                    </div>

                                    {/* Individual Category Cards */}
                                    {categoryStats.list.map((cat) => (
                                        <div
                                            key={cat.category}
                                            onClick={() => {
                                                setSelectedCategory(cat.category);
                                                setActiveTab('product_sales');
                                            }}
                                            className="p-4 rounded-xl border border-gray-200 hover:border-primary hover:shadow-xs transition-all cursor-pointer relative group bg-white"
                                        >
                                            <div className="flex items-start justify-between gap-2 mb-2">
                                                <span className="font-bold text-sm text-gray-900 group-hover:text-primary transition-colors truncate" title={cat.category}>
                                                    {cat.category}
                                                </span>
                                                <span className="text-[11px] font-bold text-gray-400 group-hover:text-primary transition-colors shrink-0">
                                                    {cat.totalSold} sold
                                                </span>
                                            </div>

                                            <div className="mt-1">
                                                <div className="text-xs text-gray-500 font-medium">Total Sale</div>
                                                <div className="text-2xl font-black text-blue-600 tracking-tight">
                                                    {currency}{cat.revenue.toFixed(2)}
                                                </div>
                                            </div>

                                            {/* Share of Sales Bar */}
                                            <div className="mt-3">
                                                <div className="flex justify-between items-center text-[11px] text-gray-500 mb-1">
                                                    <span>Share of Sales</span>
                                                    <span className="font-bold text-gray-700">{cat.percentage}%</span>
                                                </div>
                                                <div className="w-full bg-gray-100 rounded-full h-1.5 overflow-hidden">
                                                    <div
                                                        className="h-full rounded-full transition-all duration-500 bg-blue-500 group-hover:bg-primary"
                                                        style={{ width: `${Math.min(cat.percentage, 100)}%` }}
                                                    />
                                                </div>
                                            </div>

                                            <div className="mt-3 pt-2.5 border-t border-gray-100 flex items-center justify-between text-[11px]">
                                                <span className="text-gray-500">
                                                    Profit: <strong className="text-green-600 font-bold">{currency}{cat.profit.toFixed(0)}</strong>
                                                </span>
                                                <span className={`px-1.5 py-0.5 rounded font-extrabold text-[10px] ${
                                                    cat.margin >= 50 ? 'bg-green-100 text-green-800' :
                                                    cat.margin >= 20 ? 'bg-amber-100 text-amber-800' :
                                                    'bg-gray-100 text-gray-700'
                                                }`}>
                                                    {cat.margin}% Margin
                                                </span>
                                            </div>
                                        </div>
                                    ))}
                                </div>
                            )}

                            {/* Table Breakdown View */}
                            {categoryViewMode === 'table' && (
                                <div className="overflow-x-auto border border-gray-100 rounded-xl">
                                    <table className="w-full text-left border-collapse">
                                        <thead>
                                            <tr className="bg-gray-50 text-xs text-gray-500 uppercase tracking-wider border-b border-gray-200">
                                                <th className="py-3 px-4 font-bold">Category</th>
                                                <th className="py-3 px-4 font-bold text-center">Items Count</th>
                                                <th className="py-3 px-4 font-bold text-right">Qty Sold</th>
                                                <th className="py-3 px-4 font-bold text-right">Total Sale (Revenue)</th>
                                                <th className="py-3 px-4 font-bold text-right">Total Cost</th>
                                                <th className="py-3 px-4 font-bold text-right">Net Profit</th>
                                                <th className="py-3 px-4 font-bold text-right">Margin %</th>
                                                <th className="py-3 px-4 font-bold text-right">% of Sales</th>
                                                <th className="py-3 px-4 font-bold text-center">Action</th>
                                            </tr>
                                        </thead>
                                        <tbody className="divide-y divide-gray-100 text-sm">
                                            {categoryStats.list.map((cat) => (
                                                <tr 
                                                    key={cat.category}
                                                    className="hover:bg-gray-50/60 transition-colors"
                                                >
                                                    <td className="py-3 px-4 font-bold text-gray-900 flex items-center gap-2">
                                                        <Tag className="w-3.5 h-3.5 text-gray-400" />
                                                        {cat.category}
                                                    </td>
                                                    <td className="py-3 px-4 text-center text-gray-600 font-medium">
                                                        {cat.itemCount}
                                                    </td>
                                                    <td className="py-3 px-4 text-right font-black text-gray-800">
                                                        <span className="bg-gray-100 px-2 py-0.5 rounded-md text-xs">{cat.totalSold}x</span>
                                                    </td>
                                                    <td className="py-3 px-4 text-right font-black text-blue-600">
                                                        {currency}{cat.revenue.toFixed(2)}
                                                    </td>
                                                    <td className="py-3 px-4 text-right font-semibold text-amber-600">
                                                        {currency}{cat.cost.toFixed(2)}
                                                    </td>
                                                    <td className="py-3 px-4 text-right font-extrabold text-green-600">
                                                        {currency}{cat.profit.toFixed(2)}
                                                    </td>
                                                    <td className="py-3 px-4 text-right">
                                                        <span className={`inline-flex px-2 py-0.5 rounded-full text-xs font-bold ${
                                                            cat.margin >= 50 ? 'bg-green-100 text-green-800' :
                                                            cat.margin >= 20 ? 'bg-amber-100 text-amber-800' :
                                                            'bg-red-100 text-red-800'
                                                        }`}>
                                                            {cat.margin}%
                                                        </span>
                                                    </td>
                                                    <td className="py-3 px-4 text-right font-bold text-gray-700">
                                                        {cat.percentage}%
                                                    </td>
                                                    <td className="py-3 px-4 text-center">
                                                        <button
                                                            type="button"
                                                            onClick={() => {
                                                                setSelectedCategory(cat.category);
                                                                setActiveTab('product_sales');
                                                            }}
                                                            className="px-3 py-1 rounded-lg text-xs font-bold bg-primary/10 text-primary hover:bg-primary hover:text-white transition-all shadow-2xs"
                                                        >
                                                            View Items →
                                                        </button>
                                                    </td>
                                                </tr>
                                            ))}
                                        </tbody>
                                        <tfoot>
                                            <tr className="bg-gray-100/80 font-black text-sm border-t-2 border-gray-200">
                                                <td className="py-3 px-4 text-gray-900">Total Across All Categories</td>
                                                <td className="py-3 px-4 text-center text-gray-700">{categoryStats.list.reduce((sum, c) => sum + c.itemCount, 0)}</td>
                                                <td className="py-3 px-4 text-right text-gray-900">{categoryStats.grandSold}x</td>
                                                <td className="py-3 px-4 text-right text-blue-700">{currency}{categoryStats.grandRevenue.toFixed(2)}</td>
                                                <td className="py-3 px-4 text-right text-amber-700">{currency}{categoryStats.grandCost.toFixed(2)}</td>
                                                <td className="py-3 px-4 text-right text-green-700">{currency}{categoryStats.grandProfit.toFixed(2)}</td>
                                                <td className="py-3 px-4 text-right text-gray-800">{categoryStats.grandMargin}%</td>
                                                <td className="py-3 px-4 text-right text-gray-900">100%</td>
                                                <td className="py-3 px-4 text-center">
                                                    <button
                                                        type="button"
                                                        onClick={() => {
                                                            setSelectedCategory('all');
                                                            setActiveTab('product_sales');
                                                        }}
                                                        className="text-xs text-primary font-bold hover:underline"
                                                    >
                                                        View All Items
                                                    </button>
                                                </td>
                                            </tr>
                                        </tfoot>
                                    </table>
                                </div>
                            )}
                        </CardContent>
                    </Card>
                </div>
            )}

            {/* ==================== TAB 4: DELIVERY CHARGES ==================== */}
            {activeTab === 'delivery_charges' && (
                <div className="space-y-6">
                    {/* Delivery KPI Summary Cards */}
                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-5">
                        <Card className="bg-gradient-to-br from-emerald-500 to-green-600 text-white border-0 shadow-md relative overflow-hidden">
                            <CardContent className="p-6">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-bold text-white/80 uppercase tracking-wider mb-1">Collected Delivery Charges</p>
                                        <h3 className="text-3xl font-black">{currency}{(deliverySummary.collectedDeliveryCharges || 0).toFixed(2)}</h3>
                                        <p className="text-xs text-emerald-100 mt-1 font-medium">Total delivery fees collected from customers</p>
                                    </div>
                                    <div className="w-12 h-12 rounded-xl bg-white/20 flex items-center justify-center text-white backdrop-blur-xs">
                                        <Truck className="w-6 h-6" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>

                        <Card className="bg-white border-0 shadow-sm relative overflow-hidden border-l-4 border-l-blue-600">
                            <CardContent className="p-6">
                                <div className="flex justify-between items-start">
                                    <div>
                                        <p className="text-xs font-bold text-gray-500 uppercase tracking-wider mb-1">Total Delivered Orders</p>
                                        <h3 className="text-3xl font-black text-gray-900">{deliverySummary.totalDeliveredOrders || 0}</h3>
                                        <p className="text-xs text-gray-400 mt-1 font-medium">Total home delivery order count</p>
                                    </div>
                                    <div className="w-12 h-12 rounded-xl bg-blue-50 flex items-center justify-center text-blue-600">
                                        <ShoppingBag className="w-6 h-6" />
                                    </div>
                                </div>
                            </CardContent>
                        </Card>
                    </div>

                    {/* Real-time Delivery Search */}
                    <div className="bg-white p-4 rounded-2xl shadow-xs border border-gray-100 flex flex-col sm:flex-row gap-4 items-center justify-between">
                        <div className="relative w-full sm:w-96">
                            <Search className="w-5 h-5 absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
                            <input 
                                type="text"
                                placeholder="Search by Order #, Customer Name, Phone, or Address..."
                                value={deliverySearch}
                                onChange={(e) => setDeliverySearch(e.target.value)}
                                className="w-full pl-10 pr-4 py-2.5 rounded-xl border border-gray-200 focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary text-sm transition-all"
                            />
                        </div>

                        <div className="text-xs font-semibold text-gray-500">
                            Showing <strong className="text-gray-900">{filteredDeliveryOrders.length}</strong> delivery order logs
                        </div>
                    </div>

                    {/* Delivery Orders Log Table */}
                    <Card className="shadow-xs border-gray-100">
                        <CardHeader className="bg-gray-50/60 border-b border-gray-100 py-4">
                            <CardTitle className="text-base font-bold text-gray-800 flex items-center gap-2">
                                <Truck className="w-5 h-5 text-emerald-600" />
                                Delivered Orders & Fee Log
                            </CardTitle>
                        </CardHeader>
                        <CardContent className="p-0">
                            <div className="overflow-x-auto">
                                <table className="w-full text-left border-collapse">
                                    <thead>
                                        <tr className="bg-gray-50 text-xs text-gray-500 uppercase tracking-wider border-b border-gray-100">
                                            <th className="py-3.5 px-5 font-bold">Order #</th>
                                            <th className="py-3.5 px-5 font-bold">Customer Name</th>
                                            <th className="py-3.5 px-5 font-bold">Phone Number</th>
                                            <th className="py-3.5 px-5 font-bold">Delivery Address</th>
                                            <th className="py-3.5 px-5 font-bold text-right">Delivery Fee</th>
                                            <th className="py-3.5 px-5 font-bold text-right">Order Total</th>
                                            <th className="py-3.5 px-5 font-bold text-center">Status</th>
                                            <th className="py-3.5 px-5 font-bold text-right">Date</th>
                                        </tr>
                                    </thead>
                                    <tbody className="divide-y divide-gray-100 text-sm">
                                        {filteredDeliveryOrders.map((order) => (
                                            <tr key={order.id} className="hover:bg-gray-50/60 transition-colors">
                                                <td className="py-3.5 px-5 font-black text-gray-900">#{order.id}</td>
                                                <td className="py-3.5 px-5 font-semibold text-gray-800">{order.customer_name}</td>
                                                <td className="py-3.5 px-5 text-gray-600 font-mono text-xs">{order.customer_phone}</td>
                                                <td className="py-3.5 px-5 text-gray-600 text-xs max-w-xs truncate" title={order.delivery_address}>
                                                    {order.delivery_address}
                                                </td>
                                                <td className="py-3.5 px-5 text-right font-black text-emerald-700 bg-emerald-50/50">
                                                    +{currency}{order.delivery_fee.toFixed(2)}
                                                </td>
                                                <td className="py-3.5 px-5 text-right font-bold text-gray-900">
                                                    {currency}{order.total.toFixed(2)}
                                                </td>
                                                <td className="py-3.5 px-5 text-center">
                                                    <Badge variant={order.payment_status === 'paid' ? 'success' : 'warning'}>
                                                        {order.payment_status.toUpperCase()}
                                                    </Badge>
                                                </td>
                                                <td className="py-3.5 px-5 text-right text-xs text-gray-500 font-medium">
                                                    {order.date}
                                                </td>
                                            </tr>
                                        ))}

                                        {filteredDeliveryOrders.length === 0 && (
                                            <tr>
                                                <td colSpan="8" className="py-12 text-center text-gray-400">
                                                    No delivery orders logged for this time period.
                                                </td>
                                            </tr>
                                        )}
                                    </tbody>
                                </table>
                            </div>
                        </CardContent>
                    </Card>
                </div>
            )}
        </AdminLayout>
    );
}
