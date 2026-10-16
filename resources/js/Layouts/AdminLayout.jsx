import React, { useState, useEffect, useRef } from 'react';
import { Link, usePage, useForm, router } from '@inertiajs/react';
import { Dialog } from '@headlessui/react';
import { 
    Menu, X, LogOut, LayoutDashboard, ShoppingBag, Utensils, Table, 
    ChefHat, Package, BookOpen, Receipt, BarChart3, Users, Settings, 
    Lock, AlertTriangle, ArrowRight, Mail, Box, ChevronLeft, ChevronRight,
    Landmark, MessageSquare, Upload, CheckCircle2, Clock, DollarSign, Image as ImageIcon, CreditCard,
    Monitor, Smartphone, Download, Globe
} from 'lucide-react';

export default function AdminLayout({ children }) {
    const { 
        auth, 
        tenantSubscription, 
        platformBankSettings, 
        pendingPaymentProof, 
        subscriptionPlans = [],
        currencySymbol = '$',
        pendingWebOrdersCount = 0
    } = usePage().props;

    const user = auth?.user || { name: 'Admin' };
    const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
    const [isPayNowModalOpen, setIsPayNowModalOpen] = useState(false);
    const [imagePreview, setImagePreview] = useState(null);
    const prevWebCountRef = useRef(pendingWebOrdersCount);

    // Automatic real-time polling for new Web Storefront Orders without page reload
    useEffect(() => {
        const interval = setInterval(() => {
            router.reload({
                only: ['pendingWebOrdersCount'],
                preserveScroll: true,
                preserveState: true,
            });
        }, 5000); // Polls every 5 seconds seamlessly

        return () => clearInterval(interval);
    }, []);

    // Persist sidebar collapsed state in localStorage
    const [isCollapsed, setIsCollapsed] = useState(() => {
        if (typeof window !== 'undefined') {
            return localStorage.getItem('sidebar_collapsed') === 'true';
        }
        return false;
    });

    const toggleSidebar = () => {
        setIsCollapsed(prev => {
            const next = !prev;
            if (typeof window !== 'undefined') {
                localStorage.setItem('sidebar_collapsed', String(next));
            }
            return next;
        });
    };

    const isSuperAdmin = tenantSubscription?.isSuperAdmin || Number(user.role_id) === 1;
    const subStatus = tenantSubscription?.status || 'active';
    const allowedFeatures = Array.isArray(tenantSubscription?.features) ? tenantSubscription.features : [];

    // Pay Now Form
    const payForm = useForm({
        plan_id: tenantSubscription?.plan_id || (subscriptionPlans.length > 0 ? subscriptionPlans[0].id : ''),
        months: 1,
        proof_image: null,
    });

    const selectedPlan = subscriptionPlans.find(p => p.id.toString() === payForm.data.plan_id.toString()) 
        || { name: tenantSubscription?.plan_name || 'Standard', price: tenantSubscription?.plan_price || 0 };

    const totalCalculatedAmount = (parseFloat(selectedPlan.price || 0) * parseInt(payForm.data.months || 1)).toFixed(2);

    const handleImageChange = (e) => {
        const file = e.target.files[0];
        if (file) {
            payForm.setData('proof_image', file);
            setImagePreview(URL.createObjectURL(file));
        }
    };

    const submitPaymentProof = (e) => {
        e.preventDefault();
        payForm.post('/subscription/upload-proof', {
            onSuccess: () => {
                setIsPayNowModalOpen(false);
                payForm.reset();
                setImagePreview(null);
            },
        });
    };

    // Construct WhatsApp URL
    const cleanWaNumber = (platformBankSettings?.saas_whatsapp_number || '').replace(/[^0-9]/g, '');
    const waText = encodeURIComponent(
        `Hello SaaS Admin, I am reaching out regarding subscription renewal for ${user.name}. Plan: ${selectedPlan.name}, Duration: ${payForm.data.months} Month(s), Total: ${currencySymbol}${totalCalculatedAmount}. Please verify my payment.`
    );
    const waUrl = cleanWaNumber ? `https://wa.me/${cleanWaNumber}?text=${waText}` : null;

    const allNavigation = [
        { name: 'Dashboard', href: '/dashboard', roles: [2, 3], feature: 'dashboard', icon: LayoutDashboard },
        { name: 'POS Billing', href: '/pos', roles: [2, 3, 4], feature: 'pos_billing', icon: ShoppingBag },
        { name: 'Orders', href: '/orders', roles: [2, 3, 6], feature: 'orders', icon: Receipt },
        { name: 'Web Orders', href: '/web-orders', roles: [2, 3, 6], feature: 'website_builder', icon: Globe },
        { name: 'Tables', href: '/tables', roles: [2, 4], feature: 'tables', icon: Table },
        { name: 'Kitchen', href: '/kitchen', roles: [2, 5], feature: 'kitchen', icon: ChefHat },
        { name: 'Inventory & Stock', href: '/inventory', roles: [2, 3, 5], feature: 'inventory', icon: Package },
        { name: 'Menu', href: '/menu', roles: [2, 3, 4], feature: 'menu', icon: BookOpen },
        {name: 'AI 3D Menu Studio', href: '/menu/3d-studio', roles: [2, 3, 4], feature: 'ai_3d_scanner', icon: Box },
        { name: 'Website Builder', href: '/website-builder', roles: [2], feature: 'website_builder', icon: Globe },
        { name: 'Expenses', href: '/expenses', roles: [2], feature: 'expenses', icon: Utensils },
        { name: 'Reports', href: '/reports', roles: [2], feature: 'reports', icon: BarChart3 },
        { name: 'Staff', href: '/staff', roles: [2], feature: 'staff', icon: Users },
        { name: 'Settings', href: '/settings/profile', roles: [2], feature: 'settings', icon: Settings },
    ];

    const isFeatureAllowed = (featureKey) => {
        if (isSuperAdmin) return true;
        if (featureKey === 'dashboard' || featureKey === 'settings') return true;
        if (subStatus !== 'active') return false;
        return allowedFeatures.some(f => 
            f === featureKey || 
            (typeof f === 'string' && f.toLowerCase().includes(featureKey.replace('_', ' ')))
        );
    };

    const userRoleNavigation = allNavigation.filter(item => item.roles.includes(Number(user.role_id)));
    const navigation = userRoleNavigation.filter(item => isFeatureAllowed(item.feature));

    const currentPath = typeof window !== 'undefined' ? window.location.pathname : '';
    const currentNavItem = allNavigation.find(item => currentPath.startsWith(item.href) && item.href !== '#');
    const isCurrentPageAllowed = !currentNavItem || isFeatureAllowed(currentNavItem.feature);

    return (
        <div className="min-h-screen bg-gray-50 flex">
            {/* Mobile Backdrop */}
            {isMobileMenuOpen && (
                <div 
                    className="fixed inset-0 bg-gray-900/50 backdrop-blur-xs z-30 lg:hidden transition-opacity"
                    onClick={() => setIsMobileMenuOpen(false)}
                />
            )}

            {/* Sidebar */}
            <aside className={`bg-white shadow-xl flex flex-col fixed h-full z-40 transition-all duration-300 left-0 top-0 ${
                isCollapsed ? 'lg:w-20' : 'lg:w-64'
            } ${
                isMobileMenuOpen ? 'w-64 translate-x-0' : '-translate-x-full lg:translate-x-0'
            }`}>
                {/* Header Logo & Collapse Toggle */}
                <div className="flex items-center justify-between px-4 h-20 border-b border-gray-100 relative">
                    <div className="flex items-center gap-3 overflow-hidden">
                        <img src="/images/logo.png" alt="DineDesk Logo" className="w-9 h-9 rounded-xl object-contain shadow-sm shrink-0" />
                        <h1 className={`text-xl font-extrabold tracking-tight text-gray-900 transition-opacity duration-200 ${
                            isCollapsed ? 'lg:hidden' : 'block'
                        }`}>
                            Dine<span className="text-primary">Desk</span>
                        </h1>
                    </div>

                    {/* Desktop Collapse / Expand Toggle Button */}
                    <button 
                        onClick={toggleSidebar}
                        className="hidden lg:flex items-center justify-center w-7 h-7 rounded-full bg-gray-100 hover:bg-primary hover:text-white text-gray-500 shadow-xs transition-colors"
                        title={isCollapsed ? "Expand Sidebar" : "Collapse Sidebar"}
                    >
                        {isCollapsed ? <ChevronRight className="w-4 h-4" /> : <ChevronLeft className="w-4 h-4" />}
                    </button>

                    {/* Mobile Close Button */}
                    <button 
                        onClick={() => setIsMobileMenuOpen(false)}
                        className="lg:hidden p-2 rounded-lg text-gray-400 hover:text-gray-600 hover:bg-gray-100"
                    >
                        <X className="w-5 h-5" />
                    </button>
                </div>
                
                {/* Subscription Status Banner */}
                {!isSuperAdmin && (
                    <div className="px-3 pt-3">
                        <div className={`p-2.5 rounded-xl border text-xs transition-all ${
                            subStatus === 'active' 
                                ? 'bg-emerald-50 border-emerald-100 text-emerald-800' 
                                : 'bg-amber-50 border-amber-200 text-amber-900'
                        }`}>
                            <div className="font-bold flex items-center justify-between">
                                <span className={isCollapsed ? 'lg:hidden' : 'block'}>
                                    {tenantSubscription?.plan_name || 'Subscription'}
                                </span>
                                <span className={`px-1.5 py-0.5 rounded text-[10px] uppercase font-extrabold mx-auto lg:mx-0 ${
                                    subStatus === 'active' ? 'bg-emerald-200 text-emerald-900' : 'bg-amber-200 text-amber-900'
                                }`}>
                                    {subStatus}
                                </span>
                            </div>
                            {tenantSubscription?.ends_at && !isCollapsed && (
                                <div className="text-[11px] opacity-80 mt-1 hidden lg:block">
                                    Expires: {tenantSubscription.ends_at}
                                </div>
                            )}
                        </div>
                    </div>
                )}

                {/* Navigation Links */}
                <nav className="flex-1 px-3 py-4 space-y-1.5 overflow-y-auto overflow-x-hidden">
                    {navigation.map((item) => {
                        const isActive = currentPath.startsWith(item.href);
                        const Icon = item.icon;
                        return (
                            <Link
                                key={item.name}
                                href={item.href}
                                onClick={() => setIsMobileMenuOpen(false)}
                                title={isCollapsed ? item.name : undefined}
                                className={`flex items-center gap-3 px-3.5 py-3 rounded-xl transition-all relative group ${
                                    isActive 
                                    ? 'bg-primary text-white shadow-md shadow-primary/30 font-semibold' 
                                    : 'text-gray-600 hover:bg-orange-50 hover:text-primary'
                                } ${isCollapsed ? 'lg:justify-center' : ''}`}
                            >
                                {Icon && <Icon className={`w-5 h-5 shrink-0 ${isActive ? 'text-white' : 'text-gray-400 group-hover:text-primary'}`} />}
                                <span className={`font-medium text-sm transition-opacity duration-200 whitespace-nowrap ${
                                    isCollapsed ? 'lg:hidden' : 'block'
                                }`}>
                                    {item.name}
                                </span>

                                {item.name === 'Web Orders' && pendingWebOrdersCount > 0 && (
                                    <span className={`ml-auto px-2 py-0.5 text-[11px] font-black rounded-full shadow-2xs transition-all ${
                                        isActive 
                                            ? 'bg-white text-orange-600' 
                                            : 'bg-orange-500 text-white animate-pulse'
                                    } ${isCollapsed ? 'lg:absolute lg:top-2 lg:right-2 lg:w-2.5 lg:h-2.5 lg:p-0 lg:rounded-full' : ''}`}>
                                        {!isCollapsed ? pendingWebOrdersCount : ''}
                                    </span>
                                )}

                                {isCollapsed && (
                                    <div className="hidden lg:group-hover:block absolute left-full ml-2 px-3 py-1.5 bg-gray-900 text-white text-xs font-semibold rounded-lg shadow-lg z-50 whitespace-nowrap flex items-center gap-2">
                                        <span>{item.name}</span>
                                        {item.name === 'Web Orders' && pendingWebOrdersCount > 0 && (
                                            <span className="px-1.5 py-0.2 bg-orange-500 text-white text-[10px] font-bold rounded-full">
                                                {pendingWebOrdersCount}
                                            </span>
                                        )}
                                    </div>
                                )}
                            </Link>
                        );
                    })}
                </nav>

                {/* Logout Button */}
                <div className="p-3 border-t border-gray-100">
                    <Link
                        href="/logout"
                        method="post"
                        as="button"
                        title={isCollapsed ? "Logout" : undefined}
                        className={`flex items-center gap-3 px-3.5 py-3 w-full text-left text-gray-600 rounded-xl hover:bg-red-50 hover:text-red-500 transition-colors relative group ${
                            isCollapsed ? 'lg:justify-center' : ''
                        }`}
                    >
                        <LogOut className="w-5 h-5 text-gray-400 shrink-0 group-hover:text-red-500" />
                        <span className={`font-medium text-sm transition-opacity duration-200 ${
                            isCollapsed ? 'lg:hidden' : 'block'
                        }`}>
                            Logout
                        </span>
                        {isCollapsed && (
                            <div className="hidden lg:group-hover:block absolute left-full ml-2 px-3 py-1.5 bg-red-600 text-white text-xs font-semibold rounded-lg shadow-lg z-50 whitespace-nowrap">
                                Logout
                            </div>
                        )}
                    </Link>
                </div>
            </aside>

            {/* Main Content Area */}
            <div className={`flex-1 flex flex-col min-h-screen w-full min-w-0 transition-all duration-300 ${
                isCollapsed ? 'lg:ml-20' : 'lg:ml-64'
            }`}>
                {/* Top Header */}
                <header className="h-20 bg-white shadow-xs border-b border-gray-100 flex items-center justify-between px-4 sm:px-6 lg:px-8 sticky top-0 z-20">
                    <div className="flex items-center gap-3">
                        <button 
                            onClick={() => setIsMobileMenuOpen(true)}
                            className="lg:hidden p-2.5 rounded-xl text-gray-700 hover:bg-gray-100 border border-gray-200 shadow-2xs"
                            aria-label="Open menu"
                        >
                            <Menu className="w-6 h-6" />
                        </button>
                        
                        <button
                            onClick={toggleSidebar}
                            className="hidden lg:flex items-center justify-center p-2 rounded-xl text-gray-500 hover:text-primary hover:bg-orange-50 border border-gray-200 transition-colors"
                            title={isCollapsed ? "Expand Sidebar" : "Collapse Sidebar"}
                        >
                            {isCollapsed ? <ChevronRight className="w-5 h-5" /> : <ChevronLeft className="w-5 h-5" />}
                        </button>

                        <div>
                            <h2 className="text-base sm:text-xl font-bold text-gray-800 line-clamp-1">Welcome back, {user.name} 👋</h2>
                            <p className="text-xs sm:text-sm text-gray-500 hidden sm:block">Here's what's happening with your store today.</p>
                        </div>
                    </div>

                    <div className="flex items-center gap-3">
                        {/* Download Offline App Buttons on DineDesk Web Header */}
                        <div className="hidden md:flex items-center gap-2 mr-2">
                            <a
                                href="/downloads/dinedesk-setup.exe"
                                target="_blank"
                                rel="noopener noreferrer"
                                download
                                className="flex items-center gap-1.5 px-3 py-1.5 bg-slate-100 hover:bg-orange-50 text-slate-700 hover:text-orange-600 rounded-xl text-xs font-bold border border-slate-200 transition-colors shadow-2xs"
                                title="Download DineDesk Offline App for Windows PC (.exe)"
                            >
                                <Monitor className="w-3.5 h-3.5 text-orange-500" />
                                <span>Desktop App (.exe)</span>
                            </a>
                            <a
                                href="/downloads/dinedesk-app.apk"
                                target="_blank"
                                rel="noopener noreferrer"
                                download
                                className="flex items-center gap-1.5 px-3 py-1.5 bg-slate-100 hover:bg-emerald-50 text-slate-700 hover:text-emerald-600 rounded-xl text-xs font-bold border border-slate-200 transition-colors shadow-2xs"
                                title="Download DineDesk Offline App for Android (.apk)"
                            >
                                <Smartphone className="w-3.5 h-3.5 text-emerald-500" />
                                <span>Android (.apk)</span>
                            </a>
                        </div>

                        <div className="w-10 h-10 rounded-full bg-primary/10 text-primary flex items-center justify-center font-bold text-sm sm:text-base shadow-2xs">
                            {user.name ? user.name.charAt(0).toUpperCase() : 'A'}
                        </div>
                    </div>
                </header>

                {/* Page Content */}
                <main className="flex-1 p-3 sm:p-5 lg:p-6 min-w-0 max-w-full overflow-x-hidden">
                    {subStatus !== 'active' && !isSuperAdmin ? (
                        <div className="max-w-3xl mx-auto my-8 bg-white border border-rose-200 rounded-3xl p-6 sm:p-10 shadow-2xl space-y-6">
                            <div className="text-center">
                                <div className="w-16 h-16 bg-rose-100 text-rose-600 rounded-2xl flex items-center justify-center mx-auto mb-4 shadow-xs">
                                    <AlertTriangle className="w-8 h-8" />
                                </div>
                                <h2 className="text-2xl sm:text-3xl font-extrabold text-slate-900 mb-2">
                                    Subscription Expired
                                </h2>
                                <p className="text-slate-600 text-sm sm:text-base max-w-md mx-auto">
                                    Your subscription plan has expired. To restore full access to POS Billing, Orders & Inventory, please make a bank transfer and submit your payment screenshot.
                                </p>
                            </div>

                            {/* Pending Proof Submission Banner */}
                            {pendingPaymentProof && pendingPaymentProof.status === 'pending' && (
                                <div className="bg-amber-50 border border-amber-200 rounded-2xl p-4 flex items-start gap-3 text-amber-900 text-xs sm:text-sm shadow-2xs">
                                    <Clock className="w-5 h-5 text-amber-600 shrink-0 mt-0.5" />
                                    <div>
                                        <strong className="block text-amber-950 font-bold mb-0.5">Payment Verification Under Review ⏳</strong>
                                        Your payment proof of <span className="font-bold text-amber-900">{currencySymbol}{pendingPaymentProof.total_amount.toFixed(2)}</span> for <span className="font-bold text-amber-900">{pendingPaymentProof.months} Month(s)</span> (submitted on {pendingPaymentProof.submitted_at}) is currently under review by SaaS Admin.
                                    </div>
                                </div>
                            )}

                            {/* Rejection Alert */}
                            {pendingPaymentProof && pendingPaymentProof.status === 'rejected' && (
                                <div className="bg-rose-50 border border-rose-200 rounded-2xl p-4 flex items-start gap-3 text-rose-900 text-xs sm:text-sm shadow-2xs">
                                    <AlertTriangle className="w-5 h-5 text-rose-600 shrink-0 mt-0.5" />
                                    <div>
                                        <strong className="block text-rose-950 font-bold mb-0.5">Previous Payment Proof Rejected ❌</strong>
                                        {pendingPaymentProof.notes && <p className="text-rose-800 font-medium mb-1">Reason: {pendingPaymentProof.notes}</p>}
                                        Please check your transfer details and upload a valid screenshot below.
                                    </div>
                                </div>
                            )}

                            {/* Bank Details Card */}
                            <div className="bg-slate-900 text-white rounded-2xl p-6 shadow-xl space-y-4">
                                <div className="flex items-center justify-between border-b border-slate-800 pb-3">
                                    <div className="flex items-center gap-2">
                                        <Landmark className="w-5 h-5 text-emerald-400" />
                                        <h3 className="font-bold text-base text-white">SaaS Platform Bank Details</h3>
                                    </div>
                                    <span className="text-[11px] font-semibold bg-emerald-500/20 text-emerald-400 px-2.5 py-1 rounded-full border border-emerald-500/30">
                                        Official Transfer Account
                                    </span>
                                </div>

                                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 text-sm">
                                    <div>
                                        <span className="text-slate-400 text-xs block uppercase font-medium">Bank Name</span>
                                        <span className="font-bold text-slate-100">{platformBankSettings?.bank_name || 'Standard Bank'}</span>
                                    </div>
                                    <div>
                                        <span className="text-slate-400 text-xs block uppercase font-medium">Account Title / Owner</span>
                                        <span className="font-bold text-slate-100">{platformBankSettings?.bank_account_name || 'DineDesk Software'}</span>
                                    </div>
                                    <div className="sm:col-span-2 bg-slate-800/80 p-3.5 rounded-xl border border-slate-700/60">
                                        <span className="text-slate-400 text-xs block uppercase font-medium mb-1">Account Number / IBAN</span>
                                        <span className="font-mono font-extrabold text-emerald-400 text-base sm:text-lg select-all tracking-wider">
                                            {platformBankSettings?.bank_account_number || 'N/A'}
                                        </span>
                                    </div>
                                </div>

                                {platformBankSettings?.bank_instructions && (
                                    <p className="text-xs text-slate-400 italic bg-slate-800/40 p-2.5 rounded-lg border border-slate-800">
                                        💡 {platformBankSettings.bank_instructions}
                                    </p>
                                )}
                            </div>

                            {/* Action Buttons: Pay Now & WhatsApp Notify */}
                            <div className="flex flex-col sm:flex-row items-center justify-center gap-3 pt-2">
                                {/* Pay Now Button */}
                                <button
                                    onClick={() => setIsPayNowModalOpen(true)}
                                    className="w-full sm:w-auto px-7 py-3 bg-emerald-600 hover:bg-emerald-700 text-white font-bold rounded-xl shadow-lg shadow-emerald-600/30 transition-all flex items-center justify-center gap-2 text-sm"
                                >
                                    <CreditCard className="w-5 h-5" />
                                    Pay Now & Upload Proof
                                </button>

                                {/* WhatsApp Notify Button */}
                                {waUrl ? (
                                    <a
                                        href={waUrl}
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        className="w-full sm:w-auto px-6 py-3 bg-emerald-50 text-emerald-700 border border-emerald-300 hover:bg-emerald-100 font-bold rounded-xl transition-all flex items-center justify-center gap-2 text-sm"
                                    >
                                        <MessageSquare className="w-5 h-5 text-emerald-600" />
                                        Notify on WhatsApp
                                    </a>
                                ) : (
                                    <div className="text-xs text-slate-400">
                                        (WhatsApp support link unavailable)
                                    </div>
                                )}

                                <Link
                                    href="/logout"
                                    method="post"
                                    as="button"
                                    className="w-full sm:w-auto px-5 py-3 bg-slate-100 text-slate-600 font-medium rounded-xl hover:bg-slate-200 transition-colors text-sm"
                                >
                                    Log Out
                                </Link>
                            </div>
                        </div>
                    ) : isCurrentPageAllowed ? (
                        children
                    ) : (
                        <div className="max-w-2xl mx-auto my-12 bg-white border border-amber-200 rounded-3xl p-8 shadow-xl text-center">
                            <div className="w-16 h-16 bg-amber-100 text-amber-600 rounded-2xl flex items-center justify-center mx-auto mb-4">
                                <Lock className="w-8 h-8" />
                            </div>
                            <h2 className="text-2xl font-bold text-gray-900 mb-2">
                                Feature Not Included in Your Plan
                            </h2>
                            <p className="text-gray-600 mb-6 max-w-md mx-auto">
                                The module "{currentNavItem?.name || 'Feature'}" is not enabled under your current plan ({tenantSubscription?.plan_name || 'Standard'}). Please contact the SaaS Administrator to upgrade your plan.
                            </p>
                            <div className="flex justify-center gap-4">
                                <Link 
                                    href="/dashboard" 
                                    className="px-6 py-3 bg-gray-900 text-white font-semibold rounded-xl hover:bg-gray-800 transition-colors inline-flex items-center gap-2 text-sm"
                                >
                                    Back to Dashboard
                                    <ArrowRight className="w-4 h-4" />
                                </Link>
                            </div>
                        </div>
                    )}
                </main>
            </div>

            {/* Pay Now & Upload Screenshot Modal */}
            <Dialog open={isPayNowModalOpen} onClose={() => setIsPayNowModalOpen(false)} className="relative z-50">
                <div className="fixed inset-0 bg-slate-950/70 backdrop-blur-xs" aria-hidden="true" />
                <div className="fixed inset-0 flex items-center justify-center p-4">
                    <Dialog.Panel className="mx-auto max-w-lg w-full bg-white rounded-2xl shadow-2xl overflow-hidden">
                        <div className="px-6 py-4 border-b border-slate-100 flex justify-between items-center bg-slate-50">
                            <div className="flex items-center gap-2">
                                <CreditCard className="w-5 h-5 text-emerald-600" />
                                <Dialog.Title className="text-lg font-bold text-slate-800">
                                    Renew Subscription & Submit Proof
                                </Dialog.Title>
                            </div>
                            <button onClick={() => setIsPayNowModalOpen(false)} className="text-slate-400 hover:text-slate-600">
                                <X className="w-5 h-5" />
                            </button>
                        </div>

                        <form onSubmit={submitPaymentProof} className="p-6 space-y-4">
                            {/* Plan Selection */}
                            <div className="grid grid-cols-2 gap-4">
                                <div>
                                    <label className="block text-sm font-medium text-slate-700 mb-1">Subscription Plan</label>
                                    <select
                                        value={payForm.data.plan_id}
                                        onChange={e => payForm.setData('plan_id', e.target.value)}
                                        className="w-full border-slate-200 rounded-xl py-2 px-3 text-sm focus:ring-2 focus:ring-emerald-500"
                                        required
                                    >
                                        {subscriptionPlans.map(p => (
                                            <option key={p.id} value={p.id}>
                                                {p.name} ({currencySymbol}{p.price}/mo)
                                            </option>
                                        ))}
                                    </select>
                                </div>

                                <div>
                                    <label className="block text-sm font-medium text-slate-700 mb-1">Renewal Duration</label>
                                    <select
                                        value={payForm.data.months}
                                        onChange={e => payForm.setData('months', parseInt(e.target.value))}
                                        className="w-full border-slate-200 rounded-xl py-2 px-3 text-sm focus:ring-2 focus:ring-emerald-500"
                                        required
                                    >
                                        <option value={1}>1 Month</option>
                                        <option value={2}>2 Months</option>
                                        <option value={3}>3 Months</option>
                                        <option value={6}>6 Months</option>
                                        <option value={12}>12 Months (1 Year)</option>
                                    </select>
                                </div>
                            </div>

                            {/* Price Calculation Banner */}
                            <div className="bg-emerald-50 border border-emerald-200 rounded-xl p-3.5 flex items-center justify-between">
                                <span className="text-xs font-bold text-emerald-900 uppercase tracking-wider">Total Amount Due:</span>
                                <span className="text-xl font-black text-emerald-700">
                                    {currencySymbol}{totalCalculatedAmount}
                                </span>
                            </div>

                            {/* Screenshot Upload Input */}
                            <div>
                                <label className="block text-sm font-medium text-slate-700 mb-1">
                                    Upload Payment Proof Screenshot <span className="text-red-500">*</span>
                                </label>
                                <div className="border-2 border-dashed border-slate-300 rounded-xl p-4 text-center hover:border-emerald-500 transition-colors bg-slate-50 relative cursor-pointer">
                                    <input
                                        type="file"
                                        accept="image/*"
                                        onChange={handleImageChange}
                                        className="absolute inset-0 w-full h-full opacity-0 cursor-pointer"
                                        required
                                    />
                                    {imagePreview ? (
                                        <div className="flex flex-col items-center">
                                            <img src={imagePreview} alt="Receipt Preview" className="h-32 object-contain rounded-lg mb-2 shadow-xs" />
                                            <span className="text-xs text-emerald-600 font-semibold">Click to change screenshot image</span>
                                        </div>
                                    ) : (
                                        <div className="flex flex-col items-center py-2 text-slate-500">
                                            <Upload className="w-8 h-8 text-slate-400 mb-1" />
                                            <span className="text-xs font-semibold text-slate-700">Click or drag image file here</span>
                                            <span className="text-[11px] text-slate-400 mt-0.5">Supports JPG, PNG, WEBP (Max 5MB)</span>
                                        </div>
                                    )}
                                </div>
                                {payForm.errors.proof_image && (
                                    <span className="text-red-500 text-xs block mt-1">{payForm.errors.proof_image}</span>
                                )}
                            </div>

                            <div className="pt-3 border-t border-slate-100 flex justify-between items-center gap-3">
                                {waUrl && (
                                    <a
                                        href={waUrl}
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        className="text-xs font-bold text-emerald-600 hover:underline flex items-center gap-1"
                                    >
                                        <MessageSquare className="w-4 h-4" /> Open WhatsApp
                                    </a>
                                )}
                                <div className="flex gap-2 ml-auto">
                                    <button
                                        type="button"
                                        onClick={() => setIsPayNowModalOpen(false)}
                                        className="px-4 py-2 text-xs font-semibold text-slate-600 hover:bg-slate-100 rounded-xl"
                                    >
                                        Cancel
                                    </button>
                                    <button
                                        type="submit"
                                        disabled={payForm.processing || !payForm.data.proof_image}
                                        className="px-5 py-2.5 bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-bold rounded-xl shadow-md disabled:opacity-50"
                                    >
                                        Submit Payment Proof
                                    </button>
                                </div>
                            </div>
                        </form>
                    </Dialog.Panel>
                </div>
            </Dialog>
        </div>
    );
}
