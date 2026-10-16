import React, { useState } from 'react';
import AdminLayout from '../../Layouts/AdminLayout';
import { Card, CardContent } from '../../Components/ui/Card';
import { Button } from '../../Components/ui/Button';
import { router, usePage } from '@inertiajs/react';
import { Dialog } from '@headlessui/react';
import { 
    Globe, Search, Clock, CheckCircle2, XCircle, Truck, ShoppingBag, 
    Printer, Eye, FileText, Filter, AlertCircle, Phone, MapPin, CreditCard, X, Check, Image as ImageIcon
} from 'lucide-react';

export default function WebOrders({ orders, restaurant }) {
    const { flash } = usePage().props;
    const [searchQuery, setSearchQuery] = useState('');
    const [statusFilter, setStatusFilter] = useState('all');
    const [selectedOrderProof, setSelectedOrderProof] = useState(null);

    const currencySymbol = restaurant?.currency_symbol || 'Rs';
    const orderList = orders?.data || orders || [];

    const filteredOrders = orderList.filter(order => {
        const matchesSearch = !searchQuery || 
            (order.order_number && order.order_number.toString().includes(searchQuery)) ||
            (order.customer_name && order.customer_name.toLowerCase().includes(searchQuery.toLowerCase())) ||
            (order.customer_phone && order.customer_phone.includes(searchQuery)) ||
            (order.payment_method && order.payment_method.toLowerCase().includes(searchQuery.toLowerCase()));

        const matchesStatus = statusFilter === 'all' || order.status === statusFilter;

        return matchesSearch && matchesStatus;
    });

    const handleUpdateStatus = (orderId, newStatus, newPaymentStatus = null) => {
        const payload = {};
        if (newStatus) payload.status = newStatus;
        if (newPaymentStatus) payload.payment_status = newPaymentStatus;

        router.post(`/web-orders/${orderId}/status`, payload, {
            preserveScroll: true,
        });
    };

    return (
        <AdminLayout>
            <div className="max-w-7xl mx-auto space-y-6 pb-12">
                {/* Header Strip */}
                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 bg-white p-6 rounded-3xl border border-gray-200 shadow-xs">
                    <div>
                        <div className="flex items-center gap-2">
                            <span className="p-2 bg-orange-50 text-orange-600 rounded-xl">
                                <Globe className="w-5 h-5" />
                            </span>
                            <h1 className="text-2xl font-black text-gray-900 tracking-tight">Web Storefront Orders</h1>
                        </div>
                        <p className="text-xs text-gray-500 mt-1">
                            Live online customer orders placed through your DineDesk website storefront.
                        </p>
                    </div>

                    <div className="flex items-center gap-3">
                        <span className="px-3.5 py-1.5 bg-orange-100 text-orange-800 font-extrabold text-xs rounded-full border border-orange-200">
                            {filteredOrders.length} Online Order(s)
                        </span>
                    </div>
                </div>

                {flash?.message && (
                    <div className="p-4 bg-emerald-50 text-emerald-800 rounded-2xl border border-emerald-200 font-bold text-xs flex items-center gap-2">
                        <CheckCircle2 className="w-4 h-4 text-emerald-600" />
                        {flash.message}
                    </div>
                )}

                {/* Filter & Search Bar */}
                <div className="bg-white p-4 rounded-2xl border border-gray-200 shadow-2xs flex flex-col md:flex-row items-center justify-between gap-3">
                    <div className="relative w-full md:w-80">
                        <Search className="w-4 h-4 absolute left-3.5 top-3 text-gray-400" />
                        <input
                            type="text"
                            placeholder="Search by Ticket #, Name, Phone..."
                            value={searchQuery}
                            onChange={e => setSearchQuery(e.target.value)}
                            className="w-full bg-gray-50 border border-gray-200 rounded-xl pl-9 pr-4 py-2 text-xs font-medium text-gray-900 focus:ring-2 focus:ring-orange-500 outline-none"
                        />
                    </div>

                    <div className="flex items-center gap-2 overflow-x-auto w-full md:w-auto pb-1 md:pb-0">
                        {[
                            { id: 'all', label: 'All Orders' },
                            { id: 'pending', label: '⏳ Pending' },
                            { id: 'kot_fired', label: '👨‍🍳 KOT Fired' },
                            { id: 'dispatched', label: '🛵 Dispatched' },
                            { id: 'completed', label: '✅ Delivered' },
                            { id: 'cancelled', label: '❌ Cancelled' },
                        ].map(st => (
                            <button
                                key={st.id}
                                onClick={() => setStatusFilter(st.id)}
                                className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition-all whitespace-nowrap ${
                                    statusFilter === st.id
                                        ? 'bg-slate-900 text-white shadow-xs'
                                        : 'bg-gray-100 text-gray-600 hover:bg-gray-200'
                                }`}
                            >
                                {st.label}
                            </button>
                        ))}
                    </div>
                </div>

                {/* Orders Cards Grid */}
                <div className="space-y-4">
                    {filteredOrders.map(order => (
                        <div key={order.id} className="bg-white rounded-3xl p-6 border border-gray-200 shadow-sm hover:shadow-md transition-all space-y-4">
                            {/* Card Top Strip */}
                            <div className="flex flex-wrap items-center justify-between gap-3 border-b border-gray-100 pb-4">
                                <div className="flex items-center gap-3">
                                    <div className="w-10 h-10 rounded-2xl bg-orange-600 text-white font-black text-sm flex items-center justify-center shadow-xs">
                                        #{order.order_number}
                                    </div>
                                    <div>
                                        <div className="flex items-center gap-2">
                                            <h3 className="font-extrabold text-base text-gray-900">{order.customer_name || 'Customer'}</h3>
                                            <span className={`px-2.5 py-0.5 rounded-full text-[10px] font-extrabold uppercase ${
                                                order.order_type === 'delivery' ? 'bg-blue-100 text-blue-800' : 'bg-purple-100 text-purple-800'
                                            }`}>
                                                {order.order_type === 'delivery' ? '🚚 Delivery' : '🛍️ Pickup'}
                                            </span>
                                        </div>
                                        <span className="text-xs text-gray-500 font-mono">
                                            Placed at {new Date(order.created_at).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })} • {new Date(order.created_at).toLocaleDateString()}
                                        </span>
                                    </div>
                                </div>

                                <div className="flex items-center gap-2">
                                    {/* Status Badge */}
                                    <span className={`px-3 py-1 rounded-full text-xs font-black uppercase ${
                                        order.status === 'completed' || order.status === 'delivered'
                                            ? 'bg-emerald-100 text-emerald-800 border border-emerald-200'
                                            : order.status === 'cancelled'
                                            ? 'bg-rose-100 text-rose-800 border border-rose-200'
                                            : order.status === 'dispatched'
                                            ? 'bg-blue-100 text-blue-800 border border-blue-200'
                                            : 'bg-amber-100 text-amber-800 border border-amber-200 animate-pulse'
                                    }`}>
                                        {order.status}
                                    </span>

                                    {/* Payment Status Badge */}
                                    <span className={`px-3 py-1 rounded-full text-xs font-black uppercase ${
                                        order.payment_status === 'paid'
                                            ? 'bg-emerald-100 text-emerald-800 border border-emerald-200'
                                            : order.payment_status === 'paid_pending_verification'
                                            ? 'bg-purple-100 text-purple-800 border border-purple-200'
                                            : 'bg-slate-100 text-slate-700 border border-slate-200'
                                    }`}>
                                        {order.payment_method ? order.payment_method.toUpperCase() : 'CASH'} • {order.payment_status}
                                    </span>
                                </div>
                            </div>

                            {/* Main Details Grid */}
                            <div className="grid grid-cols-1 md:grid-cols-12 gap-6">
                                {/* Customer & Delivery info */}
                                <div className="md:col-span-4 space-y-2 text-xs bg-gray-50/70 p-4 rounded-2xl border border-gray-100">
                                    <h4 className="font-extrabold text-gray-900 uppercase tracking-wider text-[11px] mb-1">Customer & Transit Info</h4>
                                    
                                    <div className="flex items-center gap-2 text-gray-700">
                                        <Phone className="w-3.5 h-3.5 text-orange-600 shrink-0" />
                                        <a href={`tel:${order.customer_phone}`} className="font-mono font-bold hover:underline">{order.customer_phone || 'N/A'}</a>
                                    </div>

                                    {order.delivery_address && (
                                        <div className="flex items-start gap-2 text-gray-700 pt-1">
                                            <MapPin className="w-3.5 h-3.5 text-orange-600 shrink-0 mt-0.5" />
                                            <span className="font-medium text-gray-800">{order.delivery_address}</span>
                                        </div>
                                    )}

                                    {order.notes && (
                                        <div className="pt-2 text-[11px] text-gray-500 italic border-t border-gray-200">
                                            Notes: {order.notes}
                                        </div>
                                    )}
                                </div>

                                {/* Items Breakdown */}
                                <div className="md:col-span-5 space-y-2 text-xs bg-gray-50/70 p-4 rounded-2xl border border-gray-100">
                                    <h4 className="font-extrabold text-gray-900 uppercase tracking-wider text-[11px] mb-1">Order Items ({(order.order_items || order.orderItems || []).length})</h4>
                                    <div className="space-y-1.5 max-h-36 overflow-y-auto pr-1">
                                        {(order.order_items || order.orderItems || []).map((item, idx) => (
                                            <div key={idx} className="flex justify-between items-center text-gray-800 font-medium">
                                                <span>{item.quantity}x {item.menu_item?.name || item.name || 'Item'}</span>
                                                <span className="font-mono font-bold">{currencySymbol} {parseFloat(item.price).toFixed(2)}</span>
                                            </div>
                                        ))}
                                    </div>
                                    <div className="pt-2 border-t border-gray-200 flex justify-between font-black text-sm text-gray-900">
                                        <span>Total Payable:</span>
                                        <span className="text-orange-600">{currencySymbol} {parseFloat(order.total).toFixed(2)}</span>
                                    </div>
                                </div>

                                {/* Digital Payment Proof & Verification Card */}
                                <div className="md:col-span-3 space-y-2 text-xs bg-orange-50/40 p-4 rounded-2xl border border-orange-100 flex flex-col justify-between">
                                    <div>
                                        <h4 className="font-extrabold text-orange-950 uppercase tracking-wider text-[11px] mb-1.5 flex items-center gap-1.5">
                                            <CreditCard className="w-3.5 h-3.5 text-orange-600" />
                                            Payment Verification
                                        </h4>

                                        <div className="space-y-1 text-[#565e74]">
                                            <div className="flex justify-between">
                                                <span>Method:</span>
                                                <strong className="text-gray-900 uppercase">{order.payment_method || 'Cash'}</strong>
                                            </div>
                                            {order.transaction_reference && (
                                                <div className="flex justify-between">
                                                    <span>Ref / TRX #:</span>
                                                    <strong className="font-mono text-gray-900">{order.transaction_reference}</strong>
                                                </div>
                                            )}
                                        </div>

                                        {order.payment_proof && (
                                            <div className="mt-2.5">
                                                <button
                                                    onClick={() => setSelectedOrderProof(order)}
                                                    className="w-full py-1.5 px-3 bg-white hover:bg-orange-100 border border-orange-200 rounded-xl text-orange-700 font-bold text-xs flex items-center justify-center gap-1.5 shadow-2xs transition-all"
                                                >
                                                    <ImageIcon className="w-3.5 h-3.5" /> View Payment Proof Image
                                                </button>
                                            </div>
                                        )}
                                    </div>

                                    {/* Payment Status Quick Action */}
                                    {order.payment_status === 'paid_pending_verification' && (
                                        <button
                                            onClick={() => handleUpdateStatus(order.id, order.status, 'paid')}
                                            className="mt-2 w-full py-1.5 bg-emerald-600 hover:bg-emerald-700 text-white font-extrabold text-[11px] rounded-xl shadow-xs transition-all flex items-center justify-center gap-1"
                                        >
                                            <Check className="w-3 h-3" /> Approve Digital Payment
                                        </button>
                                    )}
                                </div>
                            </div>

                            {/* Card Bottom Action Bar */}
                            <div className="flex flex-wrap items-center justify-between gap-3 pt-3 border-t border-gray-100">
                                <div className="flex flex-wrap items-center gap-2">
                                    {order.status === 'pending' && (
                                        <button
                                            onClick={() => handleUpdateStatus(order.id, 'kot_fired')}
                                            className="px-4 py-2 bg-orange-600 hover:bg-orange-700 text-white font-extrabold text-xs rounded-xl shadow-sm transition-all flex items-center gap-1.5"
                                        >
                                            <span>👨‍🍳 Accept & Fire KOT</span>
                                        </button>
                                    )}

                                    {order.status === 'kot_fired' && (
                                        <button
                                            onClick={() => handleUpdateStatus(order.id, 'dispatched')}
                                            className="px-4 py-2 bg-blue-600 hover:bg-blue-700 text-white font-extrabold text-xs rounded-xl shadow-sm transition-all flex items-center gap-1.5"
                                        >
                                            <span>🛵 Dispatch Rider</span>
                                        </button>
                                    )}

                                    {order.status !== 'completed' && order.status !== 'cancelled' && (
                                        <button
                                            onClick={() => handleUpdateStatus(order.id, 'completed', 'paid')}
                                            className="px-4 py-2 bg-emerald-600 hover:bg-emerald-700 text-white font-extrabold text-xs rounded-xl shadow-sm transition-all flex items-center gap-1.5"
                                        >
                                            <span>✅ Mark Delivered / Paid</span>
                                        </button>
                                    )}

                                    {order.status !== 'cancelled' && order.status !== 'completed' && (
                                        <button
                                            onClick={() => handleUpdateStatus(order.id, 'cancelled')}
                                            className="px-3.5 py-2 bg-gray-100 hover:bg-rose-50 text-rose-700 font-bold text-xs rounded-xl transition-all"
                                        >
                                            Cancel Order
                                        </button>
                                    )}
                                </div>

                                <div className="flex items-center gap-2">
                                    <a
                                        href={`/orders/${order.id}/receipt`}
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        className="px-3 py-1.5 bg-gray-100 hover:bg-gray-200 text-gray-800 font-bold text-xs rounded-xl transition-all flex items-center gap-1"
                                    >
                                        <Printer className="w-3.5 h-3.5" /> Receipt
                                    </a>
                                    <a
                                        href={`/orders/${order.id}/kot`}
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        className="px-3 py-1.5 bg-gray-100 hover:bg-gray-200 text-gray-800 font-bold text-xs rounded-xl transition-all flex items-center gap-1"
                                    >
                                        <Printer className="w-3.5 h-3.5" /> KOT Ticket
                                    </a>
                                </div>
                            </div>
                        </div>
                    ))}

                    {filteredOrders.length === 0 && (
                        <div className="bg-white rounded-3xl p-12 text-center border border-gray-200 space-y-3 shadow-xs">
                            <Globe className="w-12 h-12 text-gray-300 mx-auto" />
                            <h3 className="font-extrabold text-base text-gray-900">No Web Orders Found</h3>
                            <p className="text-xs text-gray-500 max-w-sm mx-auto">
                                Online orders placed by customers from your DineDesk web storefront will automatically appear here in real-time.
                            </p>
                        </div>
                    )}
                </div>
            </div>

            {/* Payment Proof Image Modal */}
            {selectedOrderProof && (
                <Dialog open={true} onClose={() => setSelectedOrderProof(null)} className="relative z-50">
                    <div className="fixed inset-0 bg-slate-950/70 backdrop-blur-xs" aria-hidden="true" />
                    <div className="fixed inset-0 flex items-center justify-center p-4">
                        <Dialog.Panel className="mx-auto max-w-lg w-full bg-white rounded-3xl shadow-2xl overflow-hidden p-6 space-y-4">
                            <div className="flex justify-between items-center border-b border-gray-100 pb-3">
                                <h3 className="font-extrabold text-base text-gray-900">
                                    Payment Proof — Order #{selectedOrderProof.order_number}
                                </h3>
                                <button onClick={() => setSelectedOrderProof(null)} className="text-gray-400 hover:text-gray-600">
                                    <X className="w-5 h-5" />
                                </button>
                            </div>

                            <div className="relative rounded-2xl overflow-hidden bg-gray-100 max-h-96 flex items-center justify-center border border-gray-200">
                                <img
                                    src={selectedOrderProof.payment_proof.startsWith('http') ? selectedOrderProof.payment_proof : `/storage/${selectedOrderProof.payment_proof}`}
                                    alt="Payment Screenshot Proof"
                                    className="max-h-96 w-full object-contain"
                                    onError={(e) => {
                                        e.target.style.display = 'none';
                                    }}
                                />
                            </div>

                            <div className="bg-gray-50 p-3.5 rounded-xl border border-gray-200 text-xs space-y-1">
                                <div className="flex justify-between font-bold text-gray-900">
                                    <span>Customer:</span>
                                    <span>{selectedOrderProof.customer_name} ({selectedOrderProof.customer_phone})</span>
                                </div>
                                <div className="flex justify-between text-gray-600">
                                    <span>Payment Method:</span>
                                    <span className="uppercase font-bold text-orange-600">{selectedOrderProof.payment_method}</span>
                                </div>
                                {selectedOrderProof.transaction_reference && (
                                    <div className="flex justify-between text-gray-600">
                                        <span>Reference TRX #:</span>
                                        <span className="font-mono font-bold">{selectedOrderProof.transaction_reference}</span>
                                    </div>
                                )}
                            </div>

                            <div className="flex justify-end gap-2 pt-2">
                                <button
                                    onClick={() => setSelectedOrderProof(null)}
                                    className="px-5 py-2 text-xs font-bold text-gray-600 bg-gray-100 hover:bg-gray-200 rounded-xl"
                                >
                                    Close Preview
                                </button>
                                {selectedOrderProof.payment_status !== 'paid' && (
                                    <button
                                        onClick={() => {
                                            handleUpdateStatus(selectedOrderProof.id, selectedOrderProof.status, 'paid');
                                            setSelectedOrderProof(null);
                                        }}
                                        className="px-5 py-2 text-xs font-bold text-white bg-emerald-600 hover:bg-emerald-700 rounded-xl shadow-sm"
                                    >
                                        Approve Payment
                                    </button>
                                )}
                            </div>
                        </Dialog.Panel>
                    </div>
                </Dialog>
            )}
        </AdminLayout>
    );
}
