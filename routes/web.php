<?php

use App\Http\Controllers\ApprovalController;
use App\Http\Controllers\CompletionNoteController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\DataImportExportController;
use App\Http\Controllers\ExpenseController;
use App\Http\Controllers\FundingWorkflowController;
use App\Http\Controllers\InvoiceController;
use App\Http\Controllers\InvoiceDocumentSettingController;
use App\Http\Controllers\MasterCompanyController;
use App\Http\Controllers\MasterPortController;
use App\Http\Controllers\MasterProductController;
use App\Http\Controllers\MasterRoleController;
use App\Http\Controllers\MasterUserController;
use App\Http\Controllers\MasterVendorController;
use App\Http\Controllers\MasterVesselController;
use App\Http\Controllers\NeedController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\OperationController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\PushSubscriptionController;
use App\Http\Controllers\ReceivableController;
use App\Http\Controllers\ReportController;
use App\Http\Controllers\ReportExportController;
use App\Http\Controllers\RequestController;
use App\Http\Controllers\RequestItemSupplierInvoiceController;
use App\Http\Controllers\RequestReportController;
use App\Http\Controllers\ServiceTypeController;
use App\Http\Controllers\VendorInvoiceController;
use App\Http\Controllers\VesselController;
use App\Http\Controllers\VesselSummaryController;
use App\Http\Controllers\WorkOrderController;
use Illuminate\Foundation\Application;
use Illuminate\Support\Facades\Route;
use Inertia\Inertia;

Route::get('/', function () {
    return Inertia::render('Welcome', [
        'canLogin' => Route::has('login'),
        'canRegister' => Route::has('register'),
        'laravelVersion' => Application::VERSION,
        'phpVersion' => PHP_VERSION,
    ]);
})->name('home');

