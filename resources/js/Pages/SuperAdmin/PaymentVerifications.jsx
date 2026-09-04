import React, { useState, useMemo } from 'react';
import SuperAdminLayout from '../../Layouts/SuperAdminLayout';
import { Card, CardContent } from '../../Components/ui/Card';
import { Badge } from '../../Components/ui/Badge';
import { Button } from '../../Components/ui/Button';
import { 
    CheckCircle2, 
    XCircle, 
    Clock, 
    Search, 
    Filter, 
    Eye, 
    Download, 
    AlertTriangle,
    X,
    FileText,
    Calendar,
    DollarSign,
    Layers,
    Check,
    Ban
} from 'lucide-react';
import { useForm, router, usePage } from '@inertiajs/react';
import { Dialog } from '@headlessui/react';

export default function PaymentVerifications({ proofs = [] }) {
    const { currencySymbol = '$' } = usePage().props;
    const [searchTerm, setSearchTerm] = useState('');
    const [statusFilter, setStatusFilter] = useState('all');

    // Lightbox image modal state
    const [selectedImage, setSelectedImage] = useState(null);

    // Reject Modal state
    const [selectedProofForReject, setSelectedProofForReject] = useState(null);
    const rejectForm = useForm({
        notes: '',
    });

    // Compute Summary Stats
    const stats = useMemo(() => {
        const total = proofs.length;
        let pending = 0;
        let approved = 0;
        let rejected = 0;

        proofs.forEach(p => {
            if (p.status === 'pending') pending++;
            else if (p.status === 'approved') approved++;
            else if (p.status === 'rejected') rejected++;
        });

        return { total, pending, approved, rejected };
    }, [proofs]);

    // Real-time Search and Filter Logic
    const filteredProofs = useMemo(() => {
        return proofs.filter(p => {
            const searchLower = searchTerm.toLowerCase();
            const restaurantName = p.restaurant?.name?.toLowerCase() || '';
            const restaurantEmail = p.restaurant?.email?.toLowerCase() || '';
            const planName = p.plan?.name?.toLowerCase() || '';

            const matchesSearch = !searchTerm || 
                restaurantName.includes(searchLower) || 
                restaurantEmail.includes(searchLower) ||
                planName.includes(searchLower);

            const matchesStatus = statusFilter === 'all' || p.status === statusFilter;

            return matchesSearch && matchesStatus;
        });
    }, [proofs, searchTerm, statusFilter]);

    const handleApprove = (proof) => {
        if (confirm(`Approve payment of ${currencySymbol}${proof.total_amount} for "${proof.restaurant?.name}" and extend subscription by ${proof.months} month(s)?`)) {
            router.post(`/admin/payment-verifications/${proof.id}/approve`);
        }
    };

    const openRejectModal = (proof) => {
        setSelectedProofForReject(proof);
        rejectForm.setData('notes', 'Payment screenshot could not be verified by admin.');
    };

    const submitReject = (e) => {
        e.preventDefault();
        if (!selectedProofForReject) return;

        rejectForm.post(`/admin/payment-verifications/${selectedProofForReject.id}/reject`, {
            onSuccess: () => {
                setSelectedProofForReject(null);
                rejectForm.reset();
            }
        });
    };

    return (
        <SuperAdminLayout>
            {/* Header */}
            <div className="mb-6 flex flex-col md:flex-row md:items-center justify-between gap-4">
                <div>
                    <h1 className="text-2xl font-bold text-slate-900 mb-1">Payment Verifications Portal</h1>
                    <p className="text-slate-500 text-sm">Verify tenant bank payment screenshots, approve renewals, or reject invalid receipts.</p>
                </div>
            </div>

            {/* Metrics Overview */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
                <Card className="border-slate-200 bg-white">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Total Submissions</p>
                            <h3 className="text-2xl font-extrabold text-slate-900 mt-1">{stats.total}</h3>
                        </div>
                        <div className="w-12 h-12 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center">
                            <Layers className="w-6 h-6" />
                        </div>
                    </CardContent>
                </Card>

                <Card className="border-slate-200 bg-white">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Pending Review</p>
                            <h3 className="text-2xl font-extrabold text-amber-600 mt-1">{stats.pending}</h3>
                        </div>
                        <div className="w-12 h-12 rounded-xl bg-amber-50 text-amber-600 flex items-center justify-center">
                            <Clock className="w-6 h-6" />
                        </div>
                    </CardContent>
                </Card>

                <Card className="border-slate-200 bg-white">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Approved</p>
                            <h3 className="text-2xl font-extrabold text-emerald-600 mt-1">{stats.approved}</h3>
                        </div>
                        <div className="w-12 h-12 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center">
                            <CheckCircle2 className="w-6 h-6" />
                        </div>
                    </CardContent>
                </Card>

                <Card className="border-slate-200 bg-white">
                    <CardContent className="p-4 flex items-center justify-between">
                        <div>
                            <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Rejected</p>
                            <h3 className="text-2xl font-extrabold text-rose-600 mt-1">{stats.rejected}</h3>
                        </div>
                        <div className="w-12 h-12 rounded-xl bg-rose-50 text-rose-600 flex items-center justify-center">
                            <XCircle className="w-6 h-6" />
                        </div>
                    </CardContent>
                </Card>
            </div>

            {/* Search & Filter Controls */}
            <Card className="mb-6 border-slate-200 shadow-xs">
                <CardContent className="p-4">
                    <div className="flex flex-col lg:flex-row gap-4 items-center justify-between">
                        <div className="relative w-full lg:w-96">
                            <Search className="w-4 h-4 absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
                            <input
                                type="text"
                                value={searchTerm}
                                onChange={(e) => setSearchTerm(e.target.value)}
                                placeholder="Search restaurant, email, plan..."
                                className="w-full pl-10 pr-4 py-2 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                            />
                            {searchTerm && (
                                <button onClick={() => setSearchTerm('')} className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400">
                                    <X className="w-4 h-4" />
                                </button>
                            )}
                        </div>

                        <div className="flex items-center gap-3 w-full lg:w-auto">
                            <Filter className="w-4 h-4 text-slate-400" />
                            <select
                                value={statusFilter}
                                onChange={(e) => setStatusFilter(e.target.value)}
                                className="bg-slate-50 border border-slate-200 text-slate-700 text-sm rounded-xl px-3 py-2"
                            >
                                <option value="all">All Statuses</option>
                                <option value="pending">Pending</option>
                                <option value="approved">Approved</option>
                                <option value="rejected">Rejected</option>
                            </select>
                        </div>
                    </div>
                </CardContent>
            </Card>

            {/* Verification Table */}
            <Card className="border-slate-200 shadow-sm overflow-hidden">
                <CardContent className="p-0">
                    <div className="overflow-x-auto">
                        <table className="w-full text-left border-collapse">
                            <thead>
                                <tr className="bg-slate-50/80 border-b border-slate-200">
                                    <th className="py-4 px-6 font-semibold text-slate-600 text-xs uppercase tracking-wider">Restaurant</th>
                                    <th className="py-4 px-6 font-semibold text-slate-600 text-xs uppercase tracking-wider">Plan & Duration</th>
                                    <th className="py-4 px-6 font-semibold text-slate-600 text-xs uppercase tracking-wider">Total Amount</th>
                                    <th className="py-4 px-6 font-semibold text-slate-600 text-xs uppercase tracking-wider">Payment Proof</th>
                                    <th className="py-4 px-6 font-semibold text-slate-600 text-xs uppercase tracking-wider">Submitted At</th>
                                    <th className="py-4 px-6 font-semibold text-slate-600 text-xs uppercase tracking-wider">Status</th>
                                    <th className="py-4 px-6 font-semibold text-slate-600 text-xs uppercase tracking-wider text-right">Actions</th>
                                </tr>
                            </thead>
                            <tbody className="divide-y divide-slate-100">
                                {filteredProofs.length === 0 ? (
                                    <tr>
                                        <td colSpan="7" className="py-12 text-center text-slate-500">
                                            <div className="flex flex-col items-center justify-center">
                                                <FileText className="w-8 h-8 text-slate-300 mb-2" />
                                                <p className="font-medium text-slate-600">No payment verification requests found.</p>
                                            </div>
                                        </td>
                                    </tr>
                                ) : filteredProofs.map(proof => (
                                    <tr key={proof.id} className="hover:bg-slate-50/50 transition-colors">
                                        <td className="py-4 px-6">
                                            <div className="font-bold text-slate-900">{proof.restaurant?.name}</div>
                                            <div className="text-xs text-slate-500">{proof.restaurant?.email}</div>
                                        </td>

                                        <td className="py-4 px-6">
                                            <div className="font-semibold text-slate-800">{proof.plan?.name}</div>
                                            <div className="text-xs text-slate-500 font-medium">{proof.months} Month(s)</div>
                                        </td>

                                        <td className="py-4 px-6 font-bold text-emerald-600">
                                            {currencySymbol}{proof.total_amount.toFixed(2)}
                                        </td>

                                        <td className="py-4 px-6">
                                            {proof.proof_image_url ? (
                                                <button
                                                    onClick={() => setSelectedImage(proof.proof_image_url)}
                                                    className="group relative flex items-center gap-2 p-1 border border-slate-200 rounded-xl hover:border-blue-500 transition-all bg-slate-50"
                                                >
                                                    <img 
                                                        src={proof.proof_image_url} 
                                                        alt="Receipt Proof" 
                                                        className="w-10 h-10 object-cover rounded-lg shadow-xs" 
                                                    />
                                                    <span className="text-xs font-semibold text-blue-600 group-hover:underline pr-2">Inspect</span>
                                                </button>
                                            ) : (
                                                <span className="text-xs text-slate-400">No Image</span>
                                            )}
                                        </td>

                                        <td className="py-4 px-6 text-sm text-slate-600">
                                            {proof.submitted_at}
                                        </td>

                                        <td className="py-4 px-6">
                                            {proof.status === 'pending' && <Badge className="bg-amber-50 text-amber-700 border border-amber-200">Pending Review</Badge>}
                                            {proof.status === 'approved' && <Badge className="bg-emerald-50 text-emerald-700 border border-emerald-200">Approved</Badge>}
                                            {proof.status === 'rejected' && <Badge className="bg-rose-50 text-rose-700 border border-rose-200">Rejected</Badge>}
                                        </td>

                                        <td className="py-4 px-6 text-right">
                                            <div className="flex items-center justify-end gap-2">
                                                {proof.status === 'pending' && (
                                                    <>
                                                        <button
                                                            onClick={() => handleApprove(proof)}
                                                            className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs font-semibold bg-emerald-600 text-white hover:bg-emerald-700 shadow-2xs transition-colors"
                                                            title="Approve & Extend Subscription"
                                                        >
                                                            <Check className="w-3.5 h-3.5" />
                                                            Approve
                                                        </button>
                                                        <button
                                                            onClick={() => openRejectModal(proof)}
                                                            className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs font-semibold bg-rose-50 text-rose-600 border border-rose-200 hover:bg-rose-100 transition-colors"
                                                            title="Reject Payment Proof"
                                                        >
                                                            <Ban className="w-3.5 h-3.5" />
                                                            Reject
                                                        </button>
                                                    </>
                                                )}
                                                {proof.status !== 'pending' && (
                                                    <span className="text-xs text-slate-400 font-medium">Processed</span>
                                                )}
                                            </div>
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                </CardContent>
            </Card>

            {/* Screenshot Lightbox Modal */}
            <Dialog open={!!selectedImage} onClose={() => setSelectedImage(null)} className="relative z-50">
                <div className="fixed inset-0 bg-slate-950/80 backdrop-blur-xs" aria-hidden="true" />
                <div className="fixed inset-0 flex items-center justify-center p-4">
                    <Dialog.Panel className="mx-auto max-w-3xl w-full bg-white rounded-2xl shadow-2xl overflow-hidden flex flex-col max-h-[90vh]">
                        <div className="px-6 py-4 border-b border-slate-100 flex justify-between items-center bg-slate-50">
                            <Dialog.Title className="text-lg font-bold text-slate-800">Payment Receipt Screenshot</Dialog.Title>
                            <div className="flex items-center gap-3">
                                {selectedImage && (
                                    <a 
                                        href={selectedImage} 
                                        download 
                                        target="_blank" 
                                        rel="noreferrer"
                                        className="text-xs font-semibold text-blue-600 hover:underline flex items-center gap-1"
                                    >
                                        <Download className="w-4 h-4" /> Download Full Image
                                    </a>
                                )}
                                <button onClick={() => setSelectedImage(null)} className="text-slate-400 hover:text-slate-600">
                                    <X className="w-5 h-5" />
                                </button>
                            </div>
                        </div>
                        <div className="p-4 flex-1 overflow-auto flex justify-center bg-slate-900/5">
                            {selectedImage && (
                                <img src={selectedImage} alt="Payment Proof Full" className="max-w-full h-auto object-contain rounded-xl shadow-md" />
                            )}
                        </div>
                    </Dialog.Panel>
                </div>
            </Dialog>

            {/* Reject Reason Modal */}
            <Dialog open={!!selectedProofForReject} onClose={() => setSelectedProofForReject(null)} className="relative z-50">
                <div className="fixed inset-0 bg-slate-900/60 backdrop-blur-xs" aria-hidden="true" />
                <div className="fixed inset-0 flex items-center justify-center p-4">
                    <Dialog.Panel className="mx-auto max-w-md w-full bg-white rounded-2xl shadow-xl overflow-hidden">
                        <div className="px-6 py-4 border-b border-slate-100 flex justify-between items-center bg-rose-50">
                            <Dialog.Title className="text-lg font-bold text-rose-900">Reject Payment Proof</Dialog.Title>
                            <button onClick={() => setSelectedProofForReject(null)} className="text-slate-400 hover:text-slate-600">
                                <X className="w-5 h-5" />
                            </button>
                        </div>
                        <form onSubmit={submitReject} className="p-6 space-y-4">
                            <div>
                                <label className="block text-sm font-medium text-slate-700 mb-1">
                                    Rejection Reason / Notes for Tenant
                                </label>
                                <textarea
                                    rows="3"
                                    value={rejectForm.data.notes}
                                    onChange={e => rejectForm.setData('notes', e.target.value)}
                                    className="w-full border border-slate-200 rounded-xl p-3 text-sm focus:ring-2 focus:ring-rose-500"
                                    placeholder="Explain why the payment proof was rejected..."
                                    required
                                />
                            </div>

                            <div className="pt-2 flex justify-end gap-3">
                                <Button type="button" variant="ghost" onClick={() => setSelectedProofForReject(null)}>
                                    Cancel
                                </Button>
                                <Button type="submit" disabled={rejectForm.processing} className="bg-rose-600 hover:bg-rose-700 text-white">
                                    Confirm Rejection
                                </Button>
                            </div>
                        </form>
                    </Dialog.Panel>
                </div>
            </Dialog>
        </SuperAdminLayout>
    );
}
