import { FormEvent, KeyboardEvent, useEffect, useMemo, useState } from 'react';
import { Head, Link, router, useForm, usePage } from '@inertiajs/react';
import {
    AlertCircle,
    AlertTriangle,
    Anchor,
    ArrowLeft,
    Building2,
    CalendarDays,
    Check,
    CheckCircle,
    CheckCircle2,
    CirclePause,
    CircleX,
    Clock,
    Copy,
    DollarSign,
    ExternalLink,
    FileCheck2,
    FileText,
    FileUp,
    Flame,
    Layers,
    LockKeyhole,
    MapPin,
    PackagePlus,
    Plus,
    Printer,
    RotateCcw,
    Save,
    Send,
    Ship as ShipIcon,
    SlidersHorizontal,
    Tag,
    Trash2,
    UserRound,
    X,
} from 'lucide-react';
import AppLayout from '../../Layouts/AppLayout';
import Button, { getButtonClassName } from '../../Components/ui/Button';
import Card from '../../Components/ui/Card';
import StatusBadge from '../../Components/ui/StatusBadge';
import { playSjaChime } from '../../Components/feedback/AudioNotification';
import Modal from '../../Components/overlays/Modal';
import ConfirmDialog from '../../Components/overlays/ConfirmDialog';
import ActionMenu, { type ActionMenuGroup, type ActionMenuItem } from '../../Components/ui/ActionMenu';
import { formatRupiahInput, normalizeRupiahInput } from '../../Components/forms/MoneyInput';
import MoneyInput from '../../Components/forms/MoneyInput';
import PhotoUploadPicker from '../../Components/forms/PhotoUploadPicker';
import RequestWorkflowPanel, {
    RequestItemWorkflowAction,
} from '../../Components/RequestWorkflowPanel';
import Table from '../../Components/tables/Table';
import ShipImage from '../../Components/vessels/ShipImage';
import type { PageProps } from '../../types';
import FormErrorSummary from '../../Components/forms/FormErrorSummary';
import Input from '../../Components/forms/Input';
import Textarea from '../../Components/forms/Textarea';
import Checkbox from '../../Components/forms/Checkbox';
import Select from '../../Components/selects/Select';
import RequirementDate from '../../Components/ui/RequirementDate';
import { toDateInputValue } from '../../lib/formatDate';
import FileViewer, { FileViewerTrigger } from '../../Components/ui/FileViewer';
import { RequestAuditHistory, type RequestHistoryItem } from '../../Components/requests/RequestAuditHistory';
import ItemSubmissionHistoryBadge, { type ItemSubmissionRound } from '../../Components/requests/ItemSubmissionHistoryBadge';

interface ProductOption {
    id: string;
    code: string;
    name: string;
    unit: string;
    item_type: 'jasa' | 'non_jasa';
    hpp_default: number | string;
}

interface VendorOption {
    id: string;
    name: string;
}

interface RequestItem {
    id: string;
    item_name: string;
    unit?: string;
    quantity: number | string;
    hpp_price?: number | string;
    attachment_url?: string | null;
    attachment_is_image?: boolean;
    supplier_invoice_number?: string | null;
    supplier_invoice_date?: string | null;
    supplier_invoice_received_date?: string | null;
    supplier_invoice_due_date?: string | null;
    supplier_invoice_url?: string | null;
    supplier_invoice_is_image?: boolean;
    supplier_invoice_complete?: boolean;
    vendor_invoice_url?: string | null;
    status: string;
    director_status?: string;
    director_notes?: string;
    is_urgent: boolean;
    is_invoiced?: boolean;
    notes?: string;
    required_date?: string | null;
    created_at?: string;
    updated_at?: string;
    vendor?: {
        id: string;
        name: string;
    };
    surplus_source_item_id?: string | null;
    surplus_source_item_name?: string | null;
    surplus_amount?: number | string | null;
    original_hpp_price?: number | string | null;
    submission_count?: number;
    submission_round_label?: string;
    was_previously_unselected?: boolean;
    submission_history?: ItemSubmissionRound[];
    latest_submission_date?: string;
    history_summary?: string;
}

interface JobInfo {
    id: string;
    job_number?: string;
    status?: string;
    eta_at?: string;
    etd_at?: string;
    arrived_at?: string;
    berthed_at?: string;
    departed_at?: string;
    port?: {
        id: string;
        name: string;
        code?: string;
    };
    ship?: {
        id: string;
        name: string;
        imo_number?: string;
        call_sign?: string;
        flag?: string;
        ship_type?: string;
        image?: string | null;
        company?: {
            id: string;
            name: string;
        };
    };
    work_order?: {
        id: string;
        system_number: string;
        client_number?: string;
    };
    completion_note?: {
        id: string;
        document_number: string;
        status: string;
    } | null;
}

interface ShipRequest {
    id: string;
    request_number: string;
    status: string;
    request_date: string;
    created_at: string;
    updated_at?: string;
    completed_at?: string | null;
    forwarded_to_director_at?: string | null;
    director_reviewed_at?: string | null;
    notes?: string;
    service_type?: string;
    ship_id?: string | null;
    port_call_id?: string | null;
    requested_port_call_status?: string | null;
    operational_occurred_at?: string | null;
    ship?: {
        id: string;
        name: string;
        imo_number?: string;
        call_sign?: string;
        flag?: string;
        ship_type?: string;
        image?: string | null;
        company?: {
            id: string;
            name: string;
        };
    };
    company?: {
        id: string;
        name: string;
    };
    port?: {
        id: string;
        name: string;
        code?: string;
    };
    port_call?: JobInfo;
    creator?: {
        id: number;
        name: string;
    };
    items: RequestItem[];
    histories?: RequestHistoryItem[];
    invoices: Array<{
        id: string;
        invoice_number: string;
        invoice_type: string;
        grand_total: number | string;
        status: string;
    }>;
}

interface RequestShowProps {
    job?: JobInfo;
    requests?: ShipRequest[];
    request?: ShipRequest;
    products: ProductOption[];
    vendors: VendorOption[];
    capabilities: {
        can_review_prices: boolean;
        can_decide_items: boolean;
        can_view_hpp: boolean;
        can_create_requests: boolean;
        can_process_requests: boolean;
        can_create_completion_notes: boolean;
        can_print_request_reports: boolean;
        can_complete_spk?: boolean;
        can_reopen_spk?: boolean;
        is_spk_completed?: boolean;
    };
}

const formatRupiah = (value?: number | string): string => {
    const amount = Number(value ?? 0);

    return new Intl.NumberFormat('id-ID', {
        style: 'currency',
        currency: 'IDR',
        minimumFractionDigits: 0,
        maximumFractionDigits: 0,
    }).format(Number.isFinite(amount) ? amount : 0);
};

const parseRupiah = (value?: number | string | null): number => {
    if (typeof value === 'number') return Number.isFinite(value) ? value : 0;
    const digits = String(value ?? '').replace(/\D/g, '');
    return digits ? parseInt(digits, 10) : 0;
};

const formatDateTime = (value?: string | null): string => {
    if (!value) return '-';

    return new Intl.DateTimeFormat('id-ID', {
        day: '2-digit',
        month: 'long',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit',
    }).format(new Date(value));
};

const supplierLabel = (item: RequestItem): string => {
    return item.vendor?.name || 'Tanpa vendor/supplier';
};

const formatDateOnly = (value?: string | null): string => {
    if (!value) return '-';
    return new Intl.DateTimeFormat('id-ID', { day: '2-digit', month: 'long', year: 'numeric' }).format(new Date(value));
};

const MONTHS_ID = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

const formatEtaDateTime = (dateStr?: string | null): string => {
    if (!dateStr) return '-';
    try {
        const d = new Date(dateStr);
        if (isNaN(d.getTime())) return dateStr;

        const day = d.getDate().toString().padStart(2, '0');
        const month = MONTHS_ID[d.getMonth()] || '-';
        const year = d.getFullYear();
        const hours = d.getHours().toString().padStart(2, '0');
        const minutes = d.getMinutes().toString().padStart(2, '0');

        if (hours === '00' && minutes === '00') {
            return `${day} ${month} ${year}  --:--`;
        }

        return `${day} ${month} ${year}  ${hours}:${minutes}`;
    } catch {
        return dateStr;
    }
};

const getEtaParts = (dateStr?: string | null): { date: string; time: string } => {
    if (!dateStr) return { date: 'Belum ditentukan', time: '--:--' };
    try {
        const d = new Date(dateStr);
        if (isNaN(d.getTime())) return { date: dateStr, time: '' };

        const day = d.getDate().toString().padStart(2, '0');
        const month = MONTHS_ID[d.getMonth()] || '-';
        const year = d.getFullYear();
        return {
            date: `${day} ${month} ${year}`,
            time: '',
        };
    } catch {
        return { date: dateStr || '-', time: '' };
    }
};

const requestStatusLabel = (status: string): string =>
    status.trim().toLowerCase() === 'menunggu approval' ? 'Menunggu Approval Admin' : status;

const portCallStatusLabel = (status?: string): string => {
    const normalizedStatus = (status || '').trim().toLowerCase();

    return ({
        scheduled: 'Akan Datang',
        anchored: 'Labuh',
        berthed: 'Sandar',
        departed: 'Selesai',
        cancelled: 'Dibatalkan',
    } as Record<string, string>)[normalizedStatus] || status || 'Belum tersedia';
};

const renderVesselStatusBadge = (status?: string) => {
    const s = (status || '').toLowerCase();
    if (s.includes('anchor') || s.includes('labuh')) {
        return (
            <span className="whitespace-nowrap inline-flex items-center px-3 py-1 rounded-full text-xs font-bold bg-[#FEF3C7] text-[#D97706] shadow-2xs">
                Labuh
            </span>
        );
    }
    if (s.includes('berth') || s.includes('sandar')) {
        return (
            <span className="whitespace-nowrap inline-flex items-center px-3 py-1 rounded-full text-xs font-bold bg-[#FFE7EC] text-[#C62840] border border-rose-200 shadow-2xs">
                Sandar
            </span>
        );
    }
    if (s.includes('sched') || s.includes('datang') || s.includes('akan')) {
        return (
            <span className="whitespace-nowrap inline-flex items-center px-3 py-1 rounded-full text-xs font-bold bg-[#E0F0FF] text-[#0060F4] shadow-2xs">
                Akan Datang
            </span>
        );
    }
    if (s.includes('depart') || s.includes('selesai') || s.includes('finish')) {
        return (
            <span className="whitespace-nowrap inline-flex items-center px-3 py-1 rounded-full text-xs font-bold bg-[#DCF7E8] text-[#087443] shadow-2xs">
                Selesai
            </span>
        );
    }
    return (
        <span className="whitespace-nowrap inline-flex items-center px-3 py-1 rounded-full text-xs font-bold bg-[#E0F0FF] text-[#0060F4] shadow-2xs">
            {status || 'Labuh'}
        </span>
    );
};

const formatServiceType = (type?: string): string => {
    if (!type) return 'Layanan Umum';
    switch (type.toLowerCase()) {
        case 'clearance_in':
            return 'Clearance In (Kedatangan)';
        case 'clearance_out':
            return 'Clearance Out (Keberangkatan)';
        case 'sandar':
            return 'Pelayanan Sandar Kapal';
        case 'labuh':
            return 'Pelayanan Labuh Kapal';
        case 'kebutuhan_kapal':
            return 'Logistik Kebutuhan Kapal';
        default:
            return type
                .replace(/_/g, ' ')
                .replace(/\b\w/g, (char) => char.toUpperCase());
    }
};