Route::middleware(['auth'])->group(function () {
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');
    Route::post('/notifications/read-all', [NotificationController::class, 'markAllRead'])->name('notifications.read-all');
    Route::post('/notifications/{notification}/read', [NotificationController::class, 'markRead'])->name('notifications.read');
    Route::post('/push-subscriptions', [PushSubscriptionController::class, 'store'])
        ->middleware('throttle:20,1')
        ->name('push-subscriptions.store');
    Route::delete('/push-subscriptions', [PushSubscriptionController::class, 'destroy'])
        ->middleware('throttle:20,1')
        ->name('push-subscriptions.destroy');

    // SPK / Work Order
    Route::get('/work-orders', [WorkOrderController::class, 'index'])->name('work-orders.index');
    Route::get('/work-orders/create', [WorkOrderController::class, 'create'])->name('work-orders.create');
    Route::post('/work-orders', [WorkOrderController::class, 'store'])->name('work-orders.store');
    Route::get('/work-orders/{workOrder}/edit', [WorkOrderController::class, 'edit'])->name('work-orders.edit');
    Route::patch('/work-orders/{workOrder}', [WorkOrderController::class, 'update'])->name('work-orders.update');
    Route::delete('/work-orders/{workOrder}', [WorkOrderController::class, 'destroy'])->name('work-orders.destroy');
    Route::get('/work-orders/{workOrder}/detail', [WorkOrderController::class, 'show'])->name('work-orders.detail');
    Route::patch('/work-orders/{workOrder}/status', [WorkOrderController::class, 'updateStatus'])->name('work-orders.status');
    Route::get('/work-orders/{workOrder}/document', [WorkOrderController::class, 'download'])->name('work-orders.document');

    // Kedatangan kapal
    Route::get('/vessels', [VesselController::class, 'index'])->name('vessels.index');
    Route::post('/vessels', [VesselController::class, 'store'])->name('vessels.store');
    Route::post('/ship-arrivals', [VesselController::class, 'storeArrival'])->name('ship-arrivals.store');
    Route::post('/companies', [VesselController::class, 'storeCompany'])->name('companies.store');
    Route::get('/vessels/{id}', [VesselController::class, 'show'])->name('vessels.show');
    Route::post('/vessels/{ship}/photo', [VesselController::class, 'updatePhoto'])->name('vessels.photo.update');
    Route::delete('/vessels/{ship}/photo', [VesselController::class, 'deletePhoto'])->name('vessels.photo.delete');
    Route::redirect('/master/ships', '/master/vessels')->name('master.ships.index');

    // Kebutuhan (Logistik Armada)
    Route::get('/needs', [NeedController::class, 'index'])->name('needs.index');
    Route::post('/needs', [NeedController::class, 'store'])->name('needs.store');
    Route::patch('/needs/{id}/status', [NeedController::class, 'updateStatus'])->name('needs.update-status');
    Route::patch('/needs/{id}/items/status', [NeedController::class, 'updateItemStatuses'])->name('needs.items.update-status');

    // Requests / Pengajuan Kebutuhan (Form Wizard 3-Langkah Lapangan & Admin Actions)
    Route::get('/requests', [RequestController::class, 'index'])->name('requests.index');
    Route::get('/requests/create', [RequestController::class, 'create'])->name('requests.create');
    Route::get('/requests/{id}/detail', [RequestController::class, 'show'])->name('requests.detail')->where('id', '.*');
    Route::get('/requests/{id}', [RequestController::class, 'show'])->name('requests.show');
    Route::post('/requests', [RequestController::class, 'store'])->name('requests.store');
    Route::post('/requests/wizard', [RequestController::class, 'storeWizard'])->name('requests.store-wizard');
    Route::post('/requests/multi', [RequestController::class, 'storeMulti'])->name('requests.store-multi');
    Route::post('/requests/company-expense', [RequestController::class, 'storeCompanyExpense'])->name('requests.company-expense.store');
    Route::post('/requests/batch-forward-director', [RequestController::class, 'batchForwardDirector'])->name('requests.batch-forward-director');
    Route::post('/requests/{id}/forward-director', [RequestController::class, 'forwardToDirector'])->name('requests.forward-director');
    Route::post('/requests/{requestId}/items/{itemId}/revision', [RequestController::class, 'requestItemRevision'])->name('requests.items.revision');
    Route::post('/requests/{requestId}/items/{itemId}/update-price', [RequestController::class, 'updateItemPrice'])->name('requests.items.update-price');
    Route::delete('/requests/{requestId}/items/{itemId}', [RequestController::class, 'destroyItem'])->name('requests.items.destroy');
    Route::post('/requests/items/batch-update-prices', [RequestController::class, 'batchUpdateItemPrices'])->name('requests.items.batch-update-prices');
    Route::post('/requests/items/batch-complete', [RequestController::class, 'batchCompleteItems'])->name('requests.items.batch-complete');
    Route::post('/requests/{id}/create-clearance-in-invoice', [RequestController::class, 'createClearanceInInvoice'])->name('requests.clearance-in-invoice');
    Route::post('/requests/{id}/split-invoices', [RequestController::class, 'splitInvoices'])->name('requests.split-invoices');
    Route::post('/requests/{id}/items', [RequestController::class, 'addItem'])->name('requests.items.store');
    Route::post('/requests/{id}/taktis-supplement', [RequestController::class, 'storeTaktisSupplement'])->name('requests.taktis-supplement');
    Route::post('/requests/{id}/complete-spk', [RequestController::class, 'completeSpk'])->name('requests.complete-spk')->where('id', '.*');
    Route::post('/requests/{id}/reopen-spk', [RequestController::class, 'reopenSpk'])->name('requests.reopen-spk')->where('id', '.*');
    Route::post('/requests/{id}/nota-rampung-kurang-bayar', [RequestController::class, 'storeNotaRampungKurangBayar'])->name('requests.nota-rampung-kurang-bayar')->where('id', '.*');
    Route::get('/request-items/{requestItem}/attachment', [RequestController::class, 'downloadItemAttachment'])->name('request-items.attachment');
    Route::post('/request-items/{requestItem}/supplier-invoice', [RequestItemSupplierInvoiceController::class, 'store'])->name('request-items.supplier-invoice.store');
    Route::get('/request-items/{requestItem}/supplier-invoice', [RequestItemSupplierInvoiceController::class, 'show'])->name('request-items.supplier-invoice.show');

    // Approval Direktur & Otorisasi Dana Kopra
    Route::get('/approvals', [ApprovalController::class, 'index'])->name('approvals.index');
    Route::get('/approvals/{id}/detail', [ApprovalController::class, 'show'])->name('approvals.detail')->where('id', '.*');
    Route::post('/approvals/requests/batch-item-decision', [ApprovalController::class, 'batchItemDecision'])->name('approvals.requests.batch-item-decision');
    Route::post('/approvals/requests/{id}/approve', [ApprovalController::class, 'approveRequest'])->name('approvals.requests.approve');
    Route::post('/approvals/requests/{id}/reject', [ApprovalController::class, 'rejectRequest'])->name('approvals.requests.reject');
    Route::post('/approvals/requests/{id}/item-decision', [ApprovalController::class, 'itemDecision'])->name('approvals.requests.item-decision');
    Route::post('/approvals/items/{id}', [ApprovalController::class, 'singleItemDecision'])->name('approvals.items.decision');
    Route::post('/approvals/payments/{id}/verify', [ApprovalController::class, 'verifyPayment'])->name('approvals.payments.verify');
    Route::post('/approvals/company-expenses/{expenseRequest}/decision', [ApprovalController::class, 'decideCompanyExpense'])->name('approvals.company-expenses.decision');

    // Operasional & Laporan Lapangan Pak Prima
    Route::get('/operations', [OperationController::class, 'index'])->name('operations.index');
    Route::post('/operations/activities', [OperationController::class, 'storeActivity'])->name('operations.activities.store');
    Route::delete('/operations/activities/{activity}', [OperationController::class, 'destroyActivity'])->name('operations.activities.destroy');
    Route::post('/operations/daily-reports', [OperationController::class, 'storeDailyReport'])->name('operations.daily-reports.store');
    Route::patch('/operations/port-calls/{id}/status', [OperationController::class, 'updateStatus'])->name('operations.port-calls.status');

    // Pengeluaran / Disbursement
    Route::get('/expenses', [ExpenseController::class, 'index'])->name('expenses.index');
    Route::post('/expenses', [ExpenseController::class, 'store'])->name('expenses.store');
    Route::post('/expenses/company-requests', [ExpenseController::class, 'storeCompanyExpense'])->name('expenses.company.store');
    Route::post('/expenses/company-requests/{expenseRequest}/decision', [ExpenseController::class, 'decideCompanyExpense'])->name('expenses.company.decision');
    Route::post('/expenses/company-requests/{expenseRequest}/realize', [ExpenseController::class, 'realizeCompanyExpense'])->name('expenses.company.realize');
    Route::get('/expenses/company-requests/{expenseRequest}/documents/{type}', [ExpenseController::class, 'downloadCompanyExpenseDocument'])->name('expenses.company.documents');

    // Pengajuan dana operasional, approval Direktur, pencatatan proses eksternal Kopra, pencairan, dan realisasi.
    Route::get('/funding', [FundingWorkflowController::class, 'index'])->name('funding.index');
    Route::post('/funding/requests', [FundingWorkflowController::class, 'store'])->name('funding.requests.store');
    Route::post('/funding/batches', [FundingWorkflowController::class, 'storeBatch'])->name('funding.batches.store');
    Route::post('/funding/expense-requests/{expenseRequest}/admin-review', [FundingWorkflowController::class, 'adminReview'])->name('funding.admin-review');
    Route::post('/funding/expense-requests/{expenseRequest}/director-review', [FundingWorkflowController::class, 'directorReview'])->name('funding.director-review');
    Route::post('/funding/requests/{fundingRequest}/transition', [FundingWorkflowController::class, 'updateFunding'])->name('funding.transition');
    Route::post('/funding/payments/{payment}/transition', [FundingWorkflowController::class, 'updatePayment'])->name('funding.payments.transition');
    Route::get('/funding/documents/{type}/{id}', [FundingWorkflowController::class, 'download'])->name('funding.documents.download');

    // Invoice vendor dibuat dari item pengajuan, diverifikasi, lalu dibayar melalui menu Pengeluaran.
    Route::get('/vendor-invoices', [VendorInvoiceController::class, 'index'])->name('vendor-invoices.index');
    Route::get('/vendor-invoices/create', [VendorInvoiceController::class, 'create'])->name('vendor-invoices.create');
    Route::post('/vendor-invoices', [VendorInvoiceController::class, 'store'])->name('vendor-invoices.store');
    Route::post('/vendor-invoices/{costDocument}/verify', [VendorInvoiceController::class, 'verify'])->name('vendor-invoices.verify');
    Route::get('/vendor-invoices/{costDocument}/document', [VendorInvoiceController::class, 'download'])->name('vendor-invoices.document');

    // Nota Rampung per Kunjungan/Job.
    Route::get('/completion-notes', [CompletionNoteController::class, 'index'])->name('completion-notes.index');
    Route::get('/completion-notes/create', [CompletionNoteController::class, 'create'])->name('completion-notes.create');
    Route::post('/completion-notes', [CompletionNoteController::class, 'store'])->name('completion-notes.store');
    Route::get('/completion-notes/{completionNote}/document', [CompletionNoteController::class, 'download'])->name('completion-notes.document');

    // Invoice & Tagihan (Dual Invoices: Keagenan & Reimburse)
    Route::get('/invoices', [InvoiceController::class, 'index'])->name('invoices.index');
    Route::get('/invoices/create', [InvoiceController::class, 'create'])->name('invoices.create');
    Route::post('/invoices', [InvoiceController::class, 'store'])->name('invoices.store');
    Route::get('/invoices/{invoice}/edit', [InvoiceController::class, 'edit'])->name('invoices.edit');
    Route::patch('/invoices/{invoice}', [InvoiceController::class, 'update'])->name('invoices.update');
    Route::post('/invoices/{id}/release', [InvoiceController::class, 'release'])->name('invoices.release');
    Route::post('/invoices/{id}/mark-sent', [InvoiceController::class, 'markSent'])->name('invoices.mark-sent');
    Route::get('/invoices/{invoice}/generated-document', [InvoiceController::class, 'generatedDocument'])->name('invoices.documents.generated');
    Route::get('/invoices/{invoice}/documents/{type}', [InvoiceController::class, 'download'])->name('invoices.documents.download');

    // Piutang Klien & Aging
    Route::get('/receivables', [ReceivableController::class, 'index'])->name('receivables.index');
    Route::post('/receivables/receipts', [ReceivableController::class, 'storeReceipt'])->name('receivables.receipts.store');
    Route::get('/receivables/receipts/{clientReceipt}/document', [ReceivableController::class, 'downloadReceipt'])->name('receivables.receipts.document');

    // Laporan Rekonsiliasi & Operasional
    Route::get('/reports', [ReportController::class, 'index'])->name('reports.index');
    Route::get('/reports/margin', [ReportController::class, 'index'])
        ->defaults('report', 'ringkasan_margin')
        ->name('reports.margin');
    Route::get('/reports/invoices', [ReportController::class, 'index'])
        ->defaults('report', 'invoice')
        ->name('reports.invoices');
    Route::get('/reports/receivables', [ReportController::class, 'index'])
        ->defaults('report', 'piutang')
        ->name('reports.receivables');
    Route::get('/reports/expenses', [ReportController::class, 'index'])
        ->defaults('report', 'pengeluaran')
        ->name('reports.expenses');
    Route::get('/reports/vessel-daily-expenses', [ReportController::class, 'index'])
        ->defaults('report', 'pengeluaran_kapal')
        ->name('reports.vessel-daily-expenses');
    Route::get('/summary-vessel', [VesselSummaryController::class, 'index'])
        ->name('summary-vessel.index');
    Route::get('/reports/summary-vessel', [VesselSummaryController::class, 'index'])
        ->name('reports.summary-vessel');
    Route::get('/summary-vessel/export', [VesselSummaryController::class, 'export'])
        ->name('summary-vessel.export');
    Route::get('/reports/activities', [ReportController::class, 'index'])
        ->defaults('report', 'aktivitas')
        ->name('reports.activities');
    Route::get('/reports/requests', [RequestReportController::class, 'index'])
        ->name('reports.requests');
    Route::get('/reports/requests/export', [RequestReportController::class, 'export'])
        ->name('reports.requests.export');
    Route::get('/reports/requests/{shipRequest}/document', [RequestReportController::class, 'document'])
        ->name('reports.requests.document');
    Route::get('/reports/profit-loss', [ReportController::class, 'index'])
        ->defaults('report', 'laba_rugi')
        ->name('reports.profit-loss');
    Route::get('/reports/cash-flow', [ReportController::class, 'index'])
        ->defaults('report', 'keuangan_kas')
        ->name('reports.cash-flow');
    Route::get('/reports/operations', [ReportController::class, 'index'])
        ->defaults('report', 'operasional')
        ->name('reports.operations');

    // Queued Reports Export (PDF & Excel)
    Route::post('/reports/exports', [ReportExportController::class, 'store'])->name('reports.exports.store');
    Route::get('/reports/exports/{reportExport}/status', [ReportExportController::class, 'status'])->name('reports.exports.status');
    Route::get('/reports/exports/{reportExport}/download/{filename?}', [ReportExportController::class, 'download'])->name('reports.exports.download');

    // Generic Data Export, Template Download, and Import for Modules
    Route::get('/import-export/{resource}/template', [DataImportExportController::class, 'template'])->name('import-export.template');
    Route::get('/import-export/{resource}/export', [DataImportExportController::class, 'export'])->name('import-export.export');
    Route::post('/import-export/{resource}/import', [DataImportExportController::class, 'import'])->name('import-export.import');

    // Master Data 1-8:
    // 1. Kapal (/master/vessels)
    Route::get('/master/vessels', [MasterVesselController::class, 'index'])->name('master.vessels.index');
    Route::post('/master/vessels', [MasterVesselController::class, 'store'])->name('master.vessels.store');
    Route::patch('/master/vessels/{ship}', [MasterVesselController::class, 'update'])->name('master.vessels.update');
    Route::delete('/master/vessels/{ship}', [MasterVesselController::class, 'destroy'])->name('master.vessels.destroy');

    // 2. Perusahaan (/master/companies)
    Route::get('/master/companies', [MasterCompanyController::class, 'index'])->name('master.companies.index');
    Route::post('/master/companies', [MasterCompanyController::class, 'store'])->name('master.companies.store');
    Route::put('/master/companies/{id}', [MasterCompanyController::class, 'update'])->name('master.companies.update');
    Route::delete('/master/companies/{id}', [MasterCompanyController::class, 'destroy'])->name('master.companies.destroy');

    // 3. Role (/master/roles - Owner, Direktur, Admin, Lapangan)
    Route::get('/master/roles', [MasterRoleController::class, 'index'])->name('master.roles.index');

    // 4. User (/master/users - Owner, Direktur, Bu Titik, Pak Prima)
    Route::get('/master/users', [MasterUserController::class, 'index'])->name('master.users.index');
    Route::post('/master/users', [MasterUserController::class, 'store'])->name('master.users.store');
    Route::put('/master/users/{id}', [MasterUserController::class, 'update'])->name('master.users.update');
    Route::delete('/master/users/{id}', [MasterUserController::class, 'destroy'])->name('master.users.destroy');

    // 5. Pelabuhan (/master/ports)
    Route::get('/master/ports', [MasterPortController::class, 'index'])->name('master.ports.index');
    Route::post('/master/ports', [MasterPortController::class, 'store'])->name('master.ports.store');
    Route::put('/master/ports/{id}', [MasterPortController::class, 'update'])->name('master.ports.update');
    Route::delete('/master/ports/{id}', [MasterPortController::class, 'destroy'])->name('master.ports.destroy');

    // 6. Vendor (/master/vendors)
    Route::get('/master/vendors', [MasterVendorController::class, 'index'])->name('master.vendors.index');
    Route::post('/master/vendors', [MasterVendorController::class, 'store'])->name('master.vendors.store');
    Route::put('/master/vendors/{id}', [MasterVendorController::class, 'update'])->name('master.vendors.update');
    Route::delete('/master/vendors/{id}', [MasterVendorController::class, 'destroy'])->name('master.vendors.destroy');

    // 7. Type Layanan (Sandar / Labuh via tautan khusus)
    Route::get('/master/service-types', [ServiceTypeController::class, 'index'])->name('master.service-types.index');
    Route::post('/master/service-types', [ServiceTypeController::class, 'store'])->name('master.service-types.store');
    Route::put('/master/service-types/{id}', [ServiceTypeController::class, 'update'])->name('master.service-types.update');
    Route::delete('/master/service-types/{id}', [ServiceTypeController::class, 'destroy'])->name('master.service-types.destroy');

    // 8. Produk (/master/products - HPP, Harga Sandar/Labuh, Vendor info, Jasa vs Non-Jasa)
    Route::get('/master/products', [MasterProductController::class, 'index'])->name('master.products.index');
    Route::post('/master/products', [MasterProductController::class, 'store'])->name('master.products.store');
    Route::put('/master/products/{id}', [MasterProductController::class, 'update'])->name('master.products.update');
    Route::delete('/master/products/{id}', [MasterProductController::class, 'destroy'])->name('master.products.destroy');
    Route::get('/master/products/lookup', [MasterProductController::class, 'lookupPrice'])->name('master.products.lookup');
    Route::get('/api/products/lookup-price', [MasterProductController::class, 'lookupPrice'])->name('api.products.lookup-price');

    // Pengaturan identitas, rekening, dan penanda tangan dokumen invoice klien.
    Route::get('/master/invoice-settings', [InvoiceDocumentSettingController::class, 'index'])->name('master.invoice-settings.index');
    Route::patch('/master/invoice-settings', [InvoiceDocumentSettingController::class, 'update'])->name('master.invoice-settings.update');

    // Profile
    Route::get('/profile', [ProfileController::class, 'edit'])->name('profile.edit');
    Route::patch('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::delete('/profile', [ProfileController::class, 'destroy'])->name('profile.destroy');

    // SJA Corporate Maritime Component Library Showcase
    Route::get('/components', fn () => Inertia::render('DesignSystem/Showcase'))->name('components.showcase');
});

require __DIR__.'/auth.php';

Route::redirect('/', 'dashboard');
