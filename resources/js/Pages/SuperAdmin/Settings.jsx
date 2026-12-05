import React, { useState } from 'react';
import SuperAdminLayout from '../../Layouts/SuperAdminLayout';
import { useForm, usePage } from '@inertiajs/react';
import { Card, CardContent, CardHeader, CardTitle } from '../../Components/ui/Card';
import { Button } from '../../Components/ui/Button';
import {
    User, Lock, DollarSign, Mail, Send, CheckCircle, AlertCircle,
    Landmark, MessageSquare, Download, Smartphone, Monitor,
    FileText, ShieldCheck, ArrowLeft, ChevronRight
} from 'lucide-react';

export default function Settings({ auth, settings }) {
    const { flash } = usePage().props;
    const [activeSection, setActiveSection] = useState(null);

    // Profile form (Name + SaaS Admin Email)
    const profileForm = useForm({
        name: auth?.user?.name || '',
        email: auth?.user?.email || '',
    });

    // Password form
    const passwordForm = useForm({
        current_password: '',
        password: '',
        password_confirmation: '',
    });

    // Currency form
    const currencyForm = useForm({
        currency: settings?.currency || 'USD',
        currency_symbol: settings?.currency_symbol || '$',
    });

    // Bank & WhatsApp Form
    const bankForm = useForm({
        bank_name: settings?.bank_name || '',
        bank_account_number: settings?.bank_account_number || '',
        bank_account_name: settings?.bank_account_name || '',
        bank_instructions: settings?.bank_instructions || '',
        saas_whatsapp_number: settings?.saas_whatsapp_number || '',
    });

    // SMTP Form
    const smtpForm = useForm({
        mail_host: settings?.mail_host || '',
        mail_port: settings?.mail_port || 587,
        mail_username: settings?.mail_username || '',
        mail_password: settings?.mail_password || '',
        mail_encryption: settings?.mail_encryption || 'tls',
        mail_from_address: settings?.mail_from_address || '',
        mail_from_name: settings?.mail_from_name || 'DineDesk POS',
    });

    // Test Email Form
    const testSmtpForm = useForm({
        test_email: auth?.user?.email || '',
    });

    // Legal & Policy Settings Form
    const policiesForm = useForm({
        privacy_policy: settings?.privacy_policy || '',
        terms_and_conditions: settings?.terms_and_conditions || '',
    });

    // DineDesk Offline App Release & Version Form
    const appReleaseForm = useForm({
        offline_app_version: settings?.offline_app_version || '1.0.0',
        offline_app_release_notes: settings?.offline_app_release_notes || '',
        offline_app_windows_url: settings?.offline_app_windows_url || '',
        offline_app_android_url: settings?.offline_app_android_url || '',
        exe_file: null,
        apk_file: null,
    });

    const updateProfile = (e) => {
        e.preventDefault();
        profileForm.post('/admin/settings/profile', {
            preserveScroll: true,
        });
    };

    const updatePassword = (e) => {
        e.preventDefault();
        passwordForm.post('/admin/settings/password', {
            preserveScroll: true,
            onSuccess: () => passwordForm.reset(),
        });
    };

    const updateCurrency = (e) => {
        e.preventDefault();
        currencyForm.post('/admin/settings/currency', {
            preserveScroll: true,
        });
    };

    const updateBank = (e) => {
        e.preventDefault();
        bankForm.post('/admin/settings/bank', {
            preserveScroll: true,
        });
    };

    const updateSmtp = (e) => {
        e.preventDefault();
        smtpForm.post('/admin/settings/smtp', {
            preserveScroll: true,
        });
    };

    const updatePolicies = (e) => {
        e.preventDefault();
        policiesForm.post('/admin/settings/policies', {
            preserveScroll: true,
        });
    };

    const updateAppRelease = (e) => {
        e.preventDefault();
        appReleaseForm.post('/admin/settings/app-release', {
            preserveScroll: true,
            forceFormData: true,
        });
    };

    const sendTestEmail = (e) => {
        e.preventDefault();
        testSmtpForm.post('/admin/settings/test-smtp', {
            preserveScroll: true,
        });
    };

    const settingCards = [
        {
            id: 'profile',
            title: 'Profile & Admin Email',
            description: 'Update your SaaS Super Admin display name and login email address.',
            icon: User,
            color: 'bg-blue-50 text-blue-600 border-blue-100',
            meta: auth?.user?.email || 'No email set',
        },
        {
            id: 'password',
            title: 'Security & Password',
            description: 'Change your Super Admin account password to keep the portal secure.',
            icon: Lock,
            color: 'bg-slate-100 text-slate-700 border-slate-200',
            meta: 'Account Credentials',
        },
        {
            id: 'currency',
            title: 'Platform Currency',
            description: 'Set default currency code and symbol across plans, billing, and landing page.',
            icon: DollarSign,
            color: 'bg-amber-50 text-amber-600 border-amber-100',
            meta: `${settings?.currency || 'USD'} (${settings?.currency_symbol || '$'})`,
        },
        {
            id: 'bank',
            title: 'Bank & WhatsApp Renewals',
            description: 'Configure bank transfer account details and WhatsApp support for tenant renewals.',
            icon: Landmark,
            color: 'bg-emerald-50 text-emerald-600 border-emerald-100',
            meta: settings?.bank_name || 'Not configured',
        },
        {
            id: 'smtp',
            title: 'SMTP Mail Server',
            description: 'Configure outgoing SMTP server for OTP resets, payment notices, and alerts.',
            icon: Mail,
            color: 'bg-sky-50 text-sky-600 border-sky-100',
            meta: settings?.mail_host || 'Not configured',
        },
        {
            id: 'app-release',
            title: 'Offline App Releases',
            description: 'Upload Windows (.exe) and Android (.apk) POS packages and manage versions.',
            icon: Download,
            color: 'bg-indigo-50 text-indigo-600 border-indigo-100',
            meta: `v${settings?.offline_app_version || '1.0.0'}`,
        },
        {
            id: 'policies',
            title: 'Legal & Policies',
            description: 'Edit public Privacy Policy and Terms & Conditions displayed on the website.',
            icon: ShieldCheck,
            color: 'bg-orange-50 text-orange-600 border-orange-100',
            meta: '/privacy-policy & /terms',
        },
    ];

    const activeCardMeta = settingCards.find(c => c.id === activeSection);

    return (
        <SuperAdminLayout>
            <div className="max-w-5xl mx-auto space-y-6 pb-12">
                {/* Header */}
                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                    <div>
                        <h1 className="text-3xl font-bold text-slate-900">
                            {activeCardMeta ? activeCardMeta.title : 'Settings'}
                        </h1>
                        <p className="text-slate-500 mt-1 text-sm">
                            {activeCardMeta
                                ? activeCardMeta.description
                                : 'Select a settings category below to configure your SaaS platform.'}
                        </p>
                    </div>
                    {activeSection && (
                        <Button
                            type="button"
                            variant="outline"
                            onClick={() => setActiveSection(null)}
                            className="inline-flex items-center gap-2 self-start sm:self-auto"
                        >
                            <ArrowLeft className="w-4 h-4" /> Back to All Settings
                        </Button>
                    )}
                </div>

                {/* Flash Messages */}
                {flash?.success && (
                    <div className="flex items-center gap-2.5 p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-sm font-medium">
                        <CheckCircle className="w-5 h-5 text-emerald-600 shrink-0" />
                        <span>{flash.success}</span>
                    </div>
                )}
                {flash?.error && (
                    <div className="flex items-center gap-2.5 p-4 rounded-xl bg-rose-50 border border-rose-200 text-rose-800 text-sm font-medium">
                        <AlertCircle className="w-5 h-5 text-rose-600 shrink-0" />
                        <span>{flash.error}</span>
                    </div>
                )}

                {/* Card Grid Overview */}
                {!activeSection && (
                    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
                        {settingCards.map((card) => {
                            const IconComponent = card.icon;
                            return (
                                <button
                                    key={card.id}
                                    type="button"
                                    onClick={() => setActiveSection(card.id)}
                                    className="group text-left bg-white border border-slate-200 rounded-2xl p-5 shadow-xs hover:shadow-md hover:border-blue-300 transition-all flex flex-col justify-between gap-4 cursor-pointer"
                                >
                                    <div>
                                        <div className="flex items-start justify-between gap-3 mb-4">
                                            <div className={`w-12 h-12 rounded-xl border flex items-center justify-center ${card.color}`}>
                                                <IconComponent className="w-6 h-6" />
                                            </div>
                                            <span className="text-[11px] font-semibold px-2.5 py-1 rounded-full bg-slate-100 text-slate-600 max-w-[150px] truncate">
                                                {card.meta}
                                            </span>
                                        </div>
                                        <h3 className="text-base font-bold text-slate-900 group-hover:text-blue-600 transition-colors">
                                            {card.title}
                                        </h3>
                                        <p className="text-xs text-slate-500 mt-1.5 leading-relaxed">
                                            {card.description}
                                        </p>
                                    </div>
                                    <div className="pt-3 border-t border-slate-100 flex items-center justify-between text-xs font-semibold text-blue-600">
                                        <span>Configure Settings</span>
                                        <ChevronRight className="w-4 h-4 group-hover:translate-x-1 transition-transform" />
                                    </div>
                                </button>
                            );
                        })}
                    </div>
                )}

                {/* Section: Profile & Admin Email */}
                {activeSection === 'profile' && (
                    <Card>
                        <CardHeader>
                            <CardTitle className="flex items-center gap-2">
                                <User className="w-5 h-5 text-blue-600" /> Profile & SaaS Admin Email
                            </CardTitle>
                        </CardHeader>
                        <CardContent>
                            <form onSubmit={updateProfile} className="space-y-4 max-w-xl">
                                <div>
                                    <label className="block text-sm font-medium text-slate-700 mb-1">Full Name</label>
                                    <input
                                        type="text"
                                        value={profileForm.data.name}
                                        onChange={e => profileForm.setData('name', e.target.value)}
                                        className="w-full border border-slate-300 rounded-lg px-4 py-2.5 focus:outline-none focus:ring-2 focus:ring-blue-500"
                                        required
                                    />
                                    {profileForm.errors.name && (
                                        <p className="text-xs text-rose-600 mt-1">{profileForm.errors.name}</p>
                                    )}
                                </div>

                                <div>
                                    <label className="block text-sm font-medium text-slate-700 mb-1">SaaS Admin Email Address</label>
                                    <input
                                        type="email"
                                        value={profileForm.data.email}
                                        onChange={e => profileForm.setData('email', e.target.value)}
                                        className="w-full border border-slate-300 rounded-lg px-4 py-2.5 focus:outline-none focus:ring-2 focus:ring-blue-500"
                                        required
                                    />
                                    <p className="text-[11px] text-slate-400 mt-1">
                                        Used to log in to the Super Admin Portal (`/admin/login`). Changing this updates your login credentials immediately.
                                    </p>
                                    {profileForm.errors.email && (
                                        <p className="text-xs text-rose-600 mt-1">{profileForm.errors.email}</p>
                                    )}
                                </div>

                                <div className="pt-2">
                                    <Button type="submit" disabled={profileForm.processing}>
                                        {profileForm.processing ? 'Saving...' : 'Save Profile & Email'}
                                    </Button>
                                </div>
                            </form>
                        </CardContent>
                    </Card>
                )}

                {/* Section: Change Password */}
                {activeSection === 'password' && (
                    <Card>
                        <CardHeader>
                            <CardTitle className="flex items-center gap-2">
                                <Lock className="w-5 h-5 text-slate-700" /> Change Password
                            </CardTitle>
                        </CardHeader>
                        <CardContent>
                            <form onSubmit={updatePassword} className="space-y-4 max-w-xl">
                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Current Password</label>
                                        <input
                                            type="password"
                                            value={passwordForm.data.current_password}
                                            onChange={e => passwordForm.setData('current_password', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5"
                                            required
                                        />
                                        {passwordForm.errors.current_password && (
                                            <p className="text-xs text-rose-600 mt-1">{passwordForm.errors.current_password}</p>
                                        )}
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">New Password</label>
                                        <input
                                            type="password"
                                            value={passwordForm.data.password}
                                            onChange={e => passwordForm.setData('password', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5"
                                            required
                                        />
                                        {passwordForm.errors.password && (
                                            <p className="text-xs text-rose-600 mt-1">{passwordForm.errors.password}</p>
                                        )}
                                    </div>
                                </div>

                                <div>
                                    <label className="block text-sm font-medium text-slate-700 mb-1">Confirm New Password</label>
                                    <input
                                        type="password"
                                        value={passwordForm.data.password_confirmation}
                                        onChange={e => passwordForm.setData('password_confirmation', e.target.value)}
                                        className="w-full border border-slate-300 rounded-lg px-4 py-2.5"
                                        required
                                    />
                                </div>

                                <div className="pt-2">
                                    <Button type="submit" disabled={passwordForm.processing}>
                                        {passwordForm.processing ? 'Updating...' : 'Update Password'}
                                    </Button>
                                </div>
                            </form>
                        </CardContent>
                    </Card>
                )}

                {/* Section: Platform Currency Settings */}
                {activeSection === 'currency' && (
                    <Card>
                        <CardHeader>
                            <CardTitle className="flex items-center gap-2">
                                <DollarSign className="w-5 h-5 text-amber-600" /> Platform Currency Settings
                            </CardTitle>
                        </CardHeader>
                        <CardContent>
                            <form onSubmit={updateCurrency} className="space-y-4 max-w-xl">
                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Currency Code</label>
                                        <input
                                            type="text"
                                            value={currencyForm.data.currency}
                                            onChange={e => currencyForm.setData('currency', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5"
                                            placeholder="PKR"
                                            required
                                        />
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Currency Symbol</label>
                                        <input
                                            type="text"
                                            value={currencyForm.data.currency_symbol}
                                            onChange={e => currencyForm.setData('currency_symbol', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5"
                                            placeholder="Rs"
                                            required
                                        />
                                    </div>
                                </div>

                                <div className="pt-2">
                                    <Button type="submit" disabled={currencyForm.processing}>
                                        Save Currency Settings
                                    </Button>
                                </div>
                            </form>
                        </CardContent>
                    </Card>
                )}

                {/* Section: SaaS Bank Details & WhatsApp Support Settings */}
                {activeSection === 'bank' && (
                    <Card className="border-slate-200">
                        <CardHeader>
                            <CardTitle className="flex items-center gap-2">
                                <Landmark className="w-5 h-5 text-emerald-600" /> Bank Account & WhatsApp Details for Renewals
                            </CardTitle>
                        </CardHeader>
                        <CardContent className="space-y-4">
                            <p className="text-xs text-slate-500">
                                Configure your platform bank details and WhatsApp support number. Expired restaurant tenants will see these details on their dashboard to transfer funds and submit payment receipts.
                            </p>

                            <form onSubmit={updateBank} className="space-y-4">
                                <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Bank Name</label>
                                        <input
                                            type="text"
                                            value={bankForm.data.bank_name}
                                            onChange={e => bankForm.setData('bank_name', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm"
                                            placeholder="e.g. Standard Chartered / HBL / Meezan Bank"
                                        />
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Account Title / Owner Name</label>
                                        <input
                                            type="text"
                                            value={bankForm.data.bank_account_name}
                                            onChange={e => bankForm.setData('bank_account_name', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm"
                                            placeholder="e.g. DineDesk POS Software Solutions"
                                        />
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Account Number / IBAN</label>
                                        <input
                                            type="text"
                                            value={bankForm.data.bank_account_number}
                                            onChange={e => bankForm.setData('bank_account_number', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm font-mono"
                                            placeholder="e.g. PK36MEZN00012345678901"
                                        />
                                    </div>
                                </div>

                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1 flex items-center gap-1">
                                            <MessageSquare className="w-4 h-4 text-emerald-600" /> WhatsApp Support Number
                                        </label>
                                        <input
                                            type="text"
                                            value={bankForm.data.saas_whatsapp_number}
                                            onChange={e => bankForm.setData('saas_whatsapp_number', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm font-mono"
                                            placeholder="e.g. +923001234567 or 923001234567"
                                        />
                                        <span className="text-[11px] text-slate-400">Include country code for direct 1-click WhatsApp chat link generation.</span>
                                    </div>

                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Payment Instructions / Notes</label>
                                        <textarea
                                            rows="2"
                                            value={bankForm.data.bank_instructions}
                                            onChange={e => bankForm.setData('bank_instructions', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2 text-sm"
                                            placeholder="e.g. Transfer funds to above account and upload screenshot receipt below."
                                        />
                                    </div>
                                </div>

                                <div className="pt-2">
                                    <Button type="submit" disabled={bankForm.processing} className="bg-emerald-600 hover:bg-emerald-700 text-white">
                                        Save Bank & WhatsApp Details
                                    </Button>
                                </div>
                            </form>
                        </CardContent>
                    </Card>
                )}

                {/* Section: SMTP Mail Server Settings */}
                {activeSection === 'smtp' && (
                    <Card>
                        <CardHeader>
                            <CardTitle className="flex items-center gap-2">
                                <Mail className="w-5 h-5 text-blue-600" /> SMTP Mail Server Configuration
                            </CardTitle>
                        </CardHeader>
                        <CardContent className="space-y-6">
                            <p className="text-xs text-slate-500">
                                Configure your custom SMTP mail credentials to send OTP password resets, notifications, and tenant emails.
                            </p>

                            <form onSubmit={updateSmtp} className="space-y-4">
                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">SMTP Host</label>
                                        <input
                                            type="text"
                                            value={smtpForm.data.mail_host}
                                            onChange={e => smtpForm.setData('mail_host', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm"
                                            placeholder="smtp.gmail.com or mail.yourdomain.com"
                                            required
                                        />
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">SMTP Port</label>
                                        <input
                                            type="number"
                                            value={smtpForm.data.mail_port}
                                            onChange={e => smtpForm.setData('mail_port', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm"
                                            placeholder="587"
                                            required
                                        />
                                    </div>
                                </div>

                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">SMTP Username / Email</label>
                                        <input
                                            type="text"
                                            value={smtpForm.data.mail_username}
                                            onChange={e => smtpForm.setData('mail_username', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm"
                                            placeholder="info@yourdomain.com"
                                            required
                                        />
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">SMTP Password</label>
                                        <input
                                            type="password"
                                            value={smtpForm.data.mail_password}
                                            onChange={e => smtpForm.setData('mail_password', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm"
                                            placeholder="••••••••••••"
                                        />
                                    </div>
                                </div>

                                <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Encryption</label>
                                        <select
                                            value={smtpForm.data.mail_encryption}
                                            onChange={e => smtpForm.setData('mail_encryption', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm bg-white"
                                        >
                                            <option value="tls">TLS (Port 587 / 25)</option>
                                            <option value="ssl">SSL (Port 465)</option>
                                            <option value="null">None</option>
                                        </select>
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">From Address</label>
                                        <input
                                            type="email"
                                            value={smtpForm.data.mail_from_address}
                                            onChange={e => smtpForm.setData('mail_from_address', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm"
                                            placeholder="noreply@yourdomain.com"
                                            required
                                        />
                                    </div>
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">From Sender Name</label>
                                        <input
                                            type="text"
                                            value={smtpForm.data.mail_from_name}
                                            onChange={e => smtpForm.setData('mail_from_name', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm"
                                            placeholder="DineDesk POS"
                                            required
                                        />
                                    </div>
                                </div>

                                <div className="pt-2">
                                    <Button type="submit" disabled={smtpForm.processing}>
                                        Save SMTP Settings
                                    </Button>
                                </div>
                            </form>

                            {/* Test Email Section */}
                            <div className="border-t border-slate-100 pt-5 mt-6">
                                <h4 className="text-sm font-bold text-slate-800 mb-2 flex items-center gap-1.5">
                                    <Send className="w-4 h-4 text-emerald-600" /> Send Test Email
                                </h4>
                                <form onSubmit={sendTestEmail} className="flex flex-col sm:flex-row gap-3 items-end">
                                    <div className="flex-1 w-full">
                                        <label className="block text-xs font-medium text-slate-500 mb-1">Recipient Email</label>
                                        <input
                                            type="email"
                                            value={testSmtpForm.data.test_email}
                                            onChange={e => testSmtpForm.setData('test_email', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2 text-sm"
                                            placeholder="your-email@example.com"
                                            required
                                        />
                                    </div>
                                    <Button type="submit" variant="outline" disabled={testSmtpForm.processing} className="w-full sm:w-auto">
                                        {testSmtpForm.processing ? 'Sending...' : 'Send Test Mail'}
                                    </Button>
                                </form>
                            </div>
                        </CardContent>
                    </Card>
                )}

                {/* Section: DineDesk Offline App Release & Package Management */}
                {activeSection === 'app-release' && (
                    <Card className="border-indigo-100 bg-linear-to-br from-white to-indigo-50/20">
                        <CardHeader>
                            <CardTitle className="flex items-center gap-2 text-indigo-950">
                                <Download className="w-5 h-5 text-indigo-600" /> DineDesk Offline App Release & Package Upload
                            </CardTitle>
                        </CardHeader>
                        <CardContent className="space-y-4">
                            <p className="text-xs text-slate-500">
                                Upload new DineDesk Offline `.apk` and `.exe` installer releases and manage version control. Offline terminals will automatically prompt users when a new version is released.
                            </p>

                            <form onSubmit={updateAppRelease} className="space-y-4">
                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">
                                            Latest App Version Number <span className="text-red-500">*</span>
                                        </label>
                                        <input
                                            type="text"
                                            value={appReleaseForm.data.offline_app_version}
                                            onChange={e => appReleaseForm.setData('offline_app_version', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2.5 text-sm font-mono font-bold"
                                            placeholder="e.g. 1.2.0"
                                            required
                                        />
                                        <span className="text-[11px] text-slate-400">Increment version number (e.g., 1.1.0 to 1.2.0) to trigger auto-update alert on DineDesk Offline terminals.</span>
                                    </div>

                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Release Notes / Changelog</label>
                                        <textarea
                                            rows="2"
                                            value={appReleaseForm.data.offline_app_release_notes}
                                            onChange={e => appReleaseForm.setData('offline_app_release_notes', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-4 py-2 text-sm"
                                            placeholder="e.g. Added multi-station KOT split printing, performance fixes, and 7-day offline lockout security."
                                        />
                                    </div>
                                </div>

                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4 p-4 bg-slate-50 border border-slate-200 rounded-xl">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-800 mb-1 flex items-center gap-1.5">
                                            <Monitor className="w-4 h-4 text-orange-600" /> Windows Desktop Installer (.exe) File Upload
                                        </label>
                                        <input
                                            type="file"
                                            accept=".exe,.zip,.msi"
                                            onChange={e => appReleaseForm.setData('exe_file', e.target.files[0])}
                                            className="w-full text-xs text-slate-600 border border-slate-300 rounded-lg px-3 py-2 bg-white"
                                        />
                                        <span className="text-[11px] text-slate-400 block mt-1">Upload executable installer file directly to server.</span>
                                    </div>

                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Or Windows Download External URL</label>
                                        <input
                                            type="text"
                                            value={appReleaseForm.data.offline_app_windows_url}
                                            onChange={e => appReleaseForm.setData('offline_app_windows_url', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-3 py-2 text-xs font-mono"
                                            placeholder="https://yourdomain.com/downloads/dinedesk-setup.exe"
                                        />
                                    </div>
                                </div>

                                <div className="grid grid-cols-1 md:grid-cols-2 gap-4 p-4 bg-slate-50 border border-slate-200 rounded-xl">
                                    <div>
                                        <label className="block text-sm font-medium text-slate-800 mb-1 flex items-center gap-1.5">
                                            <Smartphone className="w-4 h-4 text-emerald-600" /> Android App Package (.apk) File Upload
                                        </label>
                                        <input
                                            type="file"
                                            accept=".apk,.zip"
                                            onChange={e => appReleaseForm.setData('apk_file', e.target.files[0])}
                                            className="w-full text-xs text-slate-600 border border-slate-300 rounded-lg px-3 py-2 bg-white"
                                        />
                                        <span className="text-[11px] text-slate-400 block mt-1">Upload Android APK package file directly to server.</span>
                                    </div>

                                    <div>
                                        <label className="block text-sm font-medium text-slate-700 mb-1">Or Android Download External URL</label>
                                        <input
                                            type="text"
                                            value={appReleaseForm.data.offline_app_android_url}
                                            onChange={e => appReleaseForm.setData('offline_app_android_url', e.target.value)}
                                            className="w-full border border-slate-300 rounded-lg px-3 py-2 text-xs font-mono"
                                            placeholder="https://yourdomain.com/downloads/dinedesk-app.apk"
                                        />
                                    </div>
                                </div>

                                <div className="pt-2">
                                    <Button type="submit" disabled={appReleaseForm.processing} className="bg-indigo-600 hover:bg-indigo-700 text-white font-bold">
                                        {appReleaseForm.processing ? 'Uploading & Saving Package...' : 'Save App Release & Version Package'}
                                    </Button>
                                </div>
                            </form>
                        </CardContent>
                    </Card>
                )}

                {/* Section: Legal & Policy Pages */}
                {activeSection === 'policies' && (
                    <Card className="border-orange-100 bg-linear-to-br from-white to-orange-50/20">
                        <CardHeader>
                            <CardTitle className="flex items-center gap-2 text-slate-900">
                                <ShieldCheck className="w-5 h-5 text-orange-600" /> Legal & Policy Settings (Privacy Policy & Terms)
                            </CardTitle>
                        </CardHeader>
                        <CardContent className="space-y-4">
                            <p className="text-xs text-slate-500">
                                Directly manage and update the public Privacy Policy and Terms & Conditions pages on your website. Any changes saved here will immediately reflect on <code className="bg-slate-100 px-1.5 py-0.5 rounded text-orange-600 font-semibold">/privacy-policy</code> and <code className="bg-slate-100 px-1.5 py-0.5 rounded text-orange-600 font-semibold">/terms-and-conditions</code>.
                            </p>

                            <form onSubmit={updatePolicies} className="space-y-5">
                                <div>
                                    <label className="block text-sm font-medium text-slate-800 mb-1 flex items-center gap-1.5">
                                        <FileText className="w-4 h-4 text-orange-600" /> Privacy Policy Content
                                    </label>
                                    <textarea
                                        rows="8"
                                        value={policiesForm.data.privacy_policy}
                                        onChange={e => policiesForm.setData('privacy_policy', e.target.value)}
                                        className="w-full border border-slate-300 rounded-lg p-3 text-xs font-sans leading-relaxed focus:ring-2 focus:ring-orange-500 focus:outline-none"
                                        placeholder="Enter your Privacy Policy text, terms, or HTML/markdown formatted content here..."
                                    />
                                    <span className="text-[11px] text-slate-400">Leave blank to display default DineDesk SaaS Privacy Policy.</span>
                                </div>

                                <div>
                                    <label className="block text-sm font-medium text-slate-800 mb-1 flex items-center gap-1.5">
                                        <FileText className="w-4 h-4 text-orange-600" /> Terms & Conditions Content
                                    </label>
                                    <textarea
                                        rows="8"
                                        value={policiesForm.data.terms_and_conditions}
                                        onChange={e => policiesForm.setData('terms_and_conditions', e.target.value)}
                                        className="w-full border border-slate-300 rounded-lg p-3 text-xs font-sans leading-relaxed focus:ring-2 focus:ring-orange-500 focus:outline-none"
                                        placeholder="Enter your Terms & Conditions text, rules, or HTML/markdown formatted content here..."
                                    />
                                    <span className="text-[11px] text-slate-400">Leave blank to display default DineDesk Terms & Conditions.</span>
                                </div>

                                <div className="pt-2">
                                    <Button type="submit" disabled={policiesForm.processing} className="bg-orange-600 hover:bg-orange-700 text-white font-bold">
                                        {policiesForm.processing ? 'Saving Policy Content...' : 'Save Privacy Policy & Terms Content'}
                                    </Button>
                                </div>
                            </form>
                        </CardContent>
                    </Card>
                )}
            </div>
        </SuperAdminLayout>
    );
}