function DirectorStatus({
    status,
    itemStatus,
    directorNotes,
}: {
    status?: string;
    itemStatus?: string;
    directorNotes?: string | null;
}) {
    const normalized = status === 'approved' || status === 'rejected' ? status : 'pending';

    if (normalized === 'approved') {
        if (itemStatus === 'dalam_proses') {
            return (
                <span className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border border-violet-200 bg-[#EEE5FF] px-2.5 py-1 text-xs font-bold text-[#6D3CCB] dark:border-violet-800 dark:bg-violet-950/60 dark:text-violet-300">
                    <span className="size-1.5 rounded-full bg-violet-500" />
                    Dalam Proses
                </span>
            );
        }

        if (itemStatus === 'selesai') {
            return (
                <span className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border border-emerald-200 bg-[#DCF7E8] px-2.5 py-1 text-xs font-bold text-[#087443] dark:border-emerald-800 dark:bg-emerald-950/60 dark:text-emerald-300">
                    <span className="size-1.5 rounded-full bg-emerald-500" />
                    Disetujui & Terpenuhi
                </span>
            );
        }

        return (
            <span className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border border-emerald-200 bg-[#DCF7E8] px-2.5 py-1 text-xs font-bold text-[#087443] dark:border-emerald-800 dark:bg-emerald-950/60 dark:text-emerald-300">
                <span className="size-1.5 rounded-full bg-emerald-500" />
                Disetujui Pak Ryan
            </span>
        );
    }

    if (normalized === 'rejected') {
        return (
            <span className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border border-rose-200 bg-[#FFE7EC] px-2.5 py-1 text-xs font-bold text-[#C62840] dark:border-rose-800 dark:bg-rose-950/60 dark:text-rose-300">
                <span className="size-1.5 rounded-full bg-rose-500" />
                Ditolak Pak Ryan
            </span>
        );
    }

    if (itemStatus === 'pending' && directorNotes) {
        return (
            <div className="flex flex-col items-center gap-0.5">
                <span className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border border-amber-300 bg-[#FFF0CC] px-2.5 py-1 text-xs font-bold text-[#A65300] dark:border-amber-800 dark:bg-amber-950/60 dark:text-amber-300">
                    <span className="size-1.5 rounded-full bg-amber-500" />
                    Dikembalikan ke Bu Titik
                </span>
                <span className="text-[10px] font-semibold text-amber-700 dark:text-amber-400">
                    Belum Disetujui
                </span>
            </div>
        );
    }

    const label = itemStatus === 'diajukan_ke_direktur' ? 'Review Pak Ryan' : 'Menunggu Review';

    return (
        <span className="inline-flex items-center gap-1.5 whitespace-nowrap rounded-full border border-amber-200 bg-[#FFF0CC] px-2.5 py-1 text-xs font-bold text-[#A65300] dark:border-amber-800 dark:bg-amber-950/60 dark:text-amber-300">
            <span className="size-1.5 animate-pulse rounded-full bg-amber-500 motion-reduce:animate-none" />
            {label}
        </span>
    );
}

function ItemEvidenceLinks({
    item,
    onEditSupplierInvoice,
}: {
    item: RequestItem;
    onEditSupplierInvoice?: () => void;
}) {
    if (!item.attachment_url && !item.supplier_invoice_url && !item.vendor_invoice_url && !onEditSupplierInvoice) return null;

    return (
        <div className="mt-2 flex flex-wrap items-start gap-2 text-[11px] font-semibold">
            {item.attachment_url && (
                <FileViewerTrigger
                    url={`${item.attachment_url}?view=1`}
                    title={`Bukti item ${item.item_name}`}
                    fileType={item.attachment_is_image ? 'image' : 'pdf'}
                    downloadUrl={item.attachment_url}
                    className="group overflow-hidden rounded-lg border border-[#DCEAF8] bg-white text-[#0060F4] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:border-[#1E3A5F] dark:bg-[#071322] cursor-pointer text-left"
                    aria-label={`Buka bukti item ${item.item_name}`}
                >
                    {item.attachment_is_image ? (
                        <img
                            src={`${item.attachment_url}?view=1`}
                            alt={`Bukti item ${item.item_name}`}
                            className="h-16 w-20 object-cover transition-transform group-hover:scale-105"
                            loading="lazy"
                        />
                    ) : (
                        <span className="inline-flex min-h-8 items-center gap-1 px-2 hover:underline">
                            <FileText aria-hidden="true" className="size-3" /> Bukti item
                        </span>
                    )}
                </FileViewerTrigger>
            )}
            {item.supplier_invoice_url && (
                <FileViewerTrigger
                    url={`${item.supplier_invoice_url}?view=1`}
                    title={`Nota supplier ${item.item_name}`}
                    fileType={item.supplier_invoice_is_image ? 'image' : 'pdf'}
                    downloadUrl={item.supplier_invoice_url}
                    className="group overflow-hidden rounded-lg border border-[#BCE0FD] bg-white text-[#0060F4] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:border-[#1E3A5F] dark:bg-[#071322] cursor-pointer text-left"
                    aria-label={`Buka nota supplier ${item.item_name}`}
                >
                    {item.supplier_invoice_is_image ? (
                        <span className="block">
                            <img
                                src={`${item.supplier_invoice_url}?view=1`}
                                alt={`Nota supplier ${item.item_name}`}
                                className="h-16 w-20 object-cover transition-transform group-hover:scale-105"
                                loading="lazy"
                            />
                            <span className="block max-w-20 truncate px-1.5 py-1 text-center text-[9px]">
                                {item.supplier_invoice_number || 'Nota supplier'}
                            </span>
                        </span>
                    ) : (
                        <span className="inline-flex min-h-8 items-center gap-1 px-2 hover:underline">
                            <FileCheck2 aria-hidden="true" className="size-3" /> Nota supplier
                        </span>
                    )}
                </FileViewerTrigger>
            )}
            {item.vendor_invoice_url && (
                <FileViewerTrigger
                    url={`${item.vendor_invoice_url}?view=1`}
                    title={`Invoice Vendor ${item.item_name}`}
                    fileType="pdf"
                    downloadUrl={item.vendor_invoice_url}
                    className="inline-flex min-h-8 items-center gap-1 text-[#0060F4] hover:underline cursor-pointer"
                >
                    <ExternalLink aria-hidden="true" className="size-3" /> Siap dibayar
                </FileViewerTrigger>
            )}
            {onEditSupplierInvoice && (
                <button
                    type="button"
                    onClick={onEditSupplierInvoice}
                    className={`inline-flex min-h-8 items-center gap-1 rounded-lg border px-2 font-bold focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] ${item.supplier_invoice_complete
                        ? 'border-[#DCEAF8] bg-white text-[#0060F4] hover:border-[#0060F4] dark:border-[#1E3A5F] dark:bg-[#071322]'
                        : 'border-amber-300 bg-amber-50 text-[#A65300] hover:border-amber-500 dark:border-amber-800 dark:bg-amber-950/40 dark:text-amber-300'
                        }`}
                >
                    <FileCheck2 aria-hidden="true" className="size-3" />
                    {item.supplier_invoice_complete ? 'Ubah nota supplier' : 'Unggah nota supplier'}
                </button>
            )}
        </div>
    );
}

function RequestEvidenceGallery({ request }: { request: ShipRequest }) {
    const evidenceItems = (request.items || []).filter((item) => item.attachment_url);

    if (evidenceItems.length === 0) {
        return null;
    }

    return (
        <section
            aria-labelledby={`request-evidence-${request.id}`}
            className="border-t border-[#DCEAF8] bg-[#F8FBFF]/80 px-4 py-3.5 dark:border-[#1E3A5F] dark:bg-[#071322]/60"
        >
            <div className="flex flex-col gap-3">
                <div className="min-w-0">
                    <div className="flex flex-wrap items-center gap-2">
                        <h3
                            id={`request-evidence-${request.id}`}
                            className="inline-flex items-center gap-1.5 text-xs font-black text-[#0B1F63] dark:text-[#F1F5F9]"
                        >
                            <FileCheck2 aria-hidden="true" className="size-4 text-[#0060F4]" />
                            Bukti upload REQ
                        </h3>
                        <span className="rounded-full bg-[#E0F0FF] px-2 py-0.5 text-[10px] font-bold text-[#0060F4] dark:bg-[#132847] dark:text-[#60A5FA]">
                            {evidenceItems.length} dokumen
                        </span>
                    </div>
                    <p className="mt-1 text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                        Dokumen yang diunggah saat pengajuan, dikelompokkan sesuai item kebutuhan.
                    </p>
                </div>

                <div className="grid min-w-0 w-full gap-2.5 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4">
                    {evidenceItems.map((item) => (
                        <FileViewerTrigger
                            key={item.id}
                            url={`${item.attachment_url}?view=1`}
                            title={`Bukti item ${item.item_name}`}
                            fileType={item.attachment_is_image ? 'image' : 'pdf'}
                            downloadUrl={item.attachment_url}
                            className="group flex min-h-16 min-w-0 items-center gap-2.5 rounded-xl border border-[#DCEAF8] bg-white p-2 text-left shadow-2xs transition hover:border-[#0060F4] hover:bg-[#F0F8FF] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:border-[#1E3A5F] dark:bg-[#0C1D36] dark:hover:bg-[#132847] cursor-pointer"
                            aria-label={`Buka bukti upload REQ untuk ${item.item_name}`}
                        >
                            {item.attachment_is_image ? (
                                <img
                                    src={`${item.attachment_url}?view=1`}
                                    alt=""
                                    className="size-12 shrink-0 rounded-lg border border-[#DCEAF8] object-cover dark:border-[#1E3A5F]"
                                    loading="lazy"
                                />
                            ) : (
                                <span className="flex size-12 shrink-0 items-center justify-center rounded-lg bg-[#E0F0FF] text-[#0060F4] dark:bg-[#132847] dark:text-[#60A5FA]">
                                    <FileText aria-hidden="true" className="size-5" />
                                </span>
                            )}
                            <span className="min-w-0">
                                <span className="line-clamp-2 block text-xs font-bold leading-4 text-[#0B1F63] group-hover:text-[#0060F4] dark:text-[#F1F5F9]">
                                    {item.item_name}
                                </span>
                                <span className="mt-0.5 inline-flex items-center gap-1 text-[10px] font-semibold text-[#52658E] dark:text-[#94A3B8]">
                                    Lihat bukti <ExternalLink aria-hidden="true" className="size-2.5" />
                                </span>
                            </span>
                        </FileViewerTrigger>
                    ))}
                </div>
            </div>
        </section>
    );
}

type DirectorDecision = 'approved' | 'pending' | 'rejected';

interface PriceDraft {
    hpp_price: string;
}

interface DecisionDraft {
    status: DirectorDecision;
    director_notes: string;
}

interface DesktopRequestItemRow {
    request: ShipRequest;
    item: RequestItem;
    needsAttention: boolean;
    isFirstForRequest: boolean;
    updatedAt: number;
}

export default function RequestShow({
    job,
    requests = [],
    request: initialRequest,
    products,
    vendors,
    capabilities,
}: RequestShowProps) {
    const { auth, errors } = usePage<PageProps>().props;

    const allRequests = useMemo(() => {
        const source = requests && requests.length > 0
            ? requests
            : initialRequest
                ? [initialRequest]
                : [];
        const createdTimestamp = (shipRequest: ShipRequest): number => {
            const value = shipRequest.created_at ?? shipRequest.request_date;

            return value ? Date.parse(value) || 0 : 0;
        };

        return [...source].sort((first, second) => {
            const createdOrder = createdTimestamp(second) - createdTimestamp(first);

            return createdOrder !== 0
                ? createdOrder
                : second.id.localeCompare(first.id);
        });
    }, [requests, initialRequest]);

    const newestRequestId = allRequests[0]?.id ?? null;

    const currentJob = job || allRequests[0]?.port_call;
    const currentShip = currentJob?.ship || allRequests[0]?.ship;
    const currentPort = currentJob?.port || allRequests[0]?.port;
    const currentCompany = currentJob?.ship?.company || currentShip?.company || allRequests[0]?.company;

    const jobNumber = currentJob?.job_number || allRequests[0]?.request_number || 'Pengajuan Biaya';
    const shipName = currentShip?.name ?? allRequests[0]?.service_type ?? allRequests[0]?.ship?.name ?? 'Biaya Operasional';
    const shipImage = currentShip?.image ?? allRequests[0]?.ship?.image ?? null;
    const imoNumber = currentShip?.imo_number ?? allRequests[0]?.ship?.imo_number ?? '-';
    const shipType = currentShip?.ship_type ?? allRequests[0]?.ship?.ship_type ?? (currentJob ? '-' : 'Non-Kapal / Kantor');
    const companyName = currentCompany?.name ?? allRequests[0]?.company?.name ?? allRequests[0]?.ship?.company?.name ?? 'PT Samudra Jaya Andalas';
    const portName = currentPort?.name ?? allRequests[0]?.port?.name ?? 'Kantor Perusahaan';

    const isCompanyExpense = Boolean(
        (!currentJob?.id && !allRequests[0]?.port_call_id && !allRequests[0]?.ship_id) ||
        (allRequests.length > 0 && allRequests.every((r) => !r.port_call_id && !r.ship_id)) ||
        allRequests[0]?.service_type?.toLowerCase().includes('biaya perusahaan') ||
        allRequests[0]?.service_type?.toLowerCase().includes('operasional kantor')
    );

    const canUseAdminActions = capabilities.can_review_prices;

    const [activeRequestId, setActiveRequestId] = useState<string>(
        initialRequest?.id ?? allRequests[0]?.id ?? ''
    );

    // Track selected items per request for forward-to-director
    const [selectedItemIdsByReq, setSelectedItemIdsByReq] = useState<Record<string, string[]>>({});
    // Track price drafts per item
    const [priceDrafts, setPriceDrafts] = useState<Record<string, PriceDraft>>({});
    // Track director decision drafts per item
    const [decisionDrafts, setDecisionDrafts] = useState<Record<string, DecisionDraft>>({});

    const [savingItemId, setSavingItemId] = useState<string | null>(null);
    const [deleteItemTarget, setDeleteItemTarget] = useState<{
        requestId: string;
        requestNumber: string;
        item: RequestItem;
    } | null>(null);
    const [isDeletingItem, setIsDeletingItem] = useState(false);

    const handleConfirmDeleteItem = () => {
        if (!deleteItemTarget) return;
        setIsDeletingItem(true);
        router.delete(
            route('requests.items.destroy', [deleteItemTarget.requestId, deleteItemTarget.item.id]),
            {
                preserveScroll: true,
                onSuccess: () => {
                    setSelectedItemIdsByReq((prev) => ({
                        ...prev,
                        [deleteItemTarget.requestId]: (prev[deleteItemTarget.requestId] || []).filter(
                            (id) => id !== deleteItemTarget.item.id
                        ),
                    }));
                    setDeleteItemTarget(null);
                },
                onFinish: () => setIsDeletingItem(false),
            }
        );
    };
    const [savingReqId, setSavingReqId] = useState<string | null>(null);
    const [activeAction, setActiveAction] = useState<string | null>(null);
    const [priceValidationErrors, setPriceValidationErrors] = useState<string[]>([]);
    const [batchAdminNotes, setBatchAdminNotes] = useState('');
    const [submissionDate, setSubmissionDate] = useState<string>(() => new Date().toISOString().split('T')[0]);

    // Modals
    const [addItemTargetReqId, setAddItemTargetReqId] = useState<string | null>(null);
    const [supplierInvoiceItem, setSupplierInvoiceItem] = useState<RequestItem | null>(null);
    const [copiedNumber, setCopiedNumber] = useState<string | null>(null);
    const [taktisSupplementTarget, setTaktisSupplementTarget] = useState<{
        request: ShipRequest;
        item?: RequestItem;
    } | null>(null);
    const [notaRampungModalOpen, setNotaRampungModalOpen] = useState(false);
    const [viewingDocument, setViewingDocument] = useState<{ url: string; title: string; downloadUrl?: string } | null>(null);

    useEffect(() => {
        if (allRequests.length === 0) {
            setActiveRequestId('');
            return;
        }

        if (!allRequests.some((shipRequest) => shipRequest.id === activeRequestId)) {
            setActiveRequestId(initialRequest?.id ?? allRequests[0].id);
        }
    }, [activeRequestId, allRequests, initialRequest?.id]);

    const activeRequest = useMemo(
        () => allRequests.find((shipRequest) => shipRequest.id === activeRequestId) ?? allRequests[0],
        [activeRequestId, allRequests]
    );

    const availableSurplusItems = useMemo(() => {
        return allRequests.flatMap((req) => req.items || []).filter((item) => {
            return item.id !== taktisSupplementTarget?.item?.id;
        });
    }, [allRequests, taktisSupplementTarget]);

    // Initialize drafts from items
    useEffect(() => {
        const drafts: Record<string, PriceDraft> = {};
        const decisions: Record<string, DecisionDraft> = {};

        allRequests.forEach((req) => {
            (req.items || []).forEach((item) => {
                drafts[item.id] = {
                    hpp_price: normalizeRupiahInput(item.hpp_price ?? 0),
                };
                if (item.status === 'diajukan_ke_direktur' && item.director_status === 'pending') {
                    decisions[item.id] = {
                        status: 'pending' as DirectorDecision,
                        director_notes: item.director_notes ?? '',
                    };
                }
            });
        });

        setPriceDrafts(drafts);
        setDecisionDrafts(decisions);
        setSelectedItemIdsByReq((current) => {
            const next: Record<string, string[]> = {};

            allRequests.forEach((req) => {
                const selectableItemIds = new Set(
                    (req.items || [])
                        .filter((item) =>
                            !['Selesai', 'Dibatalkan'].includes(req.status) &&
                            item.director_status !== 'approved' &&
                            item.status !== 'diajukan_ke_direktur' &&
                            !item.is_invoiced
                        )
                        .map((item) => item.id)
                );

                next[req.id] = (current[req.id] || []).filter((itemId) => selectableItemIds.has(itemId));
            });

            return next;
        });
    }, [allRequests]);

    const allCompletableItemsAcrossJob = useMemo(() => {
        const list: { requestId: string; item: RequestItem }[] = [];
        allRequests.forEach((req) => {
            if (!['Selesai', 'Dibatalkan'].includes(req.status)) {
                (req.items || []).forEach((it) => {
                    if (it.director_status === 'approved' && it.status !== 'selesai') {
                        list.push({ requestId: req.id, item: it });
                    }
                });
            }
        });
        return list;
    }, [allRequests]);

    const [batchCompleting, setBatchCompleting] = useState(false);

    const handleCompleteAllInRequest = (requestId: string) => {
        if (batchCompleting) return;
        setBatchCompleting(true);
        router.post(
            route('requests.items.batch-complete'),
            { request_id: requestId },
            {
                preserveScroll: true,
                onSuccess: () => {
                    playSjaChime('success');
                },
                onFinish: () => setBatchCompleting(false),
            }
        );
    };

    const handleCompleteAllApprovedAcrossJob = () => {
        if (batchCompleting) return;
        const targetJob = currentJob?.job_number || currentJob?.id || activeRequest?.id;
        setBatchCompleting(true);
        router.post(
            route('requests.items.batch-complete'),
            { job_number: targetJob },
            {
                preserveScroll: true,
                onSuccess: () => {
                    playSjaChime('success');
                },
                onFinish: () => setBatchCompleting(false),
            }
        );
    };

    const notaRampungForm = useForm({
        document: null as File | null,
        shortfall_amount: '',
        document_number: '',
        submission_date: toDateInputValue(),
        notes: '',
    });

    const openNotaRampungModal = () => {
        notaRampungForm.setData({
            document: null,
            shortfall_amount: '',
            document_number: currentJob?.completion_note?.document_number || '',
            submission_date: toDateInputValue(),
            notes: '',
        });
        notaRampungForm.clearErrors();
        setNotaRampungModalOpen(true);
    };

    const closeNotaRampungModal = () => {
        setNotaRampungModalOpen(false);
        notaRampungForm.reset();
        notaRampungForm.clearErrors();
    };

    const [showCompleteSpkModal, setShowCompleteSpkModal] = useState(false);
    const [isCompletingSpk, setIsCompletingSpk] = useState(false);
    const [showReopenSpkModal, setShowReopenSpkModal] = useState(false);
    const [isReopeningSpk, setIsReopeningSpk] = useState(false);

    const handleCompleteSpk = () => {
        setIsCompletingSpk(true);
        const targetId = currentJob?.job_number || currentJob?.id || activeRequest?.request_number || activeRequest?.id;
        router.post(
            route('requests.complete-spk', targetId),
            {},
            {
                preserveScroll: true,
                onFinish: () => {
                    setIsCompletingSpk(false);
                    setShowCompleteSpkModal(false);
                },
            }
        );
    };

    const handleReopenSpk = () => {
        setIsReopeningSpk(true);
        const targetId = currentJob?.job_number || currentJob?.id || activeRequest?.request_number || activeRequest?.id;
        router.post(
            route('requests.reopen-spk', targetId),
            {},
            {
                preserveScroll: true,
                onFinish: () => {
                    setIsReopeningSpk(false);
                    setShowReopenSpkModal(false);
                },
            }
        );
    };

    const submitNotaRampung = (event: FormEvent) => {
        event.preventDefault();
        const targetId = currentJob?.job_number || currentJob?.id || activeRequest?.request_number || activeRequest?.id;
        if (!targetId) return;

        notaRampungForm.post(route('requests.nota-rampung-kurang-bayar', targetId), {
            forceFormData: true,
            preserveScroll: true,
            onSuccess: () => {
                closeNotaRampungModal();
                playSjaChime('success');
            },
        });
    };

    const headerActionGroups = useMemo<ActionMenuGroup[]>(() => {
        const primaryItems: ActionMenuItem[] = [];
        const documentItems: ActionMenuItem[] = [];

        if (capabilities.can_complete_spk) {
            primaryItems.push({
                id: 'complete-spk-action',
                label: 'Selesaikan SPK',
                icon: <CheckCircle className="size-4 text-emerald-600" />,
                onSelect: () => setShowCompleteSpkModal(true),
                tone: 'success',
            });
        }

        if (capabilities.can_reopen_spk) {
            primaryItems.push({
                id: 'reopen-spk-action',
                label: 'Buka Kembali SPK',
                icon: <RotateCcw className="size-4 text-amber-600 dark:text-amber-400" />,
                onSelect: () => setShowReopenSpkModal(true),
            });
        }

        if (capabilities.can_create_requests) {
            primaryItems.push({
                id: 'new-request',
                label: 'Buat Pengajuan Baru',
                icon: <Plus className="size-4" />,
                href: route('requests.create'),
                inertia: true,
                tone: 'primary',
            });
        }

        if (capabilities.can_print_request_reports && activeRequest) {
            documentItems.push({
                id: 'print-request-report',
                label: 'Cetak Laporan Pengajuan',
                icon: <Printer className="size-4" />,
                onSelect: () => setViewingDocument({
                    url: route('reports.requests.document', activeRequest.id),
                    downloadUrl: `${route('reports.requests.document', activeRequest.id)}?download=1`,
                    title: `Laporan Pengajuan: ${activeRequest.request_number}`,
                }),
            });
        }

        if (currentJob?.work_order?.system_number) {
            documentItems.push({
                id: 'view-work-order',
                label: `SPK ${currentJob.work_order.system_number}`,
                icon: <FileText className="size-4" />,
                href: route('work-orders.index', { search: currentJob.work_order.system_number }),
                inertia: true,
            });
        }

        if (!isCompanyExpense && (currentJob?.id || activeRequest?.ship_id)) {
            const currentCompletionNote = currentJob?.completion_note;
            if (currentCompletionNote) {
                documentItems.push({
                    id: 'view-completion-note',
                    label: `Lihat Nota Rampung (${currentCompletionNote.document_number})`,
                    icon: <FileCheck2 className="size-4" />,
                    onSelect: () => setViewingDocument({
                        url: route('completion-notes.document', {
                            completionNote: currentCompletionNote.id,
                            view: 1,
                        }),
                        downloadUrl: route('completion-notes.document', {
                            completionNote: currentCompletionNote.id,
                            download: 1,
                        }),
                        title: `Nota Rampung: ${currentCompletionNote.document_number}`,
                    }),
                });
                if (capabilities.can_process_requests) {
                    primaryItems.push({
                        id: 'upload-nota-rampung-shortfall',
                        label: 'Ajukan Kurang Bayar Pelindo',
                        icon: <Plus className="size-4" />,
                        onSelect: () => openNotaRampungModal(),
                        tone: 'warning',
                    });
                }
            } else if (capabilities.can_process_requests || capabilities.can_create_completion_notes) {
                primaryItems.push({
                    id: 'create-completion-note',
                    label: 'Upload Nota Rampung & Kurang Bayar Pelindo',
                    icon: <FileUp className="size-4" />,
                    onSelect: () => openNotaRampungModal(),
                    tone: 'warning',
                });
            }
        }

        if (capabilities.can_process_requests && allCompletableItemsAcrossJob.length > 0) {
            primaryItems.push({
                id: 'complete-all-approved-items',
                label: `Selesaikan Semua Item (${allCompletableItemsAcrossJob.length})`,
                icon: <CheckCircle2 className="size-4 text-emerald-600" />,
                onSelect: handleCompleteAllApprovedAcrossJob,
                tone: 'success',
            });
        }

        const groups: ActionMenuGroup[] = [];
        if (primaryItems.length > 0) {
            groups.push({
                id: 'primary-actions',
                label: 'Tindakan Pengajuan',
                items: primaryItems,
            });
        }
        if (documentItems.length > 0) {
            groups.push({
                id: 'document-actions',
                label: 'Dokumen & Referensi',
                items: documentItems,
            });
        }

        return groups;
    }, [
        capabilities.can_complete_spk,
        capabilities.can_reopen_spk,
        capabilities.can_create_requests,
        capabilities.can_process_requests,
        capabilities.can_print_request_reports,
        capabilities.can_create_completion_notes,
        isCompanyExpense,
        activeRequest,
        currentJob?.work_order?.system_number,
        currentJob?.completion_note,
        currentJob?.status,
        currentJob?.id,
        allCompletableItemsAcrossJob.length,
    ]);

    const itemForm = useForm({
        product_id: '',
        item_name: '',
        item_type: 'non_jasa' as 'jasa' | 'non_jasa',
        save_as_master_product: false,
        quantity: '1',
        unit: 'Dokumen',
        notes: '',
        is_urgent: false,
    });

    const supplierInvoiceForm = useForm({
        vendor_id: '',
        hpp_price: '',
        surplus_source_item_id: '',
        surplus_amount: '',
        supplier_invoice_number: '',
        supplier_invoice_date: toDateInputValue(),
        supplier_invoice_received_date: toDateInputValue(),
        supplier_invoice_due_date: '',
        supplier_invoice_document: null as File | null,
    });

    const taktisSupplementForm = useForm({
        item_name: '',
        amount: '',
        required_date: toDateInputValue(),
        surplus_source_item_id: '',
        surplus_amount: '',
        actualization_notes: '',
        notes: '',
        attachment: null as File | null,
    });

    const isTaktisItem = (item: RequestItem): boolean => {
        const name = (item.item_name || '').toLowerCase();
        return name.includes('taktis') ||
            name.includes('clearance') ||
            name.includes('panjar') ||
            name.includes('ngebon') ||
            name.includes('sertifikat') ||
            name.includes('certificate') ||
            name.includes('entertain') ||
            name.includes('operasional');
    };

    const openTaktisSupplementModal = (targetReq: ShipRequest, item?: RequestItem) => {
        const defaultName = item
            ? `Tambahan Biaya Taktis (${item.item_name})`
            : `Tambahan Biaya Taktis Clearance`;
        const defaultNotes = item
            ? `Kekurangan realisasi biaya taktis untuk ${item.item_name} pada ${targetReq.request_number}.`
            : `Kekurangan realisasi biaya taktis lapangan pada ${targetReq.request_number}.`;

        setTaktisSupplementTarget({ request: targetReq, item });
        taktisSupplementForm.setData({
            item_name: defaultName,
            amount: '',
            required_date: toDateInputValue(),
            surplus_source_item_id: '',
            surplus_amount: '',
            actualization_notes: '',
            notes: defaultNotes,
            attachment: null,
        });
        taktisSupplementForm.clearErrors();
    };

    const closeTaktisSupplementModal = () => {
        setTaktisSupplementTarget(null);
        taktisSupplementForm.reset();
        taktisSupplementForm.clearErrors();
    };

    const submitTaktisSupplement = (event: FormEvent) => {
        event.preventDefault();
        if (!taktisSupplementTarget) return;

        taktisSupplementForm.post(route('requests.taktis-supplement', taktisSupplementTarget.request.id), {
            forceFormData: true,
            preserveScroll: true,
            onSuccess: () => {
                closeTaktisSupplementModal();
                playSjaChime('success');
            },
        });
    };

    const canEditSupplierInvoice = (item: RequestItem): boolean =>
        canUseAdminActions &&
        !item.vendor_invoice_url &&
        !item.is_invoiced &&
        (item.director_status !== 'approved' ? item.status !== 'diajukan_ke_direktur' : !item.supplier_invoice_complete);

    const closeSupplierInvoiceModal = () => {
        setSupplierInvoiceItem(null);
        supplierInvoiceForm.reset();
        supplierInvoiceForm.clearErrors();
    };

    const openSupplierInvoiceModal = (item: RequestItem) => {
        const currentDate = toDateInputValue();
        const grossHpp = item.original_hpp_price ?? item.hpp_price ?? 0;

        setSupplierInvoiceItem(item);
        supplierInvoiceForm.setData({
            vendor_id: item.vendor?.id ?? '',
            hpp_price: normalizeRupiahInput(grossHpp),
            surplus_source_item_id: item.surplus_source_item_id ?? '',
            surplus_amount: item.surplus_amount ? normalizeRupiahInput(item.surplus_amount) : '',
            supplier_invoice_number: item.supplier_invoice_number ?? '',
            supplier_invoice_date: item.supplier_invoice_date?.slice(0, 10) || currentDate,
            supplier_invoice_received_date: item.supplier_invoice_received_date?.slice(0, 10) || currentDate,
            supplier_invoice_due_date: item.supplier_invoice_due_date?.slice(0, 10) ?? '',
            supplier_invoice_document: null,
        });
        supplierInvoiceForm.clearErrors();
    };

    const submitSupplierInvoice = (event: FormEvent) => {
        event.preventDefault();
        if (!supplierInvoiceItem) return;

        supplierInvoiceForm.post(route('request-items.supplier-invoice.store', supplierInvoiceItem.id), {
            forceFormData: true,
            preserveScroll: true,
            onSuccess: () => {
                const gross = parseRupiah(supplierInvoiceForm.data.hpp_price) || 0;
                const surplus = parseRupiah(supplierInvoiceForm.data.surplus_amount) || 0;
                const net = supplierInvoiceForm.data.surplus_source_item_id && surplus > 0
                    ? Math.max(0, gross - surplus)
                    : gross;
                setPriceDrafts((current) => ({
                    ...current,
                    [supplierInvoiceItem.id]: { hpp_price: String(net) },
                }));
                closeSupplierInvoiceModal();
                playSjaChime('success');
            },
        });
    };

    const selectProduct = (productId: string) => {
        const product = products.find((item) => item.id === productId);
        itemForm.setData((current) => ({
            ...current,
            product_id: productId,
            item_name: product?.name ?? current.item_name,
            item_type: product ? (product.item_type === 'jasa' ? 'jasa' : 'non_jasa') : current.item_type,
            unit: product?.unit ?? current.unit,
        }));
    };

    const submitItem = (event: FormEvent) => {
        event.preventDefault();
        if (!addItemTargetReqId) return;

        itemForm.post(route('requests.items.store', addItemTargetReqId), {
            preserveScroll: true,
            onSuccess: () => {
                itemForm.reset();
                setAddItemTargetReqId(null);
                playSjaChime('success');
            },
        });
    };

    const handleSaveItemPrice = (requestId: string, itemId: string) => {
        const draft = priceDrafts[itemId];
        if (!draft) return;

        setSavingItemId(itemId);
        router.post(
            route('requests.items.update-price', [requestId, itemId]),
            {
                hpp_price: parseFloat(draft.hpp_price) || 0,
            },
            {
                preserveScroll: true,
                onFinish: () => setSavingItemId(null),
            }
        );
    };

    const handleSaveAllPricesForReq = (req: ShipRequest) => {
        const editableItems = (req.items || []).filter(
            (it) => it.director_status !== 'approved' && it.status !== 'diajukan_ke_direktur' && !it.is_invoiced
        );
        const itemsToSave = editableItems.map((item) => ({
            id: item.id,
            hpp_price: parseFloat(priceDrafts[item.id]?.hpp_price ?? String(item.hpp_price)) || 0,
        }));

        if (itemsToSave.length === 0) return;

        setSavingReqId(req.id);
        router.post(
            route('requests.items.batch-update-prices'),
            { items: itemsToSave },
            {
                preserveScroll: true,
                onFinish: () => setSavingReqId(null),
            }
        );
    };

    const allEditableItemsAcrossJob = useMemo(() => {
        const list: { requestId: string; item: RequestItem }[] = [];
        allRequests.forEach((req) => {
            if (!['Selesai', 'Dibatalkan'].includes(req.status)) {
                (req.items || []).forEach((it) => {
                    if (it.director_status !== 'approved' && it.status !== 'diajukan_ke_direktur' && !it.is_invoiced) {
                        list.push({ requestId: req.id, item: it });
                    }
                });
            }
        });
        return list;
    }, [allRequests]);

    const validSelectedItemsAcrossJob = useMemo(() => {
        return allEditableItemsAcrossJob.filter(({ requestId, item }) => {
            return (selectedItemIdsByReq[requestId] || []).includes(item.id);
        });
    }, [allEditableItemsAcrossJob, selectedItemIdsByReq]);

    const totalSelectedCount = validSelectedItemsAcrossJob.length;

    const desktopRows = useMemo<DesktopRequestItemRow[]>(() => {
        const rows = allRequests.flatMap((req) => {
            const requestIsActive = !['Selesai', 'Dibatalkan'].includes(req.status);

            const requestRows = (req.items || []).map((item) => {
                const isEditable =
                    requestIsActive &&
                    item.director_status !== 'approved' &&
                    item.status !== 'diajukan_ke_direktur' &&
                    !item.is_invoiced;
                const needsAttention = capabilities.can_decide_items
                    ? item.status === 'diajukan_ke_direktur' && item.director_status === 'pending'
                    : canUseAdminActions
                        ? isEditable ||
                        (item.director_status === 'approved' &&
                            ['Disetujui', 'Disetujui Sebagian'].includes(req.status)) ||
                        item.director_status === 'rejected'
                        : capabilities.can_create_requests && item.director_status === 'rejected';
                const updatedAt = Math.max(
                    0,
                    ...[item.updated_at, item.created_at, req.updated_at, req.created_at]
                        .map((value) => (value ? Date.parse(value) : 0))
                        .filter((value) => !Number.isNaN(value))
                );

                return {
                    request: req,
                    item,
                    needsAttention,
                    isFirstForRequest: false,
                    updatedAt,
                };
            });

            return requestRows.sort((first, second) => {
                const priority = (row: DesktopRequestItemRow): number => {
                    if (canUseAdminActions && row.item.director_status === 'approved') return 4;
                    if (row.item.director_status === 'rejected') return 3;
                    if (row.needsAttention) return 2;

                    return 0;
                };
                const attentionOrder = priority(second) - priority(first);

                return attentionOrder !== 0
                    ? attentionOrder
                    : second.updatedAt - first.updatedAt;
            });
        });

        const visibleRequests = new Set<string>();

        return rows.map((row) => {
            const isFirstForRequest = !visibleRequests.has(row.request.id);
            visibleRequests.add(row.request.id);

            return { ...row, isFirstForRequest };
        });
    }, [allRequests, canUseAdminActions, capabilities.can_create_requests, capabilities.can_decide_items]);

    const isAllSelectedAcrossJob =
        allEditableItemsAcrossJob.length > 0 &&
        totalSelectedCount === allEditableItemsAcrossJob.length;

    const isIndeterminateAcrossJob =
        totalSelectedCount > 0 &&
        totalSelectedCount < allEditableItemsAcrossJob.length;

    const activeDesktopRows = useMemo(
        () => desktopRows.filter((row) => row.request.id === activeRequest?.id),
        [activeRequest?.id, desktopRows]
    );

    const handleToggleSelectAllAcrossJob = () => {
        const next: Record<string, string[]> = {};
        allRequests.forEach((r) => {
            next[r.id] = [];
        });

        if (!isAllSelectedAcrossJob) {
            allEditableItemsAcrossJob.forEach(({ requestId, item }) => {
                if (!next[requestId]) {
                    next[requestId] = [];
                }
                next[requestId].push(item.id);
            });
        }

        setSelectedItemIdsByReq(next);
    };

    const handleBatchForwardAllToDirector = () => {
        if (validSelectedItemsAcrossJob.length === 0) return;

        // Approval Direktur hanya memeriksa biaya/HPP.
        const zeroPriceItems = validSelectedItemsAcrossJob.filter(({ item }) => {
            const hpp = parseFloat(priceDrafts[item.id]?.hpp_price ?? String(item.hpp_price ?? 0)) || 0;
            return hpp <= 0;
        });

        if (zeroPriceItems.length > 0) {
            playSjaChime('alert');
            const msgs = zeroPriceItems.map(({ item, requestId }) => {
                const req = allRequests.find((r) => r.id === requestId);
                return `Item "${item.item_name}" (${req?.request_number || 'Pengajuan'}) belum memiliki HPP (> Rp 0). Lengkapi biaya berdasarkan dokumen pendukung sebelum diajukan ke Direktur.`;
            });
            setPriceValidationErrors(msgs);
            return;
        }

        const incompleteInvoiceItems = validSelectedItemsAcrossJob.filter(
            ({ item }) => !item.supplier_invoice_complete
        );
        if (incompleteInvoiceItems.length > 0) {
            playSjaChime('alert');
            setPriceValidationErrors(incompleteInvoiceItems.map(({ item, requestId }) => {
                const req = allRequests.find((requestItem) => requestItem.id === requestId);

                return `Nota invoice supplier untuk "${item.item_name}" (${req?.request_number || 'Pengajuan'}) belum lengkap. Unggah dokumen dan lengkapi data nota sebelum dikirim ke Direktur. Vendor boleh dikosongkan.`;
            }));
            return;
        }

        setPriceValidationErrors([]);

        const allSelectedIds = validSelectedItemsAcrossJob.map(({ item }) => item.id);

        router.post(
            route('requests.batch-forward-director'),
            {
                selected_items: allSelectedIds,
                item_prices: allSelectedIds.map((itemId) => ({
                    id: itemId,
                    hpp_price: parseFloat(priceDrafts[itemId]?.hpp_price ?? '0') || 0,
                })),
                admin_notes: batchAdminNotes.trim() || null,
                submission_date: submissionDate,
            },
            {
                preserveScroll: true,
                onStart: () => setActiveAction('batch-forward-all'),
                onSuccess: () => {
                    setBatchAdminNotes('');
                    playSjaChime('success');
                },
                onFinish: () => setActiveAction(null),
            }
        );
    };

    const handleSaveAllPricesAcrossJob = () => {
        if (allEditableItemsAcrossJob.length === 0) return;

        const itemsToSave = allEditableItemsAcrossJob.map(({ item }) => ({
            id: item.id,
            hpp_price: parseFloat(priceDrafts[item.id]?.hpp_price ?? String(item.hpp_price)) || 0,
        }));

        setActiveAction('batch-save-all');
        router.post(
            route('requests.items.batch-update-prices'),
            { items: itemsToSave },
            {
                preserveScroll: true,
                onSuccess: () => playSjaChime('success'),
                onFinish: () => setActiveAction(null),
            }
        );
    };

    const totalUrgentCount = useMemo(() => {
        return allRequests.reduce((sum, req) => {
            return sum + (req.items || []).filter((it) => it.is_urgent).length;
        }, 0);
    }, [allRequests]);

    const submitAdminReview = (reqId: string) => {
        const req = allRequests.find((r) => r.id === reqId);
        if (!req) return;

        const selectedIds = selectedItemIdsByReq[reqId] || [];
        if (selectedIds.length === 0) return;

        const reqItems = req.items || [];
        const selectedItems = reqItems.filter((it) => selectedIds.includes(it.id));

        // Approval Direktur hanya memeriksa biaya/HPP.
        const zeroPriceItems = selectedItems.filter((item) => {
            const hpp = parseFloat(priceDrafts[item.id]?.hpp_price ?? String(item.hpp_price ?? 0)) || 0;
            return hpp <= 0;
        });

        if (zeroPriceItems.length > 0) {
            playSjaChime('alert');
            const msgs = zeroPriceItems.map(
                (item) => `Item "${item.item_name}" pada pengajuan ${req.request_number} belum memiliki HPP (> Rp 0). Lengkapi biaya berdasarkan dokumen pendukung sebelum diajukan ke Direktur.`
            );
            setPriceValidationErrors(msgs);
            return;
        }

        const incompleteInvoiceItems = selectedItems.filter(
            (item) => !item.supplier_invoice_complete
        );
        if (incompleteInvoiceItems.length > 0) {
            playSjaChime('alert');
            setPriceValidationErrors(incompleteInvoiceItems.map(
                (item) => `Nota invoice supplier untuk "${item.item_name}" pada pengajuan ${req.request_number} belum lengkap. Unggah dokumen dan lengkapi data nota sebelum dikirim ke Direktur. Vendor boleh dikosongkan.`
            ));
            return;
        }

        setPriceValidationErrors([]);

        router.post(
            route('requests.forward-director', reqId),
            {
                selected_items: selectedIds,
                item_prices: selectedIds.map((itemId) => ({
                    id: itemId,
                    hpp_price: parseFloat(priceDrafts[itemId]?.hpp_price ?? '0') || 0,
                })),
                admin_notes: batchAdminNotes.trim() || null,
                submission_date: submissionDate,
            },
            {
                preserveScroll: true,
                onStart: () => setActiveAction(`forward-${reqId}`),
                onSuccess: () => {
                    setBatchAdminNotes('');
                    playSjaChime('success');
                },
                onFinish: () => setActiveAction(null),
            }
        );
    };

    const submitDirectorDecisions = (reqId: string, forwardedItems: RequestItem[]) => {
        if (forwardedItems.length === 0) return;

        router.post(
            route('approvals.requests.item-decision', reqId),
            {
                decisions: forwardedItems.map((item) => ({
                    item_id: item.id,
                    status: decisionDrafts[item.id]?.status ?? 'pending',
                    director_notes: decisionDrafts[item.id]?.director_notes ?? '',
                })),
            },
            {
                preserveScroll: true,
                onStart: () => setActiveAction(`director-${reqId}`),
                onSuccess: () => playSjaChime('success'),
                onFinish: () => setActiveAction(null),
            }
        );
    };

    const handleCopy = (numberStr: string) => {
        navigator.clipboard.writeText(numberStr);
        setCopiedNumber(numberStr);
        playSjaChime('info');
        setTimeout(() => setCopiedNumber(null), 2000);
    };

    const handleRequestTabKeyDown = (event: KeyboardEvent<HTMLButtonElement>, requestId: string) => {
        const currentIndex = allRequests.findIndex((shipRequest) => shipRequest.id === requestId);
        let nextIndex = currentIndex;

        if (event.key === 'ArrowRight') {
            nextIndex = (currentIndex + 1) % allRequests.length;
        } else if (event.key === 'ArrowLeft') {
            nextIndex = (currentIndex - 1 + allRequests.length) % allRequests.length;
        } else if (event.key === 'Home') {
            nextIndex = 0;
        } else if (event.key === 'End') {
            nextIndex = allRequests.length - 1;
        } else {
            return;
        }

        event.preventDefault();
        const nextRequest = allRequests[nextIndex];
        setActiveRequestId(nextRequest.id);
        window.requestAnimationFrame(() => {
            document.getElementById(`request-tab-${nextRequest.id}`)?.focus();
        });
    };

    const runAction = (name: string, url: string, data: Parameters<typeof router.post>[1] = {}) => {
        router.post(url, data, {
            preserveScroll: true,
            onStart: () => setActiveAction(name),
            onFinish: () => setActiveAction(null),
        });
    };

    const renderCompletionNoteAction = (fullWidth = false) => {
        if (!currentJob || isCompanyExpense) {
            return null;
        }

        if (currentJob.completion_note) {
            return (
                <div className={`flex flex-wrap items-center gap-2 ${fullWidth ? 'w-full' : ''}`}>
                    <FileViewerTrigger
                        url={route('completion-notes.document', {
                            completionNote: currentJob.completion_note.id,
                            view: 1,
                        })}
                        title={`Nota Rampung ${currentJob.completion_note.document_number}`}
                        fileType="pdf"
                        downloadUrl={route('completion-notes.document', {
                            completionNote: currentJob.completion_note.id,
                            download: 1,
                        })}
                        className={getButtonClassName({
                            variant: 'outline',
                            className: fullWidth ? 'flex-1' : 'shrink-0',
                        })}
                        aria-label={`Lihat Nota Rampung ${currentJob.completion_note.document_number}`}
                    >
                        <FileCheck2 aria-hidden="true" className="size-4 text-emerald-600" />
                        Lihat Nota Rampung
                        <ExternalLink aria-hidden="true" className="size-3.5" />
                    </FileViewerTrigger>
                    {capabilities.can_process_requests && (
                        <Button
                            type="button"
                            variant="primary"
                            leftIcon={<Plus aria-hidden="true" className="size-4" />}
                            onClick={openNotaRampungModal}
                            className={getButtonClassName({
                                variant: 'primary',
                                className: `${fullWidth ? 'flex-1' : 'shrink-0'} bg-amber-600 hover:bg-amber-700 text-white font-bold`,
                            })}
                        >
                            Kurang Bayar Pelindo
                        </Button>
                    )}
                </div>
            );
        }

        if (capabilities.can_process_requests || capabilities.can_create_completion_notes) {
            return (
                <Button
                    type="button"
                    variant="primary"
                    leftIcon={<FileUp aria-hidden="true" className="size-4" />}
                    onClick={openNotaRampungModal}
                    className={getButtonClassName({
                        variant: 'primary',
                        className: `${fullWidth ? 'w-full' : 'shrink-0'} bg-amber-600 hover:bg-amber-700 text-white font-bold`,
                    })}
                >
                    Upload Nota Rampung & Kurang Bayar
                </Button>
            );
        }

        return null;
    };

    return (
        <AppLayout
            title={`Job ${jobNumber} — ${shipName}`}
            transparentMobileHeader
            noPaddingMobile
            mobileBackground="surface"
        >
            <Head title={`${jobNumber} • ${shipName} — ${isCompanyExpense ? 'Detail Pengajuan Biaya' : 'Detail Kegiatan Kapal & Pengajuan'}`} />

            {/* ═══════════════════════════════════════════════════════════════
                MOBILE VIEW (< md): EXACT MATCH TO Vessels/Show.tsx
               ═══════════════════════════════════════════════════════════════ */}
            {/* Mobile View Hero: Vessel photo only for vessel requests */}
            {!isCompanyExpense && (
                <div className="relative h-40 w-full overflow-hidden bg-[#DCEAF8] sm:h-44 md:hidden">
                    <ShipImage
                        src={shipImage}
                        alt={shipName}
                        width={1280}
                        height={720}
                        fetchPriority="high"
                        className="size-full object-cover object-center"
                    />
                    <div className="absolute bottom-3 right-3 z-10">
                        {renderVesselStatusBadge(currentJob?.status || 'Labuh')}
                    </div>
                </div>
            )}

            {/* Mobile Top Header Bar matching Vessels/Show */}
            <div
                className={
                    'sticky top-16 z-20 bg-white dark:bg-[#0C1D36] ' +
                    'px-4 py-2 flex items-center justify-between ' +
                    'border-b border-[#DCEAF8] dark:border-[#1E3A5F] md:hidden'
                }
            >
                <Link
                    href={route('requests.index')}
                    className="-ml-2 flex size-11 items-center justify-center rounded-full text-[#082870] transition-colors hover:bg-[#E0F0FF] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:text-white dark:hover:bg-[#152E52]"
                    aria-label="Kembali ke Daftar Pengajuan"
                >
                    <svg
                        aria-hidden="true"
                        className="size-5"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth={2.5}
                        viewBox="0 0 24 24"
                    >
                        <path
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            d="M15 19l-7-7 7-7"
                        />
                    </svg>
                </Link>

                <h1 className="min-w-0 flex-1 break-words px-2 text-center text-sm font-bold leading-tight text-[#082870] dark:text-white">
                    {isCompanyExpense ? (allRequests[0]?.service_type || 'Biaya Perusahaan') : shipName}
                </h1>

                <div className="flex items-center gap-1.5 shrink-0">
                    {capabilities.can_complete_spk && (
                        <button
                            type="button"
                            onClick={() => setShowCompleteSpkModal(true)}
                            className="inline-flex min-h-9 items-center gap-1.5 rounded-lg bg-emerald-600 px-2.5 text-xs font-bold text-white shadow-sm hover:bg-emerald-700 cursor-pointer"
                        >
                            <CheckCircle className="size-3.5" aria-hidden="true" />
                            Selesaikan
                        </button>
                    )}
                    {capabilities.is_spk_completed && (
                        <span className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-emerald-200 bg-emerald-50 px-2 text-[11px] font-bold text-emerald-700 dark:border-emerald-800/40 dark:bg-emerald-950/30 dark:text-emerald-300">
                            Selesai
                        </span>
                    )}
                    {capabilities.can_reopen_spk && (
                        <button
                            type="button"
                            onClick={() => setShowReopenSpkModal(true)}
                            className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-amber-300 bg-amber-50 px-2 text-[11px] font-bold text-amber-800 hover:bg-amber-100 dark:border-amber-700/50 dark:bg-amber-950/40 dark:text-amber-300 cursor-pointer"
                        >
                            <RotateCcw className="size-3 text-amber-600 dark:text-amber-400" aria-hidden="true" />
                            Buka Kembali
                        </button>
                    )}
                    <ActionMenu
                        label="Menu Aksi Kegiatan"
                        groups={headerActionGroups}
                    />
                </div>
            </div>

            {/* Mobile Continuous Seamless Content Surface */}
            <div className="bg-white dark:bg-[#0C1D36] pb-3 md:hidden">
                {/* Ship Name & Subtitle Card */}
                <div className="border-b border-[#E2EEF9] px-4 pb-3 pt-3 dark:border-[#1E3A5F]">
                    <div className="min-w-0">
                        <h2 className="break-words text-lg font-extrabold leading-tight text-[#082870] dark:text-white">
                            {shipName}
                        </h2>
                        <p className="mt-1 break-words text-xs leading-5 text-[#52658E] dark:text-[#94A3B8]">
                            {isCompanyExpense
                                ? (allRequests[0]?.service_type || 'Operasional Kantor & Non-Kapal')
                                : `${companyName || 'Perusahaan belum diisi'} ${imoNumber ? `• IMO ${imoNumber}` : ''}`}
                        </p>
                    </div>

                    <div className="mt-3 flex min-h-11 items-center gap-2 rounded-xl border border-[#BCE0FD] bg-[#E0F0FF] px-3 text-[#0060F4] dark:border-[#1E3A5F] dark:bg-[#132847] dark:text-[#60A5FA]">
                        <Layers className="size-4 shrink-0" aria-hidden="true" />
                        <div className="min-w-0">
                            <span className="block text-[10px] font-bold uppercase tracking-wider text-[#52658E] dark:text-[#94A3B8]">
                                {isCompanyExpense ? 'Nomor Pengajuan' : 'Nomor job'}
                            </span>
                            <span className="block break-all font-mono text-xs font-black" translate="no">
                                {jobNumber}
                            </span>
                        </div>
                    </div>

                    {/* Informasi inti kunjungan / pengajuan */}
                    {isCompanyExpense ? (
                        <div className="mt-2 grid grid-cols-2 gap-2 text-xs">
                            <div className="flex min-h-16 flex-col justify-center rounded-xl border border-[#DCEAF8] bg-[#F0F8FF] p-2.5 dark:border-[#1E3A5F] dark:bg-[#071322]">
                                <span className="block text-[10px] font-bold uppercase tracking-wider text-[#52658E] dark:text-[#94A3B8]">
                                    Tanggal Pengajuan
                                </span>
                                <span className="mt-1 block break-words text-xs font-bold leading-tight text-[#082870] dark:text-white">
                                    {allRequests[0]?.request_date ? formatDateOnly(allRequests[0].request_date) : '-'}
                                </span>
                            </div>
                            <div className="flex min-h-16 flex-col justify-center rounded-xl border border-[#DCEAF8] bg-[#F0F8FF] p-2.5 dark:border-[#1E3A5F] dark:bg-[#071322]">
                                <span className="block text-[10px] font-bold uppercase tracking-wider text-[#52658E] dark:text-[#94A3B8]">
                                    Kategori
                                </span>
                                <span className="mt-1 block break-words text-xs font-bold leading-tight text-[#082870] dark:text-white">
                                    {allRequests[0]?.service_type || 'Biaya Perusahaan'}
                                </span>
                            </div>
                        </div>
                    ) : (
                        <div className="mt-2 grid grid-cols-2 gap-2 text-xs">
                            {(() => {
                                const etaParts = getEtaParts(currentJob?.eta_at || allRequests[0]?.request_date);
                                return (
                                    <>
                                        <div className="flex min-h-16 flex-col justify-center rounded-xl border border-[#DCEAF8] bg-[#F0F8FF] p-2.5 dark:border-[#1E3A5F] dark:bg-[#071322]">
                                            <span className="block text-[10px] font-bold uppercase tracking-wider text-[#52658E] dark:text-[#94A3B8]">
                                                ETA
                                            </span>
                                            <span className="mt-1 block break-words text-xs font-bold leading-tight text-[#082870] dark:text-white">
                                                {etaParts.date}{etaParts.time ? ` • ${etaParts.time}` : ''}
                                            </span>
                                        </div>
                                        <div className="flex min-h-16 flex-col justify-center rounded-xl border border-[#DCEAF8] bg-[#F0F8FF] p-2.5 dark:border-[#1E3A5F] dark:bg-[#071322]">
                                            <span className="block text-[10px] font-bold uppercase tracking-wider text-[#52658E] dark:text-[#94A3B8]">
                                                Pelabuhan
                                            </span>
                                            <span className="mt-1 block break-words text-xs font-bold leading-tight text-[#082870] dark:text-white">
                                                {portName}
                                            </span>
                                        </div>
                                        <div className="col-span-2 flex min-h-14 items-center justify-between gap-3 rounded-xl border border-[#DCEAF8] bg-[#F8FBFF] px-3 py-2.5 dark:border-[#1E3A5F] dark:bg-[#071322]">
                                            <div className="min-w-0">
                                                <span className="block text-[10px] font-bold uppercase tracking-wider text-[#52658E] dark:text-[#94A3B8]">
                                                    SPK
                                                </span>
                                                <span className="mt-0.5 block break-all font-mono text-xs font-bold text-[#082870] dark:text-white" translate="no">
                                                    {currentJob?.work_order?.system_number || '-'}
                                                </span>
                                            </div>
                                            <span className="shrink-0 text-[10px] font-medium text-[#52658E] dark:text-[#94A3B8]">
                                                {currentShip?.call_sign ? `Call ${currentShip.call_sign}` : currentPort?.code || ''}
                                            </span>
                                        </div>
                                    </>
                                );
                            })()}
                        </div>
                    )}

                    {(currentJob?.completion_note || capabilities.can_create_completion_notes) && (
                        <div className="mt-3">
                            {renderCompletionNoteAction(true)}
                        </div>
                    )}
                </div>
            </div>

            <div className="mx-auto w-full max-w-full space-y-4 bg-white px-4 pb-24 pt-4 dark:bg-[#0C1D36] sm:px-6 md:space-y-5 md:bg-transparent md:pb-10 md:pt-6 md:dark:bg-transparent lg:px-8">
                {/* Desktop Navigation and Top Action Bar (hidden md:flex) */}
                <div className="hidden md:flex flex-wrap items-center justify-between gap-3">
                    <Link
                        href={route('requests.index')}
                        className="inline-flex min-h-11 items-center gap-2 rounded-xl bg-white px-3.5 text-sm font-semibold text-[#52658E] shadow-sm ring-1 ring-[#DCEAF8] transition hover:bg-[#F0F8FF] hover:text-[#0060F4] focus:outline-none focus-visible:ring-2 focus-visible:ring-[#0060F4] dark:bg-[#0C1D36] dark:text-[#94A3B8] dark:ring-[#1E3A5F] dark:hover:bg-[#132847] dark:hover:text-[#38BDF8]"
                    >
                        <ArrowLeft className="size-4" aria-hidden="true" />
                        {isCompanyExpense ? 'Kembali ke daftar pengajuan' : 'Kembali ke daftar kegiatan kapal'}
                    </Link>

                    <div className="flex items-center gap-2">
                        {capabilities.can_complete_spk && (
                            <button
                                type="button"
                                onClick={() => setShowCompleteSpkModal(true)}
                                className="inline-flex min-h-11 items-center gap-2 rounded-xl bg-emerald-600 px-4 text-sm font-bold text-white shadow-sm transition hover:bg-emerald-700 focus:outline-none focus-visible:ring-2 focus-visible:ring-emerald-500 cursor-pointer"
                            >
                                <CheckCircle className="size-4" aria-hidden="true" />
                                Selesaikan SPK
                            </button>
                        )}
                        {capabilities.is_spk_completed && (
                            <span className="inline-flex min-h-11 items-center gap-1.5 rounded-xl border border-emerald-200 bg-emerald-50 px-3.5 text-xs font-bold text-emerald-700 dark:border-emerald-800/40 dark:bg-emerald-950/30 dark:text-emerald-300">
                                <CheckCircle className="size-4 text-emerald-600 dark:text-emerald-400" />
                                SPK Selesai
                            </span>
                        )}
                        {capabilities.can_reopen_spk && (
                            <button
                                type="button"
                                onClick={() => setShowReopenSpkModal(true)}
                                className="inline-flex min-h-11 items-center gap-2 rounded-xl border border-amber-300 bg-amber-50 px-3.5 text-xs font-bold text-amber-800 shadow-sm transition hover:bg-amber-100 dark:border-amber-700/50 dark:bg-amber-950/40 dark:text-amber-300 dark:hover:bg-amber-900/40 cursor-pointer"
                            >
                                <RotateCcw className="size-4 text-amber-600 dark:text-amber-400" aria-hidden="true" />
                                Buka Kembali SPK
                            </button>
                        )}
                        <ActionMenu
                            label="Menu Aksi Kegiatan"
                            buttonLabel="Aksi Kegiatan"
                            buttonIcon={<SlidersHorizontal className="size-3.5 text-[#0060F4]" />}
                            groups={headerActionGroups}
                        />
                    </div>
                </div>

                {/* Desktop Overview Card (hidden md:block) */}
                <Card className="hidden md:block overflow-hidden border-[#DCEAF8] shadow-sm dark:border-[#1E3A5F]" padding="none">
                    <div className="p-5 sm:p-6 bg-gradient-to-r from-[#F0F8FF] via-white to-[#F0F8FF]/50 dark:from-[#071322] dark:via-[#0C1D36] dark:to-[#071322]">
                        <div className="flex flex-col gap-6 lg:flex-row lg:items-center lg:justify-between">
                            <div className="min-w-0 space-y-2.5">
                                <div className="space-y-1">
                                    <h1 className="text-balance text-2xl font-black tracking-tight text-[#0B1F63] dark:text-[#F1F5F9] sm:text-3xl">
                                        {shipName}
                                    </h1>
                                    <p className="max-w-2xl text-pretty text-sm text-[#52658E] dark:text-[#94A3B8]">
                                        {isCompanyExpense
                                            ? 'Pengajuan biaya operasional kantor & kebutuhan non-kapal PT Samudra Jaya Andalas.'
                                            : 'Kegiatan pelayanan keagenan dan logistik operasional kapal PT Samudra Jaya Andalas.'}
                                    </p>
                                </div>

                                <div className="flex flex-wrap items-center gap-x-5 gap-y-2.5 pt-2">
                                    <div className="flex min-w-0 items-center gap-2">
                                        <span className="flex size-8 shrink-0 items-center justify-center rounded-lg bg-[#EAF4FF] text-[#0060F4] dark:bg-[#132847] dark:text-[#60A5FA]">
                                            <Layers className="size-4" aria-hidden="true" />
                                        </span>
                                        <div className="min-w-0">
                                            <span className="block text-[11px] font-medium text-[#52658E] dark:text-[#94A3B8]">
                                                {isCompanyExpense ? 'Nomor Pengajuan' : 'Nomor job'}
                                            </span>
                                            <span className="block break-all font-mono text-sm font-bold text-[#0B1F63] dark:text-white" translate="no">
                                                {jobNumber}
                                            </span>
                                        </div>
                                    </div>

                                    {currentJob?.status && !isCompanyExpense && (
                                        <div className="flex items-center gap-2">
                                            <span className="text-[11px] font-medium text-[#52658E] dark:text-[#94A3B8]">
                                                Status
                                            </span>
                                            <StatusBadge
                                                status={portCallStatusLabel(currentJob.status)}
                                                label={portCallStatusLabel(currentJob.status)}
                                                showDot
                                                size="sm"
                                            />
                                        </div>
                                    )}

                                    {!isCompanyExpense && (
                                        <div className="flex min-w-0 items-center gap-2">
                                            <Anchor className="size-4 shrink-0 text-[#52658E] dark:text-[#94A3B8]" aria-hidden="true" />
                                            <div className="min-w-0">
                                                <span className="block text-[11px] font-medium text-[#52658E] dark:text-[#94A3B8]">
                                                    Pelabuhan
                                                </span>
                                                <span className="block text-pretty text-sm font-semibold text-[#0B1F63] dark:text-white">
                                                    {portName}
                                                </span>
                                            </div>
                                        </div>
                                    )}
                                </div>
                            </div>

                            {/* Vessel or Company Preview Box */}
                            {isCompanyExpense ? (
                                <div className="flex shrink-0 items-center gap-3.5 rounded-2xl border border-[#BCE0FD] bg-white/90 p-3.5 shadow-sm backdrop-blur-sm dark:border-[#1E3A5F] dark:bg-[#0C1D36] lg:min-w-80">
                                    <div className="flex size-14 shrink-0 items-center justify-center rounded-xl bg-[#0060F4] text-white">
                                        <Building2 className="size-7" />
                                    </div>
                                    <div className="min-w-0">
                                        <span className="text-[11px] font-extrabold uppercase tracking-wider text-[#0060F4] dark:text-[#60A5FA]">
                                            Biaya Perusahaan
                                        </span>
                                        <p className="truncate text-base font-extrabold text-[#0B1F63] dark:text-[#F1F5F9]">
                                            {allRequests[0]?.service_type || 'Operasional Kantor'}
                                        </p>
                                        <p className="mt-0.5 truncate text-xs font-medium text-[#52658E] dark:text-[#94A3B8]">
                                            Non-Kapal • {companyName}
                                        </p>
                                    </div>
                                </div>
                            ) : (
                                <div className="flex shrink-0 items-center gap-3.5 rounded-2xl border border-[#BCE0FD] bg-white/90 p-3.5 shadow-sm backdrop-blur-sm dark:border-[#1E3A5F] dark:bg-[#0C1D36] lg:min-w-80">
                                    <div className="relative">
                                        <ShipImage
                                            src={shipImage}
                                            alt={shipName}
                                            className="size-16 shrink-0 rounded-xl border border-[#DCEAF8] object-cover dark:border-[#1E3A5F]"
                                        />
                                        <span className="absolute -bottom-1 -right-1 flex size-5 items-center justify-center rounded-full bg-[#0060F4] text-white shadow">
                                            <ShipIcon className="size-3" />
                                        </span>
                                    </div>
                                    <div className="min-w-0">
                                        <span className="text-[11px] font-extrabold uppercase tracking-wider text-[#0060F4] dark:text-[#60A5FA]">
                                            Informasi Kapal
                                        </span>
                                        <p className="truncate text-base font-extrabold text-[#0B1F63] dark:text-[#F1F5F9]">
                                            {shipName}
                                        </p>
                                        <p className="mt-0.5 truncate text-xs font-medium text-[#52658E] dark:text-[#94A3B8]">
                                            IMO {imoNumber} {shipType !== '-' ? `• ${shipType}` : ''}
                                        </p>
                                    </div>
                                </div>
                            )}
                        </div>
                    </div>

                    {/* Metadata Strip */}
                    <div className="grid gap-px border-t border-[#DCEAF8] bg-[#DCEAF8] dark:border-[#1E3A5F] dark:bg-[#1E3A5F] sm:grid-cols-2 lg:grid-cols-4">
                        {(isCompanyExpense
                            ? [
                                {
                                    icon: Building2,
                                    label: 'Perusahaan / Entitas',
                                    value: companyName,
                                    sub: 'PT Samudra Jaya Andalas',
                                },
                                {
                                    icon: Layers,
                                    label: 'Kategori Biaya',
                                    value: allRequests[0]?.service_type || 'Biaya Perusahaan',
                                    sub: 'Operasional Kantor / Non-Kapal',
                                },
                                {
                                    icon: CalendarDays,
                                    label: 'Tanggal Pengajuan',
                                    value: allRequests[0]?.request_date ? formatDateOnly(allRequests[0].request_date) : '-',
                                    sub: 'Periode Berjalan',
                                },
                                {
                                    icon: FileText,
                                    label: 'Status Pengajuan',
                                    value: allRequests[0]?.status || 'Diajukan',
                                    sub: 'Jalur Tunggal Approval Direktur',
                                },
                            ]
                            : [
                                {
                                    icon: Building2,
                                    label: 'Perusahaan Pemilik / Agen',
                                    value: companyName,
                                    sub: 'Client / Owner Kapal',
                                },
                                {
                                    icon: MapPin,
                                    label: 'Pelabuhan Sandar / Labuh',
                                    value: portName,
                                    sub: currentPort?.code ? `Kode: ${currentPort.code}` : 'Wilayah Kerja SJA',
                                },
                                {
                                    icon: CalendarDays,
                                    label: 'Estimasi Kedatangan (ETA)',
                                    value: currentJob?.eta_at ? formatDateOnly(currentJob.eta_at) : (allRequests[0] ? formatDateOnly(allRequests[0].request_date) : '-'),
                                    sub: currentJob?.etd_at ? `ETD: ${formatDateOnly(currentJob.etd_at)}` : 'Jadwal operasional kapal',
                                },
                                {
                                    icon: FileText,
                                    label: 'Surat Perintah Kerja (SPK)',
                                    value: currentJob?.work_order?.system_number ? currentJob.work_order.system_number : (currentShip?.call_sign ? `Call Sign: ${currentShip.call_sign}` : 'Keagenan Kapal'),
                                    sub: currentShip?.flag ? `Bendera: ${currentShip.flag}` : 'Operasional Wilayah Kerja SJA',
                                },
                            ]
                        ).map(({ icon: Icon, label, value, sub }) => (
                            <div key={label} className="min-w-0 bg-white p-4 dark:bg-[#0C1D36]">
                                <div className="flex items-center gap-2 text-xs font-semibold text-[#52658E] dark:text-[#94A3B8]">
                                    <Icon className="size-4 shrink-0 text-[#0060F4] dark:text-[#60A5FA]" aria-hidden="true" />
                                    {label}
                                </div>
                                <p className="mt-1 text-sm font-bold text-[#0B1F63] dark:text-[#F1F5F9] break-words">
                                    {value}
                                </p>
                                <p className="mt-0.5 text-[11px] text-[#8C9BB9] dark:text-[#64748B] break-words">
                                    {sub}
                                </p>
                            </div>
                        ))}
                    </div>
                </Card>

                {/* 2. DAFTAR LANGSUNG SEMUA PENGAJUAN & ITEM-ITEMNYA */}
                <div className="space-y-4 pt-1 md:space-y-6 md:pt-2">
                    <div className="flex items-center justify-between gap-3">
                        <div className="flex items-center gap-2 min-w-0">
                            <span className="flex size-7 shrink-0 items-center justify-center rounded-lg bg-[#E0F0FF] text-[#0060F4] dark:bg-[#132847] dark:text-[#60A5FA]">
                                <FileText className="size-4" />
                            </span>
                            <h2 className="text-sm sm:text-base md:text-lg font-black tracking-tight text-[#0B1F63] dark:text-[#F1F5F9] leading-tight break-words">
                                Daftar Surat Pengajuan &amp; Rincian Kebutuhan
                            </h2>
                        </div>
                        <span className="shrink-0 rounded-xl border border-[#DCEAF8] bg-white px-2.5 py-1 font-mono text-xs font-bold text-[#0B1F63] dark:border-[#1E3A5F] dark:bg-[#0C1D36] dark:text-[#F1F5F9]">
                            {allRequests.length} Pengajuan
                        </span>
                    </div>

                    {/* Alert Banner jika ada validasi harga Rp 0 atau error backend */}
                    {(priceValidationErrors.length > 0 || errors?.selected_items) && (
                        <div role="alert" className="border-l-2 border-amber-500 bg-amber-50/70 px-3 py-2.5 dark:bg-amber-950/30">
                            <div className="flex items-start gap-2">
                                <AlertCircle className="mt-0.5 size-4 shrink-0 text-amber-600 dark:text-amber-400" />
                                <div className="min-w-0 flex-1 text-xs text-amber-900 dark:text-amber-200">
                                    <p className="font-bold">Lengkapi HPP dan harga jual item terpilih.</p>
                                    {errors?.selected_items && (
                                        <p className="mt-1 font-semibold text-rose-600 dark:text-rose-400">
                                            {errors.selected_items}
                                        </p>
                                    )}
                                    {priceValidationErrors.length > 0 && (
                                        <ul className="mt-1 list-inside list-disc space-y-0.5">
                                            {priceValidationErrors.map((msg, idx) => (
                                                <li key={idx}>{msg}</li>
                                            ))}
                                        </ul>
                                    )}
                                </div>
                                {priceValidationErrors.length > 0 && (
                                    <button
                                        type="button"
                                        onClick={() => setPriceValidationErrors([])}
                                        className="flex size-9 shrink-0 items-center justify-center rounded-lg text-amber-700 hover:bg-amber-100 focus-visible:outline-2 focus-visible:outline-[#0060F4] dark:text-amber-300 dark:hover:bg-amber-900"
                                        aria-label="Tutup pesan validasi"
                                    >
                                        <X className="size-4" />
                                    </button>
                                )}
                            </div>
                        </div>
                    )}

                    {allRequests.length > 0 && activeRequest && (
                        <div className="overflow-hidden rounded-2xl border border-[#DCEAF8] bg-white shadow-sm dark:border-[#1E3A5F] dark:bg-[#0C1D36]">
                            <div className="border-b border-[#DCEAF8] bg-[#F8FBFF] p-2 dark:border-[#1E3A5F] dark:bg-[#071322] sm:p-3">
                                <div
                                    role="tablist"
                                    aria-label="Pilih surat pengajuan"
                                    className="flex snap-x gap-2 overflow-x-auto pb-1"
                                >
                                    {allRequests.map((shipRequest) => {
                                        const isActive = shipRequest.id === activeRequest.id;
                                        const selectedCount = (selectedItemIdsByReq[shipRequest.id] || []).length;
                                        const evidenceCount = (shipRequest.items || []).filter((item) => item.attachment_url).length;

                                        return (
                                            <button
                                                key={shipRequest.id}
                                                id={`request-tab-${shipRequest.id}`}
                                                type="button"
                                                role="tab"
                                                aria-selected={isActive}
                                                aria-controls={`request-panel-${shipRequest.id}`}
                                                tabIndex={isActive ? 0 : -1}
                                                onClick={() => setActiveRequestId(shipRequest.id)}
                                                onKeyDown={(event) => handleRequestTabKeyDown(event, shipRequest.id)}
                                                className={`min-h-16 min-w-60 snap-start rounded-xl border px-3 py-2.5 text-left transition focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] ${isActive
                                                    ? 'border-[#0060F4] bg-[#E0F0FF] shadow-2xs dark:border-[#60A5FA] dark:bg-[#132847]'
                                                    : 'border-[#DCEAF8] bg-white hover:border-[#BCE0FD] hover:bg-[#F0F8FF] dark:border-[#1E3A5F] dark:bg-[#0C1D36] dark:hover:bg-[#132847]'
                                                    }`}
                                            >
                                                <span className="flex items-start justify-between gap-2">
                                                    <span
                                                        className={`min-w-0 break-all font-mono text-xs font-black ${isActive
                                                            ? 'text-[#0060F4] dark:text-[#60A5FA]'
                                                            : 'text-[#0B1F63] dark:text-[#F1F5F9]'
                                                            }`}
                                                        translate="no"
                                                    >
                                                        {shipRequest.request_number}
                                                    </span>
                                                    {shipRequest.id === newestRequestId && (
                                                        <span className="shrink-0 rounded-full bg-[#0060F4] px-2 py-0.5 text-[9px] font-bold uppercase tracking-wide text-white">
                                                            Terbaru
                                                        </span>
                                                    )}
                                                </span>
                                                <span className="mt-1.5 flex flex-wrap items-center gap-x-2 gap-y-1 text-[10px] font-semibold text-[#52658E] dark:text-[#94A3B8]">
                                                    <span>{shipRequest.items?.length ?? 0} item</span>
                                                    <span>{evidenceCount} bukti</span>
                                                    {selectedCount > 0 && (
                                                        <span className="rounded-full bg-[#0060F4] px-1.5 py-0.5 text-white">
                                                            {selectedCount} dipilih
                                                        </span>
                                                    )}
                                                </span>
                                            </button>
                                        );
                                    })}
                                </div>
                            </div>

                            <div
                                id={`request-panel-${activeRequest.id}`}
                                role="tabpanel"
                                aria-labelledby={`request-tab-${activeRequest.id}`}
                                tabIndex={0}
                                className="focus-visible:outline-2 focus-visible:outline-offset-[-2px] focus-visible:outline-[#0060F4]"
                            >
                                <div className="hidden md:flex flex-col gap-3 px-4 py-3.5 sm:flex-row sm:items-start sm:justify-between">
                                    <div className="min-w-0">
                                        <div className="flex flex-wrap items-center gap-2">
                                            <button
                                                type="button"
                                                onClick={() => handleCopy(activeRequest.request_number)}
                                                className="inline-flex min-h-9 max-w-full items-center gap-1.5 rounded-lg px-2 font-mono text-sm font-black text-[#0060F4] hover:bg-[#F0F8FF] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:hover:bg-[#132847]"
                                                title="Salin nomor pengajuan"
                                            >
                                                <Tag aria-hidden="true" className="size-3.5 shrink-0" />
                                                <span className="break-all" translate="no">{activeRequest.request_number}</span>
                                                {copiedNumber === activeRequest.request_number ? (
                                                    <Check aria-hidden="true" className="size-3.5 shrink-0 text-[#087443]" />
                                                ) : (
                                                    <Copy aria-hidden="true" className="size-3.5 shrink-0 text-[#52658E]" />
                                                )}
                                            </button>
                                            <StatusBadge status={activeRequest.status} label={requestStatusLabel(activeRequest.status)} showDot size="sm" />
                                        </div>
                                        <p className="mt-1 text-xs text-[#52658E] dark:text-[#94A3B8]">
                                            Dibuat oleh <strong className="text-[#0B1F63] dark:text-[#F1F5F9]">{activeRequest.creator?.name || 'Staff'}</strong>
                                            {' · '}{formatDateTime(activeRequest.request_date)}
                                        </p>
                                        {activeRequest.notes && !activeRequest.notes.toLowerCase().includes('pengajuan clearance in untuk kapal') && (
                                            <p className="mt-1 max-w-3xl text-pretty text-xs italic text-[#52658E] dark:text-[#94A3B8]">
                                                “{activeRequest.notes}”
                                            </p>
                                        )}
                                    </div>

                                    {totalSelectedCount > 0 && (
                                        <div className="rounded-xl bg-[#F0F8FF] px-3 py-2 text-[11px] font-semibold text-[#52658E] dark:bg-[#132847] dark:text-[#94A3B8]">
                                            <p className="font-bold text-[#0B1F63] dark:text-[#F1F5F9]">Pilihan lintas tab tetap tersimpan</p>
                                            <p>{totalSelectedCount} item dari seluruh REQ siap diajukan sekaligus.</p>
                                        </div>
                                    )}
                                </div>

                                <RequestEvidenceGallery request={activeRequest} />
                            </div>
                        </div>
                    )}

                    {/* Status Approval Breakdown (Item Disetujui vs Item Belum Disetujui oleh Direktur) */}
                    {activeRequest && activeRequest.items && (
                        (() => {
                            const approvedItems = activeRequest.items.filter((it) => it.director_status === 'approved');
                            const unapprovedItems = activeRequest.items.filter((it) => it.director_status !== 'approved');

                            if (approvedItems.length === 0 || unapprovedItems.length === 0) return null;

                            return (
                                <div className="rounded-2xl border border-amber-300 bg-amber-50/60 p-4 shadow-sm dark:border-amber-800 dark:bg-amber-950/20">
                                    <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2 mb-3">
                                        <div className="flex items-center gap-2">
                                            <AlertTriangle className="size-5 text-amber-600 dark:text-amber-400 shrink-0" />
                                            <div>
                                                <h4 className="text-sm font-bold text-[#0B1F63] dark:text-white">
                                                    Status Keputusan Direktur (Pak Ryan): Disetujui Sebagian
                                                </h4>
                                                <p className="text-xs text-[#52658E] dark:text-[#94A3B8]">
                                                    Hanya sebagian item yang disetujui. Item yang belum disetujui otomatis dikembalikan ke Bu Titik untuk diajukan ulang.
                                                </p>
                                            </div>
                                        </div>
                                        <span className="inline-flex items-center gap-1.5 self-start sm:self-auto rounded-full bg-amber-200/80 px-2.5 py-1 text-xs font-bold text-amber-900 dark:bg-amber-900/60 dark:text-amber-200">
                                            {approvedItems.length} Disetujui · {unapprovedItems.length} Perlu Diajukan Ulang
                                        </span>
                                    </div>

                                    <div className="grid grid-cols-1 md:grid-cols-2 gap-3.5">
                                        {/* Item yang Sudah Disetujui */}
                                        <div className="rounded-xl border border-emerald-200 bg-emerald-50/80 p-3.5 dark:border-emerald-800 dark:bg-emerald-950/30">
                                            <div className="flex items-center gap-2 text-xs font-bold text-emerald-800 dark:text-emerald-300 mb-2">
                                                <CheckCircle2 className="size-4 text-emerald-600 dark:text-emerald-400" />
                                                <span>Item yang Sudah Disetujui Pak Ryan ({approvedItems.length} Item)</span>
                                            </div>
                                            <div className="space-y-1.5">
                                                {approvedItems.map((it) => (
                                                    <div key={it.id} className="flex items-center justify-between text-xs bg-white/90 dark:bg-[#071322]/90 p-2 rounded-lg border border-emerald-100 dark:border-emerald-900/50">
                                                        <span className="font-semibold text-[#0B1F63] dark:text-white">
                                                            {it.item_name} ({it.quantity} {it.unit || 'Item'})
                                                        </span>
                                                        <span className="font-mono font-bold text-emerald-700 dark:text-emerald-400">
                                                            {formatRupiah(Number(it.hpp_price) * Number(it.quantity))}
                                                        </span>
                                                    </div>
                                                ))}
                                            </div>
                                            <p className="mt-2 text-[10.5px] text-emerald-700 dark:text-emerald-400 font-medium">
                                                ✓ Item di atas sudah disetujui Pak Ryan (Direktur) dan siap diproses / dibuat invoice.
                                            </p>
                                        </div>

                                        {/* Item yang Belum Disetujui / Dikembalikan ke Bu Titik */}
                                        <div className="rounded-xl border border-amber-300 bg-amber-50/90 p-3.5 dark:border-amber-700 dark:bg-amber-950/40">
                                            <div className="flex items-center justify-between gap-2 text-xs font-bold text-amber-900 dark:text-amber-200 mb-2">
                                                <div className="flex items-center gap-2">
                                                    <AlertTriangle className="size-4 text-amber-600 dark:text-amber-400" />
                                                    <span>Item Belum Disetujui / Dikembalikan ke Bu Titik ({unapprovedItems.length} Item)</span>
                                                </div>
                                            </div>
                                            <div className="space-y-1.5">
                                                {unapprovedItems.map((it) => (
                                                    <div key={it.id} className="bg-white/90 dark:bg-[#071322]/90 p-2 rounded-lg border border-amber-200 dark:border-amber-900/50">
                                                        <div className="flex items-center justify-between text-xs">
                                                            <span className="font-semibold text-[#0B1F63] dark:text-white">
                                                                {it.item_name} ({it.quantity} {it.unit || 'Item'})
                                                            </span>
                                                            <span className="font-mono font-bold text-[#0B1F63] dark:text-white">
                                                                {formatRupiah(Number(it.hpp_price) * Number(it.quantity))}
                                                            </span>
                                                        </div>
                                                        {it.director_notes && (
                                                            <div className="mt-1 text-[11px] text-amber-800 dark:text-amber-300 italic">
                                                                💬 Catatan Pak Ryan: {it.director_notes}
                                                            </div>
                                                        )}
                                                    </div>
                                                ))}
                                            </div>
                                            <p className="mt-2 text-[10.5px] text-amber-800 dark:text-amber-300 font-medium">
                                                ⚠️ Item ini belum disetujui atau dikembalikan oleh Direktur. Bu Titik dapat memilih item di bawah dan mengajukan ulang dengan tanggal pengajuan yang ditentukan.
                                            </p>
                                        </div>
                                    </div>
                                </div>
                            );
                        })()
                    )}

                    {/* Riwayat Pengajuan & Keputusan Direktur */}
                    <RequestAuditHistory
                        histories={activeRequest?.histories || []}
                        requestNumber={activeRequest?.request_number}
                    />

                    {/* Banner Nota Rampung & Kurang Bayar Pelindo */}
                    {!isCompanyExpense && (currentJob || activeRequest?.ship_id) && (
                        <div className="flex flex-col gap-3 rounded-2xl border border-amber-300 bg-amber-50/80 p-4 text-xs dark:border-amber-900/60 dark:bg-amber-950/25 sm:flex-row sm:items-center sm:justify-between shadow-2xs">
                            <div className="flex items-start gap-3">
                                <div className="flex size-9 shrink-0 items-center justify-center rounded-xl bg-amber-600 text-white shadow-2xs">
                                    <FileText className="size-5" />
                                </div>
                                <div>
                                    <div className="flex flex-wrap items-center gap-2">
                                        <h4 className="font-extrabold text-[#0B1F63] dark:text-[#F1F5F9] text-sm">
                                            Nota Rampung Pelindo & Pengajuan Kurang Bayar
                                        </h4>
                                        {currentJob?.completion_note && (
                                            <span className="inline-flex items-center gap-1 rounded-full bg-emerald-100 px-2 py-0.5 text-[10px] font-bold text-emerald-800 dark:bg-emerald-950/50 dark:text-emerald-300">
                                                <CheckCircle2 className="size-3" />
                                                Nota Tersedia ({currentJob.completion_note.document_number})
                                            </span>
                                        )}
                                    </div>
                                    <p className="mt-0.5 text-[#52658E] dark:text-[#94A3B8] leading-relaxed max-w-2xl">
                                        {currentJob?.completion_note
                                            ? `Nota Rampung resmi (${currentJob.completion_note.document_number}) telah dicatat. Masukkan nominal kekurangan bayar jika terdapat selisih tagihan riil dari Pelindo untuk diajukan ke Pak Ryan (Direktur).`
                                            : 'Upload berkas Nota Rampung resmi Pelindo dan masukkan nominal kekurangan bayar (jika ada). Pengajuan ini akan langsung diteruskan ke Pak Ryan (Direktur) untuk persetujuan pembayaran.'}
                                    </p>
                                </div>
                            </div>
                            <div className="flex flex-wrap items-center gap-2 shrink-0">
                                {currentJob?.completion_note && (
                                    <FileViewerTrigger
                                        url={route('completion-notes.document', {
                                            completionNote: currentJob.completion_note.id,
                                            view: 1,
                                        })}
                                        title={`Nota Rampung ${currentJob.completion_note.document_number}`}
                                        fileType="pdf"
                                        downloadUrl={route('completion-notes.document', {
                                            completionNote: currentJob.completion_note.id,
                                            download: 1,
                                        })}
                                        className="inline-flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-3 py-2 text-xs font-bold text-[#0B1F63] hover:bg-slate-50 dark:border-slate-700 dark:bg-[#0C1D36] dark:text-white"
                                    >
                                        <FileCheck2 className="size-3.5 text-emerald-600" />
                                        Lihat Dokumen
                                    </FileViewerTrigger>
                                )}
                                {capabilities.can_process_requests && (
                                    <Button
                                        type="button"
                                        size="sm"
                                        variant="primary"
                                        leftIcon={<FileUp className="size-3.5" />}
                                        onClick={openNotaRampungModal}
                                        className="w-full sm:w-auto bg-amber-600 hover:bg-amber-700 font-bold text-white shadow-xs"
                                    >
                                        {currentJob?.completion_note ? 'Ajukan Kurang Bayar Pelindo' : 'Upload Nota Rampung & Kurang Bayar'}
                                    </Button>
                                )}
                            </div>
                        </div>
                    )}

                    {/* Callout Tambahan Biaya Taktis (Kekurangan Realisasi / Ngebon Lapangan) */}
                    {!isCompanyExpense && activeRequest && (activeRequest.items?.some(isTaktisItem) || activeRequest.service_type === 'clearance_in') && (
                        <div className="flex flex-col gap-3 rounded-2xl border border-[#BCE0FD] bg-[#F0F8FF] p-4 text-xs dark:border-[#1E3A5F] dark:bg-[#0C1D36] sm:flex-row sm:items-center sm:justify-between shadow-2xs">
                            <div className="flex items-start gap-3">
                                <div className="flex size-9 shrink-0 items-center justify-center rounded-xl bg-[#0060F4] text-white shadow-2xs">
                                    <DollarSign className="size-5" />
                                </div>
                                <div>
                                    <h4 className="font-extrabold text-[#0B1F63] dark:text-[#F1F5F9] text-sm">
                                        Penyesuaian Biaya Taktis / Clearance (Ngebon / Realisasi Riil)
                                    </h4>
                                    <p className="mt-0.5 text-[#52658E] dark:text-[#94A3B8] leading-relaxed max-w-2xl">
                                        Biaya taktis di pelabuhan bersifat panjar / ngebon. Jika biaya riil di lapangan lebih besar dari pengajuan awal (misal diajukan Rp 1.500.000 ternyata naik menjadi Rp 1.700.000), buat pengajuan kekurangan (Rp 200.000) agar disetujui Direktur dan dimasukkan ke invoice penagihan.
                                    </p>
                                </div>
                            </div>
                            <div className="shrink-0">
                                <Button
                                    type="button"
                                    size="sm"
                                    variant="primary"
                                    leftIcon={<Plus className="size-3.5" />}
                                    onClick={() => openTaktisSupplementModal(activeRequest)}
                                    className="w-full sm:w-auto bg-[#0060F4] hover:bg-[#082870] font-bold text-white shadow-xs"
                                >
                                    Ajukan Tambahan Taktis
                                </Button>
                            </div>
                        </div>
                    )}

                    {/* Toolbar Selesaikan Semua Item Disetujui Sekaligus */}
                    {capabilities.can_process_requests && allCompletableItemsAcrossJob.length > 0 && (
                        <div className="flex flex-col gap-3 rounded-2xl border border-emerald-300 bg-emerald-50/90 p-4 text-xs dark:border-emerald-800 dark:bg-emerald-950/40 sm:flex-row sm:items-center sm:justify-between shadow-2xs">
                            <div className="flex items-start gap-3">
                                <div className="flex size-9 shrink-0 items-center justify-center rounded-xl bg-emerald-600 text-white shadow-2xs">
                                    <CheckCircle2 className="size-5" />
                                </div>
                                <div>
                                    <div className="flex items-center gap-2">
                                        <h4 className="font-extrabold text-[#0B1F63] dark:text-[#F1F5F9] text-sm">
                                            Penyelesaian Operasional Item Pengajuan
                                        </h4>
                                        <span className="inline-flex items-center gap-1 rounded-full bg-emerald-200/80 px-2.5 py-0.5 text-[10px] font-black text-emerald-900 dark:bg-emerald-900 dark:text-emerald-200">
                                            {allCompletableItemsAcrossJob.length} Item Siap Diselesaikan
                                        </span>
                                    </div>
                                    <p className="mt-0.5 text-[#52658E] dark:text-[#94A3B8] leading-relaxed max-w-2xl">
                                        Pak Ryan (Direktur) telah menyetujui item pengajuan di bawah ini. Klik tombol di samping untuk langsung menyelesaikan pemenuhan seluruh item sekaligus menjadi status <strong>Selesai</strong>.
                                    </p>
                                </div>
                            </div>
                            <div className="shrink-0">
                                <Button
                                    type="button"
                                    size="sm"
                                    variant="primary"
                                    leftIcon={<CheckCircle2 className="size-4" />}
                                    isLoading={batchCompleting}
                                    onClick={handleCompleteAllApprovedAcrossJob}
                                    className="w-full sm:w-auto bg-emerald-600 hover:bg-emerald-700 font-bold text-white shadow-xs min-h-10 px-4"
                                >
                                    Selesaikan Semua Item Sekaligus ({allCompletableItemsAcrossJob.length})
                                </Button>
                            </div>
                        </div>
                    )}

                    {/* Toolbar Aksi Sekaligus (Batch Actions ke Direktur) */}
                    {canUseAdminActions && allEditableItemsAcrossJob.length > 0 && (
                        <div className="space-y-3 rounded-2xl border border-[#BCE0FD] bg-[#E0F0FF]/90 p-4 shadow-sm dark:border-[#1E3A5F] dark:bg-[#0C1D36]">
                            <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                                <div className="flex flex-wrap items-center gap-3">
                                    <label className="inline-flex cursor-pointer select-none items-center gap-2 text-xs font-bold text-[#0B1F63] dark:text-[#F1F5F9]">
                                        <input
                                            type="checkbox"
                                            checked={isAllSelectedAcrossJob}
                                            ref={(el) => {
                                                if (el) el.indeterminate = isIndeterminateAcrossJob;
                                            }}
                                            onChange={handleToggleSelectAllAcrossJob}
                                            className="size-4 rounded border-[#BCE0FD] text-[#0060F4] focus:ring-[#0060F4]"
                                        />
                                        <span>Pilih Semua Item Lintas REQ ({totalSelectedCount} dari {allEditableItemsAcrossJob.length} dipilih)</span>
                                    </label>

                                    {/* {totalUrgentCount > 0 && (
                                        <span className="inline-flex items-center gap-1 rounded-full border border-rose-300 bg-rose-100 px-2.5 py-0.5 text-xs font-black text-rose-700 dark:border-rose-800 dark:bg-rose-950 dark:text-rose-300">
                                            <Flame className="size-3.5 animate-pulse fill-rose-600 text-rose-600 motion-reduce:animate-none" />
                                            {totalUrgentCount} Item Mendesak
                                        </span>
                                    )} */}
                                </div>

                                <div className="flex flex-wrap items-center gap-2">
                                    <Button
                                        type="button"
                                        size="sm"
                                        variant="secondary"
                                        leftIcon={<Save className="size-3.5" />}
                                        disabled={activeAction !== null || allEditableItemsAcrossJob.length === 0}
                                        onClick={handleSaveAllPricesAcrossJob}
                                    >
                                        {activeAction === 'batch-save-all' ? 'Menyimpan…' : `Simpan Semua Harga (${allEditableItemsAcrossJob.length})`}
                                    </Button>

                                    <Button
                                        type="button"
                                        size="sm"
                                        variant="primary"
                                        leftIcon={<Send className="size-3.5" />}
                                        isLoading={activeAction === 'batch-forward-all'}
                                        disabled={activeAction !== null || totalSelectedCount === 0}
                                        onClick={handleBatchForwardAllToDirector}
                                        className="bg-[#0060F4] font-bold shadow-xs hover:bg-[#082870]"
                                    >
                                        {allEditableItemsAcrossJob.some(({ item }) => item.director_notes || item.status === 'pending')
                                            ? `Ajukan Ulang ke Direktur (${totalSelectedCount} Item)`
                                            : `Ajukan Sekaligus ke Direktur (${totalSelectedCount} Item)`}
                                    </Button>
                                </div>
                            </div>

                            <div className="grid grid-cols-1 gap-3.5 sm:grid-cols-2 pt-1">
                                <div>
                                    <label className="block text-xs font-bold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                                        Tanggal Pengajuan ke Pak Ryan (Direktur)
                                    </label>
                                    <div className="flex items-center gap-2">
                                        <input
                                            type="date"
                                            value={submissionDate}
                                            onChange={(e) => setSubmissionDate(e.target.value)}
                                            className="h-9 rounded-lg border border-[#BCE0FD] bg-white px-3 text-xs font-bold text-[#0B1F63] shadow-xs focus:border-[#0060F4] focus:ring-1 focus:ring-[#0060F4] dark:border-[#1E3A5F] dark:bg-[#071322] dark:text-white"
                                        />
                                        <button
                                            type="button"
                                            onClick={() => setSubmissionDate(new Date().toISOString().split('T')[0])}
                                            className="h-9 px-2.5 rounded-lg border border-[#DCEAF8] bg-white text-[11px] font-bold text-[#0060F4] hover:bg-[#F0F8FF] dark:border-[#1E3A5F] dark:bg-[#0E223F] dark:text-[#38BDF8]"
                                        >
                                            Hari Ini
                                        </button>
                                        <button
                                            type="button"
                                            onClick={() => {
                                                const d = new Date();
                                                d.setDate(d.getDate() + 1);
                                                setSubmissionDate(d.toISOString().split('T')[0]);
                                            }}
                                            className="h-9 px-2.5 rounded-lg border border-[#DCEAF8] bg-white text-[11px] font-bold text-[#0060F4] hover:bg-[#F0F8FF] dark:border-[#1E3A5F] dark:bg-[#0E223F] dark:text-[#38BDF8]"
                                        >
                                            Besok
                                        </button>
                                    </div>
                                    <p className="mt-1 text-[10.5px] text-[#52658E] dark:text-[#94A3B8]">
                                        Tanggal pengajuan ini dicatat di riwayat pengajuan dan terlihat oleh Pak Ryan (Direktur).
                                    </p>
                                </div>

                                <div>
                                    <Textarea
                                        id="job-admin-forward-notes"
                                        name="admin_notes"
                                        autoComplete="off"
                                        label="Catatan untuk Direktur (Opsional)"
                                        helperText="Berlaku untuk seluruh item yang dipilih dan tetap terlihat pada riwayat approval."
                                        rows={2}
                                        maxLength={1000}
                                        showCharCount
                                        value={batchAdminNotes}
                                        onChange={(event) => setBatchAdminNotes(event.target.value)}
                                        disabled={activeAction !== null}
                                        placeholder="Contoh: Pengajuan ulang item setelah revisi; HPP telah disesuaikan…"
                                    />
                                </div>
                            </div>
                        </div>
                    )}

                    <Table<DesktopRequestItemRow>
                        className="hidden md:block"
                        columns={[
                            ...(canUseAdminActions
                                ? [
                                    {
                                        key: 'select',
                                        header: 'Pilih',
                                        align: 'center' as const,
                                        width: '64px',
                                        render: ({ request: req, item }: DesktopRequestItemRow) => {
                                            const isEditable =
                                                !['Selesai', 'Dibatalkan'].includes(req.status) &&
                                                item.director_status !== 'approved' &&
                                                item.status !== 'diajukan_ke_direktur' &&
                                                !item.is_invoiced;

                                            if (!isEditable) {
                                                return <span aria-hidden="true" className="text-[#8C9BB9]">—</span>;
                                            }

                                            const selectedIds = selectedItemIdsByReq[req.id] || [];

                                            return (
                                                <input
                                                    type="checkbox"
                                                    checked={selectedIds.includes(item.id)}
                                                    onChange={(event) => {
                                                        const checked = event.target.checked;
                                                        setSelectedItemIdsByReq((current) => {
                                                            const previous = current[req.id] || [];

                                                            return {
                                                                ...current,
                                                                [req.id]: checked
                                                                    ? Array.from(new Set([...previous, item.id]))
                                                                    : previous.filter((id) => id !== item.id),
                                                            };
                                                        });
                                                    }}
                                                    aria-label={`Pilih ${item.item_name}`}
                                                    className="size-4 rounded border-[#BCE0FD] text-[#0060F4] focus:ring-[#0060F4]"
                                                />
                                            );
                                        },
                                    },
                                ]
                                : []),
                            {
                                key: 'action',
                                header: 'Aksi',
                                align: 'center',
                                width: '230px',
                                render: ({ request: req, item, isFirstForRequest }) => {
                                    const isEditable =
                                        !['Selesai', 'Dibatalkan'].includes(req.status) &&
                                        item.director_status !== 'approved' &&
                                        item.status !== 'diajukan_ke_direktur' &&
                                        !item.is_invoiced;
                                    const canAddItem =
                                        capabilities.can_create_requests &&
                                        !['Selesai', 'Dibatalkan'].includes(req.status);
                                    const canCreateClearanceInvoice =
                                        canUseAdminActions &&
                                        req.service_type === 'clearance_in' &&
                                        (req.items || []).some(
                                            (requestItem) =>
                                                requestItem.director_status === 'approved' &&
                                                !requestItem.is_invoiced
                                        );

                                    return (
                                        <div className="flex flex-wrap items-center justify-center gap-1.5">
                                            <RequestItemWorkflowAction
                                                requestId={req.id}
                                                requestNumber={req.request_number}
                                                serviceType={req.service_type}
                                                item={item}
                                                canProcess={capabilities.can_process_requests}
                                                compact
                                            />

                                            {!isCompanyExpense && isTaktisItem(item) && (
                                                <button
                                                    type="button"
                                                    onClick={() => openTaktisSupplementModal(req, item)}
                                                    title="Ajukan kekurangan biaya taktis (ngebon/realisasi lapangan)"
                                                    className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-[#0060F4]/30 bg-[#F0F8FF] px-2 text-xs font-bold text-[#0060F4] hover:bg-[#0060F4] hover:text-white transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:bg-[#132847] dark:text-[#60A5FA]"
                                                >
                                                    <Plus className="size-3" aria-hidden="true" />
                                                    Tambahan Taktis
                                                </button>
                                            )}

                                            {canUseAdminActions && isEditable && (
                                                <button
                                                    type="button"
                                                    onClick={() => handleSaveItemPrice(req.id, item.id)}
                                                    disabled={savingItemId === item.id}
                                                    className="inline-flex min-h-9 items-center gap-1 rounded-lg bg-[#E0F0FF] px-2.5 text-xs font-bold text-[#0060F4] hover:bg-[#BCE0FD] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] disabled:opacity-50 dark:bg-[#132847] dark:text-[#60A5FA]"
                                                >
                                                    <Save className="size-3" aria-hidden="true" />
                                                    {savingItemId === item.id ? 'Menyimpan…' : 'Simpan'}
                                                </button>
                                            )}

                                            {isFirstForRequest && canCreateClearanceInvoice && (
                                                <button
                                                    type="button"
                                                    onClick={() =>
                                                        runAction(
                                                            `clearance-invoice-${req.id}`,
                                                            route('requests.clearance-in-invoice', req.id)
                                                        )
                                                    }
                                                    disabled={activeAction !== null}
                                                    className="inline-flex min-h-9 items-center gap-1 rounded-lg bg-[#0060F4] px-2.5 text-xs font-bold text-white hover:bg-[#082870] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] disabled:opacity-50"
                                                >
                                                    <FileText className="size-3" aria-hidden="true" />
                                                    Invoice
                                                </button>
                                            )}

                                        </div>
                                    );
                                },
                            },
                            {
                                key: 'item',
                                header: 'Item',
                                width: '230px',
                                render: ({ item }) => (
                                    <div className="space-y-1">
                                        <div className="flex flex-wrap items-center gap-1.5">
                                            <p className="text-pretty font-bold text-[#0B1F63] dark:text-[#F1F5F9]">
                                                {item.item_name}
                                            </p>
                                            <ItemSubmissionHistoryBadge item={item} />
                                        </div>
                                        <RequirementDate value={item.required_date} />
                                        <ItemEvidenceLinks
                                            item={item}
                                            onEditSupplierInvoice={canEditSupplierInvoice(item) ? () => openSupplierInvoiceModal(item) : undefined}
                                        />
                                        {item.surplus_amount && Number(item.surplus_amount) > 0 && (
                                            <div className="mt-1.5 rounded-lg border border-amber-300 bg-amber-50 p-2 text-[11px] leading-tight text-amber-900 dark:border-amber-700 dark:bg-amber-950/40 dark:text-amber-200">
                                                <div className="font-bold flex items-center gap-1 text-amber-800 dark:text-amber-300">
                                                    🔄 Pengalihan Kelebihan Dana
                                                </div>
                                                <div className="mt-1 space-y-0.5 text-[10.5px]">
                                                    <div>Total Biaya Nota ({item.quantity} {item.unit || 'Item'}): <strong className="font-mono">{formatRupiah(Number(item.original_hpp_price || item.hpp_price) * Number(item.quantity))}</strong></div>
                                                    <div className="text-emerald-700 dark:text-emerald-400">Pengalihan Sisa: <strong className="font-mono">- {formatRupiah(item.surplus_amount)}</strong> dari item <strong>{item.surplus_source_item_name || 'lain'}</strong></div>
                                                    <div className="font-bold text-[#0B1F63] dark:text-white pt-1 border-t border-amber-200 dark:border-amber-800">
                                                        Pembayaran Riil Kas: <strong className="font-mono text-[#0060F4] dark:text-[#38BDF8]">{formatRupiah(Number(item.hpp_price) * Number(item.quantity))}</strong>
                                                        <span className="font-normal text-amber-800 dark:text-amber-300 block text-[10px] mt-0.5">
                                                            (Hanya bayar {formatRupiah(Number(item.hpp_price) * Number(item.quantity))} karena ada sisa pembayaran {formatRupiah(item.surplus_amount)} dari item {item.surplus_source_item_name || 'lain'})
                                                        </span>
                                                    </div>
                                                </div>
                                            </div>
                                        )}
                                        {item.is_urgent && (
                                            <span className="inline-flex rounded-full bg-[#FFE7EC] px-2 py-0.5 text-[10px] font-bold text-[#C62840] dark:bg-rose-950/60 dark:text-rose-300">
                                                Urgent
                                            </span>
                                        )}
                                    </div>
                                ),
                            },
                            {
                                key: 'vendor',
                                header: 'Vendor',
                                width: '165px',
                                render: ({ item }) => (
                                    <span className="text-pretty text-[#52658E] dark:text-[#94A3B8]">
                                        {supplierLabel(item)}
                                    </span>
                                ),
                            },
                            {
                                key: 'quantity',
                                header: 'Qty',
                                align: 'right',
                                width: '95px',
                                render: ({ item }) => (
                                    <span className="whitespace-nowrap font-mono font-bold tabular-nums">
                                        {item.quantity} {item.unit || 'Dokumen'}
                                    </span>
                                ),
                            },
                            {
                                key: 'hpp',
                                header: 'HPP Awal',
                                align: 'right',
                                width: '150px',
                                render: ({ request: req, item }) => {
                                    const isEditable =
                                        !['Selesai', 'Dibatalkan'].includes(req.status) &&
                                        item.director_status !== 'approved' &&
                                        item.status !== 'diajukan_ke_direktur' &&
                                        !item.is_invoiced;

                                    if (!capabilities.can_view_hpp) {
                                        return '-';
                                    }

                                    if (canUseAdminActions && isEditable) {
                                        return (
                                            <label className="block">
                                                <span className="sr-only">HPP {item.item_name}</span>
                                                <div className="flex h-9 min-w-36 items-center rounded-lg border border-[#DCEAF8] bg-white px-2 focus-within:border-[#0060F4] focus-within:ring-2 focus-within:ring-[#0060F4]/20 dark:border-[#1E3A5F] dark:bg-[#071322]">
                                                    <span className="mr-1 text-[11px] font-bold text-[#52658E]">Rp</span>
                                                    <input
                                                        type="text"
                                                        name={`desktop_hpp_${item.id}`}
                                                        autoComplete="off"
                                                        inputMode="numeric"
                                                        value={formatRupiahInput(priceDrafts[item.id]?.hpp_price ?? '0')}
                                                        onChange={(event) =>
                                                            setPriceDrafts((current) => ({
                                                                ...current,
                                                                [item.id]: {
                                                                    ...current[item.id],
                                                                    hpp_price: normalizeRupiahInput(event.target.value),
                                                                },
                                                            }))
                                                        }
                                                        className="w-full border-0 bg-transparent p-0 text-right font-mono text-xs font-bold tabular-nums focus:ring-0"
                                                    />
                                                </div>
                                            </label>
                                        );
                                    }

                                    return (
                                        <div className="text-right">
                                            <span className="whitespace-nowrap font-mono font-bold tabular-nums">
                                                {formatRupiah(item.hpp_price)}
                                            </span>
                                            {item.original_hpp_price && Number(item.original_hpp_price) > Number(item.hpp_price) && (
                                                <span className="block text-[10px] line-through text-[#8A9EB5]">
                                                    {formatRupiah(item.original_hpp_price)}
                                                </span>
                                            )}
                                        </div>
                                    );
                                },
                            },
                            {
                                key: 'total_hpp',
                                header: 'Total HPP',
                                align: 'right',
                                width: '150px',
                                render: ({ item }) => {
                                    if (!capabilities.can_view_hpp) {
                                        return '-';
                                    }

                                    const currentHpp = priceDrafts[item.id]?.hpp_price !== undefined
                                        ? Number(priceDrafts[item.id]?.hpp_price || 0)
                                        : Number(item.hpp_price || 0);
                                    const total = currentHpp * Number(item.quantity || 1);

                                    return (
                                        <div className="text-right">
                                            <span className="whitespace-nowrap font-mono font-bold tabular-nums text-[#0060F4] dark:text-[#38BDF8]">
                                                {formatRupiah(total)}
                                            </span>
                                        </div>
                                    );
                                },
                            },
                            {
                                key: 'status',
                                header: 'Status',
                                align: 'center',
                                width: '165px',
                                render: ({ request: req, item }) => (
                                    <div className="space-y-1.5">
                                        <DirectorStatus
                                            status={item.director_status}
                                            itemStatus={item.status}
                                            directorNotes={item.director_notes}
                                        />
                                        <p className="text-pretty text-[11px] font-semibold text-[#52658E] dark:text-[#94A3B8]">
                                            {requestStatusLabel(req.status)}
                                        </p>
                                    </div>
                                ),
                            },
                            {
                                key: 'actions',
                                header: 'Aksi',
                                align: 'center',
                                width: '95px',
                                render: ({ request: req, item }) => {
                                    const canDelete =
                                        (canUseAdminActions || capabilities.can_create_requests) &&
                                        !['Selesai', 'Dibatalkan'].includes(req.status) &&
                                        item.director_status !== 'approved' &&
                                        item.status !== 'diajukan_ke_direktur' &&
                                        !item.is_invoiced;

                                    if (!canDelete) {
                                        return <span className="text-xs text-[#94A3B8]">-</span>;
                                    }

                                    return (
                                        <button
                                            type="button"
                                            onClick={() => setDeleteItemTarget({ requestId: req.id, requestNumber: req.request_number, item })}
                                            className="inline-flex h-8 items-center gap-1 rounded-lg border border-rose-200 bg-rose-50 px-2.5 text-xs font-bold text-rose-700 hover:bg-rose-100 dark:border-rose-900 dark:bg-rose-950/50 dark:text-rose-300 dark:hover:bg-rose-900/60"
                                            title="Hapus item yang batal diajukan"
                                        >
                                            <Trash2 aria-hidden="true" className="size-3.5" />
                                            <span>Hapus</span>
                                        </button>
                                    );
                                },
                            },
                        ]}
                        data={activeDesktopRows}
                        keyExtractor={(row) => row.item.id}
                        compact
                        minWidth="1450px"
                        emptyMessage="Belum ada item pada pengajuan ini"
                        rowClassName={(row) => {
                            if (canUseAdminActions && row.item.director_status === 'approved') {
                                return '!bg-[#F3FCF7] dark:!bg-[#123526] border-l-4 border-l-[#087443]';
                            }
                            if (row.item.director_status === 'rejected') {
                                return '!bg-[#FFF5F7] dark:!bg-[#351522] border-l-4 border-l-[#C62840]';
                            }
                            if (row.needsAttention) {
                                return '!bg-[#E0F0FF]/70 dark:!bg-[#102B4A] border-l-4 border-l-[#0060F4]';
                            }

                            return row.item.is_urgent ? '!bg-rose-50/70 dark:!bg-rose-950/30' : '';
                        }}
                    />

                    <div className="md:hidden">
                        {activeRequest ? (
                            [activeRequest].map((req) => {
                                const reqItems = req.items || [];
                                const editableItems = reqItems.filter(
                                    (it) => it.director_status !== 'approved' && it.status !== 'diajukan_ke_direktur' && !it.is_invoiced
                                );
                                const forwardedItems = reqItems.filter(
                                    (it) => it.status === 'diajukan_ke_direktur' && it.director_status === 'pending'
                                );
                                const selectedIds = selectedItemIdsByReq[req.id] || [];
                                const canForwardThisReq =
                                    canUseAdminActions &&
                                    editableItems.length > 0 &&
                                    !['Selesai', 'Dibatalkan'].includes(req.status);
                                const canAddItemToReq =
                                    capabilities.can_create_requests &&
                                    !['Selesai', 'Dibatalkan'].includes(req.status);
                                const hasApprovedUninvoicedItem = reqItems.some(
                                    (it) => it.director_status === 'approved' && !it.is_invoiced
                                );
                                const hasUrgentItem = reqItems.some((it) => it.is_urgent);

                                const reqTotalHpp = reqItems.reduce(
                                    (sum, it) => sum + Number(it.hpp_price ?? 0) * Number(it.quantity),
                                    0
                                );
                                const itemNeedsAction = (item: RequestItem): boolean => {
                                    if (capabilities.can_decide_items) {
                                        return (
                                            item.status === 'diajukan_ke_direktur' &&
                                            item.director_status === 'pending'
                                        );
                                    }

                                    if (canUseAdminActions) {
                                        return (
                                            editableItems.some((editable) => editable.id === item.id) ||
                                            (item.director_status === 'approved' &&
                                                ['Disetujui', 'Disetujui Sebagian'].includes(req.status)) ||
                                            item.director_status === 'rejected'
                                        );
                                    }

                                    return (
                                        capabilities.can_create_requests &&
                                        item.director_status === 'rejected'
                                    );
                                };
                                const itemPriority = (item: RequestItem): number => {
                                    if (canUseAdminActions && item.director_status === 'approved') return 4;
                                    if (item.director_status === 'rejected') return 3;
                                    if (itemNeedsAction(item)) return 2;

                                    return 0;
                                };
                                const itemTimestamp = (item: RequestItem): number => {
                                    const value = item.updated_at ?? item.created_at;

                                    return value ? Date.parse(value) || 0 : 0;
                                };
                                const sortedReqItems = [...reqItems].sort((first, second) => {
                                    const priorityOrder = itemPriority(second) - itemPriority(first);

                                    return priorityOrder !== 0
                                        ? priorityOrder
                                        : itemTimestamp(second) - itemTimestamp(first);
                                });

                                return (
                                    <section
                                        key={req.id}
                                        className="overflow-hidden rounded-2xl border border-[#DCEAF8] bg-white shadow-[0_2px_10px_rgba(8,40,112,0.05)] dark:border-[#1E3A5F] dark:bg-[#0C1D36]"
                                    >
                                        {/* Header Pengajuan */}
                                        <div className="border-b border-[#DCEAF8] bg-[#F8FBFF] p-3.5 dark:border-[#1E3A5F] dark:bg-[#0E223F]">
                                            <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                                                <div className="min-w-0 space-y-2">
                                                    <div className="flex items-start gap-2">
                                                        <span className="flex size-6 items-center justify-center rounded-md bg-[#0060F4] text-xs font-black text-white">
                                                            {allRequests.findIndex((shipRequest) => shipRequest.id === req.id) + 1}
                                                        </span>

                                                        <button
                                                            type="button"
                                                            onClick={() => handleCopy(req.request_number)}
                                                            title="Klik untuk menyalin nomor pengajuan"
                                                            className="group inline-flex min-h-11 min-w-0 flex-1 items-center gap-1.5 rounded-xl border border-[#BCE0FD] bg-[#E0F0FF] px-3 py-2 text-left font-mono text-xs font-black text-[#0060F4] transition hover:bg-[#BCE0FD] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:border-[#1E3A5F] dark:bg-[#132847] dark:text-[#60A5FA]"
                                                        >
                                                            <Tag className="size-3.5 shrink-0 text-[#0060F4] dark:text-[#60A5FA]" />
                                                            <span className="min-w-0 break-all" translate="no">{req.request_number}</span>
                                                            {copiedNumber === req.request_number ? (
                                                                <Check className="size-3 text-emerald-600" />
                                                            ) : (
                                                                <Copy className="size-3 text-[#52658E] opacity-70 group-hover:opacity-100" />
                                                            )}
                                                            {copiedNumber === req.request_number && (
                                                                <span className="text-[10px] font-bold text-emerald-600">Tersalin!</span>
                                                            )}
                                                        </button>

                                                    </div>

                                                    <div className="flex flex-wrap items-center gap-1.5">
                                                        {req.id === newestRequestId && (
                                                            <span className="inline-flex items-center rounded-full bg-[#0060F4] px-2 py-0.5 text-[10px] font-bold uppercase tracking-wide text-white">
                                                                Terbaru
                                                            </span>
                                                        )}
                                                        <StatusBadge status={req.status} label={requestStatusLabel(req.status)} showDot size="sm" />
                                                        {hasUrgentItem && (
                                                            <span className="inline-flex items-center gap-1 rounded-md bg-rose-600 px-2 py-0.5 text-[11px] font-black uppercase text-white shadow-2xs">
                                                                <Flame className="size-3 fill-white" />
                                                                Urgent
                                                            </span>
                                                        )}
                                                    </div>

                                                    <div className="grid gap-1 text-xs leading-5 text-[#52658E] dark:text-[#94A3B8]">
                                                        <span><strong className="font-semibold text-[#0B1F63] dark:text-[#F1F5F9]">{req.creator?.name || 'Staff'}</strong> • {formatDateTime(req.request_date)}</span>
                                                        {req.notes && !req.notes.toLowerCase().includes('pengajuan clearance in untuk kapal') && (
                                                            <span className="break-words italic">“{req.notes}”</span>
                                                        )}
                                                    </div>
                                                </div>

                                                {/* Action Buttons for this Pengajuan */}
                                                <div className="grid grid-cols-1 gap-2 min-[390px]:grid-cols-2 sm:flex sm:flex-wrap sm:items-center">
                                                    {/* {canUseAdminActions && editableItems.length > 0 && (
                                                    <Button
                                                        type="button"
                                                        size="sm"
                                                        variant="secondary"
                                                        leftIcon={<Save className="size-3" />}
                                                        disabled={savingReqId === req.id}
                                                        onClick={() => handleSaveAllPricesForReq(req)}
                                                    >
                                                        {savingReqId === req.id ? 'Menyimpan…' : `Simpan Harga (${editableItems.length})`}
                                                    </Button>
                                                )}

                                                {canForwardThisReq && (
                                                    <Button
                                                        type="button"
                                                        size="sm"
                                                        leftIcon={<Send className="size-3" />}
                                                        isLoading={activeAction === `forward-${req.id}`}
                                                        disabled={activeAction !== null || selectedIds.length === 0}
                                                        onClick={() => submitAdminReview(req.id)}
                                                        className={reqItems.some((it) => it.director_status === 'rejected') ? 'bg-amber-600 hover:bg-amber-700 text-white font-bold' : undefined}
                                                    >
                                                        {reqItems.some((it) => it.director_status === 'rejected')
                                                            ? `Ajukan Ulang ke Direktur (${selectedIds.length})`
                                                            : `Ajukan ke Direktur (${selectedIds.length})`}
                                                    </Button>
                                                )} */}

                                                    {/* {canAddItemToReq && (
                                                        <Button
                                                            type="button"
                                                            size="sm"
                                                            variant="outline"
                                                            leftIcon={<Plus className="size-3" />}
                                                            onClick={() => setAddItemTargetReqId(req.id)}
                                                            className="min-h-11 w-full sm:w-auto"
                                                        >
                                                            Tambah Item
                                                        </Button>
                                                    )} */}

                                                    {canUseAdminActions && req.service_type === 'clearance_in' && hasApprovedUninvoicedItem && (
                                                        <Button
                                                            type="button"
                                                            size="sm"
                                                            variant="primary"
                                                            leftIcon={<FileText className="size-3" />}
                                                            isLoading={activeAction === `clearance-invoice-${req.id}`}
                                                            onClick={() => runAction(`clearance-invoice-${req.id}`, route('requests.clearance-in-invoice', req.id))}
                                                            className="min-h-11 w-full sm:w-auto"
                                                        >
                                                            Terbitkan Invoice
                                                        </Button>
                                                    )}

                                                    {!isCompanyExpense && (reqItems.some(isTaktisItem) || req.service_type === 'clearance_in') && (
                                                        <Button
                                                            type="button"
                                                            size="sm"
                                                            variant="outline"
                                                            leftIcon={<Plus className="size-3" />}
                                                            onClick={() => openTaktisSupplementModal(req)}
                                                            className="min-h-11 w-full sm:w-auto border-[#0060F4] text-[#0060F4] hover:bg-[#E0F0FF] dark:hover:bg-[#132847]"
                                                        >
                                                            Tambahan Taktis
                                                        </Button>
                                                    )}

                                                    {canUseAdminActions && reqItems.some((it) => it.director_status === 'approved' && it.status !== 'selesai') && (
                                                        <Button
                                                            type="button"
                                                            size="sm"
                                                            variant="primary"
                                                            leftIcon={<CheckCircle2 className="size-3.5" />}
                                                            isLoading={batchCompleting}
                                                            onClick={() => handleCompleteAllInRequest(req.id)}
                                                            className="min-h-11 w-full sm:w-auto bg-emerald-600 hover:bg-emerald-700 text-white font-bold"
                                                        >
                                                            Selesaikan Semua Item ({reqItems.filter((it) => it.director_status === 'approved' && it.status !== 'selesai').length})
                                                        </Button>
                                                    )}
                                                </div>
                                            </div>
                                        </div>

                                        <RequestWorkflowPanel
                                            request={req}
                                            canProcess={capabilities.can_process_requests}
                                            inlineItemActions
                                            className="border-b border-[#DCEAF8] dark:border-[#1E3A5F]"
                                        />

                                        {/* Catatan ringkas jika terdapat item ditolak Direktur */}
                                        {reqItems.some((it) => it.director_status === 'rejected') && (
                                            <p className="flex items-center gap-2 border-l-2 border-rose-500 pl-3 text-xs text-rose-700 dark:text-rose-300">
                                                <CircleX className="size-4 shrink-0" />
                                                Ada item ditolak. Periksa catatan, revisi, lalu ajukan ulang.
                                            </p>
                                        )}

                                        {/* Tabel & Kartu Item Kebutuhan */}
                                        {reqItems.length > 0 ? (
                                            <>
                                                <Table<RequestItem>
                                                    className="hidden md:block"
                                                    columns={[
                                                        ...(canUseAdminActions
                                                            ? [
                                                                {
                                                                    key: 'select',
                                                                    header: (
                                                                        <input
                                                                            type="checkbox"
                                                                            checked={
                                                                                editableItems.length > 0 &&
                                                                                editableItems.every((item) =>
                                                                                    selectedIds.includes(item.id)
                                                                                )
                                                                            }
                                                                            disabled={editableItems.length === 0}
                                                                            onChange={(event) => {
                                                                                const checked = event.target.checked;
                                                                                setSelectedItemIdsByReq((current) => ({
                                                                                    ...current,
                                                                                    [req.id]: checked
                                                                                        ? editableItems.map(
                                                                                            (item) => item.id
                                                                                        )
                                                                                        : [],
                                                                                }));
                                                                            }}
                                                                            aria-label={`Pilih semua item ${req.request_number}`}
                                                                            className="size-4 rounded border-[#BCE0FD] text-[#0060F4] focus:ring-[#0060F4] disabled:opacity-40"
                                                                        />
                                                                    ),
                                                                    align: 'center' as const,
                                                                    width: '52px',
                                                                    render: (item: RequestItem) => {
                                                                        const isEditable = editableItems.some(
                                                                            (editable) =>
                                                                                editable.id === item.id
                                                                        );
                                                                        return (
                                                                            <input
                                                                                type="checkbox"
                                                                                checked={selectedIds.includes(
                                                                                    item.id
                                                                                )}
                                                                                disabled={!isEditable}
                                                                                onChange={(event) => {
                                                                                    const checked =
                                                                                        event.target.checked;
                                                                                    setSelectedItemIdsByReq(
                                                                                        (current) => {
                                                                                            const previous =
                                                                                                current[req.id] || [];
                                                                                            return {
                                                                                                ...current,
                                                                                                [req.id]: checked
                                                                                                    ? [
                                                                                                        ...previous,
                                                                                                        item.id,
                                                                                                    ]
                                                                                                    : previous.filter(
                                                                                                        (id) =>
                                                                                                            id !==
                                                                                                            item.id
                                                                                                    ),
                                                                                            };
                                                                                        }
                                                                                    );
                                                                                }}
                                                                                aria-label={`Pilih ${item.item_name}`}
                                                                                className="size-4 rounded border-[#BCE0FD] text-[#0060F4] focus:ring-[#0060F4] disabled:opacity-40"
                                                                            />
                                                                        );
                                                                    },
                                                                },
                                                            ]
                                                            : []),
                                                        {
                                                            key: 'action',
                                                            header: 'Aksi',
                                                            align: 'center' as const,
                                                            width: '120px',
                                                            render: (item) => {
                                                                const isEditable = editableItems.some(
                                                                    (editable) => editable.id === item.id
                                                                );
                                                                return (
                                                                    <div className="flex flex-col items-center gap-1">
                                                                        {canUseAdminActions && isEditable && (
                                                                            <button
                                                                                type="button"
                                                                                onClick={() =>
                                                                                    handleSaveItemPrice(
                                                                                        req.id,
                                                                                        item.id
                                                                                    )
                                                                                }
                                                                                disabled={
                                                                                    savingItemId === item.id
                                                                                }
                                                                                className="inline-flex min-h-9 items-center gap-1 rounded-[10px] bg-[#E0F0FF] px-3 font-bold text-[#0060F4] hover:bg-[#BCE0FD] disabled:opacity-50"
                                                                            >
                                                                                <Save className="size-3" />
                                                                                Simpan
                                                                            </button>
                                                                        )}
                                                                    </div>
                                                                );
                                                            },
                                                        },
                                                        {
                                                            key: 'item',
                                                            header: 'Item / Vendor',
                                                            width: '280px',
                                                            render: (item) => (
                                                                <div className="space-y-1">
                                                                    <div className="flex flex-wrap items-center gap-1.5">
                                                                        <strong>{item.item_name}</strong>
                                                                        <ItemSubmissionHistoryBadge item={item} />
                                                                        {itemNeedsAction(item) && (
                                                                            <span className="rounded-full bg-[#0060F4] px-2 py-0.5 text-[10px] font-bold uppercase text-white">
                                                                                Baru
                                                                            </span>
                                                                        )}
                                                                        {item.is_urgent && (
                                                                            <span className="rounded-full bg-[#FFE7EC] px-2 py-0.5 text-[10px] font-bold text-[#C62840]">
                                                                                Urgent
                                                                            </span>
                                                                        )}
                                                                    </div>
                                                                    <p className="text-[#52658E]">
                                                                        {supplierLabel(item)}
                                                                    </p>
                                                                    <ItemEvidenceLinks
                                                                        item={item}
                                                                        onEditSupplierInvoice={canEditSupplierInvoice(item) ? () => openSupplierInvoiceModal(item) : undefined}
                                                                    />
                                                                    {item.surplus_amount && Number(item.surplus_amount) > 0 && (
                                                                        <div className="mt-1.5 rounded-lg border border-amber-300 bg-amber-50 p-2 text-[11px] leading-tight text-amber-900 dark:border-amber-700 dark:bg-amber-950/40 dark:text-amber-200">
                                                                            <div className="font-bold flex items-center gap-1 text-amber-800 dark:text-amber-300">
                                                                                🔄 Pengalihan Kelebihan Dana
                                                                            </div>
                                                                            <div className="mt-1 space-y-0.5 text-[10.5px]">
                                                                                <div>Total Biaya Nota ({item.quantity} {item.unit || 'Item'}): <strong className="font-mono">{formatRupiah(Number(item.original_hpp_price || item.hpp_price) * Number(item.quantity))}</strong></div>
                                                                                <div className="text-emerald-700 dark:text-emerald-400">Pengalihan Sisa: <strong className="font-mono">- {formatRupiah(item.surplus_amount)}</strong> dari item <strong>{item.surplus_source_item_name || 'lain'}</strong></div>
                                                                                <div className="font-bold text-[#0B1F63] dark:text-white pt-1 border-t border-amber-200 dark:border-amber-800">
                                                                                    Pembayaran Riil Kas: <strong className="font-mono text-[#0060F4] dark:text-[#38BDF8]">{formatRupiah(Number(item.hpp_price) * Number(item.quantity))}</strong>
                                                                                    <span className="font-normal text-amber-800 dark:text-amber-300 block text-[10px] mt-0.5">
                                                                                        (Hanya bayar {formatRupiah(Number(item.hpp_price) * Number(item.quantity))} karena ada sisa pembayaran {formatRupiah(item.surplus_amount)} dari item {item.surplus_source_item_name || 'lain'})
                                                                                    </span>
                                                                                </div>
                                                                            </div>
                                                                        </div>
                                                                    )}
                                                                    {item.notes && (
                                                                        <p className="text-[11px] text-[#52658E]">
                                                                            {item.notes}
                                                                        </p>
                                                                    )}
                                                                </div>
                                                            ),
                                                        },
                                                        {
                                                            key: 'quantity',
                                                            header: 'Qty',
                                                            align: 'right' as const,
                                                            width: '100px',
                                                            render: (item) => (
                                                                <span className="whitespace-nowrap font-mono font-bold">
                                                                    {item.quantity} {item.unit || 'Dokumen'}
                                                                </span>
                                                            ),
                                                        },
                                                        ...(capabilities.can_view_hpp
                                                            ? [
                                                                {
                                                                    key: 'hpp',
                                                                    header: 'HPP Awal',
                                                                    align: 'right' as const,
                                                                    width: '150px',
                                                                    render: (item: RequestItem) => {
                                                                        const isEditable = editableItems.some(
                                                                            (editable) =>
                                                                                editable.id === item.id
                                                                        );
                                                                        if (
                                                                            canUseAdminActions &&
                                                                            isEditable
                                                                        ) {
                                                                            return (
                                                                                <label className="block">
                                                                                    <span className="sr-only">
                                                                                        HPP {item.item_name}
                                                                                    </span>
                                                                                    <div className="flex h-9 min-w-[150px] items-center rounded-[10px] border border-[#DCEAF8] bg-white px-2.5 focus-within:border-[#0060F4] focus-within:ring-2 focus-within:ring-[#0060F4]/20 dark:border-[#1E3A5F] dark:bg-[#071322]">
                                                                                        <span className="mr-1 text-[11px] font-bold text-[#52658E]">
                                                                                            Rp
                                                                                        </span>
                                                                                        <input
                                                                                            type="text"
                                                                                            name={`hpp_${item.id}`}
                                                                                            autoComplete="off"
                                                                                            inputMode="numeric"
                                                                                            value={formatRupiahInput(
                                                                                                priceDrafts[
                                                                                                    item.id
                                                                                                ]?.hpp_price ??
                                                                                                '0'
                                                                                            )}
                                                                                            onChange={(event) =>
                                                                                                setPriceDrafts(
                                                                                                    (current) => ({
                                                                                                        ...current,
                                                                                                        [item.id]: {
                                                                                                            ...current[
                                                                                                            item.id
                                                                                                            ],
                                                                                                            hpp_price:
                                                                                                                normalizeRupiahInput(
                                                                                                                    event
                                                                                                                        .target
                                                                                                                        .value
                                                                                                                ),
                                                                                                        },
                                                                                                    })
                                                                                                )
                                                                                            }
                                                                                            className="w-full border-0 bg-transparent p-0 text-right font-mono text-xs font-bold focus:ring-0"
                                                                                        />
                                                                                    </div>
                                                                                </label>
                                                                            );
                                                                        }
                                                                        return (
                                                                            <div className="text-right">
                                                                                <span className="whitespace-nowrap font-mono font-bold">
                                                                                    {formatRupiah(item.hpp_price)}
                                                                                </span>
                                                                                {item.original_hpp_price && Number(item.original_hpp_price) > Number(item.hpp_price) && (
                                                                                    <span className="block text-[10px] line-through text-[#8A9EB5]">
                                                                                        {formatRupiah(item.original_hpp_price)}
                                                                                    </span>
                                                                                )}
                                                                            </div>
                                                                        );
                                                                    },
                                                                },
                                                                {
                                                                    key: 'total_hpp',
                                                                    header: 'Total HPP',
                                                                    align: 'right' as const,
                                                                    width: '150px',
                                                                    render: (item: RequestItem) => {
                                                                        const currentHpp = priceDrafts[item.id]?.hpp_price !== undefined
                                                                            ? Number(priceDrafts[item.id]?.hpp_price || 0)
                                                                            : Number(item.hpp_price || 0);
                                                                        const total = currentHpp * Number(item.quantity || 1);

                                                                        return (
                                                                            <span className="whitespace-nowrap font-mono font-bold text-[#0060F4] dark:text-[#38BDF8]">
                                                                                {formatRupiah(total)}
                                                                            </span>
                                                                        );
                                                                    },
                                                                },
                                                            ]
                                                            : []),
                                                        {
                                                            key: 'status',
                                                            header: 'Status',
                                                            align: 'center' as const,
                                                            width: '170px',
                                                            render: (item) => (
                                                                <div>
                                                                    <DirectorStatus
                                                                        status={item.director_status}
                                                                        itemStatus={item.status}
                                                                        directorNotes={item.director_notes}
                                                                    />
                                                                    {item.director_notes && (
                                                                        <p className="mt-1 text-[11px] text-[#52658E]">
                                                                            {item.director_notes}
                                                                        </p>
                                                                    )}
                                                                </div>
                                                            ),
                                                        },
                                                    ]}
                                                    data={sortedReqItems}
                                                    keyExtractor={(item) => item.id}
                                                    compact
                                                    minWidth="1340px"
                                                    emptyMessage="Data Tidak Ditemukan"
                                                    rowClassName={(item) => {
                                                        if (canUseAdminActions && item.director_status === 'approved') {
                                                            return '!bg-[#F3FCF7] dark:!bg-[#123526] border-l-4 border-l-[#087443]';
                                                        }
                                                        if (item.director_status === 'rejected') {
                                                            return '!bg-[#FFF5F7] dark:!bg-[#351522] border-l-4 border-l-[#C62840]';
                                                        }
                                                        if (itemNeedsAction(item)) {
                                                            return '!bg-[#E0F0FF]/70 dark:!bg-[#102B4A] border-l-4 border-l-[#0060F4]';
                                                        }

                                                        return item.is_urgent ? '!bg-rose-50/70 dark:!bg-rose-950/30' : '';
                                                    }}
                                                />

                                                <div className="hidden flex-wrap justify-end gap-x-5 gap-y-1 text-xs text-[#52658E] md:flex">
                                                    {capabilities.can_view_hpp && (
                                                        <span>
                                                            HPP: <strong>{formatRupiah(reqTotalHpp)}</strong>
                                                        </span>
                                                    )}
                                                </div>

                                                {/* Mobile Item Cards View (< md) */}
                                                <div className="space-y-2.5 p-3 md:hidden">
                                                    {/* Per-Request Select All Bar for Mobile */}
                                                    {canUseAdminActions && editableItems.length > 0 && !['Selesai', 'Dibatalkan'].includes(req.status) && (
                                                        <div className="flex min-h-11 items-center justify-between gap-2 rounded-xl border border-[#BCE0FD] bg-[#F0F8FF] px-3 py-2 dark:border-[#1E3A5F] dark:bg-[#132847]/50">
                                                            <label className="inline-flex min-w-0 cursor-pointer select-none items-center gap-2 text-xs font-bold text-[#0B1F63] dark:text-[#F1F5F9]">
                                                                <input
                                                                    type="checkbox"
                                                                    checked={editableItems.length > 0 && editableItems.every((it) => selectedIds.includes(it.id))}
                                                                    onChange={(event) => {
                                                                        const checked = event.target.checked;
                                                                        setSelectedItemIdsByReq((current) => ({
                                                                            ...current,
                                                                            [req.id]: checked ? editableItems.map((it) => it.id) : [],
                                                                        }));
                                                                    }}
                                                                    className="size-5 shrink-0 rounded border-[#BCE0FD] text-[#0060F4] focus:ring-[#0060F4]"
                                                                />
                                                                <span>Pilih Semua Item ({editableItems.filter((it) => selectedIds.includes(it.id)).length}/{editableItems.length})</span>
                                                            </label>
                                                            <span className="shrink-0 text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                                                                {selectedIds.length} dipilih
                                                            </span>
                                                        </div>
                                                    )}

                                                    {canUseAdminActions && reqItems.some((it) => it.director_status === 'approved' && it.status !== 'selesai') && (
                                                        <div className="flex min-h-11 items-center justify-between gap-2 rounded-xl border border-emerald-300 bg-emerald-50 px-3 py-2 dark:border-emerald-800 dark:bg-emerald-950/40">
                                                            <span className="text-xs font-bold text-emerald-800 dark:text-emerald-300">
                                                                {reqItems.filter((it) => it.director_status === 'approved' && it.status !== 'selesai').length} item siap diselesaikan
                                                            </span>
                                                            <Button
                                                                type="button"
                                                                size="sm"
                                                                variant="primary"
                                                                leftIcon={<CheckCircle2 className="size-3.5" />}
                                                                isLoading={batchCompleting}
                                                                onClick={() => handleCompleteAllInRequest(req.id)}
                                                                className="bg-emerald-600 hover:bg-emerald-700 text-white font-bold"
                                                            >
                                                                Selesaikan Semua
                                                            </Button>
                                                        </div>
                                                    )}

                                                    {sortedReqItems.map((item) => {
                                                        const isEditable = editableItems.some((ed) => ed.id === item.id);
                                                        const isSelected = selectedIds.includes(item.id);
                                                        const isUrgent = Boolean(item.is_urgent);
                                                        const itemHpp = parseFloat(priceDrafts[item.id]?.hpp_price ?? String(item.hpp_price ?? 0)) || 0;
                                                        const hasZeroPriceWarning = isSelected && itemHpp <= 0;

                                                        return (
                                                            <div
                                                                key={item.id}
                                                                className={`space-y-2.5 rounded-xl border p-3 shadow-2xs transition-[background-color,border-color,box-shadow] ${isUrgent
                                                                    ? isSelected
                                                                        ? 'bg-rose-100/90 dark:bg-rose-950/70 border-rose-500 ring-1 ring-rose-500'
                                                                        : 'bg-rose-50/90 dark:bg-rose-950/40 border-rose-400'
                                                                    : isSelected
                                                                        ? 'bg-[#F0F8FF] dark:bg-[#132847]/70 border-[#0060F4] ring-1 ring-[#0060F4]'
                                                                        : item.director_status === 'approved'
                                                                            ? 'bg-[#F3FCF7] dark:bg-[#123526] border-[#BCE9D2] dark:border-[#1D6848]'
                                                                            : item.director_status === 'rejected'
                                                                                ? 'bg-[#FFF5F7] dark:bg-[#351522] border-[#F4B8C3] dark:border-[#6B2232]'
                                                                                : itemNeedsAction(item)
                                                                                    ? 'bg-[#EAF4FF] dark:bg-[#102B4A] border-[#0060F4]'
                                                                                    : 'bg-white dark:bg-[#0C1D36] border-[#DCEAF8] dark:border-[#1E3A5F]'
                                                                    }`}
                                                            >
                                                                {/* Item Card Header */}
                                                                <div className="flex items-start justify-between gap-2">
                                                                    <div className="flex items-start gap-2.5 min-w-0">
                                                                        {canUseAdminActions && (
                                                                            <input
                                                                                type="checkbox"
                                                                                checked={isSelected}
                                                                                disabled={!isEditable}
                                                                                aria-label={`Pilih ${item.item_name}`}
                                                                                onChange={(event) => {
                                                                                    const checked = event.target.checked;
                                                                                    setSelectedItemIdsByReq((current) => {
                                                                                        const prev = current[req.id] || [];
                                                                                        return {
                                                                                            ...current,
                                                                                            [req.id]: checked
                                                                                                ? [...prev, item.id]
                                                                                                : prev.filter((id) => id !== item.id),
                                                                                        };
                                                                                    });
                                                                                }}
                                                                                className="mt-0.5 size-5 shrink-0 rounded border-[#B7C9DF] text-[#0060F4] focus:ring-[#0060F4] disabled:opacity-40"
                                                                            />
                                                                        )}
                                                                        <div className="min-w-0 space-y-1">
                                                                            <div className="flex flex-wrap items-center gap-1.5">
                                                                                {isUrgent && (
                                                                                    <span className="inline-flex items-center gap-1 rounded-md bg-rose-600 px-1.5 py-0.5 text-[9.5px] font-black uppercase text-white shadow-2xs">
                                                                                        <Flame aria-hidden="true" className="size-2.5 fill-white" />
                                                                                        Mendesak
                                                                                    </span>
                                                                                )}
                                                                                <h4 className="break-words text-sm font-extrabold leading-5 text-[#0B1F63] dark:text-[#F1F5F9]">
                                                                                    {item.item_name}
                                                                                </h4>
                                                                                <ItemSubmissionHistoryBadge item={item} />
                                                                            </div>
                                                                            <div className="flex items-center gap-1 text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                                                                                <Building2 aria-hidden="true" className="size-3 shrink-0 text-[#0060F4]" />
                                                                                <span className="break-words">{supplierLabel(item)}</span>
                                                                            </div>
                                                                            <RequirementDate value={item.required_date} />
                                                                            <ItemEvidenceLinks
                                                                                item={item}
                                                                                onEditSupplierInvoice={canEditSupplierInvoice(item) ? () => openSupplierInvoiceModal(item) : undefined}
                                                                            />
                                                                            {item.surplus_amount && Number(item.surplus_amount) > 0 && (
                                                                                <div className="mt-1.5 rounded-lg border border-amber-300 bg-amber-50 p-2 text-[11px] leading-tight text-amber-900 dark:border-amber-700 dark:bg-amber-950/40 dark:text-amber-200">
                                                                                    <div className="font-bold flex items-center gap-1 text-amber-800 dark:text-amber-300">
                                                                                        🔄 Pengalihan Kelebihan Dana
                                                                                    </div>
                                                                                    <div className="mt-1 space-y-0.5 text-[10.5px]">
                                                                                        <div>Total Biaya Nota ({item.quantity} {item.unit || 'Item'}): <strong className="font-mono">{formatRupiah(Number(item.original_hpp_price || item.hpp_price) * Number(item.quantity))}</strong></div>
                                                                                        <div className="text-emerald-700 dark:text-emerald-400">Pengalihan Sisa: <strong className="font-mono">- {formatRupiah(item.surplus_amount)}</strong> dari item <strong>{item.surplus_source_item_name || 'lain'}</strong></div>
                                                                                        <div className="font-bold text-[#0B1F63] dark:text-white pt-1 border-t border-amber-200 dark:border-amber-800">
                                                                                            Pembayaran Riil Kas: <strong className="font-mono text-[#0060F4] dark:text-[#38BDF8]">{formatRupiah(Number(item.hpp_price) * Number(item.quantity))}</strong>
                                                                                            <span className="font-normal text-amber-800 dark:text-amber-300 block text-[10px] mt-0.5">
                                                                                                (Hanya bayar {formatRupiah(Number(item.hpp_price) * Number(item.quantity))} karena ada sisa pembayaran {formatRupiah(item.surplus_amount)} dari item {item.surplus_source_item_name || 'lain'})
                                                                                            </span>
                                                                                        </div>
                                                                                    </div>
                                                                                </div>
                                                                            )}
                                                                            {item.notes && (
                                                                                <p className="text-[11px] italic text-[#52658E] dark:text-[#94A3B8]">
                                                                                    "{item.notes}"
                                                                                </p>
                                                                            )}
                                                                        </div>
                                                                    </div>

                                                                    {/* Qty Badge */}
                                                                    <div className="shrink-0 text-right">
                                                                        <span className="inline-flex items-center gap-1 rounded-lg border border-[#BCE0FD] bg-[#E0F0FF] px-2 py-1 font-mono text-xs font-black text-[#0B1F63] dark:border-[#1E3A5F] dark:bg-[#132847] dark:text-[#F1F5F9]">
                                                                            {item.quantity} {item.unit || 'Dokumen'}
                                                                        </span>
                                                                    </div>
                                                                </div>

                                                                {/* Status Approval & Director Notes */}
                                                                <div className="flex flex-wrap items-center justify-between gap-1.5 pt-1 border-t border-[#DCEAF8]/60 dark:border-[#1E3A5F]/60 text-xs">
                                                                    <span className="text-[11px] text-[#52658E] dark:text-[#94A3B8] font-medium">Status:</span>
                                                                    <div className="flex items-center gap-1.5">
                                                                        <DirectorStatus
                                                                            status={item.director_status}
                                                                            itemStatus={item.status}
                                                                            directorNotes={item.director_notes}
                                                                        />
                                                                    </div>
                                                                </div>
                                                                {item.director_notes && (
                                                                    <p className="text-[10.5px] italic text-rose-600 dark:text-rose-400 bg-rose-50 dark:bg-rose-950/40 p-1.5 rounded-lg border border-rose-200 dark:border-rose-900">
                                                                        Catatan Direktur: "{item.director_notes}"
                                                                    </p>
                                                                )}

                                                                {/* Warning Banner if selected and Rp 0 */}
                                                                {hasZeroPriceWarning && (
                                                                    <div className="flex items-center gap-1.5 p-2 rounded-lg bg-amber-50 dark:bg-amber-950/60 border border-amber-300 dark:border-amber-800 text-[11px] font-bold text-amber-900 dark:text-amber-200">
                                                                        <AlertTriangle aria-hidden="true" className="size-3.5 shrink-0 text-amber-600" />
                                                                        <span>HPP masih Rp 0. Lengkapi biaya berdasarkan dokumen pendukung sebelum diajukan.</span>
                                                                    </div>
                                                                )}

                                                                {/* Pricing Inputs / Details */}
                                                                {capabilities.can_view_hpp && (
                                                                    <div className="rounded-xl bg-[#F8FBFF] dark:bg-[#071322]/60 p-2.5 border border-[#DCEAF8] dark:border-[#1E3A5F] space-y-2">
                                                                        {canUseAdminActions && isEditable ? (
                                                                            <div className="flex items-center justify-between gap-2 text-xs">
                                                                                <label
                                                                                    htmlFor={`mobile-hpp-${item.id}`}
                                                                                    className="shrink-0 text-[11px] font-bold text-[#52658E] dark:text-[#94A3B8]"
                                                                                >
                                                                                    HPP Awal:
                                                                                </label>
                                                                                <div className={`flex min-h-11 w-44 max-w-[68%] items-center rounded-lg border bg-white px-2.5 shadow-2xs focus-within:border-[#0060F4] focus-within:ring-2 focus-within:ring-[#0060F4]/20 dark:bg-[#0C1D36] ${isSelected && itemHpp <= 0 ? 'border-amber-400 ring-2 ring-amber-400/30' : 'border-[#DCEAF8] dark:border-[#1E3A5F]'
                                                                                    }`}>
                                                                                    <span className="text-[10.5px] font-bold text-[#52658E] mr-1">Rp</span>
                                                                                    <input
                                                                                        id={`mobile-hpp-${item.id}`}
                                                                                        name={`mobile_hpp_${item.id}`}
                                                                                        type="text"
                                                                                        inputMode="numeric"
                                                                                        autoComplete="off"
                                                                                        value={formatRupiahInput(priceDrafts[item.id]?.hpp_price ?? '0')}
                                                                                        onChange={(e) =>
                                                                                            setPriceDrafts((cur) => ({
                                                                                                ...cur,
                                                                                                [item.id]: {
                                                                                                    ...cur[item.id],
                                                                                                    hpp_price: normalizeRupiahInput(e.target.value),
                                                                                                },
                                                                                            }))
                                                                                        }
                                                                                        className="w-full border-0 bg-transparent p-0 text-right font-mono text-xs font-bold tabular-nums text-[#0B1F63] focus:ring-0 dark:text-[#F1F5F9]"
                                                                                    />
                                                                                </div>
                                                                            </div>
                                                                        ) : (
                                                                            <div className="flex items-center justify-between text-xs">
                                                                                <span className="text-[11px] text-[#52658E] dark:text-[#94A3B8]">HPP Awal:</span>
                                                                                <span className="font-mono text-xs font-bold text-[#0B1F63] dark:text-[#F1F5F9]">
                                                                                    {formatRupiah(item.hpp_price)}
                                                                                    {item.original_hpp_price && Number(item.original_hpp_price) > Number(item.hpp_price) && (
                                                                                        <span className="block text-[10px] font-normal line-through text-[#8A9EB5]">
                                                                                            {formatRupiah(item.original_hpp_price)}
                                                                                        </span>
                                                                                    )}
                                                                                </span>
                                                                            </div>
                                                                        )}
                                                                        <div className="flex items-center justify-between border-t border-[#DCEAF8] pt-1.5 text-xs dark:border-[#1E3A5F]">
                                                                            <span className="text-[11px] font-bold text-[#52658E] dark:text-[#94A3B8]">Total HPP:</span>
                                                                            <span className="font-mono text-xs font-black text-[#0060F4] dark:text-[#38BDF8]">
                                                                                {formatRupiah(Number(priceDrafts[item.id]?.hpp_price ?? item.hpp_price ?? 0) * Number(item.quantity))}
                                                                            </span>
                                                                        </div>
                                                                    </div>
                                                                )}

                                                                {/* Aksi langsung per item */}
                                                                {(canUseAdminActions || capabilities.can_process_requests || (capabilities.can_create_requests && isEditable)) && (
                                                                    <div className="flex flex-col items-stretch gap-2 pt-1 min-[390px]:flex-row min-[390px]:flex-wrap min-[390px]:items-center min-[390px]:justify-end">
                                                                        <RequestItemWorkflowAction
                                                                            requestId={req.id}
                                                                            requestNumber={req.request_number}
                                                                            serviceType={req.service_type}
                                                                            item={item}
                                                                            canProcess={capabilities.can_process_requests}
                                                                            className="w-full min-[390px]:w-auto"
                                                                        />
                                                                        {!isCompanyExpense && isTaktisItem(item) && (
                                                                            <button
                                                                                type="button"
                                                                                onClick={() => openTaktisSupplementModal(req, item)}
                                                                                className="inline-flex min-h-11 w-full min-[390px]:w-auto touch-manipulation items-center justify-center gap-1.5 rounded-lg border border-[#0060F4]/40 bg-[#F0F8FF] px-3 text-xs font-bold text-[#0060F4] hover:bg-[#0060F4] hover:text-white transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:bg-[#132847] dark:text-[#60A5FA]"
                                                                            >
                                                                                <Plus aria-hidden="true" className="size-3.5" />
                                                                                <span>Ajukan Tambahan Taktis</span>
                                                                            </button>
                                                                        )}
                                                                        {canUseAdminActions && isEditable && (
                                                                            <button
                                                                                type="button"
                                                                                onClick={() => handleSaveItemPrice(req.id, item.id)}
                                                                                disabled={savingItemId === item.id}
                                                                                className="inline-flex min-h-11 touch-manipulation items-center gap-1 rounded-lg bg-[#E0F0FF] px-3 text-xs font-bold text-[#0060F4] hover:bg-[#BCE0FD] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] disabled:opacity-60 dark:bg-[#132847] dark:text-[#60A5FA]"
                                                                            >
                                                                                <Save aria-hidden="true" className="size-3" />
                                                                                <span>{savingItemId === item.id ? 'Menyimpan…' : 'Simpan Harga'}</span>
                                                                            </button>
                                                                        )}
                                                                        {(canUseAdminActions || capabilities.can_create_requests) && isEditable && (
                                                                            <button
                                                                                type="button"
                                                                                onClick={() => setDeleteItemTarget({ requestId: req.id, requestNumber: req.request_number, item })}
                                                                                className="inline-flex min-h-11 w-full min-[390px]:w-auto touch-manipulation items-center justify-center gap-1.5 rounded-lg border border-rose-200 bg-rose-50 px-3 text-xs font-bold text-rose-700 hover:bg-rose-100 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-rose-600 dark:border-rose-900 dark:bg-rose-950/50 dark:text-rose-300"
                                                                            >
                                                                                <Trash2 aria-hidden="true" className="size-3.5" />
                                                                                <span>Hapus Item</span>
                                                                            </button>
                                                                        )}
                                                                    </div>
                                                                )}
                                                            </div>
                                                        );
                                                    })}

                                                    {capabilities.can_view_hpp && (
                                                        <div className="flex items-center justify-between rounded-xl border border-[#DCEAF8] bg-[#F8FBFF] p-3 text-xs font-bold text-[#52658E] dark:border-[#1E3A5F] dark:bg-[#071322] dark:text-[#94A3B8]">
                                                            <span>Total HPP ({reqItems.length} item)</span>
                                                            <span className="font-mono tabular-nums text-[#0B1F63] dark:text-[#F1F5F9]">{formatRupiah(reqTotalHpp)}</span>
                                                        </div>
                                                    )}
                                                </div>


                                                {/* Panel Keputusan Direktur per Pengajuan (Jika ada item menunggu keputusan) */}
                                                {capabilities.can_decide_items && forwardedItems.length > 0 && (
                                                    <div className="border-t border-[#BCE0FD] bg-[#F0F8FF]/70 p-4 dark:border-[#1E3A5F] dark:bg-[#071322]">
                                                        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                                                            <div>
                                                                <span className="inline-flex items-center gap-1 text-xs font-extrabold text-[#0060F4] dark:text-[#60A5FA]">
                                                                    <CheckCircle2 className="size-3.5" />
                                                                    Review Direktur Diperlukan ({forwardedItems.length} Item)
                                                                </span>
                                                                <p className="text-xs text-[#52658E] dark:text-[#94A3B8]">
                                                                    Tentukan keputusan persetujuan untuk item yang diajukan oleh Admin Operasional.
                                                                </p>
                                                            </div>

                                                            <div className="flex flex-wrap items-center gap-2">
                                                                <Button
                                                                    type="button"
                                                                    size="sm"
                                                                    variant="secondary"
                                                                    onClick={() =>
                                                                        setDecisionDrafts((cur) => {
                                                                            const next = { ...cur };
                                                                            forwardedItems.forEach((it) => {
                                                                                next[it.id] = { ...next[it.id], status: 'approved' };
                                                                            });
                                                                            return next;
                                                                        })
                                                                    }
                                                                >
                                                                    Setujui Semua
                                                                </Button>
                                                                <Button
                                                                    type="button"
                                                                    size="sm"
                                                                    isLoading={activeAction === `director-${req.id}`}
                                                                    onClick={() => submitDirectorDecisions(req.id, forwardedItems)}
                                                                >
                                                                    Simpan Keputusan Direktur
                                                                </Button>
                                                            </div>
                                                        </div>

                                                        <div className="mt-3 space-y-2">
                                                            {forwardedItems.map((item) => {
                                                                const decision = decisionDrafts[item.id] ?? {
                                                                    status: 'pending' as DirectorDecision,
                                                                    director_notes: '',
                                                                };

                                                                return (
                                                                    <div
                                                                        key={item.id}
                                                                        className="flex flex-col gap-2 rounded-xl border border-[#DCEAF8] bg-white p-3 dark:border-[#1E3A5F] dark:bg-[#0C1D36] sm:flex-row sm:items-center sm:justify-between"
                                                                    >
                                                                        <div className="min-w-0">
                                                                            <p className="text-xs font-bold text-[#0B1F63] dark:text-[#F1F5F9]">
                                                                                {item.item_name} ({item.quantity} {item.unit})
                                                                            </p>
                                                                            <p className="text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                                                                                HPP: {formatRupiah(item.hpp_price)}
                                                                            </p>
                                                                            <ItemEvidenceLinks
                                                                                item={item}
                                                                                onEditSupplierInvoice={canEditSupplierInvoice(item) ? () => openSupplierInvoiceModal(item) : undefined}
                                                                            />
                                                                            {item.surplus_amount && Number(item.surplus_amount) > 0 && (
                                                                                <div className="mt-1.5 rounded-lg border border-amber-300 bg-amber-50 p-2 text-[11px] leading-tight text-amber-900 dark:border-amber-700 dark:bg-amber-950/40 dark:text-amber-200">
                                                                                    <div className="font-bold flex items-center gap-1 text-amber-800 dark:text-amber-300">
                                                                                        🔄 Pengalihan Kelebihan Dana
                                                                                    </div>
                                                                                    <div className="mt-1 space-y-0.5 text-[10.5px]">
                                                                                        <div>Total Biaya Nota ({item.quantity} {item.unit || 'Item'}): <strong className="font-mono">{formatRupiah(Number(item.original_hpp_price || item.hpp_price) * Number(item.quantity))}</strong></div>
                                                                                        <div className="text-emerald-700 dark:text-emerald-400">Pengalihan Sisa: <strong className="font-mono">- {formatRupiah(item.surplus_amount)}</strong> dari item <strong>{item.surplus_source_item_name || 'lain'}</strong></div>
                                                                                        <div className="font-bold text-[#0B1F63] dark:text-white pt-1 border-t border-amber-200 dark:border-amber-800">
                                                                                            Pembayaran Riil Kas: <strong className="font-mono text-[#0060F4] dark:text-[#38BDF8]">{formatRupiah(Number(item.hpp_price) * Number(item.quantity))}</strong>
                                                                                            <span className="font-normal text-amber-800 dark:text-amber-300 block text-[10px] mt-0.5">
                                                                                                (Hanya bayar {formatRupiah(Number(item.hpp_price) * Number(item.quantity))} karena ada sisa pembayaran {formatRupiah(item.surplus_amount)} dari item {item.surplus_source_item_name || 'lain'})
                                                                                            </span>
                                                                                        </div>
                                                                                    </div>
                                                                                </div>
                                                                            )}
                                                                        </div>

                                                                        <div className="flex flex-wrap items-center gap-2">
                                                                            {([
                                                                                { val: 'approved', label: 'Setujui', icon: CheckCircle2, cls: 'bg-emerald-600 text-white' },
                                                                                { val: 'pending', label: 'Pending', icon: CirclePause, cls: 'bg-amber-500 text-white' },
                                                                                { val: 'rejected', label: 'Tolak', icon: CircleX, cls: 'bg-rose-600 text-white' },
                                                                            ] as const).map(({ val, label, icon: Icon, cls }) => (
                                                                                <button
                                                                                    key={val}
                                                                                    type="button"
                                                                                    onClick={() =>
                                                                                        setDecisionDrafts((cur) => ({
                                                                                            ...cur,
                                                                                            [item.id]: { ...decision, status: val },
                                                                                        }))
                                                                                    }
                                                                                    className={`inline-flex items-center gap-1 rounded-lg border px-2.5 py-1 text-xs font-bold transition ${decision.status === val
                                                                                        ? cls
                                                                                        : 'border-[#DCEAF8] bg-white text-[#52658E] hover:bg-[#F0F8FF] dark:border-[#1E3A5F] dark:bg-[#0C1D36]'
                                                                                        }`}
                                                                                >
                                                                                    <Icon className="size-3" />
                                                                                    <span>{label}</span>
                                                                                </button>
                                                                            ))}

                                                                            <input
                                                                                type="text"
                                                                                placeholder="Catatan Direktur…"
                                                                                value={decision.director_notes}
                                                                                onChange={(e) =>
                                                                                    setDecisionDrafts((cur) => ({
                                                                                        ...cur,
                                                                                        [item.id]: { ...decision, director_notes: e.target.value },
                                                                                    }))
                                                                                }
                                                                                className="min-h-8 rounded-lg border border-[#DCEAF8] px-2 py-0.5 text-xs text-[#0B1F63] focus:border-[#0060F4] focus:ring-0 dark:border-[#1E3A5F] dark:bg-[#0C1D36] dark:text-[#F1F5F9]"
                                                                            />
                                                                        </div>
                                                                    </div>
                                                                );
                                                            })}
                                                        </div>
                                                    </div>
                                                )}

                                                {/* Invoices Terkait Pengajuan Ini */}
                                                {req.invoices && req.invoices.length > 0 && (
                                                    <div className="flex flex-wrap items-center gap-2 border-t border-[#DCEAF8] bg-[#F8FBFF] px-4 py-2.5 text-xs dark:border-[#1E3A5F] dark:bg-[#071322]">
                                                        <span className="font-bold text-[#52658E] dark:text-[#94A3B8]">
                                                            Invoice Terbit:
                                                        </span>
                                                        {req.invoices.map((inv) => (
                                                            <span
                                                                key={inv.id}
                                                                className="inline-flex items-center gap-1.5 rounded-lg border border-[#BCE0FD] bg-white px-2.5 py-1 font-mono text-xs font-bold text-[#0060F4] dark:border-[#1E3A5F] dark:bg-[#0C1D36] dark:text-[#60A5FA]"
                                                            >
                                                                <FileText className="size-3" />
                                                                <span>{inv.invoice_number}</span>
                                                                <span className="text-[10px] text-[#52658E]">({formatRupiah(inv.grand_total)})</span>
                                                                <StatusBadge status={inv.status} label={inv.status} size="sm" showDot={false} />
                                                            </span>
                                                        ))}
                                                    </div>
                                                )}
                                            </>
                                        ) : (
                                            <div className="p-8 text-center text-xs text-[#52658E] dark:text-[#94A3B8]">
                                                <p className="font-semibold text-[#0B1F63] dark:text-[#F1F5F9]">
                                                    Data Tidak Ditemukan
                                                </p>
                                                {canAddItemToReq && (
                                                    <button
                                                        type="button"
                                                        onClick={() => {
                                                            setAddItemTargetReqId(req.id);
                                                        }}
                                                        className="mt-2.5 inline-flex items-center gap-1 font-bold text-[#0060F4] hover:underline"
                                                    >
                                                        <Plus className="size-3.5" />
                                                        Tambah item sekarang
                                                    </button>
                                                )}
                                            </div>
                                        )}
                                    </section>
                                );
                            })
                        ) : (
                            <Card className="p-12 text-center rounded-2xl border-[#DCEAF8] dark:border-[#1E3A5F]">
                                <div className="text-4xl mb-3">📋</div>
                                <h3 className="text-base font-bold text-[#0B1F63] dark:text-white">
                                    Belum ada surat pengajuan untuk kegiatan kapal ini
                                </h3>
                                <p className="text-xs text-[#52658E] dark:text-[#94A3B8] mt-1 max-w-md mx-auto">
                                    {capabilities.can_create_requests
                                        ? 'Silakan buat surat pengajuan baru untuk menambahkan rincian kebutuhan logistik kapal.'
                                        : 'Belum ada surat pengajuan yang dapat ditampilkan untuk kegiatan kapal ini.'}
                                </p>
                                {capabilities.can_create_requests && (
                                    <Link
                                        href={route('requests.create')}
                                        className="mt-4 inline-flex items-center gap-1.5 rounded-xl bg-[#0060F4] px-4 py-2 text-xs font-bold text-white shadow-xs hover:bg-[#082870]"
                                    >
                                        <Plus className="size-3.5" />
                                        <span>Buat Pengajuan Baru</span>
                                    </Link>
                                )}
                            </Card>
                        )}
                    </div>
                </div>
            </div>

            <Modal
                isOpen={supplierInvoiceItem !== null}
                onClose={closeSupplierInvoiceModal}
                title="Nota Invoice Supplier"
                subtitle={supplierInvoiceItem ? `Lengkapi dokumen biaya untuk ${supplierInvoiceItem.item_name} sebelum diajukan ke Direktur.` : undefined}
                size="xl"
                footer={(
                    <>
                        <Button type="button" variant="outline" onClick={closeSupplierInvoiceModal} disabled={supplierInvoiceForm.processing}>
                            Batal
                        </Button>
                        <Button type="submit" form="supplier-invoice-form" isLoading={supplierInvoiceForm.processing}>
                            Simpan Nota Supplier
                        </Button>
                    </>
                )}
            >
                <form id="supplier-invoice-form" noValidate onSubmit={submitSupplierInvoice} className="space-y-4">
                    <FormErrorSummary errors={supplierInvoiceForm.errors} />

                    <div className="rounded-xl border border-[#BCE0FD] bg-[#F0F8FF] p-3.5 dark:border-[#1E3A5F] dark:bg-[#071322]">
                        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                            <div className="min-w-0">
                                <p className="font-bold text-[#0B1F63] dark:text-[#F1F5F9]">{supplierInvoiceItem?.item_name}</p>
                                <p className="mt-0.5 text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                                    Setelah tersimpan, item otomatis dipilih dan siap dikirim ke Direktur.
                                </p>
                            </div>
                            <div className="flex items-center gap-3 shrink-0 rounded-lg bg-white/90 dark:bg-[#0B1F38] px-3 py-1.5 border border-[#BCE0FD] dark:border-[#1E3A5F] shadow-2xs">
                                <div>
                                    <span className="block text-[10px] font-semibold uppercase tracking-wider text-[#52658E] dark:text-[#94A3B8]">Quantity</span>
                                    <span className="font-mono text-xs sm:text-sm font-extrabold text-[#0B1F63] dark:text-[#F1F5F9]">
                                        {supplierInvoiceItem?.quantity} {supplierInvoiceItem?.unit || 'Item'}
                                    </span>
                                </div>
                                <div className="h-6 w-px bg-[#DCEAF8] dark:bg-[#1E3A5F]" />
                                <div>
                                    <span className="block text-[10px] font-semibold uppercase tracking-wider text-[#0060F4] dark:text-[#38BDF8]">Total HPP Nota</span>
                                    <span className="font-mono text-xs sm:text-sm font-extrabold text-[#0060F4] dark:text-[#38BDF8]">
                                        {formatRupiah(Number(supplierInvoiceItem?.quantity || 1) * Number(parseRupiah(supplierInvoiceForm.data.hpp_price) || 0))}
                                    </span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div className="grid gap-4 sm:grid-cols-2">
                        <Select
                            name="supplier_vendor_id"
                            label="Vendor Supplier (Opsional)"
                            value={supplierInvoiceForm.data.vendor_id}
                            onChange={(event) => supplierInvoiceForm.setData('vendor_id', event.target.value)}
                            options={[
                                { value: '', label: 'Tanpa vendor/supplier' },
                                ...vendors.map((vendor) => ({ value: vendor.id, label: vendor.name })),
                            ]}
                            error={supplierInvoiceForm.errors.vendor_id}
                        />
                        <div>
                            <MoneyInput
                                required
                                id="supplier_hpp_price"
                                label="HPP per Satuan"
                                value={supplierInvoiceForm.data.hpp_price}
                                onChange={(value) => supplierInvoiceForm.setData('hpp_price', value)}
                                error={supplierInvoiceForm.errors.hpp_price}
                            />
                            <div className="mt-1 flex items-center justify-between text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                                <span>Qty: <strong className="font-mono text-[#0B1F63] dark:text-[#F1F5F9]">{supplierInvoiceItem?.quantity} {supplierInvoiceItem?.unit || 'Item'}</strong></span>
                                <span>Total HPP: <strong className="font-mono font-bold text-[#0060F4] dark:text-[#38BDF8]">{formatRupiah(Number(supplierInvoiceItem?.quantity || 1) * Number(parseRupiah(supplierInvoiceForm.data.hpp_price) || 0))}</strong></span>
                            </div>
                        </div>
                    </div>

                    {/* Pengalihan Kelebihan Biaya dari Item Lain (Kapal Sama) — Opsional */}
                    <div className="rounded-xl border border-[#DCEAF8] bg-[#F8FBFF] p-3 text-xs dark:border-[#1E3A5F] dark:bg-[#071322]">
                        <p className="font-bold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                            Pengalihan Kelebihan Biaya dari Item Lain (Kapal Sama) — Opsional
                        </p>
                        <p className="text-[11px] text-[#52658E] dark:text-[#94A3B8] mb-2.5">
                            Jika terdapat item lain pada kapal yang sama memiliki kelebihan/sisa dana, sisa biaya tersebut dapat dialihkan untuk menutup kekurangan ini.
                        </p>

                        <div className="space-y-3">
                            <div>
                                <label className="block text-xs font-semibold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                                    Item Sumber Kelebihan Biaya
                                </label>
                                <select
                                    value={supplierInvoiceForm.data.surplus_source_item_id}
                                    onChange={(e) => supplierInvoiceForm.setData('surplus_source_item_id', e.target.value)}
                                    className="w-full h-10 rounded-xl border border-[#DCEAF8] dark:border-[#1E3A5F] bg-white dark:bg-[#0C1D36] px-2.5 text-xs text-[#0B1F63] dark:text-[#F1F5F9]"
                                >
                                    <option value="">Tanpa pengalihan (langsung ajukan riil)</option>
                                    {allRequests
                                        .flatMap((req) => req.items || [])
                                        .filter((it) => it.id !== supplierInvoiceItem?.id)
                                        .map((it) => {
                                            const totalHpp = Number(it.quantity || 1) * Number(it.hpp_price || 0);
                                            const qtyInfo = Number(it.quantity) > 1 ? `(${it.quantity} ${it.unit || 'Item'}) ` : '';
                                            return (
                                                <option key={it.id} value={it.id}>
                                                    {it.item_name} {qtyInfo}— Total HPP: {formatRupiah(totalHpp)}
                                                </option>
                                            );
                                        })}
                                </select>
                                {(() => {
                                    const srcItem = allRequests
                                        .flatMap((req) => req.items || [])
                                        .find((it) => it.id === supplierInvoiceForm.data.surplus_source_item_id);
                                    if (!srcItem) return null;
                                    const srcTotalHpp = Number(srcItem.quantity || 1) * Number(srcItem.hpp_price || 0);
                                    return (
                                        <div className="mt-2 flex items-center justify-between rounded-lg border border-[#BCE0FD] bg-[#EAF4FE] px-2.5 py-1.5 text-xs text-[#0B1F63] dark:border-[#1E3A5F] dark:bg-[#0D2447] dark:text-[#F1F5F9]">
                                            <span className="text-[#52658E] dark:text-[#94A3B8]">Total HPP Sumber ({srcItem.quantity} {srcItem.unit || 'Item'}):</span>
                                            <strong className="font-mono font-bold text-[#0060F4] dark:text-[#60A5FA]">
                                                {formatRupiah(srcTotalHpp)}
                                            </strong>
                                        </div>
                                    );
                                })()}
                            </div>

                            {supplierInvoiceForm.data.surplus_source_item_id && (
                                <div>
                                    <label className="block text-xs font-semibold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                                        Nominal Kelebihan yang Dialihkan (Rp)
                                    </label>
                                    <MoneyInput
                                        id="supplier_surplus_amount"
                                        name="surplus_amount"
                                        value={supplierInvoiceForm.data.surplus_amount}
                                        onChange={(val) => supplierInvoiceForm.setData('surplus_amount', val)}
                                        placeholder="Contoh: 500.000"
                                        error={supplierInvoiceForm.errors.surplus_amount}
                                    />
                                    {(() => {
                                        const srcItem = allRequests
                                            .flatMap((req) => req.items || [])
                                            .find((it) => it.id === supplierInvoiceForm.data.surplus_source_item_id);
                                        if (!srcItem) return null;
                                        const srcTotalHpp = Number(srcItem.quantity || 1) * Number(srcItem.hpp_price || 0);
                                        return (
                                            <div className="mt-1 flex items-center justify-between text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                                                <span>Maksimal dana pengalihan:</span>
                                                <strong className="font-mono text-[#0B1F63] dark:text-white">
                                                    {formatRupiah(srcTotalHpp)}
                                                </strong>
                                            </div>
                                        );
                                    })()}
                                </div>
                            )}
                        </div>

                        {supplierInvoiceForm.data.surplus_source_item_id && (
                            <div className="mt-3 rounded-lg border border-[#BCE0FD] bg-[#EAF4FE] p-2.5 text-[11px] text-[#0B1F63] dark:border-[#1E3A5F] dark:bg-[#0D2447] dark:text-[#F1F5F9]">
                                <div className="flex justify-between font-semibold">
                                    <span>Total HPP Nota Supplier ({supplierInvoiceItem?.quantity} {supplierInvoiceItem?.unit || 'Item'}):</span>
                                    <span>{formatRupiah((Number(supplierInvoiceItem?.quantity || 1) * (parseRupiah(supplierInvoiceForm.data.hpp_price) || 0)))}</span>
                                </div>
                                <div className="flex justify-between text-emerald-700 dark:text-emerald-400">
                                    <span>Pengalihan dari Item Lain:</span>
                                    <span>- {formatRupiah(parseRupiah(supplierInvoiceForm.data.surplus_amount) || 0)}</span>
                                </div>
                                <div className="mt-1 pt-1 border-t border-[#BCE0FD] dark:border-[#1E3A5F] flex justify-between font-bold text-xs text-[#0060F4] dark:text-[#60A5FA]">
                                    <span>Nilai Real Pengajuan ke Direktur:</span>
                                    <span>
                                        {formatRupiah(
                                            Math.max(
                                                0,
                                                ((Number(supplierInvoiceItem?.quantity || 1) * (parseRupiah(supplierInvoiceForm.data.hpp_price) || 0))) -
                                                (parseRupiah(supplierInvoiceForm.data.surplus_amount) || 0)
                                            )
                                        )}
                                    </span>
                                </div>
                            </div>
                        )}
                    </div>

                    <Input
                        required
                        name="supplier_invoice_number"
                        autoComplete="off"
                        label="Nomor Invoice Supplier"
                        value={supplierInvoiceForm.data.supplier_invoice_number}
                        onChange={(event) => supplierInvoiceForm.setData('supplier_invoice_number', event.target.value)}
                        error={supplierInvoiceForm.errors.supplier_invoice_number}
                        placeholder="Contoh: INV/VENDOR/2026/001"
                    />

                    <div className="grid gap-4 sm:grid-cols-3">
                        <Input
                            required
                            type="date"
                            name="supplier_invoice_date"
                            label="Tanggal Invoice"
                            value={supplierInvoiceForm.data.supplier_invoice_date}
                            onChange={(event) => supplierInvoiceForm.setData('supplier_invoice_date', event.target.value)}
                            error={supplierInvoiceForm.errors.supplier_invoice_date}
                        />
                        <Input
                            required
                            type="date"
                            name="supplier_invoice_received_date"
                            label="Tanggal Diterima"
                            value={supplierInvoiceForm.data.supplier_invoice_received_date}
                            onChange={(event) => supplierInvoiceForm.setData('supplier_invoice_received_date', event.target.value)}
                            error={supplierInvoiceForm.errors.supplier_invoice_received_date}
                        />
                        <Input
                            type="date"
                            name="supplier_invoice_due_date"
                            label="Jatuh Tempo (Opsional)"
                            value={supplierInvoiceForm.data.supplier_invoice_due_date}
                            onChange={(event) => supplierInvoiceForm.setData('supplier_invoice_due_date', event.target.value)}
                            error={supplierInvoiceForm.errors.supplier_invoice_due_date}
                        />
                    </div>

                    {supplierInvoiceItem?.supplier_invoice_url && (
                        <FileViewerTrigger
                            url={`${supplierInvoiceItem.supplier_invoice_url}?view=1`}
                            title={`Nota Supplier ${supplierInvoiceItem.supplier_invoice_number || supplierInvoiceItem.item_name}`}
                            fileType={supplierInvoiceItem.supplier_invoice_is_image ? 'image' : 'pdf'}
                            downloadUrl={supplierInvoiceItem.supplier_invoice_url}
                            className="inline-flex min-h-9 items-center gap-1.5 rounded-lg border border-[#DCEAF8] px-3 text-xs font-bold text-[#0060F4] hover:border-[#0060F4] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#0060F4] dark:border-[#1E3A5F] cursor-pointer"
                        >
                            <ExternalLink aria-hidden="true" className="size-3.5" />
                            Lihat nota supplier tersimpan
                        </FileViewerTrigger>
                    )}

                    <PhotoUploadPicker
                        required={!supplierInvoiceItem?.supplier_invoice_url}
                        label={supplierInvoiceItem?.supplier_invoice_url ? 'Ganti Dokumen Nota (Opsional)' : 'Dokumen Nota Invoice Supplier'}
                        value={supplierInvoiceForm.data.supplier_invoice_document}
                        onChange={(file) => supplierInvoiceForm.setData('supplier_invoice_document', file)}
                        mode="gallery"
                        accept=".pdf,.jpg,.jpeg,.png"
                        maxSizeMb={10}
                        variant="compact"
                        resizeImages={false}
                        error={supplierInvoiceForm.errors.supplier_invoice_document}
                        helperText="PDF, JPG, JPEG, atau PNG. Maksimal 10 MB. Setiap item wajib memiliki dokumen sendiri."
                    />
                </form>
            </Modal>

            {/* Modal Tambah Item Kebutuhan */}
            <Modal
                isOpen={addItemTargetReqId !== null}
                onClose={() => {
                    setAddItemTargetReqId(null);
                    itemForm.reset();
                    itemForm.clearErrors();
                }}
                title="Tambah Kebutuhan Kapal"
                subtitle="Tambahkan item barang atau jasa logistik untuk surat pengajuan ini."
                size="md"
                footer={(
                    <>
                        <Button
                            type="button"
                            variant="outline"
                            size="sm"
                            onClick={() => {
                                setAddItemTargetReqId(null);
                                itemForm.reset();
                                itemForm.clearErrors();
                            }}
                            disabled={itemForm.processing}
                        >
                            Batal
                        </Button>
                        <Button
                            type="submit"
                            form="add-item-form"
                            size="sm"
                            isLoading={itemForm.processing}
                        >
                            Simpan Item
                        </Button>
                    </>
                )}
            >
                <form id="add-item-form" noValidate onSubmit={submitItem} className="space-y-4">
                    <FormErrorSummary errors={itemForm.errors} />
                    {/* Pilih Cepat dari Katalog Master Produk */}
                    <Select
                        name="product_id"
                        label="Pilih dari Katalog Layanan / Produk (Opsional)"
                        value={itemForm.data.product_id}
                        onChange={(event) => selectProduct(event.target.value)}
                        error={itemForm.errors.product_id}
                        options={[
                            { value: '', label: 'Ketik manual atau pilih dari katalog master' },
                            ...products.map((product) => ({
                                value: product.id,
                                label: `${product.name} (${product.unit}) — ${product.item_type === 'jasa' ? 'Jasa' : 'Non-Jasa'}`
                            }))
                        ]}
                    />

                    <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                        <div className="sm:col-span-2">
                            <Input
                                required
                                name="item_name"
                                autoComplete="off"
                                label="Nama Item Kebutuhan / Layanan"
                                value={itemForm.data.item_name}
                                onChange={(event) => itemForm.setData('item_name', event.target.value)}
                                placeholder="Contoh: Pengurusan Sertifikat Sanitasi / Air Tawar 50 Ton"
                                error={itemForm.errors.item_name}
                            />
                        </div>
                        <div>
                            <label className="block text-xs font-bold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                                Tipe Item
                            </label>
                            <select
                                value={itemForm.data.item_type}
                                onChange={(e) => itemForm.setData('item_type', e.target.value as 'jasa' | 'non_jasa')}
                                className="w-full h-11 rounded-xl border border-[#DCEAF8] dark:border-[#1E3A5F] bg-white dark:bg-[#071322] px-3 text-xs font-medium text-[#0B1F63] dark:text-[#F1F5F9] focus:outline-none focus:ring-2 focus:ring-[#0060F4]"
                            >
                                <option value="jasa">Jasa (Clearance / Sertifikat / Taktis)</option>
                                <option value="non_jasa">Non-Jasa (Barang / Logistik)</option>
                            </select>
                        </div>
                    </div>

                    {!itemForm.data.product_id && (
                        <div className="rounded-xl border border-[#DCEAF8] bg-[#F8FBFF] p-2.5 dark:border-[#1E3A5F] dark:bg-[#071322]">
                            <Checkbox
                                id="save_master_product_checkbox"
                                checked={itemForm.data.save_as_master_product}
                                onChange={(event) => itemForm.setData('save_as_master_product', event.target.checked)}
                                label={<span className="text-xs font-medium text-[#082870] dark:text-[#60A5FA]">Simpan otomatis sebagai Master Produk baru di katalog sistem</span>}
                            />
                        </div>
                    )}

                    <div className="grid grid-cols-2 gap-3">
                        <Input required name="quantity" label="Jumlah (Qty)" type="number" step="any" min="0.01" value={itemForm.data.quantity} onChange={(event) => itemForm.setData('quantity', event.target.value)} error={itemForm.errors.quantity} />
                        <Input required name="unit" autoComplete="off" label="Satuan" value={itemForm.data.unit} onChange={(event) => itemForm.setData('unit', event.target.value)} placeholder="Ton, Dokumen, Jam, Trip" error={itemForm.errors.unit} />
                    </div>

                    <Textarea name="notes" label="Catatan / Spesifikasi Khusus (Opsional)" rows={2} value={itemForm.data.notes} onChange={(event) => itemForm.setData('notes', event.target.value)} placeholder="Keterangan tambahan untuk vendor atau kebutuhan operasional…" error={itemForm.errors.notes} maxLength={500} showCharCount />

                    <Checkbox id="is_urgent_checkbox" checked={itemForm.data.is_urgent} onChange={(event) => itemForm.setData('is_urgent', event.target.checked)} error={itemForm.errors.is_urgent} label={<span className="flex items-center gap-1 text-rose-600"><Flame className="size-3.5 fill-rose-500" /> Tandai Sebagai Kebutuhan Mendesak</span>} />
                </form>
            </Modal>

            {/* Modal Pengajuan Tambahan Biaya Taktis (Kekurangan Realisasi / Ngebon Lapangan) */}
            <Modal
                isOpen={taktisSupplementTarget !== null}
                onClose={closeTaktisSupplementModal}
                title="Pengajuan Tambahan Biaya Taktis"
                subtitle={`Ajukan kekurangan biaya taktis riil di lapangan untuk ${taktisSupplementTarget?.request.request_number || 'pengajuan ini'}.`}
                size="lg"
                footer={(
                    <>
                        <Button
                            type="button"
                            variant="outline"
                            size="sm"
                            onClick={closeTaktisSupplementModal}
                            disabled={taktisSupplementForm.processing}
                        >
                            Batal
                        </Button>
                        <Button
                            type="submit"
                            form="taktis-supplement-form"
                            size="sm"
                            isLoading={taktisSupplementForm.processing}
                            className="bg-[#0060F4] hover:bg-[#082870] text-white font-bold"
                        >
                            Kirim Pengajuan Tambahan
                        </Button>
                    </>
                )}
            >
                <form id="taktis-supplement-form" noValidate onSubmit={submitTaktisSupplement} className="space-y-4">
                    <FormErrorSummary errors={taktisSupplementForm.errors} />

                    <div className="rounded-xl border border-[#BCE0FD] bg-[#F0F8FF] p-3 text-xs text-[#0B1F63] dark:border-[#1E3A5F] dark:bg-[#0C1D36] dark:text-[#F1F5F9]">
                        <p className="font-bold">Informasi Pengajuan Asal:</p>
                        <p className="mt-0.5 text-[#52658E] dark:text-[#94A3B8]">
                            Nomor: <strong className="text-[#0B1F63] dark:text-[#F1F5F9]">{taktisSupplementTarget?.request.request_number}</strong> | Kapal: <strong className="text-[#0B1F63] dark:text-[#F1F5F9]">{shipName}</strong>
                        </p>
                        {taktisSupplementTarget?.item && (
                            <p className="mt-0.5 text-[#52658E] dark:text-[#94A3B8]">
                                Item Acuan: <strong className="text-[#0B1F63] dark:text-[#F1F5F9]">{taktisSupplementTarget.item.item_name}</strong> (Pengajuan awal: {formatRupiah(taktisSupplementTarget.item.hpp_price)})
                            </p>
                        )}
                    </div>

                    <Input
                        required
                        name="item_name"
                        autoComplete="off"
                        label="Nama Item Pengajuan Tambahan"
                        value={taktisSupplementForm.data.item_name}
                        onChange={(event) => taktisSupplementForm.setData('item_name', event.target.value)}
                        placeholder="Contoh: Tambahan Biaya Taktis Clearance In / Pengurusan Sertifikat (Kekurangan Realisasi)"
                        error={taktisSupplementForm.errors.item_name}
                    />

                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                        <div>
                            <label className="block text-xs font-bold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                                Besaran Kekurangan (Rp) <span className="text-rose-500">*</span>
                            </label>
                            <MoneyInput
                                id="taktis_amount"
                                name="amount"
                                value={taktisSupplementForm.data.amount}
                                onChange={(val) => taktisSupplementForm.setData('amount', val)}
                                placeholder="Contoh: 200.000"
                                error={taktisSupplementForm.errors.amount}
                            />
                            <p className="mt-1 text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                                Masukkan selisih kekurangan (misal Rp 200.000 jika dari 1.5jt naik jadi 1.7jt).
                            </p>
                        </div>

                        <Input
                            type="date"
                            name="required_date"
                            label="Tanggal Kebutuhan / Realisasi"
                            value={taktisSupplementForm.data.required_date}
                            onChange={(event) => taktisSupplementForm.setData('required_date', event.target.value)}
                            error={taktisSupplementForm.errors.required_date}
                        />
                    </div>

                    {/* Pengalihan Kelebihan Biaya dari Item Lain (Kapal Sama) */}
                    <div className="rounded-xl border border-[#DCEAF8] bg-[#F8FBFF] p-3 text-xs dark:border-[#1E3A5F] dark:bg-[#071322]">
                        <p className="font-bold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                            Pengalihan Kelebihan Biaya dari Item Lain (Kapal Sama) — Opsional
                        </p>
                        <p className="text-[11px] text-[#52658E] dark:text-[#94A3B8] mb-2.5">
                            Jika terdapat item lain pada kapal yang sama memiliki kelebihan/sisa dana, sisa biaya tersebut dapat dialihkan untuk menutup kekurangan ini.
                        </p>

                        <div className="space-y-3">
                            <div>
                                <label className="block text-xs font-semibold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                                    Item Sumber Kelebihan Biaya
                                </label>
                                <select
                                    value={taktisSupplementForm.data.surplus_source_item_id}
                                    onChange={(e) => taktisSupplementForm.setData('surplus_source_item_id', e.target.value)}
                                    className="w-full h-10 rounded-xl border border-[#DCEAF8] dark:border-[#1E3A5F] bg-white dark:bg-[#0C1D36] px-2.5 text-xs text-[#0B1F63] dark:text-[#F1F5F9]"
                                >
                                    <option value="">Tanpa pengalihan (langsung ajukan riil)</option>
                                    {availableSurplusItems.map((it) => {
                                        const totalHpp = Number(it.quantity || 1) * Number(it.hpp_price || 0);
                                        const qtyInfo = Number(it.quantity) > 1 ? `(${it.quantity} ${it.unit || 'Item'}) ` : '';
                                        return (
                                            <option key={it.id} value={it.id}>
                                                {it.item_name} {qtyInfo}— Total HPP: {formatRupiah(totalHpp)}
                                            </option>
                                        );
                                    })}
                                </select>
                                {(() => {
                                    const srcItem = availableSurplusItems.find((it) => it.id === taktisSupplementForm.data.surplus_source_item_id);
                                    if (!srcItem) return null;
                                    const srcTotalHpp = Number(srcItem.quantity || 1) * Number(srcItem.hpp_price || 0);
                                    return (
                                        <div className="mt-2 flex items-center justify-between rounded-lg border border-[#BCE0FD] bg-[#EAF4FE] px-2.5 py-1.5 text-xs text-[#0B1F63] dark:border-[#1E3A5F] dark:bg-[#0D2447] dark:text-[#F1F5F9]">
                                            <span className="text-[#52658E] dark:text-[#94A3B8]">Total HPP Sumber ({srcItem.quantity} {srcItem.unit || 'Item'}):</span>
                                            <strong className="font-mono font-bold text-[#0060F4] dark:text-[#60A5FA]">
                                                {formatRupiah(srcTotalHpp)}
                                            </strong>
                                        </div>
                                    );
                                })()}
                            </div>

                            {taktisSupplementForm.data.surplus_source_item_id && (
                                <div>
                                    <label className="block text-xs font-semibold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                                        Nominal Kelebihan yang Dialihkan (Rp)
                                    </label>
                                    <MoneyInput
                                        id="surplus_amount"
                                        name="surplus_amount"
                                        value={taktisSupplementForm.data.surplus_amount}
                                        onChange={(val) => taktisSupplementForm.setData('surplus_amount', val)}
                                        placeholder="Contoh: 200.000"
                                        error={taktisSupplementForm.errors.surplus_amount}
                                    />
                                    {(() => {
                                        const srcItem = availableSurplusItems.find((it) => it.id === taktisSupplementForm.data.surplus_source_item_id);
                                        if (!srcItem) return null;
                                        const srcTotalHpp = Number(srcItem.quantity || 1) * Number(srcItem.hpp_price || 0);
                                        return (
                                            <div className="mt-1 flex items-center justify-between text-[11px] text-[#52658E] dark:text-[#94A3B8]">
                                                <span>Maksimal dana pengalihan:</span>
                                                <strong className="font-mono text-[#0B1F63] dark:text-white">
                                                    {formatRupiah(srcTotalHpp)}
                                                </strong>
                                            </div>
                                        );
                                    })()}
                                </div>
                            )}
                        </div>

                        {(() => {
                            const srcItem = availableSurplusItems.find((it) => it.id === taktisSupplementForm.data.surplus_source_item_id);
                            if (!srcItem) return null;
                            const srcTotalHpp = Number(srcItem.quantity || 1) * Number(srcItem.hpp_price || 0);
                            const supplementAmount = parseRupiah(taktisSupplementForm.data.amount) || 0;
                            const transferredAmount = parseRupiah(taktisSupplementForm.data.surplus_amount) || 0;
                            const netPayable = Math.max(0, supplementAmount - transferredAmount);

                            return (
                                <div className="mt-3 rounded-xl border border-[#BCE0FD] bg-[#EAF4FE] p-3 text-xs dark:border-[#1E3A5F] dark:bg-[#0D2447]">
                                    <div className="flex items-center gap-1.5 font-bold text-[#0B1F63] dark:text-[#F1F5F9] mb-2">
                                        <span>📊 Laporan Pengalihan & Realisasi Kas</span>
                                    </div>
                                    <div className="space-y-1.5 text-[11.5px] text-[#0B1F63] dark:text-[#F1F5F9]">
                                        <div className="flex justify-between">
                                            <span className="text-[#52658E] dark:text-[#94A3B8]">Total Kebutuhan Tambahan:</span>
                                            <span className="font-mono font-bold">{formatRupiah(supplementAmount)}</span>
                                        </div>
                                        <div className="flex justify-between text-emerald-700 dark:text-emerald-400">
                                            <span>Pengalihan Sisa dari {srcItem.item_name} (Total HPP: {formatRupiah(srcTotalHpp)}):</span>
                                            <span className="font-mono font-bold">- {formatRupiah(transferredAmount)}</span>
                                        </div>
                                        <div className="mt-1.5 pt-1.5 border-t border-[#BCE0FD] dark:border-[#1E3A5F] flex justify-between font-extrabold text-xs text-[#0060F4] dark:text-[#60A5FA]">
                                            <span>Pembayaran Kas yang Diajukan ke Direktur:</span>
                                            <span className="font-mono text-sm">{formatRupiah(netPayable)}</span>
                                        </div>
                                        <p className="mt-1 text-[10.5px] text-[#52658E] dark:text-[#94A3B8] italic">
                                            {netPayable === 0 ? (
                                                `Seluruh kekurangan biaya sebesar ${formatRupiah(supplementAmount)} ditutup dari sisa dana item ${srcItem.item_name}, sehingga tidak membutuhkan tambahan pencairan kas baru.`
                                            ) : (
                                                `Pembayaran riil kas yang diajukan ke Direktur hanya ${formatRupiah(netPayable)} karena terdapat sisa pembayaran ${formatRupiah(transferredAmount)} yang dialihkan dari item ${srcItem.item_name} (Total HPP ${formatRupiah(srcTotalHpp)}).`
                                            )}
                                        </p>
                                    </div>
                                </div>
                            );
                        })()}
                    </div>

                    <Input
                        name="actualization_notes"
                        autoComplete="off"
                        label="Catatan Aktualisasi Lapangan (Perbandingan Riil vs Pengajuan)"
                        value={taktisSupplementForm.data.actualization_notes}
                        onChange={(event) => taktisSupplementForm.setData('actualization_notes', event.target.value)}
                        placeholder="Contoh: Pengajuan awal 1.5jt, riil lapangan 1.7jt karena penyesuaian sertifikat karantina / entertaint"
                        error={taktisSupplementForm.errors.actualization_notes}
                    />

                    <Textarea
                        name="notes"
                        label="Catatan / Penjelasan Tambahan Lapangan"
                        rows={2}
                        value={taktisSupplementForm.data.notes}
                        onChange={(event) => taktisSupplementForm.setData('notes', event.target.value)}
                        placeholder="Jelaskan alasan kenaikan biaya taktis di pelabuhan…"
                        error={taktisSupplementForm.errors.notes}
                        maxLength={1000}
                        showCharCount
                    />

                    <PhotoUploadPicker
                        label="Bukti / Kuitansi Lapangan (Opsional)"
                        onChange={(file) => taktisSupplementForm.setData('attachment', file)}
                        accept=".pdf,.doc,.docx,.jpg,.jpeg,.png"
                        helperText="PDF atau Foto struk/kuitansi lapangan jika ada. Maksimal 10 MB."
                    />
                </form>
            </Modal>

            {/* Modal Upload Nota Rampung & Ajukan Kurang Bayar Pelindo */}
            <Modal
                isOpen={notaRampungModalOpen}
                onClose={closeNotaRampungModal}
                title="Upload Nota Rampung & Ajukan Kurang Bayar Pelindo"
                subtitle="Dokumen Nota Rampung diunggah dan nominal kurang bayar langsung diajukan ke Pak Ryan (Direktur) untuk persetujuan."
                size="xl"
                footer={
                    <div className="flex w-full items-center justify-end gap-2">
                        <Button
                            type="button"
                            variant="outline"
                            size="sm"
                            onClick={closeNotaRampungModal}
                            disabled={notaRampungForm.processing}
                        >
                            Batal
                        </Button>
                        <Button
                            type="submit"
                            form="nota-rampung-kurang-bayar-form"
                            variant="primary"
                            size="sm"
                            leftIcon={<Send className="size-3.5" />}
                            isLoading={notaRampungForm.processing}
                            className="bg-amber-600 hover:bg-amber-700 text-white font-bold"
                        >
                            Kirim Pengajuan ke Pak Ryan
                        </Button>
                    </div>
                }
            >
                <form
                    id="nota-rampung-kurang-bayar-form"
                    onSubmit={submitNotaRampung}
                    className="space-y-4"
                >
                    <div className="rounded-xl border border-amber-200 bg-amber-50/50 p-3 text-xs text-amber-900 dark:border-amber-900/50 dark:bg-amber-950/20 dark:text-amber-300">
                        <p className="font-bold flex items-center gap-1.5">
                            <AlertCircle className="size-4 text-amber-600 shrink-0" />
                            Alur Nota Rampung Pelindo (Bu Titik &rarr; Pak Ryan)
                        </p>
                        <p className="mt-1 text-[11px] leading-relaxed">
                            Pengajuan panjar awal Pelindo memiliki selisih dengan realisasi akhir di Nota Rampung resmi.
                            Unggah berkas Nota Rampung dan masukkan nominal kekurangan agar Pak Ryan (Direktur) dapat langsung menyetujui pembayaran kekurangan ke Pelindo.
                        </p>
                    </div>

                    <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                        <Input
                            name="document_number"
                            label="Nomor Dokumen Nota Rampung (Opsional)"
                            value={notaRampungForm.data.document_number}
                            onChange={(e) => notaRampungForm.setData('document_number', e.target.value)}
                            placeholder="Contoh: NR-PLD/2026/04/..."
                            error={notaRampungForm.errors.document_number}
                        />

                        <div>
                            <label className="block text-xs font-semibold text-[#0B1F63] dark:text-[#F1F5F9] mb-1">
                                Nominal Kurang Bayar Pelindo (Rp) <span className="text-rose-500">*</span>
                            </label>
                            <MoneyInput
                                id="shortfall_amount"
                                name="shortfall_amount"
                                value={notaRampungForm.data.shortfall_amount}
                                onChange={(val) => notaRampungForm.setData('shortfall_amount', val)}
                                placeholder="Contoh: 1.250.000"
                                error={notaRampungForm.errors.shortfall_amount}
                            />
                        </div>
                    </div>

                    <PhotoUploadPicker
                        required
                        label="Unggah Berkas Nota Rampung Pelindo"
                        value={notaRampungForm.data.document}
                        onChange={(file) => notaRampungForm.setData('document', file)}
                        mode="gallery"
                        accept=".pdf,.jpg,.jpeg,.png"
                        maxSizeMb={10}
                        error={notaRampungForm.errors.document}
                        helperText="PDF atau file gambar resmi Nota Rampung dari Pelindo. Maksimal 10 MB."
                    />

                    <div>
                        <div className="flex items-center justify-between mb-1">
                            <label className="block text-xs font-semibold text-[#0B1F63] dark:text-[#F1F5F9]">
                                Tanggal Pengajuan ke Direktur
                            </label>
                            <div className="flex items-center gap-1">
                                <button
                                    type="button"
                                    onClick={() => notaRampungForm.setData('submission_date', toDateInputValue())}
                                    className="rounded px-2 py-0.5 text-[11px] font-semibold text-[#0060F4] hover:bg-[#F0F8FF] dark:text-[#38BDF8] dark:hover:bg-[#1E3A5F]"
                                >
                                    Hari Ini
                                </button>
                                <button
                                    type="button"
                                    onClick={() => notaRampungForm.setData('submission_date', toDateInputValue(1))}
                                    className="rounded px-2 py-0.5 text-[11px] font-semibold text-[#0060F4] hover:bg-[#F0F8FF] dark:text-[#38BDF8] dark:hover:bg-[#1E3A5F]"
                                >
                                    Besok
                                </button>
                            </div>
                        </div>
                        <Input
                            type="date"
                            name="submission_date"
                            value={notaRampungForm.data.submission_date}
                            onChange={(e) => notaRampungForm.setData('submission_date', e.target.value)}
                            error={notaRampungForm.errors.submission_date}
                        />
                    </div>

                    <Textarea
                        name="notes"
                        label="Catatan untuk Pak Ryan / Keterangan Pelindo"
                        rows={2}
                        value={notaRampungForm.data.notes}
                        onChange={(e) => notaRampungForm.setData('notes', e.target.value)}
                        placeholder="Jelaskan rincian kekurangan bayar (misal: selisih labuh tambat, pandu tambahan Pelindo, dsb)…"
                        error={notaRampungForm.errors.notes}
                        maxLength={1000}
                        showCharCount
                    />
                </form>
            </Modal>

            <ConfirmDialog
                isOpen={showCompleteSpkModal}
                onClose={() => setShowCompleteSpkModal(false)}
                onConfirm={handleCompleteSpk}
                processing={isCompletingSpk}
                title="Selesaikan SPK & Kegiatan Kapal"
                description={`Apakah Anda yakin ingin menyelesaikan SPK ${currentJob?.work_order?.system_number || currentJob?.job_number || 'ini'}? Setelah diselesaikan, seluruh pengajuan dan kegiatan operasional untuk kapal ini akan ditutup dan statusnya ditandai Selesai.`}
                confirmLabel="Ya, Selesaikan SPK"
            />

            <ConfirmDialog
                isOpen={showReopenSpkModal}
                onClose={() => setShowReopenSpkModal(false)}
                onConfirm={handleReopenSpk}
                processing={isReopeningSpk}
                title="Buka Kembali SPK & Kegiatan Kapal"
                description={`Apakah Anda yakin ingin membuka kembali SPK ${currentJob?.work_order?.system_number || currentJob?.job_number || 'ini'}? Status SPK akan dikembalikan menjadi aktif sehingga Anda dapat membuat pengajuan baru, mengunggah berkas, atau merevisi kegiatan kapal ini kembali.`}
                confirmLabel="Ya, Buka Kembali SPK"
            />

            <ConfirmDialog
                isOpen={deleteItemTarget !== null}
                onClose={() => {
                    if (!isDeletingItem) {
                        setDeleteItemTarget(null);
                    }
                }}
                onConfirm={handleConfirmDeleteItem}
                processing={isDeletingItem}
                title="Hapus Item Pengajuan"
                description={`Item "${deleteItemTarget?.item.item_name || ''}" akan dihapus dari pengajuan ${deleteItemTarget?.requestNumber || ''}. Jika ini satu-satunya item pada pengajuan tersebut, nomor pengajuan akan ikut dibatalkan.`}
                confirmLabel="Ya, Hapus Item"
            />

            <FileViewer
                isOpen={viewingDocument !== null}
                onClose={() => setViewingDocument(null)}
                url={viewingDocument?.url || ''}
                downloadUrl={viewingDocument?.downloadUrl}
                title={viewingDocument?.title || 'Dokumen'}
                fileType="pdf"
            />
        </AppLayout>
    );
}
