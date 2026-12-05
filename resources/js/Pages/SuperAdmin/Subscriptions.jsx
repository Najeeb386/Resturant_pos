import React, { useState, useMemo } from 'react';
import SuperAdminLayout from '../../Layouts/SuperAdminLayout';
import { Card, CardContent } from '../../Components/ui/Card';
import { Badge } from '../../Components/ui/Badge';
import { Button } from '../../Components/ui/Button';
import {
    Search,
    Filter,
    RefreshCw,
    XCircle,
    CheckCircle2,
    Clock,
    AlertTriangle,
    X,
    Layers,
    Sparkles,
    Printer,
    Wallet,
    CheckCircle,
} from 'lucide-react';
import { router, usePage } from '@inertiajs/react';
import { Dialog } from '@headlessui/react';

export default function Subscriptions({ subscriptions = [], plans = [] }) {
    const { currencySymbol = '$', flash } = usePage().props;
    const [searchTerm, setSearchTerm] = useState('');
    const [statusFilter, setStatusFilter] = useState('all');
    const [planFilter, setPlanFilter] = useState('all');
    const [paymentFilter, setPaymentFilter] = useState('all');

    // Unified Renew / Extend Modal State
    const [actionModalOpen, setActionModalOpen] = useState(false);
    const [actionMode, setActionMode] = useState('extend'); // 'extend' | 'renew'
    const [selectedSub, setSelectedSub] = useState(null);
    const [months, setMonths] = useState(1);
    const [isTrial, setIsTrial] = useState(false);
    const [paymentStatus, setPaymentStatus] = useState('paid');
    const [amountDue, setAmountDue] = useState('0');
    const [amountPaid, setAmountPaid] = useState('0');
    const [paymentDueDate, setPaymentDueDate] = useState('');
    const [paymentMethod, setPaymentMethod] = useState('Bank Transfer');
    const [paymentNotes, setPaymentNotes] = useState('');
    const [submittingAction, setSubmittingAction] = useState(false);

    // Collect / Mark Paid Modal State
    const [collectModalOpen, setCollectModalOpen] = useState(false);
    const [collectSub, setCollectSub] = useState(null);
    const [collectAmount, setCollectAmount] = useState('0');
    const [collectMethod, setCollectMethod] = useState('Bank Transfer');
    const [collectNotes, setCollectNotes] = useState('');
    const [submittingCollect, setSubmittingCollect] = useState(false);

    const getTomorrowDate = () => {
        const d = new Date();
        d.setDate(d.getDate() + 1);
        return d.toISOString().split('T')[0];
    };

    // Compute Summary Stats
    const stats = useMemo(() => {
        const total = subscriptions.length;
        let active = 0;
        let expired = 0;
        let cancelled = 0;
        let trials = 0;
        let unpaidCount = 0;
        let pendingReceivables = 0;

        subscriptions.forEach(sub => {
            const isExpired = sub.ends_at && new Date(sub.ends_at) < new Date();
            if (sub.is_trial) {
                trials++;
            }
            if (sub.status === 'cancelled') {
                cancelled++;
            } else if (sub.status === 'expired' || isExpired) {
                expired++;
            } else if (sub.status === 'active') {
                active++;
            }

            const pStatus = sub.payment_status || 'paid';
            if (!sub.is_trial && (pStatus === 'unpaid' || pStatus === 'partial')) {
                unpaidCount++;
                const due = parseFloat(sub.amount_due || 0);
                const paid = parseFloat(sub.amount_paid || 0);
                pendingReceivables += Math.max(0, due - paid);
            }
        });

        return { total, active, expired, cancelled, trials, unpaidCount, pendingReceivables };
    }, [subscriptions]);

    // Real-time Search and Filter Logic
    const filteredSubscriptions = useMemo(() => {
        return subscriptions.filter(sub => {
            const isExpired = sub.ends_at && new Date(sub.ends_at) < new Date();
            const currentStatus = sub.status === 'cancelled'
                ? 'cancelled'
                : (isExpired ? 'expired' : (sub.status || 'active'));
            const pStatus = sub.is_trial ? 'paid' : (sub.payment_status || 'paid');

            const searchLower = searchTerm.toLowerCase();
            const restaurantName = sub.restaurant?.name?.toLowerCase() || '';
            const restaurantEmail = sub.restaurant?.email?.toLowerCase() || '';
            const planName = sub.plan?.name?.toLowerCase() || '';
            const matchesSearch = !searchTerm ||
                restaurantName.includes(searchLower) ||
                restaurantEmail.includes(searchLower) ||
                planName.includes(searchLower);

            const matchesStatus = statusFilter === 'all'
                ? true
                : (statusFilter === 'trial' ? sub.is_trial : currentStatus === statusFilter);

            const matchesPlan = planFilter === 'all' || (sub.plan?.id?.toString() === planFilter.toString());

            const matchesPayment = paymentFilter === 'all'
                ? true
                : (paymentFilter === 'pending_due'
                    ? (!sub.is_trial && (pStatus === 'unpaid' || pStatus === 'partial'))
                    : (!sub.is_trial && pStatus === paymentFilter));

            return matchesSearch && matchesStatus && matchesPlan && matchesPayment;
        });
    }, [subscriptions, searchTerm, statusFilter, planFilter, paymentFilter]);

    const openActionModal = (sub, mode) => {
        const defaultMonths = 1;
        const unitPrice = parseFloat(sub.plan?.price || 0);
        const initialTotal = (unitPrice * defaultMonths).toFixed(2);
        const defaultTrial = mode === 'renew' ? false : !!sub.is_trial;

        setActionMode(mode);
        setSelectedSub(sub);
        setMonths(defaultMonths);
        setIsTrial(defaultTrial);
        setPaymentStatus('paid');
        setAmountDue(defaultTrial ? '0.00' : initialTotal);
        setAmountPaid(defaultTrial ? '0.00' : initialTotal);
        setPaymentDueDate(getTomorrowDate());
        setPaymentMethod('Bank Transfer');
        setPaymentNotes('');
        setActionModalOpen(true);
    };

    const handleMonthsChange = (newMonths) => {
        const m = parseInt(newMonths, 10) || 1;
        setMonths(m);
        if (!isTrial && selectedSub) {
            const total = (parseFloat(selectedSub.plan?.price || 0) * m).toFixed(2);
            setAmountDue(total);
            if (paymentStatus === 'paid') {
                setAmountPaid(total);
            }
        }
    };

    const handleTrialToggle = (checked) => {
        setIsTrial(checked);
        if (checked) {
            setAmountDue('0.00');
            setAmountPaid('0.00');
            setPaymentStatus('paid');
        } else if (selectedSub) {
            const total = (parseFloat(selectedSub.plan?.price || 0) * months).toFixed(2);
            setAmountDue(total);
            setAmountPaid(paymentStatus === 'paid' ? total : '0.00');
        }
    };

    const handlePaymentStatusChange = (nextStatus) => {
        setPaymentStatus(nextStatus);
        if (nextStatus === 'paid') {
            setAmountPaid(amountDue);
        } else if (nextStatus === 'unpaid') {
            setAmountPaid('0.00');
            if (!paymentDueDate) setPaymentDueDate(getTomorrowDate());
        } else if (nextStatus === 'partial') {
            if (!paymentDueDate) setPaymentDueDate(getTomorrowDate());
        }
    };

    const handleActionSubmit = (e) => {
        e.preventDefault();
        if (!selectedSub) return;

        setSubmittingAction(true);
        const endpoint = actionMode === 'renew'
            ? `/admin/subscriptions/${selectedSub.id}/renew`
            : `/admin/subscriptions/${selectedSub.id}/extend`;

        router.post(endpoint, {
            months,
            is_trial: isTrial,
            payment_status: isTrial ? 'paid' : paymentStatus,
            amount_due: isTrial ? 0 : parseFloat(amountDue || 0),
            amount_paid: isTrial ? 0 : (paymentStatus === 'paid' ? parseFloat(amountDue || 0) : parseFloat(amountPaid || 0)),
            payment_due_date: (!isTrial && paymentStatus !== 'paid') ? paymentDueDate : null,
            payment_method: isTrial ? 'Free Trial' : paymentMethod,
            payment_notes: paymentNotes,
        }, {
            onSuccess: () => {
                setActionModalOpen(false);
                setSelectedSub(null);
            },
            onFinish: () => setSubmittingAction(false),
        });
    };

    const openCollectModal = (sub) => {
        const due = parseFloat(sub.amount_due || sub.plan?.price || 0);
        const paid = parseFloat(sub.amount_paid || 0);
        const remaining = Math.max(0, due - paid).toFixed(2);

        setCollectSub(sub);
        setCollectAmount(due.toFixed(2));
        setCollectMethod(sub.payment_method || 'Bank Transfer');
        setCollectNotes(sub.payment_notes || `Remaining ${currencySymbol}${remaining} collected`);
        setCollectModalOpen(true);
    };

    const handleCollectSubmit = (e) => {
        e.preventDefault();
        if (!collectSub) return;

        setSubmittingCollect(true);
        router.post(`/admin/subscriptions/${collectSub.id}/mark-paid`, {
            amount_paid: parseFloat(collectAmount || 0),
            payment_method: collectMethod,
            payment_notes: collectNotes,
        }, {
            onSuccess: () => {
                setCollectModalOpen(false);
                setCollectSub(null);
            },
            onFinish: () => setSubmittingCollect(false),
        });
    };

    const handleCancel = (subId) => {
        if (confirm('Are you sure you want to cancel this subscription? The restaurant will lose access after expiry.')) {
            router.post(`/admin/subscriptions/${subId}/cancel`);
        }
    };

    const clearFilters = () => {
        setSearchTerm('');
        setStatusFilter('all');
        setPlanFilter('all');
        setPaymentFilter('all');
    };

    return (
        <SuperAdminLayout>
            {/* Header */}
            <div className="mb-6 flex flex-col md:flex-row md:items-center justify-between gap-4">
                <div>
                    <h1 className="text-2xl font-bold text-slate-900 mb-1">Subscription Management</h1>
                    <p className="text-slate-500 text-sm">Monitor, renew, extend, track pending payments, and print subscriber invoices.</p>
                </div>
            </div>

            {flash?.success && (
                <div className="mb-6 flex items-center gap-2.5 p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-sm font-medium">
                    <CheckCircle className="w-5 h-5 text-emerald-600 shrink-0" />
                    <span>{flash.success}</span>
                </div>
            )}

            {/* Metrics Overview */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4 mb-6">
                <Card className="border-slate-200 bg-white">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Total</p>
                            <h3 className="text-2xl font-extrabold text-slate-900 mt-1">{stats.total}</h3>
                        </div>
                        <div className="w-11 h-11 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center">
                            <Layers className="w-5 h-5" />
                        </div>
                    </CardContent>
                </Card>

                <Card className="border-slate-200 bg-white">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Active Paid</p>
                            <h3 className="text-2xl font-extrabold text-emerald-600 mt-1">{stats.active - stats.trials}</h3>
                        </div>
                        <div className="w-11 h-11 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center">
                            <CheckCircle2 className="w-5 h-5" />
                        </div>
                    </CardContent>
                </Card>

                <Card className="border-slate-200 bg-white">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Active Trials</p>
                            <h3 className="text-2xl font-extrabold text-purple-600 mt-1">{stats.trials}</h3>
                        </div>
                        <div className="w-11 h-11 rounded-xl bg-purple-50 text-purple-600 flex items-center justify-center">
                            <Sparkles className="w-5 h-5" />
                        </div>
                    </CardContent>
                </Card>

                <Card className="border-slate-200 bg-white">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Expired / Cancelled</p>
                            <h3 className="text-2xl font-extrabold text-amber-600 mt-1">{stats.expired + stats.cancelled}</h3>
                        </div>
                        <div className="w-11 h-11 rounded-xl bg-amber-50 text-amber-600 flex items-center justify-center">
                            <AlertTriangle className="w-5 h-5" />
                        </div>
                    </CardContent>
                </Card>

                <Card className="border-rose-200 bg-rose-50/40">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-rose-700 uppercase tracking-wider">Unpaid / Pay Later</p>
                            <h3 className="text-xl font-extrabold text-rose-600 mt-1">
                                {stats.unpaidCount} <span className="text-xs font-semibold">({currencySymbol}{stats.pendingReceivables.toFixed(0)})</span>
                            </h3>
                        </div>
                        <div className="w-11 h-11 rounded-xl bg-rose-100 text-rose-600 flex items-center justify-center">
                            <Wallet className="w-5 h-5" />
                        </div>
                    </CardContent>
                </Card>
            </div>

            {/* Filter & Realtime Search Controls */}
            <Card className="mb-6 border-slate-200 shadow-xs">
                <CardContent className="p-4">
                    <div className="flex flex-col lg:flex-row gap-4 items-center justify-between">
                        <div className="relative w-full lg:w-80">
                            <Search className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
                            <input
                                type="text"
                                value={searchTerm}
                                onChange={(e) => setSearchTerm(e.target.value)}
                                placeholder="Search by restaurant name, email, plan..."
                                className="w-full pl-10 pr-4 py-2 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-blue-500 focus:bg-white transition-all"
                            />
                            {searchTerm && (
                                <button
                                    onClick={() => setSearchTerm('')}
                                    className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600"
                                >
                                    <X className="w-4 h-4" />
                                </button>
                            )}
                        </div>

                        <div className="flex flex-wrap items-center gap-3 w-full lg:w-auto">
                            <div className="flex items-center gap-2">
                                <Filter className="w-4 h-4 text-slate-400" />
                                <span className="text-xs font-medium text-slate-500 uppercase">Filters:</span>
                            </div>

                            <select
                                value={statusFilter}
                                onChange={(e) => setStatusFilter(e.target.value)}
                                className="bg-slate-50 border border-slate-200 text-slate-700 text-sm rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                            >
                                <option value="all">All Statuses</option>
                                <option value="active">Active</option>
                                <option value="trial">Trial Subscriptions</option>
                                <option value="expired">Expired</option>
                                <option value="cancelled">Cancelled</option>
                            </select>

                            <select
                                value={paymentFilter}
                                onChange={(e) => setPaymentFilter(e.target.value)}
                                className="bg-slate-50 border border-slate-200 text-slate-700 text-sm rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                            >
                                <option value="all">All Payments</option>
                                <option value="pending_due">Unpaid / Partial Due</option>
                                <option value="paid">Paid</option>
                                <option value="unpaid">Unpaid Only</option>
                                <option value="partial">Partial Only</option>
                            </select>

                            <select
                                value={planFilter}
                                onChange={(e) => setPlanFilter(e.target.value)}
                                className="bg-slate-50 border border-slate-200 text-slate-700 text-sm rounded-xl px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                            >
                                <option value="all">All Plans</option>
                                {plans.map(p => (
                                    <option key={p.id} value={p.id}>{p.name}</option>
                                ))}
                            </select>

                            {(searchTerm || statusFilter !== 'all' || planFilter !== 'all' || paymentFilter !== 'all') && (
                                <Button
                                    variant="ghost"
                                    size="sm"
                                    onClick={clearFilters}
                                    className="text-slate-500 hover:text-slate-800 text-xs"
                                >
                                    Clear Filters
                                </Button>
                            )}
                        </div>
                    </div>
                </CardContent>
            </Card>

            {/* Subscriptions Table */}
            <Card className="border-slate-200 shadow-sm overflow-hidden">
                <CardContent className="p-0">
                    <div className="overflow-x-auto">
                        <table className="w-full text-left border-collapse">
                            <thead>
                                <tr className="bg-slate-50/80 border-b border-slate-200">
                                    <th className="py-4 px-5 font-semibold text-slate-600 text-xs uppercase tracking-wider">Restaurant</th>
                                    <th className="py-4 px-5 font-semibold text-slate-600 text-xs uppercase tracking-wider">Plan & Price</th>
                                    <th className="py-4 px-5 font-semibold text-slate-600 text-xs uppercase tracking-wider">Dates</th>
                                    <th className="py-4 px-5 font-semibold text-slate-600 text-xs uppercase tracking-wider">Status</th>
                                    <th className="py-4 px-5 font-semibold text-slate-600 text-xs uppercase tracking-wider">Payment</th>
                                    <th className="py-4 px-5 font-semibold text-slate-600 text-xs uppercase tracking-wider text-right">Actions</th>
                                </tr>
                            </thead>
                            <tbody className="divide-y divide-slate-100">
                                {filteredSubscriptions.length === 0 ? (
                                    <tr>
                                        <td colSpan="6" className="py-12 text-center text-slate-500">
                                            <div className="flex flex-col items-center justify-center">
                                                <AlertTriangle className="w-8 h-8 text-slate-300 mb-2" />
                                                <p className="font-medium text-slate-600">No subscriptions found matching your filters.</p>
                                                <p className="text-xs text-slate-400 mt-1">Try clearing your search term or status filter.</p>
                                            </div>
                                        </td>
                                    </tr>
                                ) : filteredSubscriptions.map(sub => {
                                    const isExpired = sub.ends_at && new Date(sub.ends_at) < new Date();
                                    const currentStatus = sub.status === 'cancelled'
                                        ? 'cancelled'
                                        : (isExpired ? 'expired' : (sub.status || 'active'));
                                    const isTrial = sub.is_trial;
                                    const pStatus = isTrial ? 'paid' : (sub.payment_status || 'paid');
                                    const dueAmt = parseFloat(sub.amount_due || 0);
                                    const paidAmt = parseFloat(sub.amount_paid || 0);
                                    const balanceDue = Math.max(0, dueAmt - paidAmt);

                                    return (
                                        <tr key={sub.id} className="hover:bg-slate-50/50 transition-colors">
                                            {/* Restaurant */}
                                            <td className="py-4 px-5">
                                                <div className="font-bold text-slate-900">{sub.restaurant?.name || 'N/A'}</div>
                                                <div className="text-xs text-slate-500">{sub.restaurant?.email || 'No Email'}</div>
                                            </td>

                                            {/* Plan & Price */}
                                            <td className="py-4 px-5">
                                                <div className="font-semibold text-slate-800 flex items-center gap-1.5">
                                                    <span>{sub.plan?.name || 'Standard'}</span>
                                                    {isTrial && (
                                                        <Badge className="bg-purple-50 text-purple-700 border border-purple-200 text-[10px]">Trial</Badge>
                                                    )}
                                                </div>
                                                <div className="text-xs text-slate-500">
                                                    {isTrial ? (
                                                        <span className="text-purple-600 font-semibold">{currencySymbol}0.00 (Trial)</span>
                                                    ) : (
                                                        <span>{currencySymbol}{sub.plan?.price || '0.00'} / {sub.plan?.billing_cycle || 'month'}</span>
                                                    )}
                                                </div>
                                            </td>

                                            {/* Dates */}
                                            <td className="py-4 px-5 text-xs text-slate-600 space-y-0.5">
                                                <div><span className="text-slate-400">Start:</span> {sub.starts_at ? new Date(sub.starts_at).toLocaleDateString() : 'N/A'}</div>
                                                <div className="font-medium text-slate-800"><span className="text-slate-400 font-normal">End:</span> {sub.ends_at ? new Date(sub.ends_at).toLocaleDateString() : 'N/A'}</div>
                                            </td>

                                            {/* Subscription Status */}
                                            <td className="py-4 px-5">
                                                {currentStatus === 'active' && !isTrial && (
                                                    <Badge className="bg-emerald-50 text-emerald-700 border border-emerald-200">Active Paid</Badge>
                                                )}
                                                {currentStatus === 'active' && isTrial && (
                                                    <Badge className="bg-purple-50 text-purple-700 border border-purple-200">Active Trial</Badge>
                                                )}
                                                {currentStatus === 'expired' && (
                                                    <Badge className="bg-amber-50 text-amber-700 border border-amber-200">Expired</Badge>
                                                )}
                                                {currentStatus === 'cancelled' && (
                                                    <Badge className="bg-rose-50 text-rose-700 border border-rose-200">Cancelled</Badge>
                                                )}
                                            </td>

                                            {/* Payment Status */}
                                            <td className="py-4 px-5">
                                                {isTrial ? (
                                                    <span className="text-xs text-slate-400 font-medium">N/A (Trial)</span>
                                                ) : pStatus === 'paid' ? (
                                                    <div>
                                                        <Badge className="bg-emerald-50 text-emerald-700 border border-emerald-200">Paid</Badge>
                                                        {sub.payment_method && (
                                                            <div className="text-[11px] text-slate-400 mt-0.5">{sub.payment_method}</div>
                                                        )}
                                                    </div>
                                                ) : pStatus === 'partial' ? (
                                                    <div>
                                                        <Badge className="bg-amber-50 text-amber-700 border border-amber-200">Partial</Badge>
                                                        <div className="text-[11px] text-rose-600 font-semibold mt-0.5">
                                                            Due: {currencySymbol}{balanceDue.toFixed(2)}
                                                        </div>
                                                        {sub.payment_due_date && (
                                                            <div className="text-[10px] text-slate-500">By {new Date(sub.payment_due_date).toLocaleDateString()}</div>
                                                        )}
                                                    </div>
                                                ) : (
                                                    <div>
                                                        <Badge className="bg-rose-50 text-rose-700 border border-rose-200">Unpaid / Pay Later</Badge>
                                                        {dueAmt > 0 && (
                                                            <div className="text-[11px] text-rose-600 font-semibold mt-0.5">
                                                                Due: {currencySymbol}{dueAmt.toFixed(2)}
                                                            </div>
                                                        )}
                                                        {sub.payment_due_date && (
                                                            <div className="text-[10px] text-slate-500">Promised: {new Date(sub.payment_due_date).toLocaleDateString()}</div>
                                                        )}
                                                    </div>
                                                )}
                                            </td>

                                            {/* Actions */}
                                            <td className="py-4 px-5 text-right">
                                                <div className="flex items-center justify-end gap-1.5 flex-wrap">
                                                    {!isTrial && (pStatus === 'unpaid' || pStatus === 'partial') && (
                                                        <button
                                                            onClick={() => openCollectModal(sub)}
                                                            title="Record payment received"
                                                            className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold bg-emerald-600 text-white hover:bg-emerald-700 transition-colors"
                                                        >
                                                            <Wallet className="w-3.5 h-3.5" />
                                                            Mark Paid
                                                        </button>
                                                    )}

                                                    {currentStatus === 'expired' && (
                                                        <button
                                                            onClick={() => openActionModal(sub, 'renew')}
                                                            title="Renew subscription with payment tracking"
                                                            className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold bg-emerald-50 text-emerald-700 hover:bg-emerald-100 transition-colors border border-emerald-200"
                                                        >
                                                            <RefreshCw className="w-3.5 h-3.5" />
                                                            Renew
                                                        </button>
                                                    )}

                                                    <button
                                                        onClick={() => openActionModal(sub, 'extend')}
                                                        title="Extend subscription duration"
                                                        className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold bg-blue-50 text-blue-700 hover:bg-blue-100 transition-colors border border-blue-200"
                                                    >
                                                        <Clock className="w-3.5 h-3.5" />
                                                        Extend
                                                    </button>

                                                    <a
                                                        href={`/admin/subscriptions/${sub.id}/invoice`}
                                                        target="_blank"
                                                        rel="noopener noreferrer"
                                                        title="Print or Save PDF Invoice"
                                                        className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold bg-slate-100 text-slate-700 hover:bg-slate-200 transition-colors border border-slate-200"
                                                    >
                                                        <Printer className="w-3.5 h-3.5" />
                                                        Invoice
                                                    </a>

                                                    {currentStatus !== 'cancelled' && (
                                                        <button
                                                            onClick={() => handleCancel(sub.id)}
                                                            title="Cancel subscription"
                                                            className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-lg text-xs font-semibold bg-slate-100 text-slate-600 hover:bg-rose-50 hover:text-rose-600 transition-colors border border-slate-200"
                                                        >
                                                            <XCircle className="w-3.5 h-3.5" />
                                                            Cancel
                                                        </button>
                                                    )}
                                                </div>
                                            </td>
                                        </tr>
                                    );
                                })}
                            </tbody>
                        </table>
                    </div>
                </CardContent>
            </Card>

            {/* Renew / Extend Modal with Payment Handling */}
            <Dialog open={actionModalOpen} onClose={() => setActionModalOpen(false)} className="relative z-50">
                <div className="fixed inset-0 bg-slate-900/60 backdrop-blur-xs" aria-hidden="true" />
                <div className="fixed inset-0 flex items-center justify-center p-4">
                    <Dialog.Panel className="mx-auto max-w-lg w-full bg-white rounded-2xl shadow-xl overflow-hidden max-h-[90vh] flex flex-col">
                        <div className="px-6 py-4 border-b border-slate-100 flex justify-between items-center bg-slate-50">
                            <Dialog.Title className="text-lg font-bold text-slate-800">
                                {actionMode === 'renew' ? 'Renew Subscription & Payment' : 'Extend Subscription & Payment'}
                            </Dialog.Title>
                            <button onClick={() => setActionModalOpen(false)} className="text-slate-400 hover:text-slate-600">
                                <X className="w-5 h-5" />
                            </button>
                        </div>

                        <form onSubmit={handleActionSubmit} className="p-6 space-y-4 overflow-y-auto">
                            <div className="bg-slate-50 p-3 rounded-xl border border-slate-200 flex justify-between items-center">
                                <div>
                                    <div className="text-slate-900 font-bold text-sm">
                                        {selectedSub?.restaurant?.name || 'N/A'}
                                    </div>
                                    <div className="text-xs text-slate-500">
                                        Plan: {selectedSub?.plan?.name || 'Standard'} ({currencySymbol}{selectedSub?.plan?.price || 0}/mo)
                                    </div>
                                </div>
                                <div className="text-right text-xs text-slate-500">
                                    <div>Current Expiry</div>
                                    <div className="font-semibold text-slate-800">
                                        {selectedSub?.ends_at ? new Date(selectedSub.ends_at).toLocaleDateString() : 'None'}
                                    </div>
                                </div>
                            </div>

                            <div>
                                <label className="block text-sm font-medium text-slate-700 mb-1">
                                    Duration (Months)
                                </label>
                                <select
                                    value={months}
                                    onChange={(e) => handleMonthsChange(e.target.value)}
                                    className="w-full border border-slate-200 rounded-xl py-2 px-3 text-slate-800 font-medium focus:ring-2 focus:ring-blue-500"
                                >
                                    <option value={1}>+1 Month</option>
                                    <option value={3}>+3 Months</option>
                                    <option value={6}>+6 Months</option>
                                    <option value={12}>+1 Year (12 Months)</option>
                                    <option value={24}>+2 Years (24 Months)</option>
                                </select>
                            </div>

                            {/* Trial Toggle */}
                            <div className="bg-purple-50/60 p-3 rounded-xl border border-purple-100">
                                <label className="flex items-center gap-2.5 cursor-pointer">
                                    <input
                                        type="checkbox"
                                        checked={isTrial}
                                        onChange={e => handleTrialToggle(e.target.checked)}
                                        className="rounded text-purple-600 focus:ring-purple-500"
                                    />
                                    <div>
                                        <span className="text-sm font-bold text-slate-800">Free Trial Mode</span>
                                        <p className="text-xs text-slate-500">Uncheck to bill as a Paid Subscription and track payment.</p>
                                    </div>
                                </label>
                            </div>

                            {/* Payment Tracking Section */}
                            {!isTrial && (
                                <div className="border border-slate-200 rounded-xl p-4 space-y-3 bg-slate-50/50">
                                    <div className="text-xs font-bold text-slate-700 uppercase tracking-wider">
                                        Payment Handling
                                    </div>

                                    <div>
                                        <label className="block text-xs font-medium text-slate-600 mb-1">Payment Status</label>
                                        <div className="grid grid-cols-3 gap-2">
                                            {[
                                                { id: 'paid', label: 'Paid Now' },
                                                { id: 'unpaid', label: 'Pay Later (Unpaid)' },
                                                { id: 'partial', label: 'Partial Paid' },
                                            ].map(opt => (
                                                <button
                                                    key={opt.id}
                                                    type="button"
                                                    onClick={() => handlePaymentStatusChange(opt.id)}
                                                    className={`py-2 px-2 rounded-lg text-xs font-bold border transition-all ${
                                                        paymentStatus === opt.id
                                                            ? opt.id === 'paid'
                                                                ? 'bg-emerald-600 text-white border-emerald-600'
                                                                : opt.id === 'unpaid'
                                                                    ? 'bg-rose-600 text-white border-rose-600'
                                                                    : 'bg-amber-500 text-white border-amber-500'
                                                            : 'bg-white text-slate-600 border-slate-200 hover:bg-slate-50'
                                                    }`}
                                                >
                                                    {opt.label}
                                                </button>
                                            ))}
                                        </div>
                                    </div>

                                    <div className="grid grid-cols-2 gap-3">
                                        <div>
                                            <label className="block text-xs font-medium text-slate-600 mb-1">
                                                Total Bill ({currencySymbol})
                                            </label>
                                            <input
                                                type="number"
                                                step="0.01"
                                                min="0"
                                                value={amountDue}
                                                onChange={(e) => {
                                                    setAmountDue(e.target.value);
                                                    if (paymentStatus === 'paid') setAmountPaid(e.target.value);
                                                }}
                                                className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm bg-white"
                                                required
                                            />
                                        </div>

                                        {paymentStatus === 'partial' ? (
                                            <div>
                                                <label className="block text-xs font-medium text-slate-600 mb-1">
                                                    Amount Paid Now ({currencySymbol})
                                                </label>
                                                <input
                                                    type="number"
                                                    step="0.01"
                                                    min="0"
                                                    max={amountDue}
                                                    value={amountPaid}
                                                    onChange={(e) => setAmountPaid(e.target.value)}
                                                    className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm bg-white"
                                                    required
                                                />
                                            </div>
                                        ) : (
                                            <div>
                                                <label className="block text-xs font-medium text-slate-600 mb-1">Payment Method</label>
                                                <select
                                                    value={paymentMethod}
                                                    onChange={(e) => setPaymentMethod(e.target.value)}
                                                    className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm bg-white"
                                                >
                                                    <option value="Bank Transfer">Bank Transfer</option>
                                                    <option value="Cash">Cash</option>
                                                    <option value="JazzCash">JazzCash</option>
                                                    <option value="EasyPaisa">EasyPaisa</option>
                                                    <option value="Card">Card</option>
                                                </select>
                                            </div>
                                        )}
                                    </div>

                                    {paymentStatus !== 'paid' && (
                                        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                                            <div>
                                                <label className="block text-xs font-medium text-rose-700 mb-1">
                                                    Promised / Payment Due Date
                                                </label>
                                                <input
                                                    type="date"
                                                    value={paymentDueDate}
                                                    onChange={(e) => setPaymentDueDate(e.target.value)}
                                                    className="w-full border border-rose-200 rounded-lg px-3 py-2 text-sm bg-white"
                                                    required
                                                />
                                            </div>
                                            {paymentStatus === 'partial' && (
                                                <div>
                                                    <label className="block text-xs font-medium text-slate-600 mb-1">Payment Method</label>
                                                    <select
                                                        value={paymentMethod}
                                                        onChange={(e) => setPaymentMethod(e.target.value)}
                                                        className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm bg-white"
                                                    >
                                                        <option value="Bank Transfer">Bank Transfer</option>
                                                        <option value="Cash">Cash</option>
                                                        <option value="JazzCash">JazzCash</option>
                                                        <option value="EasyPaisa">EasyPaisa</option>
                                                        <option value="Card">Card</option>
                                                    </select>
                                                </div>
                                            )}
                                        </div>
                                    )}

                                    <div>
                                        <label className="block text-xs font-medium text-slate-600 mb-1">Payment Notes (Optional)</label>
                                        <input
                                            type="text"
                                            value={paymentNotes}
                                            onChange={(e) => setPaymentNotes(e.target.value)}
                                            placeholder="e.g. Customer promised to pay tomorrow"
                                            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm bg-white"
                                        />
                                    </div>
                                </div>
                            )}

                            <div className="pt-3 border-t border-slate-100 flex justify-end gap-3">
                                <Button type="button" variant="ghost" onClick={() => setActionModalOpen(false)}>
                                    Cancel
                                </Button>
                                <Button type="submit" disabled={submittingAction} className="bg-blue-600 hover:bg-blue-700 text-white">
                                    {submittingAction
                                        ? 'Saving...'
                                        : actionMode === 'renew' ? 'Confirm Renewal' : 'Confirm Extension'}
                                </Button>
                            </div>
                        </form>
                    </Dialog.Panel>
                </div>
            </Dialog>

            {/* Collect / Mark Paid Modal */}
            <Dialog open={collectModalOpen} onClose={() => setCollectModalOpen(false)} className="relative z-50">
                <div className="fixed inset-0 bg-slate-900/60 backdrop-blur-xs" aria-hidden="true" />
                <div className="fixed inset-0 flex items-center justify-center p-4">
                    <Dialog.Panel className="mx-auto max-w-md w-full bg-white rounded-2xl shadow-xl overflow-hidden">
                        <div className="px-6 py-4 border-b border-slate-100 flex justify-between items-center bg-slate-50">
                            <Dialog.Title className="text-lg font-bold text-slate-800">
                                Record Subscription Payment
                            </Dialog.Title>
                            <button onClick={() => setCollectModalOpen(false)} className="text-slate-400 hover:text-slate-600">
                                <X className="w-5 h-5" />
                            </button>
                        </div>

                        <form onSubmit={handleCollectSubmit} className="p-6 space-y-4">
                            <div className="bg-emerald-50/70 p-3 rounded-xl border border-emerald-200">
                                <div className="font-bold text-slate-900 text-sm">{collectSub?.restaurant?.name}</div>
                                <div className="text-xs text-slate-600 mt-0.5">
                                    Total Bill: {currencySymbol}{parseFloat(collectSub?.amount_due || collectSub?.plan?.price || 0).toFixed(2)}
                                </div>
                            </div>

                            <div>
                                <label className="block text-xs font-medium text-slate-700 mb-1">
                                    Total Amount Paid ({currencySymbol})
                                </label>
                                <input
                                    type="number"
                                    step="0.01"
                                    min="0"
                                    value={collectAmount}
                                    onChange={(e) => setCollectAmount(e.target.value)}
                                    className="w-full border border-slate-200 rounded-xl px-3 py-2 text-sm"
                                    required
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-medium text-slate-700 mb-1">Payment Method</label>
                                <select
                                    value={collectMethod}
                                    onChange={(e) => setCollectMethod(e.target.value)}
                                    className="w-full border border-slate-200 rounded-xl px-3 py-2 text-sm bg-white"
                                >
                                    <option value="Bank Transfer">Bank Transfer</option>
                                    <option value="Cash">Cash</option>
                                    <option value="JazzCash">JazzCash</option>
                                    <option value="EasyPaisa">EasyPaisa</option>
                                    <option value="Card">Card</option>
                                </select>
                            </div>

                            <div>
                                <label className="block text-xs font-medium text-slate-700 mb-1">Notes</label>
                                <input
                                    type="text"
                                    value={collectNotes}
                                    onChange={(e) => setCollectNotes(e.target.value)}
                                    className="w-full border border-slate-200 rounded-xl px-3 py-2 text-sm"
                                    placeholder="Reference / receipt note"
                                />
                            </div>

                            <div className="pt-3 border-t border-slate-100 flex justify-end gap-3">
                                <Button type="button" variant="ghost" onClick={() => setCollectModalOpen(false)}>
                                    Cancel
                                </Button>
                                <Button type="submit" disabled={submittingCollect} className="bg-emerald-600 hover:bg-emerald-700 text-white">
                                    {submittingCollect ? 'Saving...' : 'Save Payment'}
                                </Button>
                            </div>
                        </form>
                    </Dialog.Panel>
                </div>
            </Dialog>
        </SuperAdminLayout>
    );
}
