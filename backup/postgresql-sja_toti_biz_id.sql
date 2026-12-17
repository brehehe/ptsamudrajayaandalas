--
-- PostgreSQL database dump
--

\restrict a0bwkcSvzFEr73yABPgjkYRqBpWxz2Gr2JIShQb29tLczDdUAeQhA5zZDtn4ER0

-- Dumped from database version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: activity_log; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.activity_log (
    id bigint NOT NULL,
    log_name character varying(255),
    description text NOT NULL,
    subject_type character varying(255),
    subject_id character varying(255),
    causer_type character varying(255),
    causer_id bigint,
    properties json,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    event character varying(255),
    batch_uuid uuid
);


ALTER TABLE public.activity_log OWNER TO idtotech;

--
-- Name: activity_log_id_seq; Type: SEQUENCE; Schema: public; Owner: idtotech
--

CREATE SEQUENCE public.activity_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.activity_log_id_seq OWNER TO idtotech;

--
-- Name: activity_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: idtotech
--

ALTER SEQUENCE public.activity_log_id_seq OWNED BY public.activity_log.id;


--
-- Name: cache; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration bigint NOT NULL
);


ALTER TABLE public.cache OWNER TO idtotech;

--
-- Name: cache_locks; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration bigint NOT NULL
);


ALTER TABLE public.cache_locks OWNER TO idtotech;

--
-- Name: client_receipt_allocations; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.client_receipt_allocations (
    id uuid NOT NULL,
    client_receipt_id uuid NOT NULL,
    invoice_id uuid NOT NULL,
    amount numeric(15,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.client_receipt_allocations OWNER TO idtotech;

--
-- Name: client_receipts; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.client_receipts (
    id uuid NOT NULL,
    company_id uuid,
    received_date date,
    amount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    currency character varying(3) DEFAULT 'IDR'::character varying NOT NULL,
    destination_account character varying(255),
    bank_reference character varying(255) NOT NULL,
    proof_path character varying(255),
    status character varying(255) DEFAULT 'confirmed'::character varying NOT NULL,
    recorded_by bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.client_receipts OWNER TO idtotech;

--
-- Name: completion_notes; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.completion_notes (
    id uuid NOT NULL,
    port_call_id uuid NOT NULL,
    document_number character varying(255) NOT NULL,
    departed_at timestamp(0) without time zone NOT NULL,
    issued_at date NOT NULL,
    downloaded_at date,
    uploaded_at timestamp(0) without time zone NOT NULL,
    due_at timestamp(0) without time zone,
    document_path character varying(255) NOT NULL,
    actual_amount numeric(15,2) NOT NULL,
    status character varying(255) DEFAULT 'uploaded'::character varying NOT NULL,
    notes text,
    uploaded_by bigint NOT NULL,
    verified_by bigint,
    verified_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.completion_notes OWNER TO idtotech;

--
-- Name: cost_document_items; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.cost_document_items (
    id uuid NOT NULL,
    cost_document_id uuid NOT NULL,
    request_item_id uuid,
    description character varying(255) NOT NULL,
    quantity numeric(12,2) DEFAULT '1'::numeric NOT NULL,
    unit character varying(255) DEFAULT 'Paket'::character varying NOT NULL,
    amount numeric(15,2) NOT NULL,
    billable boolean DEFAULT true NOT NULL,
    billing_classification character varying(255) DEFAULT 'reimburse'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.cost_document_items OWNER TO idtotech;

--
-- Name: cost_documents; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.cost_documents (
    id uuid NOT NULL,
    port_call_id uuid,
    vendor_id uuid,
    document_type character varying(255) NOT NULL,
    document_number character varying(255),
    issuer_name character varying(255) NOT NULL,
    document_date date NOT NULL,
    received_date date NOT NULL,
    currency character varying(3) DEFAULT 'IDR'::character varying NOT NULL,
    estimated_total numeric(15,2),
    verified_total numeric(15,2) NOT NULL,
    status character varying(255) DEFAULT 'received'::character varying NOT NULL,
    document_path character varying(255),
    recorded_by bigint NOT NULL,
    verified_by bigint,
    verified_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    due_date date,
    tax_amount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    payment_status character varying(255) DEFAULT 'unpaid'::character varying NOT NULL,
    paid_amount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    paid_at timestamp(0) without time zone
);


ALTER TABLE public.cost_documents OWNER TO idtotech;

--
-- Name: cost_reconciliations; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.cost_reconciliations (
    id uuid NOT NULL,
    port_call_id uuid NOT NULL,
    completion_note_id uuid NOT NULL,
    initial_total numeric(15,2) NOT NULL,
    actual_total numeric(15,2) NOT NULL,
    variance numeric(15,2) NOT NULL,
    adjustment numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    status character varying(255) DEFAULT 'completed'::character varying NOT NULL,
    notes text,
    reconciled_by bigint NOT NULL,
    reconciled_at timestamp(0) without time zone NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.cost_reconciliations OWNER TO idtotech;

--
-- Name: daily_reports; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.daily_reports (
    id uuid NOT NULL,
    port_call_id uuid,
    officer_id bigint,
    report_date date,
    status character varying(255) DEFAULT 'submitted'::character varying NOT NULL,
    no_activity boolean DEFAULT false NOT NULL,
    summary text NOT NULL,
    submitted_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.daily_reports OWNER TO idtotech;

--
-- Name: expense_request_items; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.expense_request_items (
    id uuid NOT NULL,
    expense_request_id uuid NOT NULL,
    cost_document_item_id uuid,
    request_item_id uuid,
    description character varying(255) NOT NULL,
    amount numeric(15,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.expense_request_items OWNER TO idtotech;

--
-- Name: expense_requests; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.expense_requests (
    id uuid NOT NULL,
    request_number character varying(255) NOT NULL,
    port_call_id uuid,
    version integer DEFAULT 1 NOT NULL,
    status character varying(255) DEFAULT 'draft'::character varying NOT NULL,
    currency character varying(3) DEFAULT 'IDR'::character varying NOT NULL,
    total numeric(15,2) NOT NULL,
    notes text,
    created_by bigint NOT NULL,
    reviewed_by bigint,
    submitted_at timestamp(0) without time zone,
    reviewed_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    scope character varying(255) DEFAULT 'vessel'::character varying NOT NULL,
    category character varying(255),
    supporting_document_path character varying(255),
    realized_amount numeric(15,2),
    realized_date date,
    payment_reference character varying(255),
    payment_proof_path character varying(255),
    realized_by bigint,
    realized_at timestamp(0) without time zone
);


ALTER TABLE public.expense_requests OWNER TO idtotech;

--
-- Name: failed_jobs; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection character varying(255) NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.failed_jobs OWNER TO idtotech;

--
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: idtotech
--

CREATE SEQUENCE public.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.failed_jobs_id_seq OWNER TO idtotech;

--
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: idtotech
--

ALTER SEQUENCE public.failed_jobs_id_seq OWNED BY public.failed_jobs.id;


--
-- Name: funding_receipts; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.funding_receipts (
    id uuid NOT NULL,
    funding_request_id uuid NOT NULL,
    received_date date NOT NULL,
    amount numeric(15,2) NOT NULL,
    destination_account character varying(255) NOT NULL,
    reference_number character varying(255) NOT NULL,
    proof_path character varying(255) NOT NULL,
    recorded_by bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.funding_receipts OWNER TO idtotech;

--
-- Name: funding_requests; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.funding_requests (
    id uuid NOT NULL,
    expense_request_id uuid NOT NULL,
    kopra_reference character varying(255),
    submitted_date date,
    requested_amount numeric(15,2) NOT NULL,
    approved_amount numeric(15,2),
    status character varying(255) DEFAULT 'approved_director'::character varying NOT NULL,
    document_path character varying(255),
    created_by bigint NOT NULL,
    authorized_by bigint,
    authorized_at timestamp(0) without time zone,
    kopra_submitted_at timestamp(0) without time zone,
    kopra_approved_at timestamp(0) without time zone,
    disbursed_at timestamp(0) without time zone,
    destination_account character varying(255),
    decision_notes text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.funding_requests OWNER TO idtotech;

--
-- Name: invoice_document_settings; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.invoice_document_settings (
    id uuid NOT NULL,
    setting_key character varying(64) NOT NULL,
    company_name character varying(255) NOT NULL,
    business_label character varying(255) NOT NULL,
    office_address text NOT NULL,
    phone character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    city character varying(100) NOT NULL,
    bank_account_name character varying(255) NOT NULL,
    bank_account_number character varying(100) NOT NULL,
    bank_name character varying(255) NOT NULL,
    signatory_title character varying(100) NOT NULL,
    updated_by bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.invoice_document_settings OWNER TO idtotech;

--
-- Name: invoice_item_sources; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.invoice_item_sources (
    id uuid NOT NULL,
    invoice_item_id uuid NOT NULL,
    request_item_id uuid NOT NULL,
    allocated_quantity numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    source_cost numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.invoice_item_sources OWNER TO idtotech;

--
-- Name: invoice_items; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.invoice_items (
    id uuid NOT NULL,
    invoice_id uuid NOT NULL,
    request_item_id uuid,
    description text NOT NULL,
    vendor_name character varying(255),
    quantity numeric(12,2) NOT NULL,
    unit character varying(255) DEFAULT 'Paket'::character varying NOT NULL,
    unit_price numeric(15,2) NOT NULL,
    subtotal numeric(15,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    sort_order integer DEFAULT 0 NOT NULL,
    is_custom boolean DEFAULT false NOT NULL,
    section_title character varying(255)
);


ALTER TABLE public.invoice_items OWNER TO idtotech;

--
-- Name: invoices; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.invoices (
    id uuid NOT NULL,
    invoice_number character varying(255) NOT NULL,
    port_call_id uuid,
    company_id uuid,
    request_id uuid,
    invoice_type character varying(255) DEFAULT 'agency'::character varying NOT NULL,
    invoice_date date,
    due_date date,
    subtotal numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    addon_total numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    discount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    tax numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    grand_total numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    paid_amount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    outstanding_amount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    currency character varying(3) DEFAULT 'IDR'::character varying NOT NULL,
    status character varying(255) DEFAULT 'draft'::character varying NOT NULL,
    delivery_status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    signed_document_path character varying(255),
    version integer DEFAULT 1 NOT NULL,
    notes text,
    released_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    printed_at timestamp(0) without time zone,
    signed_at timestamp(0) without time zone,
    sent_at timestamp(0) without time zone,
    paid_at timestamp(0) without time zone,
    delivery_proof_path character varying(255),
    document_source character varying(255),
    supporting_document_path character varying(255),
    subject character varying(255),
    origin_port_name character varying(255),
    destination_port_name character varying(255)
);


ALTER TABLE public.invoices OWNER TO idtotech;

--
-- Name: job_batches; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer
);


ALTER TABLE public.job_batches OWNER TO idtotech;

--
-- Name: jobs; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);


ALTER TABLE public.jobs OWNER TO idtotech;

--
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: idtotech
--

CREATE SEQUENCE public.jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.jobs_id_seq OWNER TO idtotech;

--
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: idtotech
--

ALTER SEQUENCE public.jobs_id_seq OWNED BY public.jobs.id;


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


ALTER TABLE public.migrations OWNER TO idtotech;

--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: idtotech
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.migrations_id_seq OWNER TO idtotech;

--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: idtotech
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: model_has_permissions; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.model_has_permissions (
    permission_id bigint NOT NULL,
    model_type character varying(255) NOT NULL,
    model_id bigint NOT NULL
);


ALTER TABLE public.model_has_permissions OWNER TO idtotech;

--
-- Name: model_has_roles; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.model_has_roles (
    role_id bigint NOT NULL,
    model_type character varying(255) NOT NULL,
    model_id bigint NOT NULL
);


ALTER TABLE public.model_has_roles OWNER TO idtotech;

--
-- Name: notifications; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.notifications (
    id uuid NOT NULL,
    type character varying(255) NOT NULL,
    notifiable_type character varying(255) NOT NULL,
    notifiable_id bigint NOT NULL,
    data text NOT NULL,
    read_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.notifications OWNER TO idtotech;

--
-- Name: operational_activities; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.operational_activities (
    id uuid NOT NULL,
    activity_date date NOT NULL,
    activity_time character varying(10),
    location_name character varying(255) NOT NULL,
    latitude numeric(10,7),
    longitude numeric(10,7),
    is_vessel_related boolean DEFAULT true NOT NULL,
    ship_id uuid,
    port_call_id uuid,
    request_id uuid,
    category character varying(255) DEFAULT 'Kegiatan Kapal'::character varying NOT NULL,
    title character varying(255) NOT NULL,
    detail text NOT NULL,
    photos json,
    created_by bigint,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    vessel_position character varying(255),
    cargo_activity character varying(255),
    cargo_quantity numeric(15,2),
    cargo_unit character varying(255),
    progress_percent smallint,
    constraints text,
    next_plan text,
    custom_ship_name character varying(255)
);


ALTER TABLE public.operational_activities OWNER TO idtotech;

--
-- Name: outgoing_payment_allocations; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.outgoing_payment_allocations (
    id uuid NOT NULL,
    outgoing_payment_id uuid NOT NULL,
    cost_document_id uuid NOT NULL,
    amount numeric(15,2) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.outgoing_payment_allocations OWNER TO idtotech;

--
-- Name: outgoing_payments; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.outgoing_payments (
    id uuid NOT NULL,
    port_call_id uuid,
    payment_type character varying(255) NOT NULL,
    payment_date date,
    amount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    currency character varying(3) DEFAULT 'IDR'::character varying NOT NULL,
    recipient character varying(255) NOT NULL,
    reference_number character varying(255),
    proof_path character varying(255),
    verification_status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    recorded_by bigint,
    verified_by bigint,
    verified_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    funding_request_id uuid,
    beneficiary_user_id bigint,
    payment_destination character varying(255),
    notes text,
    actual_amount numeric(15,2),
    remaining_amount numeric(15,2),
    usage_proof_path character varying(255),
    realized_at timestamp(0) without time zone
);


ALTER TABLE public.outgoing_payments OWNER TO idtotech;

--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);


ALTER TABLE public.password_reset_tokens OWNER TO idtotech;

--
-- Name: permissions; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.permissions (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    guard_name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.permissions OWNER TO idtotech;

--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: idtotech
--

CREATE SEQUENCE public.permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.permissions_id_seq OWNER TO idtotech;

--
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: idtotech
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- Name: port_calls; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.port_calls (
    id uuid NOT NULL,
    job_number character varying(255),
    work_order_id uuid,
    ship_id uuid,
    port_id uuid,
    status character varying(255) DEFAULT 'scheduled'::character varying NOT NULL,
    eta_at date,
    etd_at date,
    arrived_at timestamp(0) without time zone,
    berthed_at timestamp(0) without time zone,
    departed_at timestamp(0) without time zone,
    financial_status character varying(255),
    arrival_payment_exception boolean DEFAULT false NOT NULL,
    arrival_payment_exception_note text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    completion_note_due_at timestamp(0) without time zone,
    reconciled_at timestamp(0) without time zone
);


ALTER TABLE public.port_calls OWNER TO idtotech;

--
-- Name: ports; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.ports (
    id uuid NOT NULL,
    code character varying(10) NOT NULL,
    name character varying(255) NOT NULL,
    city character varying(255) NOT NULL,
    country character varying(2) DEFAULT 'ID'::character varying NOT NULL,
    timezone character varying(255) DEFAULT 'Asia/Jakarta'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.ports OWNER TO idtotech;

--
-- Name: product_port_prices; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.product_port_prices (
    id uuid NOT NULL,
    product_id uuid NOT NULL,
    port_id uuid NOT NULL,
    service_type character varying(30) DEFAULT 'Sandar'::character varying NOT NULL,
    selling_price numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    hpp_price numeric(15,2),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.product_port_prices OWNER TO idtotech;

--
-- Name: products; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.products (
    id uuid NOT NULL,
    code character varying(30) NOT NULL,
    name character varying(255) NOT NULL,
    category character varying(50) DEFAULT 'Umum'::character varying NOT NULL,
    item_type character varying(30) DEFAULT 'non_jasa'::character varying NOT NULL,
    unit character varying(30) DEFAULT 'unit'::character varying NOT NULL,
    hpp_default numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    selling_price_default numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    vendor_id uuid,
    price_sandar numeric(15,2),
    price_labuh numeric(15,2),
    tax_rate numeric(5,2) DEFAULT '0'::numeric NOT NULL,
    image character varying(255),
    description text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.products OWNER TO idtotech;

--
-- Name: push_subscriptions; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.push_subscriptions (
    id uuid NOT NULL,
    user_id bigint NOT NULL,
    token character varying(1024) NOT NULL,
    platform character varying(32) DEFAULT 'web'::character varying NOT NULL,
    device_name character varying(120),
    user_agent character varying(1000),
    last_seen_at timestamp(0) without time zone NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.push_subscriptions OWNER TO idtotech;

--
-- Name: report_exports; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.report_exports (
    id uuid NOT NULL,
    user_id bigint,
    report_type character varying(255) NOT NULL,
    format character varying(255) NOT NULL,
    status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    filename character varying(255) NOT NULL,
    file_path character varying(255),
    error_message text,
    parameters json,
    job_number character varying(255),
    completed_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.report_exports OWNER TO idtotech;

--
-- Name: request_histories; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.request_histories (
    id uuid NOT NULL,
    request_id uuid NOT NULL,
    user_id bigint,
    actor_name character varying(255),
    actor_role character varying(255),
    action character varying(255) NOT NULL,
    title character varying(255) NOT NULL,
    notes text,
    submission_date date,
    action_date timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    items_snapshot json,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.request_histories OWNER TO idtotech;

--
-- Name: request_items; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.request_items (
    id uuid NOT NULL,
    request_id uuid NOT NULL,
    product_id uuid,
    service_id uuid,
    item_type character varying(255),
    item_name character varying(255) NOT NULL,
    unit character varying(255),
    quantity numeric(10,2) DEFAULT '1'::numeric NOT NULL,
    required_date date,
    required_time character varying(255),
    hpp_price numeric(15,2),
    selling_price numeric(15,2),
    status character varying(255) DEFAULT 'pending'::character varying NOT NULL,
    is_urgent boolean DEFAULT false NOT NULL,
    notes text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    vendor_id uuid,
    attachment_path character varying(255),
    director_status character varying(30) DEFAULT 'pending'::character varying NOT NULL,
    director_notes text,
    is_invoiced boolean DEFAULT false NOT NULL,
    supplier_invoice_number character varying(255),
    supplier_invoice_date date,
    supplier_invoice_received_date date,
    supplier_invoice_due_date date,
    supplier_invoice_path character varying(255),
    supplier_invoice_uploaded_by bigint,
    surplus_source_item_id uuid,
    surplus_amount numeric(15,2) DEFAULT '0'::numeric NOT NULL,
    original_hpp_price numeric(15,2)
);


ALTER TABLE public.request_items OWNER TO idtotech;

--
-- Name: requests; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.requests (
    id uuid NOT NULL,
    request_number character varying(255) NOT NULL,
    ship_id uuid,
    created_by bigint,
    status character varying(255) DEFAULT 'Menunggu Approval'::character varying NOT NULL,
    request_date date,
    notes text,
    completed_at timestamp(0) without time zone,
    cancelled_at timestamp(0) without time zone,
    port_call_id uuid,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    port_id uuid,
    service_type character varying(150),
    company_id uuid,
    forwarded_to_director_at timestamp(0) without time zone,
    director_reviewed_at timestamp(0) without time zone,
    requested_port_call_status character varying(255),
    operational_occurred_at timestamp(0) without time zone,
    batch_number character varying(50),
    admin_forward_notes text
);


ALTER TABLE public.requests OWNER TO idtotech;

--
-- Name: role_has_permissions; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.role_has_permissions (
    permission_id bigint NOT NULL,
    role_id bigint NOT NULL
);


ALTER TABLE public.role_has_permissions OWNER TO idtotech;

--
-- Name: roles; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    guard_name character varying(255) NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.roles OWNER TO idtotech;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: idtotech
--

CREATE SEQUENCE public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO idtotech;

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: idtotech
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: service_types; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.service_types (
    id uuid NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    is_default boolean DEFAULT false NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.service_types OWNER TO idtotech;

--
-- Name: sessions; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.sessions (
    id character varying(255) NOT NULL,
    user_id bigint,
    ip_address character varying(45),
    user_agent text,
    payload text NOT NULL,
    last_activity integer NOT NULL
);


ALTER TABLE public.sessions OWNER TO idtotech;

--
-- Name: ship_companies; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.ship_companies (
    id uuid NOT NULL,
    code character varying(255),
    name character varying(255) NOT NULL,
    address text,
    phone character varying(255),
    email character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.ship_companies OWNER TO idtotech;

--
-- Name: ships; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.ships (
    id uuid NOT NULL,
    ship_company_id uuid,
    imo_number character varying(255),
    name character varying(255) NOT NULL,
    call_sign character varying(255),
    flag character varying(255),
    ship_type character varying(255),
    gross_tonnage integer,
    status character varying(255) DEFAULT 'Akan Datang'::character varying NOT NULL,
    eta date,
    agent_name character varying(255),
    image character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    port_id uuid,
    length numeric(8,2),
    captain_name character varying(255),
    captain_phone character varying(255),
    arrival_notes text,
    created_by bigint
);


ALTER TABLE public.ships OWNER TO idtotech;

--
-- Name: COLUMN ships.length; Type: COMMENT; Schema: public; Owner: idtotech
--

COMMENT ON COLUMN public.ships.length IS 'Panjang kapal (LOA) dalam meter';


--
-- Name: COLUMN ships.captain_name; Type: COMMENT; Schema: public; Owner: idtotech
--

COMMENT ON COLUMN public.ships.captain_name IS 'Nama Nahkoda';


--
-- Name: COLUMN ships.captain_phone; Type: COMMENT; Schema: public; Owner: idtotech
--

COMMENT ON COLUMN public.ships.captain_phone IS 'Nomor Telepon Nahkoda';


--
-- Name: users; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    email_verified_at timestamp(0) without time zone,
    password character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    employee_id character varying(255),
    phone character varying(255),
    job_title character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    deleted_at timestamp(0) without time zone,
    account_status character varying(255) DEFAULT 'active'::character varying NOT NULL,
    invitation_sent_at timestamp(0) without time zone,
    activated_at timestamp(0) without time zone,
    last_login_at timestamp(0) without time zone
);


ALTER TABLE public.users OWNER TO idtotech;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: idtotech
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO idtotech;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: idtotech
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: vendors; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.vendors (
    id uuid NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255),
    phone character varying(255),
    address text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone
);


ALTER TABLE public.vendors OWNER TO idtotech;

--
-- Name: work_order_items; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.work_order_items (
    id uuid NOT NULL,
    work_order_id uuid NOT NULL,
    service_id uuid,
    name character varying(255) NOT NULL,
    description text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


ALTER TABLE public.work_order_items OWNER TO idtotech;

--
-- Name: work_orders; Type: TABLE; Schema: public; Owner: idtotech
--

CREATE TABLE public.work_orders (
    id uuid NOT NULL,
    system_number character varying(255) NOT NULL,
    client_number character varying(255),
    company_id uuid,
    document_date date,
    received_at timestamp(0) without time zone,
    source character varying(255) DEFAULT 'email'::character varying NOT NULL,
    status character varying(255) DEFAULT 'accepted'::character varying NOT NULL,
    revision_reason text,
    document_path character varying(255),
    client_pic_name character varying(255),
    client_pic_contact character varying(255),
    created_by bigint,
    assigned_to bigint,
    reviewed_by bigint,
    submitted_at timestamp(0) without time zone,
    reviewed_at timestamp(0) without time zone,
    planned_ship_id uuid,
    planned_port_id uuid,
    planned_eta_at date,
    planned_etd_at date,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    deleted_at timestamp(0) without time zone,
    operational_completed_at timestamp(0) without time zone,
    closed_at timestamp(0) without time zone
);


ALTER TABLE public.work_orders OWNER TO idtotech;

--
-- Name: activity_log id; Type: DEFAULT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.activity_log ALTER COLUMN id SET DEFAULT nextval('public.activity_log_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- Name: jobs id; Type: DEFAULT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.jobs ALTER COLUMN id SET DEFAULT nextval('public.jobs_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: activity_log; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.activity_log (id, log_name, description, subject_type, subject_id, causer_type, causer_id, properties, created_at, updated_at, event, batch_uuid) FROM stdin;
1	work-order	SPK dan kunjungan kapal dibuat	App\\Models\\WorkOrder	01a1eca4-e482-7245-b871-6a00d3a739b3	App\\Models\\User	3	{"status":"active","assigned_to":"4"}	2026-11-18 10:13:11	2026-11-18 10:13:11	\N	\N
2	clearance	Pengajuan Clearance In dibuat	App\\Models\\PortCall	01a1eca4-e494-73fd-830a-a898f8d36815	App\\Models\\User	3	{"from":"scheduled","requested_to":"anchored","occurred_at":"2026-11-18T00:00:00+07:00","request_id":"01a1eca5-239a-7105-b405-1e692884513a"}	2026-11-18 10:13:27	2026-11-18 10:13:27	\N	\N
3	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a1eca5-239e-71c5-85a6-d0da4c6b5a54	App\\Models\\User	3	{"request_id":"01a1eca5-239a-7105-b405-1e692884513a","vendor_id":"01a1e226-1017-7135-9f03-d74bfaed3932","document_number":"PK3313000007 \\/ PKK.DN.IDGRE.2611.000440","gross_hpp":1241977,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1241977}	2026-11-18 10:32:23	2026-11-18 10:32:23	\N	\N
4	request	Membuat pengajuan tambahan taktis (PGJ-2026-0015) sebesar Rp 1.000.000	App\\Models\\ShipRequest	01a1ecb7-705b-70d1-abbc-ae1c7a12c76d	App\\Models\\User	3	{"parent_request_id":"01a1eca5-239a-7105-b405-1e692884513a","parent_request_number":"REQ-CIN-26-0001","amount":1000000,"surplus_source_item_id":null,"surplus_amount":null,"actualization_notes":"Pandu naik + pkk + spog"}	2026-11-18 10:33:27	2026-11-18 10:33:27	\N	\N
5	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a1eca5-239a-7105-b405-1e692884513a	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-11-18 10:34:20	2026-11-18 10:34:20	\N	\N
6	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a1ecb7-7069-7283-afc3-c6e61847e7a7	App\\Models\\User	2	{"request_id":"01a1ecb7-705b-70d1-abbc-ae1c7a12c76d","decision":"approved","hpp_price":1000000,"notes":null}	2026-11-18 10:47:07	2026-11-18 10:47:07	\N	\N
7	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a1ecc3-f30f-72aa-b419-c80ae9d7c283	App\\Models\\User	2	{"request_item_id":"01a1eca5-239e-71c5-85a6-d0da4c6b5a54","request_id":"01a1eca5-239a-7105-b405-1e692884513a","total":1241977,"source":"director_approval"}	2026-11-18 10:47:07	2026-11-18 10:47:07	\N	\N
8	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a1eca5-239e-71c5-85a6-d0da4c6b5a54	App\\Models\\User	2	{"request_id":"01a1eca5-239a-7105-b405-1e692884513a","decision":"approved","hpp_price":1241977,"notes":null}	2026-11-18 10:47:07	2026-11-18 10:47:07	\N	\N
9	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0016 (1 kapal)	\N	\N	App\\Models\\User	3	[]	2026-11-19 09:24:42	2026-11-19 09:24:42	\N	\N
10	request-item-pricing	Admin memperbarui harga Perahu	App\\Models\\RequestItem	01a1f19e-dd9f-7322-899e-9705ea8f4563	App\\Models\\User	3	{"request_id":"01a1f19e-dd9c-73be-b373-50f4462328a9","action":"price_updated","old":{"hpp_price":100000},"new":{"hpp_price":100000}}	2026-11-19 11:16:03	2026-11-19 11:16:03	\N	\N
11	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a1f19e-dd9f-7322-899e-9705ea8f4563	App\\Models\\User	3	{"request_id":"01a1f19e-dd9c-73be-b373-50f4462328a9","vendor_id":null,"document_number":"001","gross_hpp":100000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":100000}	2026-11-19 11:17:02	2026-11-19 11:17:02	\N	\N
12	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a1f19e-dd9c-73be-b373-50f4462328a9	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-11-19 11:17:10	2026-11-19 11:17:10	\N	\N
13	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a1f206-a826-7186-afb5-5e581094e39c	App\\Models\\User	2	{"request_item_id":"01a1f19e-dd9f-7322-899e-9705ea8f4563","request_id":"01a1f19e-dd9c-73be-b373-50f4462328a9","total":100000,"source":"director_approval"}	2026-11-19 11:18:04	2026-11-19 11:18:04	\N	\N
14	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a1f19e-dd9f-7322-899e-9705ea8f4563	App\\Models\\User	2	{"request_id":"01a1f19e-dd9c-73be-b373-50f4462328a9","decision":"approved","hpp_price":100000,"notes":null}	2026-11-19 11:18:04	2026-11-19 11:18:04	\N	\N
15	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0017 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-11-23 09:59:56	2026-11-23 09:59:56	\N	\N
16	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a20658-89f5-72c3-a27e-e7bc7116879c	App\\Models\\User	3	{"request_id":"01a20658-89f0-7004-97d4-ae0da811d3da","vendor_id":null,"document_number":"080\\/SJA\\/BO\\/XI\\/26","gross_hpp":1500000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1500000}	2026-11-23 10:43:28	2026-11-23 10:43:28	\N	\N
17	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a20658-89f0-7004-97d4-ae0da811d3da	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-11-23 10:43:35	2026-11-23 10:43:35	\N	\N
18	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a206bf-5980-71e3-8ef8-d1231b429119	App\\Models\\User	2	{"request_item_id":"01a20658-89f5-72c3-a27e-e7bc7116879c","request_id":"01a20658-89f0-7004-97d4-ae0da811d3da","total":1500000,"source":"director_approval"}	2026-11-23 11:52:13	2026-11-23 11:52:13	\N	\N
19	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a20658-89f5-72c3-a27e-e7bc7116879c	App\\Models\\User	2	{"request_id":"01a20658-89f0-7004-97d4-ae0da811d3da","decision":"approved","hpp_price":1500000,"notes":null}	2026-11-23 11:52:13	2026-11-23 11:52:13	\N	\N
20	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0018 (1 kapal)	\N	\N	App\\Models\\User	3	[]	2026-11-24 10:37:24	2026-11-24 10:37:24	\N	\N
21	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a20ba1-36f6-7399-9183-3269b9c7e87d	App\\Models\\User	3	{"request_id":"01a20ba1-36f1-7120-a61a-43612c14ba7f","vendor_id":null,"document_number":"-","gross_hpp":200000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":200000}	2026-11-24 10:38:23	2026-11-24 10:38:23	\N	\N
22	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a20ba1-36f1-7120-a61a-43612c14ba7f	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-11-24 10:38:33	2026-11-24 10:38:33	\N	\N
23	work-order	SPK dan kunjungan kapal dibuat	App\\Models\\WorkOrder	01a210d1-dbf3-702a-ac04-88b7f486026a	App\\Models\\User	4	{"status":"active","assigned_to":"4"}	2026-11-25 10:48:38	2026-11-25 10:48:38	\N	\N
24	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0019 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-11-25 11:13:05	2026-11-25 11:13:05	\N	\N
25	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0020 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-11-25 11:14:36	2026-11-25 11:14:36	\N	\N
26	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0021 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-11-25 11:14:55	2026-11-25 11:14:55	\N	\N
27	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0022 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-11-25 11:20:37	2026-11-25 11:20:37	\N	\N
28	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0023 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-11-25 11:21:00	2026-11-25 11:21:00	\N	\N
29	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0024 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-11-25 11:21:22	2026-11-25 11:21:22	\N	\N
30	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a210ef-2306-72b0-bb0c-d553b15be627	App\\Models\\User	3	{"request_id":"01a210ef-2302-7052-a018-e8498cc09da1","vendor_id":null,"document_number":"-","gross_hpp":7500000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":7500000}	2026-11-25 11:23:20	2026-11-25 11:23:20	\N	\N
31	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a210ef-d1b1-72de-a354-50ab158332fa	App\\Models\\User	3	{"request_id":"01a210ef-d1ad-700b-b725-13ae295a13e2","vendor_id":null,"document_number":"-","gross_hpp":1800000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1800000}	2026-11-25 11:24:14	2026-11-25 11:24:14	\N	\N
32	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a210ef-7ba7-714e-9712-cc721b126677	App\\Models\\User	3	{"request_id":"01a210ef-7ba4-7132-8f8f-0211bf1f55e6","vendor_id":null,"document_number":"-","gross_hpp":1500000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1500000}	2026-11-25 11:24:57	2026-11-25 11:24:57	\N	\N
33	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a210ef-2302-7052-a018-e8498cc09da1	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-11-25 11:30:03	2026-11-25 11:30:03	\N	\N
34	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a210ef-7ba4-7132-8f8f-0211bf1f55e6	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-11-25 11:30:03	2026-11-25 11:30:03	\N	\N
35	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a210ef-d1ad-700b-b725-13ae295a13e2	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-11-25 11:30:03	2026-11-25 11:30:03	\N	\N
36	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a21710-6c98-72c7-b3ae-df055ba83ed5	App\\Models\\User	2	{"request_item_id":"01a210ef-d1b1-72de-a354-50ab158332fa","request_id":"01a210ef-d1ad-700b-b725-13ae295a13e2","total":1800000,"source":"director_approval"}	2026-11-26 15:54:42	2026-11-26 15:54:42	\N	\N
37	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a210ef-d1b1-72de-a354-50ab158332fa	App\\Models\\User	2	{"request_id":"01a210ef-d1ad-700b-b725-13ae295a13e2","decision":"approved","hpp_price":1800000,"notes":null}	2026-11-26 15:54:42	2026-11-26 15:54:42	\N	\N
38	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a21710-6c98-72c7-b3ae-df055ba83ed5	App\\Models\\User	2	{"request_item_id":"01a210ef-7ba7-714e-9712-cc721b126677","request_id":"01a210ef-7ba4-7132-8f8f-0211bf1f55e6","total":3300000,"source":"director_approval"}	2026-11-26 15:54:42	2026-11-26 15:54:42	\N	\N
39	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a210ef-7ba7-714e-9712-cc721b126677	App\\Models\\User	2	{"request_id":"01a210ef-7ba4-7132-8f8f-0211bf1f55e6","decision":"approved","hpp_price":1500000,"notes":null}	2026-11-26 15:54:42	2026-11-26 15:54:42	\N	\N
40	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a21710-6c98-72c7-b3ae-df055ba83ed5	App\\Models\\User	2	{"request_item_id":"01a210ef-2306-72b0-bb0c-d553b15be627","request_id":"01a210ef-2302-7052-a018-e8498cc09da1","total":10800000,"source":"director_approval"}	2026-11-26 15:54:42	2026-11-26 15:54:42	\N	\N
41	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a210ef-2306-72b0-bb0c-d553b15be627	App\\Models\\User	2	{"request_id":"01a210ef-2302-7052-a018-e8498cc09da1","decision":"approved","hpp_price":7500000,"notes":null}	2026-11-26 15:54:42	2026-11-26 15:54:42	\N	\N
42	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a21710-6c98-72c7-b3ae-df055ba83ed5	App\\Models\\User	2	{"request_item_id":"01a20ba1-36f6-7399-9183-3269b9c7e87d","request_id":"01a20ba1-36f1-7120-a61a-43612c14ba7f","total":11000000,"source":"director_approval"}	2026-11-26 15:54:42	2026-11-26 15:54:42	\N	\N
43	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a20ba1-36f6-7399-9183-3269b9c7e87d	App\\Models\\User	2	{"request_id":"01a20ba1-36f1-7120-a61a-43612c14ba7f","decision":"approved","hpp_price":200000,"notes":null}	2026-11-26 15:54:42	2026-11-26 15:54:42	\N	\N
44	work-order	SPK dan kunjungan kapal dibuat	App\\Models\\WorkOrder	01a22a6d-8562-714c-adb4-b76c10b2c9fa	App\\Models\\User	4	{"status":"active","assigned_to":"4"}	2026-11-30 10:09:10	2026-11-30 10:09:10	\N	\N
45	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0025 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-11-30 10:22:30	2026-11-30 10:22:30	\N	\N
46	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0026 (2 kapal)	\N	\N	App\\Models\\User	3	[]	2026-11-30 11:20:14	2026-11-30 11:20:14	\N	\N
47	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a22aae-96d7-70a8-8233-1fb3cd5a9d4b	App\\Models\\User	3	{"request_id":"01a22aae-96d2-72f7-bb79-07f436722c2f","vendor_id":null,"document_number":"001","gross_hpp":1000000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1000000}	2026-11-30 14:19:50	2026-11-30 14:19:50	\N	\N
48	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a22aae-96dc-73f0-82cb-2a75877a3151	App\\Models\\User	3	{"request_id":"01a22aae-96d2-72f7-bb79-07f436722c2f","vendor_id":"01a1e226-1017-7135-9f03-d74bfaed3932","document_number":"081","gross_hpp":1713185,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1713185}	2026-11-30 14:20:26	2026-11-30 14:20:26	\N	\N
49	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a22aae-96f5-7290-9dfc-c74972e956c9	App\\Models\\User	3	{"request_id":"01a22aae-96f3-73ce-a078-e25f96d53109","vendor_id":null,"document_number":"000","gross_hpp":70000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":70000}	2026-11-30 14:23:14	2026-11-30 14:23:14	\N	\N
50	request	Admin mengajukan 2 item ke Direktur secara batch	App\\Models\\ShipRequest	01a22aae-96d2-72f7-bb79-07f436722c2f	App\\Models\\User	3	{"action":"batch_forward_director","item_count":2}	2026-11-30 14:23:36	2026-11-30 14:23:36	\N	\N
51	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a22aae-96f3-73ce-a078-e25f96d53109	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-11-30 14:23:36	2026-11-30 14:23:36	\N	\N
52	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a22aae-96d7-70a8-8233-1fb3cd5a9d4b	App\\Models\\User	2	{"request_id":"01a22aae-96d2-72f7-bb79-07f436722c2f","decision":"approved","hpp_price":1000000,"notes":null}	2026-11-30 15:23:42	2026-11-30 15:23:42	\N	\N
53	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a22b8d-7d2c-7144-902c-cb035dabf0d9	App\\Models\\User	2	{"request_item_id":"01a22aae-96dc-73f0-82cb-2a75877a3151","request_id":"01a22aae-96d2-72f7-bb79-07f436722c2f","total":1713185,"source":"director_approval"}	2026-11-30 15:23:42	2026-11-30 15:23:42	\N	\N
54	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a22aae-96dc-73f0-82cb-2a75877a3151	App\\Models\\User	2	{"request_id":"01a22aae-96d2-72f7-bb79-07f436722c2f","decision":"approved","hpp_price":1713185,"notes":null}	2026-11-30 15:23:42	2026-11-30 15:23:42	\N	\N
55	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a22b8d-7d5e-71a7-9d4b-11e488c90a91	App\\Models\\User	2	{"request_item_id":"01a22aae-96f5-7290-9dfc-c74972e956c9","request_id":"01a22aae-96f3-73ce-a078-e25f96d53109","total":2100000,"source":"director_approval"}	2026-11-30 15:23:42	2026-11-30 15:23:42	\N	\N
56	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a22aae-96f5-7290-9dfc-c74972e956c9	App\\Models\\User	2	{"request_id":"01a22aae-96f3-73ce-a078-e25f96d53109","decision":"approved","hpp_price":70000,"notes":null}	2026-11-30 15:23:42	2026-11-30 15:23:42	\N	\N
57	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0028 (2 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-02 07:49:58	2026-12-02 07:49:58	\N	\N
58	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a2343a-cb54-716c-b9a0-9c774cf245bc	App\\Models\\User	3	{"request_id":"01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c","vendor_id":null,"document_number":"000","gross_hpp":3000000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":3000000}	2026-12-02 07:51:28	2026-12-02 07:51:28	\N	\N
59	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0030 (1 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-02 07:52:54	2026-12-02 07:52:54	\N	\N
60	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a2343d-7e1a-710e-a0e8-9c37c0835f14	App\\Models\\User	3	{"request_id":"01a2343d-7e16-703e-9856-640cba4765f6","vendor_id":null,"document_number":"000","gross_hpp":200000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":200000}	2026-12-02 07:53:26	2026-12-02 07:53:26	\N	\N
61	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a2343a-cb3c-713f-a5af-a6c13e700080	App\\Models\\User	3	{"request_id":"01a2343a-cb38-7143-9684-2f108a9b2f8d","vendor_id":null,"document_number":"000","gross_hpp":200000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":200000}	2026-12-02 07:54:10	2026-12-02 07:54:10	\N	\N
62	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a2343a-cb3f-70ed-b21a-20e930f08f96	App\\Models\\User	3	{"request_id":"01a2343a-cb38-7143-9684-2f108a9b2f8d","vendor_id":null,"document_number":"000","gross_hpp":100000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":100000}	2026-12-02 07:54:39	2026-12-02 07:54:39	\N	\N
63	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0031 (1 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-02 10:51:09	2026-12-02 10:51:09	\N	\N
64	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a234e0-ad62-70e5-b516-989eb38133d4	App\\Models\\User	3	{"request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","vendor_id":null,"document_number":"-","gross_hpp":3760000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":3760000}	2026-12-02 13:30:03	2026-12-02 13:30:03	\N	\N
65	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a234e0-ad66-73ab-bd3e-e747e623b234	App\\Models\\User	3	{"request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","vendor_id":null,"document_number":"-","gross_hpp":2467434,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":2467434}	2026-12-02 13:30:17	2026-12-02 13:30:17	\N	\N
66	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a234e0-ad68-73b1-88ba-c405f3945ccf	App\\Models\\User	3	{"request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","vendor_id":null,"document_number":"-","gross_hpp":1250000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1250000}	2026-12-02 13:30:38	2026-12-02 13:30:38	\N	\N
67	request	Admin mengajukan 2 item ke Direktur secara batch	App\\Models\\ShipRequest	01a2343a-cb38-7143-9684-2f108a9b2f8d	App\\Models\\User	3	{"action":"batch_forward_director","item_count":2}	2026-12-02 13:31:17	2026-12-02 13:31:17	\N	\N
68	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-12-02 13:31:17	2026-12-02 13:31:17	\N	\N
69	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a2343d-7e16-703e-9856-640cba4765f6	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-12-02 13:31:17	2026-12-02 13:31:17	\N	\N
70	request	Admin mengajukan 3 item ke Direktur secara batch	App\\Models\\ShipRequest	01a234e0-ad5b-7182-a04b-2cbb4af732b6	App\\Models\\User	3	{"action":"batch_forward_director","item_count":3}	2026-12-02 13:31:17	2026-12-02 13:31:17	\N	\N
71	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a21710-6c98-72c7-b3ae-df055ba83ed5	App\\Models\\User	2	{"request_item_id":"01a234e0-ad62-70e5-b516-989eb38133d4","request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","total":14760000,"source":"director_approval"}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
72	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a234e0-ad62-70e5-b516-989eb38133d4	App\\Models\\User	2	{"request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","decision":"approved","hpp_price":3760000,"notes":null}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
73	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a21710-6c98-72c7-b3ae-df055ba83ed5	App\\Models\\User	2	{"request_item_id":"01a234e0-ad66-73ab-bd3e-e747e623b234","request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","total":17227434,"source":"director_approval"}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
74	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a234e0-ad66-73ab-bd3e-e747e623b234	App\\Models\\User	2	{"request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","decision":"approved","hpp_price":2467434,"notes":null}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
75	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a21710-6c98-72c7-b3ae-df055ba83ed5	App\\Models\\User	2	{"request_item_id":"01a234e0-ad68-73b1-88ba-c405f3945ccf","request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","total":18477434,"source":"director_approval"}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
76	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a234e0-ad68-73b1-88ba-c405f3945ccf	App\\Models\\User	2	{"request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","decision":"approved","hpp_price":1250000,"notes":null}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
77	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a22b8d-7d5e-71a7-9d4b-11e488c90a91	App\\Models\\User	2	{"request_item_id":"01a2343d-7e1a-710e-a0e8-9c37c0835f14","request_id":"01a2343d-7e16-703e-9856-640cba4765f6","total":2300000,"source":"director_approval"}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
78	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a2343d-7e1a-710e-a0e8-9c37c0835f14	App\\Models\\User	2	{"request_id":"01a2343d-7e16-703e-9856-640cba4765f6","decision":"approved","hpp_price":200000,"notes":null}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
79	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a22b8d-7d5e-71a7-9d4b-11e488c90a91	App\\Models\\User	2	{"request_item_id":"01a2343a-cb54-716c-b9a0-9c774cf245bc","request_id":"01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c","total":5300000,"source":"director_approval"}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
80	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a2343a-cb54-716c-b9a0-9c774cf245bc	App\\Models\\User	2	{"request_id":"01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c","decision":"approved","hpp_price":3000000,"notes":null}	2026-12-02 20:01:15	2026-12-02 20:01:15	\N	\N
81	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a2343a-cb3c-713f-a5af-a6c13e700080	App\\Models\\User	2	{"request_id":"01a2343a-cb38-7143-9684-2f108a9b2f8d","decision":"approved","hpp_price":200000,"notes":null}	2026-12-02 20:01:26	2026-12-02 20:01:26	\N	\N
82	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a2343a-cb3f-70ed-b21a-20e930f08f96	App\\Models\\User	2	{"request_id":"01a2343a-cb38-7143-9684-2f108a9b2f8d","decision":"approved","hpp_price":100000,"notes":null}	2026-12-02 20:01:26	2026-12-02 20:01:26	\N	\N
83	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0032 (1 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-05 13:28:50	2026-12-05 13:28:50	\N	\N
84	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a244e4-1f3c-7343-af1b-1b14a18f02c7	App\\Models\\User	3	{"request_id":"01a244e4-1f28-71ee-b348-09bf13d01d03","vendor_id":null,"document_number":"000","gross_hpp":70000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":70000}	2026-12-05 13:30:41	2026-12-05 13:30:41	\N	\N
85	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a244e4-1f49-72a9-8301-a3c0806991e1	App\\Models\\User	3	{"request_id":"01a244e4-1f28-71ee-b348-09bf13d01d03","vendor_id":null,"document_number":"000","gross_hpp":1500000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1500000}	2026-12-05 13:32:59	2026-12-05 13:32:59	\N	\N
86	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a244e4-1f4c-7076-a710-1aef6f15b347	App\\Models\\User	3	{"request_id":"01a244e4-1f28-71ee-b348-09bf13d01d03","vendor_id":null,"document_number":"000","gross_hpp":1500000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1500000}	2026-12-05 13:33:18	2026-12-05 13:33:18	\N	\N
87	request	Admin mengajukan 3 item ke Direktur secara batch	App\\Models\\ShipRequest	01a244e4-1f28-71ee-b348-09bf13d01d03	App\\Models\\User	3	{"action":"batch_forward_director","item_count":3}	2026-12-05 13:33:27	2026-12-05 13:33:27	\N	\N
88	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a244e4-1f3c-7343-af1b-1b14a18f02c7	App\\Models\\User	2	{"request_id":"01a244e4-1f28-71ee-b348-09bf13d01d03","decision":"approved","hpp_price":70000,"notes":null}	2026-12-05 14:14:23	2026-12-05 14:14:23	\N	\N
89	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a244e4-1f49-72a9-8301-a3c0806991e1	App\\Models\\User	2	{"request_id":"01a244e4-1f28-71ee-b348-09bf13d01d03","decision":"approved","hpp_price":1500000,"notes":null}	2026-12-05 14:14:23	2026-12-05 14:14:23	\N	\N
90	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a244e4-1f4c-7076-a710-1aef6f15b347	App\\Models\\User	2	{"request_id":"01a244e4-1f28-71ee-b348-09bf13d01d03","decision":"approved","hpp_price":1500000,"notes":null}	2026-12-05 14:14:23	2026-12-05 14:14:23	\N	\N
91	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0033 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-12-07 08:46:14	2026-12-07 08:46:14	\N	\N
92	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0034 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-12-07 08:47:03	2026-12-07 08:47:03	\N	\N
93	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0035 (1 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-09 14:58:48	2026-12-09 14:58:48	\N	\N
94	spk	SPK SPK-SJA-261118-F3C5U0 (JOB-185/ARM/KBM/XI/2026) telah diselesaikan secara manual oleh Bu Titik.	App\\Models\\WorkOrder	01a1eca4-e482-7245-b871-6a00d3a739b3	App\\Models\\User	3	[]	2026-12-09 15:03:15	2026-12-09 15:03:15	\N	\N
95	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a24e2e-1aca-70f1-ad7a-137cc995c507	App\\Models\\User	3	{"request_id":"01a24e2e-1ac5-7103-9056-f0b07caa7bcb","vendor_id":null,"document_number":"000","gross_hpp":1500000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1500000}	2026-12-09 15:08:02	2026-12-09 15:08:02	\N	\N
96	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a259cf-eae1-7305-9f56-63a96f97c874	App\\Models\\User	3	{"request_id":"01a259cf-eadb-7111-97b4-63e65a2130a6","vendor_id":"01a1e226-1017-7135-9f03-d74bfaed3932","document_number":"000","gross_hpp":3684245,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":3684245}	2026-12-09 15:08:19	2026-12-09 15:08:19	\N	\N
97	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a24e2e-dbc1-70fe-8fab-90b069d0d851	App\\Models\\User	3	{"request_id":"01a24e2e-dbbb-7342-a83e-c9f53c00d98e","vendor_id":null,"document_number":"000","gross_hpp":1500000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1500000}	2026-12-09 15:08:40	2026-12-09 15:08:40	\N	\N
98	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a24e2e-1ac5-7103-9056-f0b07caa7bcb	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-12-09 15:08:49	2026-12-09 15:08:49	\N	\N
99	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a24e2e-dbbb-7342-a83e-c9f53c00d98e	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-12-09 15:08:49	2026-12-09 15:08:49	\N	\N
100	request	Admin mengajukan 1 item ke Direktur secara batch	App\\Models\\ShipRequest	01a259cf-eadb-7111-97b4-63e65a2130a6	App\\Models\\User	3	{"action":"batch_forward_director","item_count":1}	2026-12-09 15:08:49	2026-12-09 15:08:49	\N	\N
101	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a25a3f-8601-7335-ad18-593a435fb530	App\\Models\\User	2	{"request_item_id":"01a259cf-eae1-7305-9f56-63a96f97c874","request_id":"01a259cf-eadb-7111-97b4-63e65a2130a6","total":3684245,"source":"director_approval"}	2026-12-09 17:00:42	2026-12-09 17:00:42	\N	\N
102	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a259cf-eae1-7305-9f56-63a96f97c874	App\\Models\\User	2	{"request_id":"01a259cf-eadb-7111-97b4-63e65a2130a6","decision":"approved","hpp_price":3684245,"notes":null}	2026-12-09 17:00:42	2026-12-09 17:00:42	\N	\N
103	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a24e2e-dbc1-70fe-8fab-90b069d0d851	App\\Models\\User	2	{"request_id":"01a24e2e-dbbb-7342-a83e-c9f53c00d98e","decision":"approved","hpp_price":1500000,"notes":null}	2026-12-09 17:00:42	2026-12-09 17:00:42	\N	\N
104	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a24e2e-1aca-70f1-ad7a-137cc995c507	App\\Models\\User	2	{"request_id":"01a24e2e-1ac5-7103-9056-f0b07caa7bcb","decision":"approved","hpp_price":1500000,"notes":null}	2026-12-09 17:00:42	2026-12-09 17:00:42	\N	\N
105	work-order	SPK dan kunjungan kapal dibuat	App\\Models\\WorkOrder	01a25eda-4605-725f-94d0-e751c49bd7b6	App\\Models\\User	4	{"status":"active","assigned_to":"4"}	2026-12-10 14:28:12	2026-12-10 14:28:12	\N	\N
106	work-order	SPK dan kunjungan kapal dibuat	App\\Models\\WorkOrder	01a25edd-4200-7283-803c-0deb9db2cb36	App\\Models\\User	4	{"status":"active","assigned_to":"4"}	2026-12-10 14:31:28	2026-12-10 14:31:28	\N	\N
107	request	Pengajuan Kurang Bayar Nota Rampung Pelindo diajukan ke Pak Ryan	App\\Models\\ShipRequest	01a25edf-d26f-716f-9e8c-13933f6d8d82	App\\Models\\User	3	{"parent_request_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","port_call_id":"01a1eca4-e494-73fd-830a-a898f8d36815","document_number":"040.12201.26.00051007R3","shortfall_amount":1}	2026-12-10 14:34:16	2026-12-10 14:34:16	\N	\N
108	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0037 (2 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-10 15:15:32	2026-12-10 15:15:32	\N	\N
109	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a25f05-9b3d-72c7-951b-b6d11355f939	App\\Models\\User	3	{"request_id":"01a25f05-9b39-72af-a5b7-b3df6675737f","vendor_id":null,"document_number":"-","gross_hpp":1000000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1000000}	2026-12-10 15:20:18	2026-12-10 15:20:18	\N	\N
110	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a25f05-9b40-71af-afd4-3d93269595f8	App\\Models\\User	3	{"request_id":"01a25f05-9b39-72af-a5b7-b3df6675737f","vendor_id":"01a1e226-1017-7135-9f03-d74bfaed3932","document_number":"-","gross_hpp":1394944,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1394944}	2026-12-10 15:20:45	2026-12-10 15:20:45	\N	\N
111	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a25f05-9b52-7277-9c06-b302fe18d97c	App\\Models\\User	3	{"request_id":"01a25f05-9b50-7257-b16c-6614d5d9eb8c","vendor_id":null,"document_number":"-","gross_hpp":1000000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1000000}	2026-12-10 15:21:22	2026-12-10 15:21:22	\N	\N
112	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a25f05-9b54-72dd-9e63-c5849bb75824	App\\Models\\User	3	{"request_id":"01a25f05-9b50-7257-b16c-6614d5d9eb8c","vendor_id":"01a1e226-1017-7135-9f03-d74bfaed3932","document_number":"-","gross_hpp":1421317,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1421317}	2026-12-10 15:21:37	2026-12-10 15:21:37	\N	\N
113	request-item-supplier-invoice	Admin melengkapi nota invoice supplier item pengajuan	App\\Models\\RequestItem	01a25f05-9b56-73d3-99de-0290a66b88b0	App\\Models\\User	3	{"request_id":"01a25f05-9b50-7257-b16c-6614d5d9eb8c","vendor_id":null,"document_number":"-","gross_hpp":1500000,"surplus_source_item_id":null,"surplus_amount":0,"net_hpp":1500000}	2026-12-10 15:21:53	2026-12-10 15:21:53	\N	\N
114	request	Admin mengajukan 2 item ke Direktur secara batch	App\\Models\\ShipRequest	01a25f05-9b39-72af-a5b7-b3df6675737f	App\\Models\\User	3	{"action":"batch_forward_director","item_count":2}	2026-12-10 15:28:55	2026-12-10 15:28:55	\N	\N
115	request	Admin mengajukan 3 item ke Direktur secara batch	App\\Models\\ShipRequest	01a25f05-9b50-7257-b16c-6614d5d9eb8c	App\\Models\\User	3	{"action":"batch_forward_director","item_count":3}	2026-12-10 15:28:55	2026-12-10 15:28:55	\N	\N
116	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0039 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-12-12 09:08:51	2026-12-12 09:08:51	\N	\N
117	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0040 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-12-12 09:09:33	2026-12-12 09:09:33	\N	\N
118	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0041 (1 kapal)	\N	\N	App\\Models\\User	4	[]	2026-12-12 09:10:13	2026-12-12 09:10:13	\N	\N
119	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0042 (2 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-12 10:48:57	2026-12-12 10:48:57	\N	\N
120	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0044 (1 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-12 10:50:48	2026-12-12 10:50:48	\N	\N
121	request	Staf lapangan mengajukan pengajuan multi kapal PGJ-2026-0045 (1 kapal)	\N	\N	App\\Models\\User	3	[]	2026-12-12 10:56:08	2026-12-12 10:56:08	\N	\N
122	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a25f05-9b3d-72c7-951b-b6d11355f939	App\\Models\\User	2	{"request_id":"01a25f05-9b39-72af-a5b7-b3df6675737f","decision":"approved","hpp_price":1000000,"notes":null}	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N
123	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a268ee-d6d6-707e-b957-d5b32a631a5e	App\\Models\\User	2	{"request_item_id":"01a25f05-9b40-71af-afd4-3d93269595f8","request_id":"01a25f05-9b39-72af-a5b7-b3df6675737f","total":1394944,"source":"director_approval"}	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N
124	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a25f05-9b40-71af-afd4-3d93269595f8	App\\Models\\User	2	{"request_id":"01a25f05-9b39-72af-a5b7-b3df6675737f","decision":"approved","hpp_price":1394944,"notes":null}	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N
125	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a25f05-9b52-7277-9c06-b302fe18d97c	App\\Models\\User	2	{"request_id":"01a25f05-9b50-7257-b16c-6614d5d9eb8c","decision":"approved","hpp_price":1000000,"notes":null}	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N
126	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a25f05-9b54-72dd-9e63-c5849bb75824	App\\Models\\User	2	{"request_id":"01a25f05-9b50-7257-b16c-6614d5d9eb8c","decision":"approved","hpp_price":1421317,"notes":null}	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N
127	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a25f05-9b56-73d3-99de-0290a66b88b0	App\\Models\\User	2	{"request_id":"01a25f05-9b50-7257-b16c-6614d5d9eb8c","decision":"approved","hpp_price":1500000,"notes":null}	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N
128	vendor-invoice	Invoice vendor otomatis siap dibayar setelah item disetujui Direktur	App\\Models\\CostDocument	01a268ee-d722-73c8-8b30-ac376a7957d5	App\\Models\\User	2	{"request_item_id":"01a25edf-d281-71ee-ad6d-ed4c702dbea3","request_id":"01a25edf-d26f-716f-9e8c-13933f6d8d82","total":1,"source":"director_approval"}	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N
129	request-item-approval	Direktur memberikan keputusan pada item pengajuan	App\\Models\\RequestItem	01a25edf-d281-71ee-ad6d-ed4c702dbea3	App\\Models\\User	2	{"request_id":"01a25edf-d26f-716f-9e8c-13933f6d8d82","decision":"approved","hpp_price":1,"notes":null}	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N
\.


--
-- Data for Name: cache; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.cache (key, value, expiration) FROM stdin;
\.


--
-- Data for Name: cache_locks; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.cache_locks (key, owner, expiration) FROM stdin;
\.


--
-- Data for Name: client_receipt_allocations; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.client_receipt_allocations (id, client_receipt_id, invoice_id, amount, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: client_receipts; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.client_receipts (id, company_id, received_date, amount, currency, destination_account, bank_reference, proof_path, status, recorded_by, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: completion_notes; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.completion_notes (id, port_call_id, document_number, departed_at, issued_at, downloaded_at, uploaded_at, due_at, document_path, actual_amount, status, notes, uploaded_by, verified_by, verified_at, created_at, updated_at, deleted_at) FROM stdin;
01a25edf-d242-7327-9e89-0345b26f2797	01a1eca4-e494-73fd-830a-a898f8d36815	040.12201.26.00051007R3	2026-12-09 15:03:15	2026-12-10	\N	2026-12-10 14:34:16	\N	sja/completion-notes/8ruUn4NzKYiNHiHrAQeekcg2R9bvIwR2ud4gygbd.pdf	1.00	uploaded	Kurang bayar Nota Rampung Pelindo	3	\N	\N	2026-12-10 14:34:16	2026-12-10 14:34:16	\N
\.


--
-- Data for Name: cost_document_items; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.cost_document_items (id, cost_document_id, request_item_id, description, quantity, unit, amount, billable, billing_classification, created_at, updated_at) FROM stdin;
01a1ecc3-f317-70e4-810e-f1b8251c85c5	01a1ecc3-f30f-72aa-b419-c80ae9d7c283	01a1eca5-239e-71c5-85a6-d0da4c6b5a54	Clearance In (Syahbandar & Karantina)	1.00	Dokumen	1241977.00	t	reimburse	2026-11-18 10:47:07	2026-11-18 10:47:07
01a1f206-a82b-72ec-9741-d6676654e6b2	01a1f206-a826-7186-afb5-5e581094e39c	01a1f19e-dd9f-7322-899e-9705ea8f4563	Perahu	1.00	kali	100000.00	t	reimburse	2026-11-19 11:18:04	2026-11-19 11:18:04
01a206bf-5986-7056-910e-9bac0687ad61	01a206bf-5980-71e3-8ef8-d1231b429119	01a20658-89f5-72c3-a27e-e7bc7116879c	Ijin Las	1.00	Unit	1500000.00	t	reimburse	2026-11-23 11:52:13	2026-11-23 11:52:13
01a21710-6c9e-7016-b349-70d9d02fa3d6	01a21710-6c98-72c7-b3ae-df055ba83ed5	01a210ef-d1b1-72de-a354-50ab158332fa	PERPANJANGAN SERTIFIKAT DERRATING	1.00	Unit	1800000.00	t	reimburse	2026-11-26 15:54:42	2026-11-26 15:54:42
01a21710-6cbb-7357-9a72-cdcf5d364cbf	01a21710-6c98-72c7-b3ae-df055ba83ed5	01a210ef-7ba7-714e-9712-cc721b126677	PERPANJANGAN SERTIFIKAT SAFE MANNING	1.00	Unit	1500000.00	t	reimburse	2026-11-26 15:54:42	2026-11-26 15:54:42
01a21710-6cd1-72ea-8aef-650dc9633fd4	01a21710-6c98-72c7-b3ae-df055ba83ed5	01a210ef-2306-72b0-bb0c-d553b15be627	PERPANJANGAN SERTIFIKAT NTR	1.00	Unit	7500000.00	t	reimburse	2026-11-26 15:54:42	2026-11-26 15:54:42
01a21710-6ceb-7285-9ff6-51ce705d44c7	01a21710-6c98-72c7-b3ae-df055ba83ed5	01a20ba1-36f6-7399-9183-3269b9c7e87d	Kekurangan Ijin Las	1.00	KALI	200000.00	t	reimburse	2026-11-26 15:54:42	2026-11-26 15:54:42
01a22b8d-7d39-7093-8b3e-ac714d051222	01a22b8d-7d2c-7144-902c-cb035dabf0d9	01a22aae-96dc-73f0-82cb-2a75877a3151	Pembayaran EPB (Pandu Tunda)	1.00	Kegiatan	1713185.00	t	reimburse	2026-11-30 15:23:42	2026-11-30 15:23:42
01a22b8d-7d63-70df-b82a-30a63cc46bf3	01a22b8d-7d5e-71a7-9d4b-11e488c90a91	01a22aae-96f5-7290-9dfc-c74972e956c9	Air Tawar Kapal (Fresh Water Supply)	30.00	Ton	2100000.00	t	reimburse	2026-11-30 15:23:42	2026-11-30 15:23:42
01a236d8-4e48-7251-b2d8-0ab80e397076	01a21710-6c98-72c7-b3ae-df055ba83ed5	01a234e0-ad62-70e5-b516-989eb38133d4	Kekurangan Perpanjangan Ntr	1.00	Unit	3760000.00	t	reimburse	2026-12-02 20:01:15	2026-12-02 20:01:15
01a236d8-4e61-73e3-867d-1f1e20bc4980	01a21710-6c98-72c7-b3ae-df055ba83ed5	01a234e0-ad66-73ab-bd3e-e747e623b234	Kekurangan Clearence	1.00	Unit	2467434.00	t	reimburse	2026-12-02 20:01:15	2026-12-02 20:01:15
01a236d8-4e7b-7187-bd30-d4ce5d91087c	01a21710-6c98-72c7-b3ae-df055ba83ed5	01a234e0-ad68-73b1-88ba-c405f3945ccf	Taktis temuan kecoa	1.00	Unit	1250000.00	t	reimburse	2026-12-02 20:01:15	2026-12-02 20:01:15
01a236d8-4e92-728d-8076-974111b50ca5	01a22b8d-7d5e-71a7-9d4b-11e488c90a91	01a2343d-7e1a-710e-a0e8-9c37c0835f14	Perahu	1.00	Paket	200000.00	t	reimburse	2026-12-02 20:01:15	2026-12-02 20:01:15
01a236d8-4ea8-706c-9b80-72be4aaa3575	01a22b8d-7d5e-71a7-9d4b-11e488c90a91	01a2343a-cb54-716c-b9a0-9c774cf245bc	Clearance Out (Syahbandar & Karantina)	1.00	Paket	3000000.00	t	reimburse	2026-12-02 20:01:15	2026-12-02 20:01:15
01a25a3f-8609-70c4-9f56-f4bebec30f1e	01a25a3f-8601-7335-ad18-593a435fb530	01a259cf-eae1-7305-9f56-63a96f97c874	Pembayaran EPB (Pandu Tunda)	1.00	Kegiatan	3684245.00	t	reimburse	2026-12-09 17:00:42	2026-12-09 17:00:42
01a268ee-d6dd-7098-92cc-f8940cabf475	01a268ee-d6d6-707e-b957-d5b32a631a5e	01a25f05-9b40-71af-afd4-3d93269595f8	Pembayaran EPB (Pandu Tunda)	1.00	Kegiatan	1394944.00	t	reimburse	2026-12-12 13:26:52	2026-12-12 13:26:52
01a268ee-d726-717a-b96d-e0386878c1e2	01a268ee-d722-73c8-8b30-ac376a7957d5	01a25edf-d281-71ee-ad6d-ed4c702dbea3	Kurang Bayar Nota Rampung Pelindo (040.12201.26.00051007R3)	1.00	Dokumen	1.00	t	reimburse	2026-12-12 13:26:52	2026-12-12 13:26:52
\.


--
-- Data for Name: cost_documents; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.cost_documents (id, port_call_id, vendor_id, document_type, document_number, issuer_name, document_date, received_date, currency, estimated_total, verified_total, status, document_path, recorded_by, verified_by, verified_at, created_at, updated_at, deleted_at, due_date, tax_amount, payment_status, paid_amount, paid_at) FROM stdin;
01a1ecc3-f30f-72aa-b419-c80ae9d7c283	01a1eca4-e494-73fd-830a-a898f8d36815	01a1e226-1017-7135-9f03-d74bfaed3932	vendor_invoice	PK3313000007 / PKK.DN.IDGRE.2611.000440	PT Pelabuhan Indonesia (Persero)	2026-11-18	2026-11-18	IDR	1241977.00	1241977.00	verified	sja/vendor-invoices/lnTxH7IEcsjEQywGfVj3DEOnLkx7ZlOdmStCLlyC.pdf	3	2	2026-11-18 10:47:07	2026-11-18 10:47:07	2026-11-18 10:47:07	\N	\N	0.00	unpaid	0.00	\N
01a1f206-a826-7186-afb5-5e581094e39c	01a1eca4-e494-73fd-830a-a898f8d36815	\N	vendor_invoice	001	Tanpa vendor/supplier	2026-11-19	2026-11-19	IDR	100000.00	100000.00	verified	sja/vendor-invoices/eVUgaTRWs6p6qn4A62dNtM1bOLQdTg7okJGJxpZw.jpg	3	2	2026-11-19 11:18:04	2026-11-19 11:18:04	2026-11-19 11:18:04	\N	\N	0.00	unpaid	0.00	\N
01a206bf-5980-71e3-8ef8-d1231b429119	01a1eca4-e494-73fd-830a-a898f8d36815	\N	vendor_invoice	080/SJA/BO/XI/26	Tanpa vendor/supplier	2026-11-23	2026-11-23	IDR	1500000.00	1500000.00	verified	sja/vendor-invoices/OTsQhgDEuKakhdV10AcY0fSJDTyCiTkqQVOW1AGF.jpg	3	2	2026-11-23 11:52:13	2026-11-23 11:52:13	2026-11-23 11:52:13	\N	\N	0.00	unpaid	0.00	\N
01a22b8d-7d2c-7144-902c-cb035dabf0d9	01a22a6d-8578-7263-8314-f743281da9a0	01a1e226-1017-7135-9f03-d74bfaed3932	vendor_invoice	081	PT Pelabuhan Indonesia (Persero)	2026-11-30	2026-11-30	IDR	1713185.00	1713185.00	verified	sja/vendor-invoices/3hTtJpSdWNQYGciwDpsNDvqQg99kZOhb3pCH7GX2.pdf	3	2	2026-11-30 15:23:42	2026-11-30 15:23:42	2026-11-30 15:23:42	\N	\N	0.00	unpaid	0.00	\N
01a21710-6c98-72c7-b3ae-df055ba83ed5	01a1eca4-e494-73fd-830a-a898f8d36815	\N	vendor_invoice	-	Tanpa vendor/supplier	2026-11-25	2026-11-25	IDR	18477434.00	18477434.00	verified	sja/vendor-invoices/dLiYPSu3r00umeHTnczmNM8cLEyxOQYku2xlxNvy.jpg	3	2	2026-12-02 20:01:15	2026-11-26 15:54:42	2026-12-02 20:01:15	\N	\N	0.00	unpaid	0.00	\N
01a22b8d-7d5e-71a7-9d4b-11e488c90a91	01a1eca4-e494-73fd-830a-a898f8d36815	\N	vendor_invoice	000	Tanpa vendor/supplier	2026-11-30	2026-11-30	IDR	5300000.00	5300000.00	verified	sja/vendor-invoices/PTkWYQwGY5NAXWJSRVZOhS6HkBDMt85Gf09uXs3q.jpg	3	2	2026-12-02 20:01:15	2026-11-30 15:23:42	2026-12-02 20:01:15	\N	\N	0.00	unpaid	0.00	\N
01a25a3f-8601-7335-ad18-593a435fb530	01a22a6d-8578-7263-8314-f743281da9a0	01a1e226-1017-7135-9f03-d74bfaed3932	vendor_invoice	000	PT Pelabuhan Indonesia (Persero)	2026-12-09	2026-12-09	IDR	3684245.00	3684245.00	verified	sja/vendor-invoices/B83R9P6iyD0aHof0vMj7BxRsD6ZuNgOjWfEX2MlO.pdf	3	2	2026-12-09 17:00:42	2026-12-09 17:00:42	2026-12-09 17:00:42	\N	\N	0.00	unpaid	0.00	\N
01a268ee-d6d6-707e-b957-d5b32a631a5e	01a25edd-4209-7198-a6ec-075e72bbf73f	01a1e226-1017-7135-9f03-d74bfaed3932	vendor_invoice	-	PT Pelabuhan Indonesia (Persero)	2026-12-10	2026-12-10	IDR	1394944.00	1394944.00	verified	sja/vendor-invoices/P4gkAN4msvWLQnjjkL86vYfnlZw4anJS5LDG8OTZ.pdf	3	2	2026-12-12 13:26:52	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	\N	0.00	unpaid	0.00	\N
01a268ee-d722-73c8-8b30-ac376a7957d5	01a1eca4-e494-73fd-830a-a898f8d36815	01a1e226-1017-7135-9f03-d74bfaed3932	vendor_invoice	040.12201.26.00051007R3	PT Pelabuhan Indonesia (Persero)	2026-12-10	2026-12-10	IDR	1.00	1.00	verified	sja/completion-notes/8ruUn4NzKYiNHiHrAQeekcg2R9bvIwR2ud4gygbd.pdf	3	2	2026-12-12 13:26:52	2026-12-12 13:26:52	2026-12-12 13:26:52	\N	2026-12-17	0.00	unpaid	0.00	\N
\.


--
-- Data for Name: cost_reconciliations; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.cost_reconciliations (id, port_call_id, completion_note_id, initial_total, actual_total, variance, adjustment, status, notes, reconciled_by, reconciled_at, created_at, updated_at) FROM stdin;
01a25edf-d259-7225-a6bc-d72f2d702d0f	01a1eca4-e494-73fd-830a-a898f8d36815	01a25edf-d242-7327-9e89-0345b26f2797	0.00	1.00	1.00	0.00	shortfall	Kurang bayar Nota Rampung Pelindo	3	2026-12-10 14:34:16	2026-12-10 14:34:16	2026-12-10 14:34:16
\.


--
-- Data for Name: daily_reports; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.daily_reports (id, port_call_id, officer_id, report_date, status, no_activity, summary, submitted_at, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: expense_request_items; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.expense_request_items (id, expense_request_id, cost_document_item_id, request_item_id, description, amount, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: expense_requests; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.expense_requests (id, request_number, port_call_id, version, status, currency, total, notes, created_by, reviewed_by, submitted_at, reviewed_at, created_at, updated_at, deleted_at, scope, category, supporting_document_path, realized_amount, realized_date, payment_reference, payment_proof_path, realized_by, realized_at) FROM stdin;
\.


--
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
1	24fb74f5-9a92-4471-81f1-ef88d28c00a9	redis	default	{"countCrashesAsExceptions":false,"uuid":"24fb74f5-9a92-4471-81f1-ef88d28c00a9","timeout":180,"maxExceptions":null,"id":"izR36W1CfeVfTbMsSBrqIEWOA16M9BiE","displayName":"App\\\\Jobs\\\\GenerateReportExportJob","backoff":null,"job":"Illuminate\\\\Queue\\\\CallQueuedHandler@call","maxTries":3,"createdAt":1796137460,"failOnTimeout":false,"deleteWhenMissingModels":false,"retryUntil":null,"data":{"command":"O:32:\\"App\\\\Jobs\\\\GenerateReportExportJob\\":1:{s:8:\\"exportId\\";s:36:\\"01a23222-a3b6-71ba-b2c5-6e3a9354f580\\";}","commandName":"App\\\\Jobs\\\\GenerateReportExportJob","batchId":null},"delay":null,"attempts":2}	ErrorException: Undefined array key "columns" in /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportPdfBuilder.php:72\nStack trace:\n#0 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Foundation/Bootstrap/HandleExceptions.php(265): Illuminate\\Foundation\\Bootstrap\\HandleExceptions->handleError()\n#1 /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportPdfBuilder.php(72): Illuminate\\Foundation\\Bootstrap\\HandleExceptions->{closure:Illuminate\\Foundation\\Bootstrap\\HandleExceptions::forwardsTo():264}()\n#2 /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportManager.php(1062): App\\Support\\ReportExportPdfBuilder->build()\n#3 /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportManager.php(48): App\\Support\\ReportExportManager->generateExpenseReport()\n#4 /var/www/html/toti/sja.toti.biz.id/app/Jobs/GenerateReportExportJob.php(34): App\\Support\\ReportExportManager->generate()\n#5 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): App\\Jobs\\GenerateReportExportJob->handle()\n#6 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::{closure:Illuminate\\Container\\BoundMethod::call():35}()\n#7 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#8 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#9 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/Container.php(803): Illuminate\\Container\\BoundMethod::call()\n#10 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Bus/Dispatcher.php(136): Illuminate\\Container\\Container->call()\n#11 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(180): Illuminate\\Bus\\Dispatcher->{closure:Illuminate\\Bus\\Dispatcher::dispatchNow():133}()\n#12 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(137): Illuminate\\Pipeline\\Pipeline->{closure:Illuminate\\Pipeline\\Pipeline::prepareDestination():178}()\n#13 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Bus/Dispatcher.php(140): Illuminate\\Pipeline\\Pipeline->then()\n#14 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(159): Illuminate\\Bus\\Dispatcher->dispatchNow()\n#15 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(180): Illuminate\\Queue\\CallQueuedHandler->{closure:Illuminate\\Queue\\CallQueuedHandler::dispatchThroughMiddleware():148}()\n#16 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(137): Illuminate\\Pipeline\\Pipeline->{closure:Illuminate\\Pipeline\\Pipeline::prepareDestination():178}()\n#17 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(148): Illuminate\\Pipeline\\Pipeline->then()\n#18 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(86): Illuminate\\Queue\\CallQueuedHandler->dispatchThroughMiddleware()\n#19 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Jobs/Job.php(102): Illuminate\\Queue\\CallQueuedHandler->call()\n#20 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(631): Illuminate\\Queue\\Jobs\\Job->fire()\n#21 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(573): Illuminate\\Queue\\Worker->process()\n#22 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(282): Illuminate\\Queue\\Worker->runJob()\n#23 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(152): Illuminate\\Queue\\Worker->daemon()\n#24 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(135): Illuminate\\Queue\\Console\\WorkCommand->runWorker()\n#25 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): Illuminate\\Queue\\Console\\WorkCommand->handle()\n#26 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::{closure:Illuminate\\Container\\BoundMethod::call():35}()\n#27 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#28 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#29 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/Container.php(803): Illuminate\\Container\\BoundMethod::call()\n#30 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Console/Command.php(292): Illuminate\\Container\\Container->call()\n#31 /var/www/html/toti/sja.toti.biz.id/vendor/symfony/console/Command/Command.php(285): Illuminate\\Console\\Command->execute()\n#32 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Console/Command.php(261): Symfony\\Component\\Console\\Command\\Command->run()\n#33 /var/www/html/toti/sja.toti.biz.id/vendor/symfony/console/Application.php(1144): Illuminate\\Console\\Command->run()\n#34 /var/www/html/toti/sja.toti.biz.id/vendor/symfony/console/Application.php(379): Symfony\\Component\\Console\\Application->doRunCommand()\n#35 /var/www/html/toti/sja.toti.biz.id/vendor/symfony/console/Application.php(218): Symfony\\Component\\Console\\Application->doRun()\n#36 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Foundation/Console/Kernel.php(198): Symfony\\Component\\Console\\Application->run()\n#37 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Foundation/Application.php(1243): Illuminate\\Foundation\\Console\\Kernel->handle()\n#38 /var/www/html/toti/sja.toti.biz.id/artisan(16): Illuminate\\Foundation\\Application->handleCommand()\n#39 {main}	2026-12-01 22:04:21
2	2129f1a9-fc40-4902-a7e5-a3e168502ddb	redis	default	{"countCrashesAsExceptions":false,"uuid":"2129f1a9-fc40-4902-a7e5-a3e168502ddb","timeout":180,"maxExceptions":null,"id":"jUngxbKHkkNs0zbbYydWoZ7L2nQTSRL6","displayName":"App\\\\Jobs\\\\GenerateReportExportJob","backoff":null,"job":"Illuminate\\\\Queue\\\\CallQueuedHandler@call","maxTries":3,"createdAt":1796137463,"failOnTimeout":false,"deleteWhenMissingModels":false,"retryUntil":null,"data":{"command":"O:32:\\"App\\\\Jobs\\\\GenerateReportExportJob\\":1:{s:8:\\"exportId\\";s:36:\\"01a23222-af92-72ad-9465-5e42358276c2\\";}","commandName":"App\\\\Jobs\\\\GenerateReportExportJob","batchId":null},"delay":null,"attempts":2}	ErrorException: Undefined array key "columns" in /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportXlsxBuilder.php:93\nStack trace:\n#0 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Foundation/Bootstrap/HandleExceptions.php(265): Illuminate\\Foundation\\Bootstrap\\HandleExceptions->handleError()\n#1 /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportXlsxBuilder.php(93): Illuminate\\Foundation\\Bootstrap\\HandleExceptions->{closure:Illuminate\\Foundation\\Bootstrap\\HandleExceptions::forwardsTo():264}()\n#2 /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportXlsxBuilder.php(34): App\\Support\\ReportExportXlsxBuilder->writeWorksheet()\n#3 /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportManager.php(1042): App\\Support\\ReportExportXlsxBuilder->build()\n#4 /var/www/html/toti/sja.toti.biz.id/app/Support/ReportExportManager.php(48): App\\Support\\ReportExportManager->generateExpenseReport()\n#5 /var/www/html/toti/sja.toti.biz.id/app/Jobs/GenerateReportExportJob.php(34): App\\Support\\ReportExportManager->generate()\n#6 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): App\\Jobs\\GenerateReportExportJob->handle()\n#7 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::{closure:Illuminate\\Container\\BoundMethod::call():35}()\n#8 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#9 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#10 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/Container.php(803): Illuminate\\Container\\BoundMethod::call()\n#11 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Bus/Dispatcher.php(136): Illuminate\\Container\\Container->call()\n#12 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(180): Illuminate\\Bus\\Dispatcher->{closure:Illuminate\\Bus\\Dispatcher::dispatchNow():133}()\n#13 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(137): Illuminate\\Pipeline\\Pipeline->{closure:Illuminate\\Pipeline\\Pipeline::prepareDestination():178}()\n#14 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Bus/Dispatcher.php(140): Illuminate\\Pipeline\\Pipeline->then()\n#15 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(159): Illuminate\\Bus\\Dispatcher->dispatchNow()\n#16 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(180): Illuminate\\Queue\\CallQueuedHandler->{closure:Illuminate\\Queue\\CallQueuedHandler::dispatchThroughMiddleware():148}()\n#17 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Pipeline/Pipeline.php(137): Illuminate\\Pipeline\\Pipeline->{closure:Illuminate\\Pipeline\\Pipeline::prepareDestination():178}()\n#18 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(148): Illuminate\\Pipeline\\Pipeline->then()\n#19 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/CallQueuedHandler.php(86): Illuminate\\Queue\\CallQueuedHandler->dispatchThroughMiddleware()\n#20 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Jobs/Job.php(102): Illuminate\\Queue\\CallQueuedHandler->call()\n#21 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(631): Illuminate\\Queue\\Jobs\\Job->fire()\n#22 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(573): Illuminate\\Queue\\Worker->process()\n#23 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Worker.php(282): Illuminate\\Queue\\Worker->runJob()\n#24 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(152): Illuminate\\Queue\\Worker->daemon()\n#25 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Queue/Console/WorkCommand.php(135): Illuminate\\Queue\\Console\\WorkCommand->runWorker()\n#26 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(36): Illuminate\\Queue\\Console\\WorkCommand->handle()\n#27 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/Util.php(43): Illuminate\\Container\\BoundMethod::{closure:Illuminate\\Container\\BoundMethod::call():35}()\n#28 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(96): Illuminate\\Container\\Util::unwrapIfClosure()\n#29 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/BoundMethod.php(35): Illuminate\\Container\\BoundMethod::callBoundMethod()\n#30 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Container/Container.php(803): Illuminate\\Container\\BoundMethod::call()\n#31 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Console/Command.php(292): Illuminate\\Container\\Container->call()\n#32 /var/www/html/toti/sja.toti.biz.id/vendor/symfony/console/Command/Command.php(285): Illuminate\\Console\\Command->execute()\n#33 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Console/Command.php(261): Symfony\\Component\\Console\\Command\\Command->run()\n#34 /var/www/html/toti/sja.toti.biz.id/vendor/symfony/console/Application.php(1144): Illuminate\\Console\\Command->run()\n#35 /var/www/html/toti/sja.toti.biz.id/vendor/symfony/console/Application.php(379): Symfony\\Component\\Console\\Application->doRunCommand()\n#36 /var/www/html/toti/sja.toti.biz.id/vendor/symfony/console/Application.php(218): Symfony\\Component\\Console\\Application->doRun()\n#37 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Foundation/Console/Kernel.php(198): Symfony\\Component\\Console\\Application->run()\n#38 /var/www/html/toti/sja.toti.biz.id/vendor/laravel/framework/src/Illuminate/Foundation/Application.php(1243): Illuminate\\Foundation\\Console\\Kernel->handle()\n#39 /var/www/html/toti/sja.toti.biz.id/artisan(16): Illuminate\\Foundation\\Application->handleCommand()\n#40 {main}	2026-12-01 22:04:24
\.


--
-- Data for Name: funding_receipts; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.funding_receipts (id, funding_request_id, received_date, amount, destination_account, reference_number, proof_path, recorded_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: funding_requests; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.funding_requests (id, expense_request_id, kopra_reference, submitted_date, requested_amount, approved_amount, status, document_path, created_by, authorized_by, authorized_at, kopra_submitted_at, kopra_approved_at, disbursed_at, destination_account, decision_notes, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: invoice_document_settings; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.invoice_document_settings (id, setting_key, company_name, business_label, office_address, phone, email, city, bank_account_name, bank_account_number, bank_name, signatory_title, updated_by, created_at, updated_at) FROM stdin;
01a1e226-11cc-732f-be4f-f58b16591b36	invoice_document	PT. SAMUDRA JAYA ANDALAS	Shipping Agency (Keagenan Kapal)	Jl. Raya Sukomulyo No. 35, Gresik	(031) 3957944	ptsamudrajayaandalas@gmail.com	Gresik	PT. SAMUDRA JAYA ANDALAS	178-00-0899988-6	Bank Mandiri	Direktur	3	2026-11-16 09:18:28	2026-11-16 09:18:28
\.


--
-- Data for Name: invoice_item_sources; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.invoice_item_sources (id, invoice_item_id, request_item_id, allocated_quantity, source_cost, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: invoice_items; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.invoice_items (id, invoice_id, request_item_id, description, vendor_name, quantity, unit, unit_price, subtotal, created_at, updated_at, sort_order, is_custom, section_title) FROM stdin;
\.


--
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.invoices (id, invoice_number, port_call_id, company_id, request_id, invoice_type, invoice_date, due_date, subtotal, addon_total, discount, tax, grand_total, paid_amount, outstanding_amount, currency, status, delivery_status, signed_document_path, version, notes, released_at, created_at, updated_at, deleted_at, printed_at, signed_at, sent_at, paid_at, delivery_proof_path, document_source, supporting_document_path, subject, origin_port_name, destination_port_name) FROM stdin;
\.


--
-- Data for Name: job_batches; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.job_batches (id, name, total_jobs, pending_jobs, failed_jobs, failed_job_ids, options, cancelled_at, created_at, finished_at) FROM stdin;
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.jobs (id, queue, payload, attempts, reserved_at, available_at, created_at) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.migrations (id, migration, batch) FROM stdin;
1	0001_01_01_000000_create_users_table	1
2	0001_01_01_000001_create_cache_table	1
3	0001_01_01_000002_create_jobs_table	1
4	2026_09_20_231130_create_permission_tables	1
5	2026_09_20_231216_create_activity_log_table	1
6	2026_09_20_231217_add_event_column_to_activity_log_table	1
7	2026_09_20_231218_add_batch_uuid_column_to_activity_log_table	1
8	2026_09_20_231220_create_sja_domain_tables	1
9	2026_09_21_060000_enhance_products_and_service_types_tables	1
10	2026_09_28_093843_add_arrival_fields_to_ships_table	1
11	2026_09_29_121058_add_operational_transition_fields_to_requests_table	1
12	2026_09_30_150000_create_operational_activities_table	1
13	2026_10_01_140118_update_requests_table_for_multi_ship_and_service_type	1
14	2026_10_01_175556_complete_sja_workflow_tables	1
15	2026_10_01_193311_finalize_sja_operational_financial_flow	1
16	2026_10_05_103346_make_imo_number_nullable_in_ships_table	1
17	2026_10_07_101508_change_activity_log_subject_id_to_string	1
18	2026_10_07_143647_add_document_source_to_invoices_table	1
19	2026_10_07_144959_add_unique_workflow_item_links	1
20	2026_10_07_151909_create_invoice_items_table	1
21	2026_10_07_180121_create_notifications_table	1
22	2026_10_07_183623_create_push_subscriptions_table	1
23	2026_10_09_135004_change_eta_columns_to_dates	1
24	2026_10_09_135005_create_invoice_item_sources_table	1
25	2026_10_09_140945_add_company_expense_fields_to_expense_requests_table	1
26	2026_10_09_144628_add_supplier_invoice_fields_to_request_items_table	1
27	2026_10_09_151241_backfill_request_item_hpp_from_products	1
28	2026_10_16_214337_add_document_fields_to_invoices_table	1
29	2026_10_16_214338_add_section_title_to_invoice_items_table	1
30	2026_10_17_142524_create_invoice_document_settings_table	1
31	2026_10_19_100421_add_requires_supplier_invoice_to_products_table	1
32	2026_10_19_100422_add_admin_forward_notes_to_requests_table	1
33	2026_10_19_101443_remove_requires_supplier_invoice_from_products_table	1
34	2026_10_19_161000_create_report_exports_table	1
35	2026_10_19_174155_add_performance_indexes_to_sja_tables	1
36	2026_10_21_182349_add_surplus_allocation_fields_to_request_items_table	1
37	2026_10_22_091115_add_custom_ship_name_to_operational_activities_table	1
38	2026_11_02_161538_make_ship_id_nullable_on_requests_table	1
39	2026_11_03_061632_make_port_call_id_nullable_on_cost_documents_table	1
40	2026_11_03_102216_make_reference_number_nullable_on_outgoing_payments_table	1
41	2026_11_03_111657_create_request_histories_table	1
42	2026_11_03_133437_change_description_to_long_text_on_invoice_items_table	1
\.


--
-- Data for Name: model_has_permissions; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.model_has_permissions (permission_id, model_type, model_id) FROM stdin;
\.


--
-- Data for Name: model_has_roles; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.model_has_roles (role_id, model_type, model_id) FROM stdin;
2	App\\Models\\User	3
4	App\\Models\\User	4
3	App\\Models\\User	2
1	App\\Models\\User	1
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.notifications (id, type, notifiable_type, notifiable_id, data, read_at, created_at, updated_at) FROM stdin;
1489543e-e2df-491c-b469-86edd955b2fd	workflow-action	App\\Models\\User	2	{"url":"\\/approvals\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a1eca5-239a-7105-b405-1e692884513a","entity_type":"ship_request","entity_id":"01a1eca5-239a-7105-b405-1e692884513a","request_number":"REQ-CIN-26-0001","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-11-18T10:34:20+07:00","title":"Persetujuan baru REQ-CIN-26-0001","message":"Bu Titik meneruskan pengajuan KM PUTRA KUSUMA (1 item) untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-11-18 10:47:07	2026-11-18 10:34:20	2026-11-18 10:47:07
1c815b4d-8f8a-46f8-b20c-6edc9d90fb67	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail","entity_type":"ship_request_batch","entity_id":"01a1ecb7-705b-70d1-abbc-ae1c7a12c76d","entity_ids":["01a1ecb7-705b-70d1-abbc-ae1c7a12c76d","01a1eca5-239a-7105-b405-1e692884513a"],"job_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","request_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Disetujui","created_at":"2026-11-18T10:47:07+07:00","title":"Keputusan Direktur (JOB-185\\/ARM\\/KBM\\/XI\\/2026)","message":"Direktur telah memutuskan 2 pengajuan untuk kapal KM PUTRA KUSUMA (JOB-185\\/ARM\\/KBM\\/XI\\/2026): disetujui. 2 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	2026-11-19 11:17:10	2026-11-18 10:47:07	2026-11-19 11:17:10
82dd4fca-409e-454e-a896-ab90217e9328	workflow-action	App\\Models\\User	2	{"url":"\\/approvals\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a1f19e-dd9c-73be-b373-50f4462328a9","entity_type":"ship_request","entity_id":"01a1f19e-dd9c-73be-b373-50f4462328a9","request_number":"PGJ-2026-0016","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-11-19T11:17:10+07:00","title":"Persetujuan baru PGJ-2026-0016","message":"Bu Titik meneruskan pengajuan KM PUTRA KUSUMA (1 item) untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-11-19 11:18:05	2026-11-19 11:17:10	2026-11-19 11:18:05
9ac289e1-2be8-4120-9339-02cbe121bffe	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a20658-89f0-7004-97d4-ae0da811d3da","entity_type":"ship_request","entity_id":"01a20658-89f0-7004-97d4-ae0da811d3da","request_number":"PGJ-2026-0017","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval","created_at":"2026-11-23T09:59:55+07:00","title":"Pengajuan baru PGJ-2026-0017","message":"Pak Prima mengirim pengajuan untuk KM PUTRA KUSUMA dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	2026-11-23 10:43:35	2026-11-23 09:59:55	2026-11-23 10:43:35
8e8f97e4-fd8f-44cb-b026-d31345561ca6	workflow-action	App\\Models\\User	2	{"url":"\\/approvals\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a20658-89f0-7004-97d4-ae0da811d3da","entity_type":"ship_request","entity_id":"01a20658-89f0-7004-97d4-ae0da811d3da","request_number":"PGJ-2026-0017","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-11-23T10:43:35+07:00","title":"Persetujuan baru PGJ-2026-0017","message":"Bu Titik meneruskan pengajuan KM PUTRA KUSUMA (1 item) untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-11-23 11:52:13	2026-11-23 10:43:35	2026-11-23 11:52:13
26ec97da-ad7b-48ea-8002-18a7b26e9fab	workflow-action	App\\Models\\User	4	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a20658-89f0-7004-97d4-ae0da811d3da","entity_type":"ship_request","entity_id":"01a20658-89f0-7004-97d4-ae0da811d3da","request_number":"PGJ-2026-0017","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Disetujui","created_at":"2026-11-23T11:52:13+07:00","title":"Status pengajuan PGJ-2026-0017","message":"Direktur telah memutuskan pengajuan KM PUTRA KUSUMA: disetujui. 1 item disetujui dan 0 item dikembalikan ke Admin.","action_label":"Lihat status","action_required":false,"tone":"green"}	\N	2026-11-23 11:52:13	2026-11-23 11:52:13
dc6772fa-9165-4fb2-b1f1-9c0cfd883d4f	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-181\\/LL\\/SBY\\/VI-2026\\/detail?req=01a210e8-3c09-706c-afe1-cfdfa6d6fc08","entity_type":"ship_request","entity_id":"01a210e8-3c09-706c-afe1-cfdfa6d6fc08","request_number":"PGJ-2026-0019","ship_name":"KM SURYA PESONA","ship_image":null,"status":"Menunggu Approval","created_at":"2026-11-25T11:13:04+07:00","title":"Pengajuan baru PGJ-2026-0019","message":"Pak Prima mengirim pengajuan untuk KM SURYA PESONA dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	\N	2026-11-25 11:13:04	2026-11-25 11:13:04
f38f0404-5c7c-4185-af4f-5672cd352a9f	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a210e9-a1fd-70b5-919b-b36a43f35f77","entity_type":"ship_request","entity_id":"01a210e9-a1fd-70b5-919b-b36a43f35f77","request_number":"PGJ-2026-0020","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval","created_at":"2026-11-25T11:14:36+07:00","title":"Pengajuan baru PGJ-2026-0020","message":"Pak Prima mengirim pengajuan untuk KM PUTRA KUSUMA dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	\N	2026-11-25 11:14:36	2026-11-25 11:14:36
7d229009-3149-490b-b9b9-0681dcd84eee	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a210e9-ebce-7220-9e15-936a92f36945","entity_type":"ship_request","entity_id":"01a210e9-ebce-7220-9e15-936a92f36945","request_number":"PGJ-2026-0021","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval","created_at":"2026-11-25T11:14:55+07:00","title":"Pengajuan baru PGJ-2026-0021","message":"Pak Prima mengirim pengajuan untuk KM PUTRA KUSUMA dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	\N	2026-11-25 11:14:55	2026-11-25 11:14:55
4b07d932-4eda-42ea-ad62-10f140a533f1	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a210ef-2302-7052-a018-e8498cc09da1","entity_type":"ship_request","entity_id":"01a210ef-2302-7052-a018-e8498cc09da1","request_number":"PGJ-2026-0022","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval","created_at":"2026-11-25T11:20:37+07:00","title":"Pengajuan baru PGJ-2026-0022","message":"Pak Prima mengirim pengajuan untuk KM PUTRA KUSUMA dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	2026-11-25 11:30:03	2026-11-25 11:20:37	2026-11-25 11:30:03
51edfdf8-cc4f-4bfc-bbd1-b2493af11857	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a210ef-7ba4-7132-8f8f-0211bf1f55e6","entity_type":"ship_request","entity_id":"01a210ef-7ba4-7132-8f8f-0211bf1f55e6","request_number":"PGJ-2026-0023","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval","created_at":"2026-11-25T11:20:59+07:00","title":"Pengajuan baru PGJ-2026-0023","message":"Pak Prima mengirim pengajuan untuk KM PUTRA KUSUMA dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	2026-11-25 11:30:03	2026-11-25 11:20:59	2026-11-25 11:30:03
498bc7ec-aac4-4b1c-aab9-a5be3a132b25	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a210ef-d1ad-700b-b725-13ae295a13e2","entity_type":"ship_request","entity_id":"01a210ef-d1ad-700b-b725-13ae295a13e2","request_number":"PGJ-2026-0024","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval","created_at":"2026-11-25T11:21:21+07:00","title":"Pengajuan baru PGJ-2026-0024","message":"Pak Prima mengirim pengajuan untuk KM PUTRA KUSUMA dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	2026-11-25 11:30:03	2026-11-25 11:21:21	2026-11-25 11:30:03
88e502fc-14b5-4729-ba1b-5aa3fa14db51	workflow-action	App\\Models\\User	2	{"url":"\\/approvals\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail","entity_type":"ship_request_batch","entity_id":"01a210ef-2302-7052-a018-e8498cc09da1","entity_ids":["01a210ef-2302-7052-a018-e8498cc09da1","01a210ef-7ba4-7132-8f8f-0211bf1f55e6","01a210ef-d1ad-700b-b725-13ae295a13e2"],"job_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","request_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-11-25T11:30:03+07:00","title":"Persetujuan baru (JOB-185\\/ARM\\/KBM\\/XI\\/2026)","message":"Bu Titik meneruskan 3 pengajuan (3 item) untuk kapal KM PUTRA KUSUMA (JOB-185\\/ARM\\/KBM\\/XI\\/2026) untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-11-26 15:54:42	2026-11-25 11:30:03	2026-11-26 15:54:42
bc1c79aa-6695-4598-8408-9cf7d7b3e565	workflow-action	App\\Models\\User	2	{"url":"\\/approvals\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a20ba1-36f1-7120-a61a-43612c14ba7f","entity_type":"ship_request","entity_id":"01a20ba1-36f1-7120-a61a-43612c14ba7f","request_number":"PGJ-2026-0018","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-11-24T10:38:33+07:00","title":"Persetujuan baru PGJ-2026-0018","message":"Bu Titik meneruskan pengajuan KM PUTRA KUSUMA (1 item) untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-11-26 15:54:42	2026-11-24 10:38:33	2026-11-26 15:54:42
b70d09b4-69d8-421e-b1be-8a352bf2c0cf	workflow-action	App\\Models\\User	4	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail","entity_type":"ship_request_batch","entity_id":"01a210ef-d1ad-700b-b725-13ae295a13e2","entity_ids":["01a210ef-d1ad-700b-b725-13ae295a13e2","01a210ef-7ba4-7132-8f8f-0211bf1f55e6","01a210ef-2302-7052-a018-e8498cc09da1"],"job_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","request_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Disetujui","created_at":"2026-11-26T15:54:42+07:00","title":"Status pengajuan (3 pengajuan)","message":"Direktur telah memutuskan 3 pengajuan untuk KM PUTRA KUSUMA: disetujui. 4 item disetujui dan 0 item dikembalikan ke Admin.","action_label":"Lihat status","action_required":false,"tone":"green"}	\N	2026-11-26 15:54:42	2026-11-26 15:54:42
a4cd3f74-60c0-4bfe-946a-300da4244dd3	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail?req=01a22a79-b9cf-7003-96d6-d0c3bf27e930","entity_type":"ship_request","entity_id":"01a22a79-b9cf-7003-96d6-d0c3bf27e930","request_number":"PGJ-2026-0025","ship_name":"MT. NAKAEI","ship_image":null,"status":"Menunggu Approval","created_at":"2026-11-30T10:22:30+07:00","title":"Pengajuan baru PGJ-2026-0025","message":"Pak Prima mengirim pengajuan untuk MT. NAKAEI dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	\N	2026-11-30 10:22:30	2026-11-30 10:22:30
f46cdf7e-822a-454d-9f3e-3da76c38af1d	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail","entity_type":"ship_request_batch","entity_id":"01a210ef-d1ad-700b-b725-13ae295a13e2","entity_ids":["01a210ef-d1ad-700b-b725-13ae295a13e2","01a210ef-7ba4-7132-8f8f-0211bf1f55e6","01a210ef-2302-7052-a018-e8498cc09da1","01a20ba1-36f1-7120-a61a-43612c14ba7f"],"job_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","request_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Disetujui","created_at":"2026-11-26T15:54:42+07:00","title":"Keputusan Direktur (JOB-185\\/ARM\\/KBM\\/XI\\/2026)","message":"Direktur telah memutuskan 4 pengajuan untuk kapal KM PUTRA KUSUMA (JOB-185\\/ARM\\/KBM\\/XI\\/2026): disetujui. 4 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	2026-11-30 14:23:36	2026-11-26 15:54:42	2026-11-30 14:23:36
ba4f8e88-baae-4336-98bf-e4e997657c8f	workflow-action	App\\Models\\User	2	{"url":"\\/approvals?tab=menunggu","entity_type":"ship_request_batch","entity_id":"01a22aae-96d2-72f7-bb79-07f436722c2f","entity_ids":["01a22aae-96d2-72f7-bb79-07f436722c2f","01a22aae-96f3-73ce-a078-e25f96d53109"],"job_number":null,"request_number":"PGJ-2026-0026","ship_name":"2 kapal","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-11-30T14:23:36+07:00","title":"Persetujuan baru 2 pengajuan","message":"Bu Titik meneruskan 2 pengajuan (3 item) untuk 2 kapal untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-11-30 15:23:42	2026-11-30 14:23:36	2026-11-30 15:23:42
c1091233-6798-44a4-a266-c249a8580a5e	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-SPK\\/04\\/IBW\\/XII\\/2026\\/detail?req=01a26803-db94-70ac-a1fa-2dd784f2ae65","entity_type":"ship_request","entity_id":"01a26803-db94-70ac-a1fa-2dd784f2ae65","request_number":"PGJ-2026-0041","ship_name":"KM. KARYA NUSANTARA 88","ship_image":"\\/storage\\/sja\\/vessels\\/fH0cuywUk8EU1XvmaWRAWOlgcbMueYJ0trrAxZf6.jpg","status":"Menunggu Approval","created_at":"2026-12-12T09:10:13+07:00","title":"Pengajuan baru PGJ-2026-0041","message":"Pak Prima mengirim pengajuan untuk KM. KARYA NUSANTARA 88 dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	\N	2026-12-12 09:10:13	2026-12-12 09:10:13
157447b4-2502-4c64-9bb5-59d125eaa3fd	workflow-action	App\\Models\\User	2	{"url":"\\/approvals?tab=menunggu","entity_type":"ship_request_batch","entity_id":"01a2343a-cb38-7143-9684-2f108a9b2f8d","entity_ids":["01a2343a-cb38-7143-9684-2f108a9b2f8d","01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c","01a2343d-7e16-703e-9856-640cba4765f6","01a234e0-ad5b-7182-a04b-2cbb4af732b6"],"job_number":null,"request_number":"PGJ-2026-0028","ship_name":"2 kapal","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-12-02T13:31:17+07:00","title":"Persetujuan baru 4 pengajuan","message":"Bu Titik meneruskan 4 pengajuan (7 item) untuk 2 kapal untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-12-02 20:01:15	2026-12-02 13:31:17	2026-12-02 20:01:15
f9fa4503-fa4d-4827-ac4f-64d3b0452439	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail?req=01a2343a-cb38-7143-9684-2f108a9b2f8d","entity_type":"ship_request","entity_id":"01a2343a-cb38-7143-9684-2f108a9b2f8d","request_number":"PGJ-2026-0028","ship_name":"MT. NAKAEI","ship_image":null,"status":"Disetujui","created_at":"2026-12-02T20:01:26+07:00","title":"Keputusan Direktur PGJ-2026-0028","message":"Pengajuan MT. NAKAEI disetujui. 2 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	\N	2026-12-02 20:01:26	2026-12-02 20:01:26
ad0feea5-65f3-42e3-8dc7-d495fb620b11	workflow-action	App\\Models\\User	2	{"url":"\\/approvals\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail?req=01a244e4-1f28-71ee-b348-09bf13d01d03","entity_type":"ship_request","entity_id":"01a244e4-1f28-71ee-b348-09bf13d01d03","request_number":"PGJ-2026-0032","ship_name":"MT. NAKAEI","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-12-05T13:33:27+07:00","title":"Persetujuan baru PGJ-2026-0032","message":"Bu Titik meneruskan pengajuan MT. NAKAEI (3 item) untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-12-05 14:14:23	2026-12-05 13:33:27	2026-12-05 14:14:23
2fc54824-4016-4367-87ff-512ebceabed9	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail?req=01a244e4-1f28-71ee-b348-09bf13d01d03","entity_type":"ship_request","entity_id":"01a244e4-1f28-71ee-b348-09bf13d01d03","request_number":"PGJ-2026-0032","ship_name":"MT. NAKAEI","ship_image":null,"status":"Disetujui","created_at":"2026-12-05T14:14:23+07:00","title":"Keputusan Direktur PGJ-2026-0032","message":"Pengajuan MT. NAKAEI disetujui. 3 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	\N	2026-12-05 14:14:23	2026-12-05 14:14:23
60c17cd4-9de8-48fe-af11-294d47a0c6ba	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail?req=01a24e2e-1ac5-7103-9056-f0b07caa7bcb","entity_type":"ship_request","entity_id":"01a24e2e-1ac5-7103-9056-f0b07caa7bcb","request_number":"PGJ-2026-0033","ship_name":"MT. NAKAEI","ship_image":null,"status":"Menunggu Approval","created_at":"2026-12-07T08:46:14+07:00","title":"Pengajuan baru PGJ-2026-0033","message":"Pak Prima mengirim pengajuan untuk MT. NAKAEI dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	2026-12-09 15:08:49	2026-12-07 08:46:14	2026-12-09 15:08:49
42837f12-f10d-4cd5-98a0-857c4352b99a	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail?req=01a24e2e-dbbb-7342-a83e-c9f53c00d98e","entity_type":"ship_request","entity_id":"01a24e2e-dbbb-7342-a83e-c9f53c00d98e","request_number":"PGJ-2026-0034","ship_name":"MT. NAKAEI","ship_image":null,"status":"Menunggu Approval","created_at":"2026-12-07T08:47:03+07:00","title":"Pengajuan baru PGJ-2026-0034","message":"Pak Prima mengirim pengajuan untuk MT. NAKAEI dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	2026-12-09 15:08:49	2026-12-07 08:47:03	2026-12-09 15:08:49
759d40e1-043b-45ef-90d7-6c9fc6178f1e	workflow-action	App\\Models\\User	2	{"url":"\\/approvals\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail","entity_type":"ship_request_batch","entity_id":"01a24e2e-1ac5-7103-9056-f0b07caa7bcb","entity_ids":["01a24e2e-1ac5-7103-9056-f0b07caa7bcb","01a24e2e-dbbb-7342-a83e-c9f53c00d98e","01a259cf-eadb-7111-97b4-63e65a2130a6"],"job_number":"JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043","request_number":"JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043","ship_name":"MT. NAKAEI","ship_image":null,"status":"Menunggu Approval Direktur","created_at":"2026-12-09T15:08:49+07:00","title":"Persetujuan baru (JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043)","message":"Bu Titik meneruskan 3 pengajuan (3 item) untuk kapal MT. NAKAEI (JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043) untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-12-09 17:00:42	2026-12-09 15:08:49	2026-12-09 17:00:42
9dc7410c-9a0a-470a-beb4-a5514ce8396e	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail","entity_type":"ship_request_batch","entity_id":"01a259cf-eadb-7111-97b4-63e65a2130a6","entity_ids":["01a259cf-eadb-7111-97b4-63e65a2130a6","01a24e2e-dbbb-7342-a83e-c9f53c00d98e","01a24e2e-1ac5-7103-9056-f0b07caa7bcb"],"job_number":"JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043","request_number":"JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043","ship_name":"MT. NAKAEI","ship_image":null,"status":"Disetujui","created_at":"2026-12-09T17:00:42+07:00","title":"Keputusan Direktur (JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043)","message":"Direktur telah memutuskan 3 pengajuan untuk kapal MT. NAKAEI (JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043): disetujui. 3 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	\N	2026-12-09 17:00:42	2026-12-09 17:00:42
78fa4237-a0f0-4433-859e-612961f040c8	workflow-action	App\\Models\\User	4	{"url":"\\/requests\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail","entity_type":"ship_request_batch","entity_id":"01a24e2e-dbbb-7342-a83e-c9f53c00d98e","entity_ids":["01a24e2e-dbbb-7342-a83e-c9f53c00d98e","01a24e2e-1ac5-7103-9056-f0b07caa7bcb"],"job_number":"JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043","request_number":"JOB-AGEN\\/022-ISO\\/XI\\/2026 V-043","ship_name":"MT. NAKAEI","ship_image":null,"status":"Disetujui","created_at":"2026-12-09T17:00:42+07:00","title":"Status pengajuan (2 pengajuan)","message":"Direktur telah memutuskan 2 pengajuan untuk MT. NAKAEI: disetujui. 3 item disetujui dan 0 item dikembalikan ke Admin.","action_label":"Lihat status","action_required":false,"tone":"green"}	\N	2026-12-09 17:00:42	2026-12-09 17:00:42
61368969-cc08-489c-982d-f4a715b07346	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail","entity_type":"ship_request_batch","entity_id":"01a234e0-ad5b-7182-a04b-2cbb4af732b6","entity_ids":["01a234e0-ad5b-7182-a04b-2cbb4af732b6","01a2343d-7e16-703e-9856-640cba4765f6","01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c"],"job_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","request_number":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Disetujui","created_at":"2026-12-02T20:01:15+07:00","title":"Keputusan Direktur (JOB-185\\/ARM\\/KBM\\/XI\\/2026)","message":"Direktur telah memutuskan 3 pengajuan untuk kapal KM PUTRA KUSUMA (JOB-185\\/ARM\\/KBM\\/XI\\/2026): disetujui. 5 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	2026-12-10 14:34:49	2026-12-02 20:01:15	2026-12-10 14:34:49
31243c33-b703-4846-afbc-9fbf09516f7f	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a1f19e-dd9c-73be-b373-50f4462328a9","entity_type":"ship_request","entity_id":"01a1f19e-dd9c-73be-b373-50f4462328a9","request_number":"PGJ-2026-0016","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Disetujui","created_at":"2026-11-19T11:18:05+07:00","title":"Keputusan Direktur PGJ-2026-0016","message":"Pengajuan KM PUTRA KUSUMA disetujui. 1 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	2026-12-10 14:34:49	2026-11-19 11:18:05	2026-12-10 14:34:49
e6d334cf-1c2f-454c-9007-c663c22c9444	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a20658-89f0-7004-97d4-ae0da811d3da","entity_type":"ship_request","entity_id":"01a20658-89f0-7004-97d4-ae0da811d3da","request_number":"PGJ-2026-0017","ship_name":"KM PUTRA KUSUMA","ship_image":null,"status":"Disetujui","created_at":"2026-11-23T11:52:13+07:00","title":"Keputusan Direktur PGJ-2026-0017","message":"Pengajuan KM PUTRA KUSUMA disetujui. 1 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	2026-12-10 14:34:49	2026-11-23 11:52:13	2026-12-10 14:34:49
62c94cd4-37d8-4ad4-88bd-72e3743348db	workflow-action	App\\Models\\User	4	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a20658-89f0-7004-97d4-ae0da811d3da","entity_type":"ship_request","entity_id":"01a20658-89f0-7004-97d4-ae0da811d3da","request_number":"PGJ-2026-0017","ship_name":"KM PUTRA KUSUMA","ship_image":"\\/storage\\/sja\\/vessels\\/qJjpkJrlYIAKGpZG1tirDTpyELRAxXTWW3PzYMFJ.jpg","status":"Selesai","created_at":"2026-12-10T14:34:49+07:00","title":"Pengajuan Selesai","message":"Bu Titik memperbarui pengajuan PGJ-2026-0017 untuk KM PUTRA KUSUMA.","action_label":"Lihat pengajuan","action_required":false,"tone":"green"}	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
f79bc060-11c9-4943-87c7-9258528addfa	workflow-action	App\\Models\\User	4	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a210ef-2302-7052-a018-e8498cc09da1","entity_type":"ship_request","entity_id":"01a210ef-2302-7052-a018-e8498cc09da1","request_number":"PGJ-2026-0022","ship_name":"KM PUTRA KUSUMA","ship_image":"\\/storage\\/sja\\/vessels\\/qJjpkJrlYIAKGpZG1tirDTpyELRAxXTWW3PzYMFJ.jpg","status":"Selesai","created_at":"2026-12-10T14:34:49+07:00","title":"Pengajuan Selesai","message":"Bu Titik memperbarui pengajuan PGJ-2026-0022 untuk KM PUTRA KUSUMA.","action_label":"Lihat pengajuan","action_required":false,"tone":"green"}	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
ec1fcaa2-ce50-481d-b275-ba7833878359	workflow-action	App\\Models\\User	4	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a210ef-7ba4-7132-8f8f-0211bf1f55e6","entity_type":"ship_request","entity_id":"01a210ef-7ba4-7132-8f8f-0211bf1f55e6","request_number":"PGJ-2026-0023","ship_name":"KM PUTRA KUSUMA","ship_image":"\\/storage\\/sja\\/vessels\\/qJjpkJrlYIAKGpZG1tirDTpyELRAxXTWW3PzYMFJ.jpg","status":"Selesai","created_at":"2026-12-10T14:34:49+07:00","title":"Pengajuan Selesai","message":"Bu Titik memperbarui pengajuan PGJ-2026-0023 untuk KM PUTRA KUSUMA.","action_label":"Lihat pengajuan","action_required":false,"tone":"green"}	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
8c163db9-4775-464a-aeb4-10ef9d0bc4c2	workflow-action	App\\Models\\User	4	{"url":"\\/requests\\/JOB-185\\/ARM\\/KBM\\/XI\\/2026\\/detail?req=01a210ef-d1ad-700b-b725-13ae295a13e2","entity_type":"ship_request","entity_id":"01a210ef-d1ad-700b-b725-13ae295a13e2","request_number":"PGJ-2026-0024","ship_name":"KM PUTRA KUSUMA","ship_image":"\\/storage\\/sja\\/vessels\\/qJjpkJrlYIAKGpZG1tirDTpyELRAxXTWW3PzYMFJ.jpg","status":"Selesai","created_at":"2026-12-10T14:34:49+07:00","title":"Pengajuan Selesai","message":"Bu Titik memperbarui pengajuan PGJ-2026-0024 untuk KM PUTRA KUSUMA.","action_label":"Lihat pengajuan","action_required":false,"tone":"green"}	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
19b56fa6-17fe-47c3-8685-3268f0e41eb3	workflow-action	App\\Models\\User	3	{"url":"\\/requests?tab=diproses","entity_type":"ship_request_batch","entity_id":"01a22aae-96d2-72f7-bb79-07f436722c2f","entity_ids":["01a22aae-96d2-72f7-bb79-07f436722c2f","01a22aae-96f3-73ce-a078-e25f96d53109"],"job_number":null,"request_number":"PGJ-2026-0026","ship_name":"2 kapal","ship_image":null,"status":"Disetujui","created_at":"2026-11-30T15:23:42+07:00","title":"Keputusan Direktur 2 pengajuan","message":"Direktur telah memutuskan 2 pengajuan untuk 2 kapal: disetujui. 3 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	2026-12-10 14:34:49	2026-11-30 15:23:42	2026-12-10 14:34:49
56a6bead-398c-4a67-b7e0-ca68bc5f5137	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-AGEN\\/022-ISO\\/XI\\/2026%20V-043\\/detail?req=01a26802-9e99-73e6-88d9-2a867bf4cf20","entity_type":"ship_request","entity_id":"01a26802-9e99-73e6-88d9-2a867bf4cf20","request_number":"PGJ-2026-0039","ship_name":"MT. NAKAEI","ship_image":"\\/storage\\/sja\\/vessels\\/QQDXq0e3K6JIh3QEW23HAoJkEqiQINPOl22qcAaf.webp","status":"Menunggu Approval","created_at":"2026-12-12T09:08:51+07:00","title":"Pengajuan baru PGJ-2026-0039","message":"Pak Prima mengirim pengajuan untuk MT. NAKAEI dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	\N	2026-12-12 09:08:51	2026-12-12 09:08:51
c52c70c4-8290-4838-a26b-0664a88f48d9	workflow-action	App\\Models\\User	3	{"url":"\\/requests\\/JOB-09\\/SPK\\/IBW\\/XII\\/2026\\/detail?req=01a26803-42a6-7088-8952-62ccb7a44d35","entity_type":"ship_request","entity_id":"01a26803-42a6-7088-8952-62ccb7a44d35","request_number":"PGJ-2026-0040","ship_name":"KM. GRESIK NIAGA","ship_image":"\\/storage\\/sja\\/vessels\\/dcv6hoNjlO6dy6ETIYi9uojRlOIIeuUVbEUZtEJr.jpg","status":"Menunggu Approval","created_at":"2026-12-12T09:09:33+07:00","title":"Pengajuan baru PGJ-2026-0040","message":"Pak Prima mengirim pengajuan untuk KM. GRESIK NIAGA dan menunggu pemeriksaan Admin.","action_label":"Periksa pengajuan","action_required":true,"tone":"blue"}	\N	2026-12-12 09:09:33	2026-12-12 09:09:33
5c76f710-383d-432a-9326-3355ac471d31	workflow-action	App\\Models\\User	2	{"url":"\\/approvals?tab=menunggu","entity_type":"ship_request_batch","entity_id":"01a25f05-9b39-72af-a5b7-b3df6675737f","entity_ids":["01a25f05-9b39-72af-a5b7-b3df6675737f","01a25f05-9b50-7257-b16c-6614d5d9eb8c"],"job_number":null,"request_number":"PGJ-2026-0037","ship_name":"2 kapal","ship_image":"\\/storage\\/sja\\/vessels\\/dcv6hoNjlO6dy6ETIYi9uojRlOIIeuUVbEUZtEJr.jpg","status":"Menunggu Approval Direktur","created_at":"2026-12-10T15:28:55+07:00","title":"Persetujuan baru 2 pengajuan","message":"Bu Titik meneruskan 2 pengajuan (5 item) untuk 2 kapal untuk keputusan Direktur.","action_label":"Buka persetujuan","action_required":true,"tone":"blue"}	2026-12-12 13:26:52	2026-12-10 15:28:55	2026-12-12 13:26:52
93dcdc67-a9be-4b63-9c47-adfbbcca070b	workflow-action	App\\Models\\User	3	{"url":"\\/requests?tab=diproses","entity_type":"ship_request_batch","entity_id":"01a25f05-9b39-72af-a5b7-b3df6675737f","entity_ids":["01a25f05-9b39-72af-a5b7-b3df6675737f","01a25f05-9b50-7257-b16c-6614d5d9eb8c","01a25edf-d26f-716f-9e8c-13933f6d8d82"],"job_number":null,"request_number":"PGJ-2026-0037","ship_name":"3 kapal","ship_image":"\\/storage\\/sja\\/vessels\\/dcv6hoNjlO6dy6ETIYi9uojRlOIIeuUVbEUZtEJr.jpg","status":"Disetujui","created_at":"2026-12-12T13:26:52+07:00","title":"Keputusan Direktur 3 pengajuan","message":"Direktur telah memutuskan 3 pengajuan untuk 3 kapal: disetujui. 6 item disetujui dan 0 item dikembalikan ke Admin. Admin perlu menindaklanjuti hasil keputusan.","action_label":"Tindak lanjuti","action_required":true,"tone":"blue"}	\N	2026-12-12 13:26:52	2026-12-12 13:26:52
\.


--
-- Data for Name: operational_activities; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.operational_activities (id, activity_date, activity_time, location_name, latitude, longitude, is_vessel_related, ship_id, port_call_id, request_id, category, title, detail, photos, created_by, created_at, updated_at, deleted_at, vessel_position, cargo_activity, cargo_quantity, cargo_unit, progress_percent, constraints, next_plan, custom_ship_name) FROM stdin;
01a1ecd2-b40a-7113-af92-9aa480656c34	2026-11-18	10:58	Dermaga Wilmar	-7.1525684	112.6575424	t	\N	\N	\N	Bongkar Muat	MUAT PUPUK / 3.450 TON	KM. AK\r\nSandar Jetty Wilmar D3, tgl 15/11/2026, pkl 23.00 lt. \r\nKegiatan : Muat Pupuk / 3.450 Ton\r\nPBM        : PT. SBS\r\nTermuat  : 1.943 Ton\r\nBalance   : 1.507 Ton	["\\/storage\\/activities\\/hlGpqbq76KajNiC8y7YKM6541SbWQzmvOlybtgnN.jpg"]	4	2026-11-18 11:03:14	2026-11-23 10:01:01	2026-11-23 10:01:01	berthed	tidak_ada	\N	\N	\N	\N	\N	KM. AK
01a1ecdb-add4-719e-b2bd-2987b81e5331	2026-11-18	11:10	Dermaga Wilmar	-7.1525728	112.6575474	t	\N	\N	\N	Bongkar Muat	Bongkar Palm Kernel / 2.500 Ton	KM. SUMIEI\r\nSandar Jetty Wilmar D5, tgl 16/11/2026, pkl 01.20 lt. \r\nCargo : Palm Kernel / 2500 Ton\r\nPBM  : PT. SBL\r\nTerbongkar : 1.938, 37 Ton\r\nBalance       : 561,63 Ton	["\\/storage\\/activities\\/NWzH4sypPitpYGrpKSMQZZ73Yot5bAjHnobnC73i.jpg"]	4	2026-11-18 11:13:02	2026-11-23 10:28:34	2026-11-23 10:28:34	berthed	tidak_ada	\N	\N	\N	\N	\N	KM. SUMIEI
01a1ece0-a0c7-73bf-9904-1eddc04b85c1	2026-11-18	11:15	REDE GRESIK	-7.1525699	112.6575363	t	\N	\N	\N	Kegiatan Kapal	Labuh, menunggu antrian sandar	KM. Trijaya Lestari\r\nLabuh Rede Gresik, tgl 12/11/2026, pkl 03.00 lt. \r\nLast Port : Sampit \r\nCargo : Palm Kernel /1.500 Ton\r\nMenunggu antrian sandar bongkar di Wilmar.	["\\/storage\\/activities\\/vxgKzVOPyzGHJzUts9n6PaBVz3O2yTO3CCDy5KTA.jpg","\\/storage\\/activities\\/TpdLz7eLPRBjv6OpZQjPwTni9SR5w1H96kmfCMP7.jpg"]	4	2026-11-18 11:18:26	2026-11-23 10:28:36	2026-11-23 10:28:36	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a1ece8-4916-7204-a16c-3ccef677113f	2026-11-18	11:19	REDE GRESIK	-7.1525598	112.6575401	t	\N	\N	\N	Kegiatan Kapal	Labuh, menunggu antrian sandar muat.	KM. Sarana Sukses\r\nLabuh Rede Gresik tgl 17/11/2026, pkl 09.20 lt. \r\nLast Port : Lembar \r\nMenunggu antrian sandar muat di Pelabuhan Umum Gresik.	["\\/storage\\/activities\\/Y5sU70UrLJjnG5FMkrYQboJtcKPzw9PSVe09j2oe.jpg","\\/storage\\/activities\\/4yc4gpYEz4bmcwuALuydoN2LJGFWqih9gHAaME87.jpg"]	4	2026-11-18 11:26:48	2026-11-23 10:28:39	2026-11-23 10:28:39	\N	tidak_ada	\N	\N	\N	\N	\N	KM. SARANA SUKSES
01a1ecef-107f-7207-83f0-0ae86f99ce3e	2026-11-18	11:30	REDE GRESIK	-7.1526898	112.6576845	t	01a1eca3-786c-7230-bd66-8858f58662a3	01a1eca4-e494-73fd-830a-a898f8d36815	\N	Kegiatan Kapal	Rencana muat Semen / 700 Ton	KM. PUTRA KUSUMA\r\nLabuh Rede Gresik tgl 17/11/2026, pkl 18.00 lt\r\nMenunggu info muat dari Owner.	["\\/storage\\/activities\\/34b35OLHBMl9WlemyniOycmDJPVES3dl5HUB75vb.jpg","\\/storage\\/activities\\/eeIlzFRnBGcZ0ykkZBmk1BGQrtEaK9hLnh9MxP8E.jpg"]	4	2026-11-18 11:34:12	2026-11-23 10:28:42	2026-11-23 10:28:42	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a1ecf2-98ed-7181-86a3-a95af9af70c7	2026-11-18	11:35	SURABAYA	-7.1525809	112.6575599	t	01a1ec9a-f215-734c-8007-fb16912cb79d	\N	\N	Kegiatan Kapal	Rencana muat Batu Kapur /2.600 Ton	KM. Surya Pesona. \r\nSPK sdh terbit, masih menunggu kapal geser dari Surabaya ke Gresik.	["\\/storage\\/activities\\/0Eq4awbybAOucLOVxajVUUyzBpk4yRAP2QtPxCJX.jpg"]	4	2026-11-18 11:38:04	2026-11-23 10:28:44	2026-11-23 10:28:44	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a2067c-f0ab-7309-bd14-4fba0205a9df	2026-11-23	10:38	REDE GRESIK	-7.1392820	112.6214600	t	01a1eca3-786c-7230-bd66-8858f58662a3	01a1eca4-e494-73fd-830a-a898f8d36815	\N	Kegiatan Kapal	LABUH, RENCANA MUAT SEMEN / 700 TON	KM. PUTRA KUSUMA\r\nLabuh Rede Gresik tgl 17/11/2026, pkl 18.00 lt\r\nKapal masih perbaikan pengelasan crane.	["\\/storage\\/activities\\/ltzXFUYekKi5wujL5Va1nA9VIDRnSrlfMFbWYlTB.jpg"]	4	2026-11-23 10:39:41	2026-12-01 13:57:49	2026-12-01 13:57:49	berthed	tidak_ada	\N	\N	\N	\N	\N	\N
01a2067b-d7b2-72c3-8df5-e4e5e8645b6c	2026-11-23	10:35	JETTY PETROKIMIA	-7.1392820	112.6214600	t	\N	\N	\N	Bongkar Muat	MUAT PUPUK / 2.300 TON	KM. SARANA SUKSES \r\nSandar Jetty Petrokimia dlm selatan tgl 23/11/2026, pkl 03. 55 lt.\r\nPBM : SBL \r\nBalance : 2.300 Ton	["\\/storage\\/activities\\/iHcUGlyDXzucidlQfwZNsbyAWsyCDNVC8cduNrIk.jpg"]	4	2026-11-23 10:38:29	2026-12-01 13:57:51	2026-12-01 13:57:51	berthed	tidak_ada	\N	\N	\N	\N	\N	KM. SARANA SUKSES
01a20679-51b7-7011-bc54-46f2dadef75e	2026-11-23	10:30	REDE GRESIK	-7.1392820	112.6214600	t	\N	\N	\N	Kegiatan Kapal	LABUH, MENUNGGU ANTRIAN SANDAR BONGKAR	KM. Trijaya Lestari\r\nLabuh Rede Gresik, tgl 12/11/2026, pkl 03.00 lt.\r\nLast Port : Sampit\r\nCargo : Palm Kernel /1.500 Ton\r\nDiplot sandar di wilmar jetty D menggantikan KM. Bahari 25, estimasi 4 harian lg.	["\\/storage\\/activities\\/cec4ICnBv24NjaQJxvWpTG4ufQhpehvL3bGmna00.jpg","\\/storage\\/activities\\/Jx16vxWy0SkQLSVNtUwj9flMVCcReqXn3ccIghrY.jpg"]	4	2026-11-23 10:35:43	2026-12-01 13:57:53	2026-12-01 13:57:53	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a20674-b8f6-730d-8988-874883d1ebc3	2026-11-23	10:00	REDE GRESIK	-7.1392820	112.6214600	t	\N	\N	\N	Kegiatan Kapal	LABUH, MENUNGGU ANTRIAN SANDAR & PERBAIKAN	KM. SUMIEI\r\nSelesai Bongkar, labuh tgl 19/11/2026. pkl 13.45 lt.\r\nMenunggu selesai perbaikan, estimasi selesai hari ini.	["\\/storage\\/activities\\/WpfuECp3UahcmwaWSscfSnyS6XyQiLT2WqTnU3em.jpg"]	4	2026-11-23 10:30:42	2026-12-01 13:57:54	2026-12-01 13:57:54	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. SUMIEI
01a1f6be-b831-711b-8a34-76cd7b434c2c	2026-11-20	09:16	REDE SURABAYA	-7.1391801	112.6213602	t	01a1ec9a-f215-734c-8007-fb16912cb79d	\N	\N	Kegiatan Kapal	RENCANA MUAT BATU KAPUR / 2.600 TON	KM. Surya Pesona.\r\nSPK sdh terbit, masih menunggu kapal geser dari Surabaya ke Gresik.	["\\/storage\\/activities\\/twptJEXUDsEGTnHAoJw2FzNBpLTa37iShmIcayrA.jpg"]	4	2026-11-20 09:17:36	2026-12-01 13:57:56	2026-12-01 13:57:56	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a1f6bd-82f8-73bd-a540-88b4ec26c36c	2026-11-20	09:14	REDE GRESIK	-7.1391801	112.6213602	t	01a1eca3-786c-7230-bd66-8858f58662a3	01a1eca4-e494-73fd-830a-a898f8d36815	\N	Kegiatan Kapal	LABUH, RENCANA MUAT SEMEN / 700 TON	KM. PUTRA KUSUMA\r\nLabuh Rede Gresik tgl 17/11/2026, pkl 18.00 lt\r\nMenunggu info muat dari Owner.	["\\/storage\\/activities\\/FUNTmpTrCMrbh1A7tnqQoMmwc7cfacI440IMatWr.jpg","\\/storage\\/activities\\/ah7UgAD0PA4f8ZyruRi0d5cT9R9gzXmzNgo0ZTNv.jpg"]	4	2026-11-20 09:16:17	2026-12-01 13:57:57	2026-12-01 13:57:57	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a1f6bb-ef72-73c5-85f6-9b0edfb2008a	2026-11-20	09:12	REDE GRESIK	-7.1391801	112.6213602	t	\N	\N	\N	Kegiatan Kapal	LABUH, MENUNGGU ANTRIAN SANDAR MUAT.	KM. Sarana Sukses\r\nLabuh Rede Gresik tgl 17/11/2026, pkl 09.20 lt.\r\nLast Port : Lembar\r\nMenunggu antrian sandar muat di Pelabuhan Umum Gresik.	["\\/storage\\/activities\\/LQ5L9PyKYma7aTdnfrUR6WkBbZh4tzDs0CIhMO6H.jpg"]	4	2026-11-20 09:14:34	2026-12-01 13:57:59	2026-12-01 13:57:59	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. SARANA SUKSES
01a1f6b6-4492-73d1-ac42-28be8c47ac4e	2026-11-20	09:02	REDE GRESIK	-7.1391801	112.6213602	t	\N	\N	\N	Kegiatan Kapal	LABUH, MENUNGGU ANTRIAN SANDAR & PERBAIKAN	KM. SUMIEI\r\nSelesai Bongkar, labuh tgl 19/11/2026. pkl 13.45 lt. \r\nMenunggu antrian sandar & proses perbaikan estimasi 2-3 hari.	["\\/storage\\/activities\\/f22DyzICyCQG8dMEQ8J97w9Ag6ht0zDeMi48XH8r.jpg","\\/storage\\/activities\\/ctAsyrITw1nKfUbUspgslxt0RWH2ayogqUF0SGXK.jpg","\\/storage\\/activities\\/bbJcLc6U4rvqsVC1lZ4dZNsknnN7YQIFxKCCd9C9.jpg"]	4	2026-11-20 09:08:22	2026-12-01 13:58:02	2026-12-01 13:58:02	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. SUMIEI
01a1f6b0-c537-716a-b231-077f35a8c870	2026-11-20	08:55	Dermaga Wilmar	-7.1391801	112.6213602	t	\N	\N	\N	Bongkar Muat	MUAT PUPUK / 3.450 Ton	KM. AK\r\nSandar Jetty Wilmar D3, tgl 15/11/2026, pkl 23.00 lt.\r\nKegiatan : Muat Pupuk / 3.450 Ton\r\nPBM : PT. SBS\r\nTermuat : 3.211 Ton\r\nBalance : 239 Ton\r\nKendala : Cuaca Hujan	["\\/storage\\/activities\\/9ja8QKAIOanHGEgctoGhtjARseBG6IGxqAnOkWlj.jpg","\\/storage\\/activities\\/o5YGyPQ5GCBSDlRxRJEDWSl5nMgjlMnNNfajFUdG.jpg"]	4	2026-11-20 09:02:22	2026-12-01 13:58:04	2026-12-01 13:58:04	berthed	tidak_ada	\N	\N	\N	\N	\N	KM. AK
01a20b55-2293-70fd-960d-50a48444d449	2026-11-24	09:12	REDE SURABAYA	-7.1392820	112.6214600	t	01a1ec9a-f215-734c-8007-fb16912cb79d	\N	\N	Kegiatan Kapal	Rencana muat batu kapur / 2.600 Ton	KM. Surya Pesona.\r\nSPK sdh terbit, masih menunggu kapal geser dari Surabaya ke Gresik.\r\nKapal masih proses perpanjangan sertifikat.	["\\/storage\\/activities\\/qWGQSsatlkRotrag2oEgzsNN7T9pcmJTnsaFOdTb.jpg"]	4	2026-11-24 09:14:18	2026-12-01 13:57:38	2026-12-01 13:57:38	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a20b53-cf06-7161-a154-1bc84ce57fec	2026-11-24	09:11	REDE GRESIK	-7.1392820	112.6214600	t	01a1eca3-786c-7230-bd66-8858f58662a3	01a1eca4-e494-73fd-830a-a898f8d36815	\N	Kegiatan Kapal	Labuh, Rencana muat semen / 700 Ton	KM. PUTRA KUSUMA\r\nLabuh Rede Gresik tgl 17/11/2026, pkl 18.00 lt\r\nKapal masih perbaikan pengelasan crane.	["\\/storage\\/activities\\/ViG3qTgJi54YvZVZi3cxuCyyj0UJdHyh9kC0fiq1.jpg"]	4	2026-11-24 09:12:51	2026-12-01 13:57:41	2026-12-01 13:57:41	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a20b52-f542-72ef-9779-052fc28281c2	2026-11-24	09:10	JETTY PETROKIMIA	-7.1392820	112.6214600	t	\N	\N	\N	Bongkar Muat	Muat Pupuk / 2.300 Ton	KM. SARANA SUKSES\r\nSandar Jetty Petrokimia dlm selatan tgl 23/11/2026, pkl 03. 55 lt.\r\nPBM : SBL\r\ntermuat : 552 Ton\r\nBalance : 1.748 Ton	["\\/storage\\/activities\\/E140qoOzoOZpCss9ceQOXPRx9jSEAt6Db7FeS7og.jpg"]	4	2026-11-24 09:11:55	2026-12-01 13:57:43	2026-12-01 13:57:43	berthed	tidak_ada	\N	\N	\N	\N	\N	KM. SARANA SUKSES
01a20b51-56bc-7023-b5af-7050e5640bf2	2026-11-24	09:08	REDE GRESIK	-7.1392820	112.6214600	t	\N	\N	\N	Kegiatan Kapal	Labuh, estimasi sandar bongkar siang ini	KM. Trijaya Lestari\r\nLabuh Rede Gresik, tgl 12/11/2026, pkl 03.00 lt.\r\nLast Port : Sampit\r\nCargo : Palm Kernel /1.500 Ton\r\nestimasi sandar siang ini menggantikan TS 28 di wilmar jetty C	["\\/storage\\/activities\\/bjhiN1EHfAiN1waMLmqb3EdAzdIoAC4P2rC0d7AT.jpg"]	4	2026-11-24 09:10:09	2026-12-01 13:57:44	2026-12-01 13:57:44	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a20b4f-e91f-72eb-8857-86d9f688ad72	2026-11-24	09:05	REDE GRESIK	-7.1392820	112.6214600	t	\N	\N	\N	Kegiatan Kapal	Labuh, menunggu antrian sandar di Wilmar	KM. SUMIEI\r\nSelesai Bongkar, labuh tgl 19/11/2026. pkl 13.45 lt.\r\nDiplot sandar menggantikan KM. Ben 10 yg estimasi selesai besok.	["\\/storage\\/activities\\/7uffkvZX7gzLy3PiXNghUSfxgDNLiScupgR0kZBF.jpg"]	4	2026-11-24 09:08:36	2026-12-01 13:57:46	2026-12-01 13:57:46	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. SUMIEI
01a2067d-c972-72dc-b8d7-6adae24479b4	2026-11-23	10:39	REDE SURABAYA	-7.1392820	112.6214600	t	01a1ec9a-f215-734c-8007-fb16912cb79d	\N	\N	Kegiatan Kapal	RENCANA MUAT BATU KAPUR / 2.600 TON	KM. Surya Pesona.\r\nSPK sdh terbit, masih menunggu kapal geser dari Surabaya ke Gresik.\r\nKapal masih proses perpanjangan sertifikat.	["\\/storage\\/activities\\/lXmsAgbboP4g6V7Xf37jhQmO8l7m4BbfLiRkdmVl.jpg"]	4	2026-11-23 10:40:36	2026-12-01 13:57:48	2026-12-01 13:57:48	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a1f6b9-d9d5-732a-86a0-7fb320c6b23f	2026-11-20	09:08	REDE GRESIK	-7.1391801	112.6213602	t	\N	\N	\N	Bongkar Muat	LABUH, MENUNGGU ANTRIAN SANDAR BONGKAR	KM. Trijaya Lestari\r\nLabuh Rede Gresik, tgl 12/11/2026, pkl 03.00 lt.\r\nLast Port : Sampit\r\nCargo : Palm Kernel /1.500 Ton\r\nDiplot sandar di wilmar jetty D menggantikan KM. Bahari 25, estimasi 7 harian lg.	["\\/storage\\/activities\\/aIZIGW7a6JnNl9eFxXUarIecE4tc6NOVMqdwTgEU.jpg","\\/storage\\/activities\\/NUQPODnlyD60iNIOY5nhgquylQmDfygPB6Iu6ZST.jpg"]	4	2026-11-20 09:12:17	2026-12-01 13:58:01	2026-12-01 13:58:01	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a25463-fc9e-7325-8656-fb87c57bbde1	2026-12-08	13:38	REDE GRESIK	-7.1392118	112.6213912	t	\N	\N	\N	Kegiatan Kapal	Rencana Muat pupuk / 1.500 Ton	KM. TRIJAYA LESTARI\r\nSeleai bongkar kernel, labuh tgl 26/11/2026, pkl 05.20 lt.\r\nMenunggu antrian sandar di dermaga umum 265. \r\nper hari ini ada di antrian nomor 5.	["\\/storage\\/activities\\/6KQE9nGdL5VrqidMDk2PyxWHIp3693ymwV3WaolB.jpg"]	4	2026-12-08 13:42:48	2026-12-08 13:42:48	\N	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a25464-da34-7144-a5f7-791a1dc3d01e	2026-12-08	13:42	REDE GRESIK	-7.1392118	112.6213912	t	01a22a6a-92d2-7220-a4c8-d7f644de0f07	01a22a6d-8578-7263-8314-f743281da9a0	\N	Kegiatan Kapal	Bongkar CPO / 3.600 Ton	T. NAKAEI\r\nLabuh Rede Gresik tgl 28/11/2026, tgl 10.30 lt.\r\nLast Port : Bonemanjing\r\nCargo : CPO / 3600 Ton.\r\nSdh di plot sandar di Wilmar jetty B, estimasi sandar malam ini.	["\\/storage\\/activities\\/CdbUVajJV6RAK7OxHXNLvhExF8JsJ1wtfxrAAnm8.webp"]	4	2026-12-08 13:43:45	2026-12-08 13:43:45	\N	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a25465-7ff5-736b-9dd3-23f9b92e86cb	2026-12-08	13:43	REDE GRESIK	-7.1392118	112.6213912	t	01a1ec9a-f215-734c-8007-fb16912cb79d	01a210d1-dc00-7005-8d12-c9b8b045800d	\N	Kegiatan Kapal	Rencana Muat Batu Kapur / 3.600 Ton	KM. SURYA PESONA\r\nSPK sdh terbit, msh proses perpanjangan sertifikat di Surabaya.\r\nLast Port : Tg. Perak\r\nRencana muat batu kapur 2.600 Ton.	["\\/storage\\/activities\\/YhibbmtDQVUY9fWSBHZAgJ8JsatroUntHVFJwNdt.jpg"]	4	2026-12-08 13:44:27	2026-12-08 13:44:27	\N	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a23064-f036-72f2-8acc-16a544caa200	2026-12-01	13:57	REDE SURABAYA	-7.1549827	112.6603729	t	01a1ec9a-f215-734c-8007-fb16912cb79d	01a210d1-dc00-7005-8d12-c9b8b045800d	\N	Kegiatan Kapal	Rencana muat batu kapur / 2.600 Ton	KM. SURYA PESONA\r\nSPK sdh terbit, msh proses perpanjangan sertifikat di Surabaya. \r\nLast Port : Tg. Perak\r\nRencana muat batu kapur 2.600 Ton.	[]	4	2026-12-01 13:57:31	2026-12-08 13:44:38	2026-12-08 13:44:38	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a23064-501d-70a3-8dd8-8e8aa8ac340e	2026-12-01	13:56	REDE GRESIK	-7.1549827	112.6603729	t	01a22a6a-92d2-7220-a4c8-d7f644de0f07	01a22a6d-8578-7263-8314-f743281da9a0	\N	Kegiatan Kapal	Bongkar CPO / 3.600 Ton	MT. NAKAEI\r\nLabuh Rede Gresik tgl 28/11/2026, tgl 10.30 lt. \r\nLast Port : Bonemanjing\r\nCargo       : CPO / 3600 Ton. \r\nSdh di plot sandar di Wilmar jetty B, estimasi sandar +5 harian lg.	[]	4	2026-12-01 13:56:50	2026-12-08 13:44:40	2026-12-08 13:44:40	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a23063-8bc7-7365-a630-a35305bddc47	2026-12-01	13:55	REDE GRESIK	-7.1550036	112.6603509	t	01a1eca3-786c-7230-bd66-8858f58662a3	01a1eca4-e494-73fd-830a-a898f8d36815	\N	Kegiatan Kapal	Batal muat di Gresik, kapal dialihkan muat di Surabaya	KM. PUTRA KUSUMA\r\nSPB sdh terbit, rencana siang ini kapal berangkat ke Surabaya.	[]	4	2026-12-01 13:55:59	2026-12-08 13:44:43	2026-12-08 13:44:43	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a23062-c4e0-726c-aa15-bec7125891ef	2026-12-01	13:54	Rede Gresik	-7.1550036	112.6603509	t	\N	\N	\N	Kegiatan Kapal	Rencana muat pupuk / 1.500 Ton	KM. TRIJAYA LESTARI\r\nSeleai bongkar kernel, labuh tgl 26/11/2026, pkl 05.20 lt. \r\nMenunggu antrian sandar di dermaga umum 265 .	[]	4	2026-12-01 13:55:09	2026-12-08 13:44:45	2026-12-08 13:44:45	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a23060-756c-712e-af64-ab7ae34722e8	2026-12-01	13:51	Jalan RE. Martadinata, Gresik	-7.1549701	112.6603589	t	\N	\N	\N	Bongkar Muat	Muat Pupuk / 3.301 Ton	KM. SUMIEI\r\nSandar Jetty Wilmar D, tgl 26/11/2026, pkl 21.20 lt. \r\nPBM : SBL\r\nTermuat :  2.731 Ton\r\nBalance  : 570 Ton	[]	4	2026-12-01 13:52:37	2026-12-08 13:44:47	2026-12-08 13:44:47	berthed	tidak_ada	\N	\N	\N	\N	\N	KM. SUMIEI
01a239ad-918d-7098-9892-8607a8beafc5	2026-12-03	09:12	REDE GRESIK	-7.1392118	112.6213912	t	01a1ec9a-f215-734c-8007-fb16912cb79d	01a210d1-dc00-7005-8d12-c9b8b045800d	\N	Kegiatan Kapal	Rencana Muat Batu Kapur / 2.600 Ton	KM. SURYA PESONA\r\nSPK sdh terbit, msh proses perpanjangan sertifikat di Surabaya.\r\nLast Port : Tg. Perak\r\nRencana muat batu kapur 2.600 Ton.	[]	4	2026-12-03 09:13:26	2026-12-08 13:45:39	2026-12-08 13:45:39	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a239ab-4989-71f4-bcbc-0fd64a41fe99	2026-12-03	09:09	REDE GRESIK	-7.1392118	112.6213912	t	\N	\N	\N	Kegiatan Kapal	Rencana muat pupuk / 1.500 Ton	KM. TRIJAYA LESTARI\r\nSeleai bongkar kernel, labuh tgl 26/11/2026, pkl 05.20 lt.\r\nMenunggu antrian sandar di dermaga umum 265 .	["\\/storage\\/activities\\/fAqQnffs859R7mYIVHB2ayfHW3SQFqM70BidrOnR.jpg"]	4	2026-12-03 09:10:56	2026-12-08 13:45:44	2026-12-08 13:45:44	anchored	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a239ac-fb2c-70c6-aff6-07a6c1f167cd	2026-12-03	09:10	REDE GRESIK	-7.1392118	112.6213912	t	01a22a6a-92d2-7220-a4c8-d7f644de0f07	01a22a6d-8578-7263-8314-f743281da9a0	01a22a79-b9cf-7003-96d6-d0c3bf27e930	Kegiatan Kapal	Bongkar CPO / 3.600 Ton	MT. NAKAEI\r\nLabuh Rede Gresik tgl 28/11/2026, tgl 10.30 lt.\r\nLast Port : Bonemanjing\r\nCargo : CPO / 3600 Ton.\r\nSdh di plot sandar di Wilmar jetty B, estimasi sandar +5 harian lg.	["\\/storage\\/activities\\/OsnPgnnFJyu7CDVkNJ6y2bqbipxAkI5VgXKSLktN.webp"]	4	2026-12-03 09:12:47	2026-12-08 13:45:42	2026-12-08 13:45:42	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a25934-96e0-7349-b409-e5432c4634f2	2026-12-09	12:07	Rede Gresik	-7.1621721	112.6332729	t	\N	\N	\N	Kegiatan Kapal	Rencana muat Pupuk / 1.500 Ton	KM. TRIJAYA LESTARI\r\nSeleai bongkar kernel, labuh tgl 26/11/2026, pkl 05.20 lt. \r\nMenunggu antrian sandar di dermaga umum 265 . \r\nPer hari ini msh di antrian nmr 5. Estimasi diplot di meeting P2T hari Jumat.	[]	4	2026-12-09 12:09:08	2026-12-09 12:09:08	\N	\N	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a25935-3b0e-737e-ae1e-9264357dc0f8	2026-12-09	12:09	Rede Gresik	-7.1621847	112.6332625	t	01a22a6a-92d2-7220-a4c8-d7f644de0f07	01a22a6d-8578-7263-8314-f743281da9a0	\N	Kegiatan Kapal	Bongkar CPO / 3.600 Ton	MT. NAKAEI\r\nLabuh Rede Gresik tgl 28/11/2026, tgl 10.30 lt. \r\nLast Port : Bonemanjing\r\nCargo       : CPO / 3600 Ton. \r\nEstimasi sandar malam ini di Wilmar jetty B, menunggu air pasang top.	[]	4	2026-12-09 12:09:50	2026-12-09 12:09:50	\N	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a25936-248e-733f-a3c6-fcaa476455e5	2026-12-09	12:10	Rede Gresik	-7.1621847	112.6332625	t	\N	\N	\N	Kegiatan Kapal	Muat Pupuk / 2.300 Ton	KM. KARYA NUSANTARA 88\r\nSelesai Clearence out dari Surabaya tgl 08/12/2026. \r\nPer meeting hari ini ada di antrian nmr 7 di dermaga umum 180.	[]	4	2026-12-09 12:10:50	2026-12-09 12:10:50	\N	\N	tidak_ada	\N	\N	\N	\N	\N	KM. KARYA NUSANTARA 88
01a25936-c420-70fe-be63-6d003504c682	2026-12-09	12:11	Surabaya	-7.1621736	112.6332637	t	01a1ec9a-f215-734c-8007-fb16912cb79d	01a210d1-dc00-7005-8d12-c9b8b045800d	\N	Kegiatan Kapal	Rencana muat batu kapur /2.600 Ton	KM. SURYA PESONA\r\nSPK sdh terbit, msh proses perpanjangan sertifikat di Surabaya. \r\nLast Port : Tg. Perak\r\nRencana muat batu kapur 2.600 Ton.	[]	4	2026-12-09 12:11:31	2026-12-09 12:11:31	\N	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a25937-6f16-7026-aba6-af9cce4bdcb2	2026-12-09	12:11	Surabaya	-7.1621736	112.6332637	t	\N	\N	\N	Kegiatan Kapal	Rencana muat semen / 700 Ton	KM. PUTRA KUSUMA\r\nETA Gresik tgl 10/12/2026\r\nRencana muat semen 700 Ton\r\nLast Port : Tg. Perak	[]	4	2026-12-09 12:12:14	2026-12-09 12:12:14	\N	scheduled	tidak_ada	\N	\N	\N	\N	\N	KM. PUTRA KUSUMA
01a25938-29c8-71b0-b23d-82c0ac235133	2026-12-09	12:12	Sintete	-7.1621649	112.6332739	t	\N	\N	\N	Kegiatan Kapal	Rencana muat pupuk / 2.100 Ton	KM. GRESIK NIAGA\r\nETA Gresik tgl 11/12/2026\r\nLast Port : Sintete	[]	4	2026-12-09 12:13:02	2026-12-09 12:13:02	\N	scheduled	tidak_ada	\N	\N	\N	\N	\N	KM. GRESIK NIAGA
01a26806-571b-70d3-a2c5-f00f1a384722	2026-12-12	09:10	Rede Gresik	-7.1392820	112.6215030	t	\N	\N	\N	Kegiatan Kapal	Muat Pupuk di Jetty 265 / 1.500 Ton	KM. TRIJAYA LESTARI\r\nSeleai bongkar kernel, labuh tgl 26/11/2026, pkl 05.20 lt. \r\nSdh diplot di Jetty 265, menggantikan KM. STB yg estimasi slesai Minggu.	[]	4	2026-12-12 09:12:55	2026-12-12 09:12:55	\N	\N	tidak_ada	\N	\N	\N	\N	\N	KM. TRIJAYA LESTARI
01a26807-1490-715f-951a-755faa7db5c8	2026-12-12	09:12	Rede Gresik	-7.1392820	112.6215030	t	01a22a6a-92d2-7220-a4c8-d7f644de0f07	01a22a6d-8578-7263-8314-f743281da9a0	\N	Kegiatan Kapal	Proses SPB	MT. NAKAEI\r\nSelesai Bongkar, labuh Rede Gresik tgl 12/12/2026, pkl 05.00 lt. \r\nProses clearence out. \r\nTujuan : Asike	["\\/storage\\/activities\\/8Jvny1lTg4ymFnsWFmmecaPEt7Aw7U7HhoRQUKbd.jpg"]	4	2026-12-12 09:13:44	2026-12-12 09:13:44	\N	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a26808-4931-731b-84f6-6c4df633163c	2026-12-12	09:13	Rede Gresik	-7.1392820	112.6215030	t	01a25ed9-8c61-71e6-8440-905051cb3ced	01a25eda-460f-71e5-8ce9-e47eff4e61b7	\N	Kegiatan Kapal	Muat pupuk / 2.300 Ton	KM. KARYA NUSANTARA 88\r\nSelesai Clearence out dari Surabaya tgl 08/12/2026. \r\nPer meeting kemarin  msh ada di antrian nmr 6 di Dermaga 265.	[]	4	2026-12-12 09:15:03	2026-12-12 09:15:03	\N	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a26808-cc28-73da-b05c-881021464157	2026-12-12	09:15	Rede Gresik	-7.1392820	112.6215030	t	01a25edc-aadd-7058-a6e9-84e0a936e361	01a25edd-4209-7198-a6ec-075e72bbf73f	\N	Kegiatan Kapal	Muat Pupuk / 2.100 Ton	KM. GRESIK NIAGA\r\nLabuh Rede Gresik tgl 11/12/2026, pkl 15.05 lt. \r\nDiplot sandar di Jetty Petro dlm utara menggantikan KM. Damai Bahari yg estimasi slesai Minggu/Senin.	[]	4	2026-12-12 09:15:36	2026-12-12 09:15:36	\N	anchored	tidak_ada	\N	\N	\N	\N	\N	\N
01a26809-455c-72e7-9160-2c52fa12e743	2026-12-12	09:15	Rede Gresik	-7.1392820	112.6215030	t	01a1ec9a-f215-734c-8007-fb16912cb79d	01a210d1-dc00-7005-8d12-c9b8b045800d	\N	Kegiatan Kapal	Rencana muat batu kapur / 2.600 Ton	KM. SURYA PESONA\r\nSPK sdh terbit, msh proses perpanjangan sertifikat di Surabaya. \r\nLast Port : Tg. Perak\r\nRencana muat batu kapur 2.600 Ton.	[]	4	2026-12-12 09:16:07	2026-12-12 09:16:07	\N	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
01a26809-9fb4-7153-9669-cb9c85643c73	2026-12-12	09:16	Rede Gresik	-7.1392820	112.6215030	t	01a1eca3-786c-7230-bd66-8858f58662a3	01a1eca4-e494-73fd-830a-a898f8d36815	\N	Kegiatan Kapal	Rencana muat semen / 700 Ton	KM. PUTRA KUSUMA\r\nMenunggu sertifikat CLC dari Surabaya. \r\nRencana muat semen 700 Ton\r\nLast Port : Tg. Perak	[]	4	2026-12-12 09:16:30	2026-12-12 09:16:30	\N	scheduled	tidak_ada	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: outgoing_payment_allocations; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.outgoing_payment_allocations (id, outgoing_payment_id, cost_document_id, amount, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: outgoing_payments; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.outgoing_payments (id, port_call_id, payment_type, payment_date, amount, currency, recipient, reference_number, proof_path, verification_status, recorded_by, verified_by, verified_at, created_at, updated_at, deleted_at, funding_request_id, beneficiary_user_id, payment_destination, notes, actual_amount, remaining_amount, usage_proof_path, realized_at) FROM stdin;
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.password_reset_tokens (email, token, created_at) FROM stdin;
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.permissions (id, name, guard_name, created_at, updated_at) FROM stdin;
1	dashboard.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
2	work-orders.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
3	ships.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
4	requests.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
5	port-calls.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
6	daily-reports.view-all	web	2026-11-16 09:18:26	2026-11-16 09:18:26
7	expense-requests.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
8	funding.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
9	outgoing-payments.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
10	invoices.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
11	receivables.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
12	reports.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
13	reports.export	web	2026-11-16 09:18:26	2026-11-16 09:18:26
14	users.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
15	users.create	web	2026-11-16 09:18:26	2026-11-16 09:18:26
16	users.update	web	2026-11-16 09:18:26	2026-11-16 09:18:26
17	users.delete	web	2026-11-16 09:18:26	2026-11-16 09:18:26
18	roles.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
19	activity-logs.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
20	settings.manage	web	2026-11-16 09:18:26	2026-11-16 09:18:26
21	attachments.download	web	2026-11-16 09:18:26	2026-11-16 09:18:26
22	work-orders.create	web	2026-11-16 09:18:26	2026-11-16 09:18:26
23	work-orders.update	web	2026-11-16 09:18:26	2026-11-16 09:18:26
24	ships.manage	web	2026-11-16 09:18:26	2026-11-16 09:18:26
25	requests.create	web	2026-11-16 09:18:26	2026-11-16 09:18:26
26	requests.update	web	2026-11-16 09:18:26	2026-11-16 09:18:26
27	port-calls.manage	web	2026-11-16 09:18:26	2026-11-16 09:18:26
28	expense-requests.create	web	2026-11-16 09:18:26	2026-11-16 09:18:26
29	expense-requests.review	web	2026-11-16 09:18:26	2026-11-16 09:18:26
30	funding.manage	web	2026-11-16 09:18:26	2026-11-16 09:18:26
31	outgoing-payments.manage	web	2026-11-16 09:18:26	2026-11-16 09:18:26
32	invoices.create	web	2026-11-16 09:18:26	2026-11-16 09:18:26
33	invoices.update	web	2026-11-16 09:18:26	2026-11-16 09:18:26
34	invoices.release	web	2026-11-16 09:18:26	2026-11-16 09:18:26
35	masters.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
36	masters.manage	web	2026-11-16 09:18:26	2026-11-16 09:18:26
37	expense-requests.approve	web	2026-11-16 09:18:26	2026-11-16 09:18:26
38	funding.approve-kopra	web	2026-11-16 09:18:26	2026-11-16 09:18:26
39	work-orders.update-assigned	web	2026-11-16 09:18:26	2026-11-16 09:18:26
40	daily-reports.view	web	2026-11-16 09:18:26	2026-11-16 09:18:26
41	daily-reports.create	web	2026-11-16 09:18:26	2026-11-16 09:18:26
42	daily-reports.update	web	2026-11-16 09:18:26	2026-11-16 09:18:26
43	expense-requests.view-own	web	2026-11-16 09:18:26	2026-11-16 09:18:26
44	funding.view-own	web	2026-11-16 09:18:26	2026-11-16 09:18:26
45	outgoing-payments.realize	web	2026-11-16 09:18:26	2026-11-16 09:18:26
\.


--
-- Data for Name: port_calls; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.port_calls (id, job_number, work_order_id, ship_id, port_id, status, eta_at, etd_at, arrived_at, berthed_at, departed_at, financial_status, arrival_payment_exception, arrival_payment_exception_note, created_at, updated_at, deleted_at, completion_note_due_at, reconciled_at) FROM stdin;
01a210d1-dc00-7005-8d12-c9b8b045800d	JOB-181/LL/SBY/VI-2026	01a210d1-dbf3-702a-ac04-88b7f486026a	01a1ec9a-f215-734c-8007-fb16912cb79d	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	scheduled	2026-11-26	2026-12-03	\N	\N	\N	pending_reconciliation	f	\N	2026-11-25 10:48:38	2026-11-25 10:48:38	\N	\N	\N
01a22a6d-8578-7263-8314-f743281da9a0	JOB-AGEN/022-ISO/XI/2026 V-043	01a22a6d-8562-714c-adb4-b76c10b2c9fa	01a22a6a-92d2-7220-a4c8-d7f644de0f07	01a22a6b-7170-718e-b4e5-374a3fc10bf8	scheduled	2026-11-28	2026-12-10	\N	\N	\N	pending_reconciliation	f	\N	2026-11-30 10:09:10	2026-11-30 10:09:10	\N	\N	\N
01a25eda-460f-71e5-8ce9-e47eff4e61b7	JOB-SPK/04/IBW/XII/2026	01a25eda-4605-725f-94d0-e751c49bd7b6	01a25ed9-8c61-71e6-8440-905051cb3ced	01a1e226-0fc8-72a8-abd4-f3c41b279249	scheduled	2026-12-09	2026-12-22	\N	\N	\N	pending_reconciliation	f	\N	2026-12-10 14:28:12	2026-12-10 14:28:12	\N	\N	\N
01a25edd-4209-7198-a6ec-075e72bbf73f	JOB-09/SPK/IBW/XII/2026	01a25edd-4200-7283-803c-0deb9db2cb36	01a25edc-aadd-7058-a6e9-84e0a936e361	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	scheduled	2026-12-11	2026-12-16	\N	\N	\N	pending_reconciliation	f	\N	2026-12-10 14:31:28	2026-12-10 14:31:28	\N	\N	\N
01a1eca4-e494-73fd-830a-a898f8d36815	JOB-185/ARM/KBM/XI/2026	01a1eca4-e482-7245-b871-6a00d3a739b3	01a1eca3-786c-7230-bd66-8858f58662a3	01a1e226-0fc8-72a8-abd4-f3c41b279249	completed	2026-11-18	\N	\N	\N	2026-12-09 15:03:15	reconciliation_shortfall	f	\N	2026-11-18 10:13:11	2026-12-10 14:34:16	\N	\N	2026-12-10 14:34:16
\.


--
-- Data for Name: ports; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.ports (id, code, name, city, country, timezone, is_active, created_at, updated_at, deleted_at) FROM stdin;
01a1e226-0fc8-72a8-abd4-f3c41b279249	IDGRS	Pelabuhan Gresik	Gresik	ID	Asia/Jakarta	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-0fd7-71f4-8765-93e220b0df4c	IDSUB	Pelabuhan Tanjung Perak	Surabaya	ID	Asia/Jakarta	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-0fe1-70d2-93ea-f83d7b999235	IDMYR	Pelabuhan Manyar (JIIPE)	Gresik	ID	Asia/Jakarta	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	IDPKG	Dermaga Khusus Petrokimia Gresik	Gresik	ID	Asia/Jakarta	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a22a6b-7170-718e-b4e5-374a3fc10bf8	IDGRE	DERMAGA WILMAR	GRESIK	ID	Asia/Jakarta	t	2026-11-30 10:06:54	2026-11-30 10:06:54	\N
\.


--
-- Data for Name: product_port_prices; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.product_port_prices (id, product_id, port_id, service_type, selling_price, hpp_price, created_at, updated_at) FROM stdin;
01a1e226-1057-72f3-bb6a-d7d748a5afd3	01a1e226-104e-715a-b179-29156a7f32a1	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	3500000.00	1500000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-105e-702e-a2d3-74c2f6f522b2	01a1e226-104e-715a-b179-29156a7f32a1	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	2800000.00	1500000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-1064-724f-8c8e-2cf34b41ea09	01a1e226-104e-715a-b179-29156a7f32a1	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	3500000.00	1500000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-106a-7347-bd00-983e5d7c2c52	01a1e226-104e-715a-b179-29156a7f32a1	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	2800000.00	1500000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-1077-7231-8c87-0a6c62779382	01a1e226-1070-7331-8aa5-f0d698396856	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	4200000.00	2500000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-107d-7398-bd86-fe12aba3df00	01a1e226-1070-7331-8aa5-f0d698396856	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	3800000.00	2500000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-1083-7358-8eb8-5688aca7461c	01a1e226-1070-7331-8aa5-f0d698396856	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	4200000.00	2500000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-108a-7269-b180-66ac3aea1a30	01a1e226-1070-7331-8aa5-f0d698396856	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	3800000.00	2500000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-1095-73b9-a40f-ff831bdc1351	01a1e226-1090-70b6-9a42-1c99c149e3a5	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	5000000.00	3000000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-109a-7019-a6c5-375afa55728c	01a1e226-1090-70b6-9a42-1c99c149e3a5	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	0.00	3000000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-109f-72c5-8960-d949209a0a45	01a1e226-1090-70b6-9a42-1c99c149e3a5	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	5000000.00	3000000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10a4-71fe-b326-29f80f0b6ff0	01a1e226-1090-70b6-9a42-1c99c149e3a5	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	0.00	3000000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10af-735d-ba01-da62d9088cde	01a1e226-10a8-7344-b190-1b43476dc753	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	0.00	1800000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10b4-718b-ab5e-2268997ef2db	01a1e226-10a8-7344-b190-1b43476dc753	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	3000000.00	1800000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10ba-726f-a55f-2afb2f905b52	01a1e226-10a8-7344-b190-1b43476dc753	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	0.00	1800000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10c0-72c5-ab9d-26c830aff62c	01a1e226-10a8-7344-b190-1b43476dc753	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	3000000.00	1800000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10c9-73e6-a4da-92a5ee337f74	01a1e226-10c4-7073-8e56-b9aa07f03b3e	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	750000.00	400000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10cf-705c-aaab-08b4c3e31fc6	01a1e226-10c4-7073-8e56-b9aa07f03b3e	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	850000.00	400000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10d4-7044-aa30-b3f355ded3c5	01a1e226-10c4-7073-8e56-b9aa07f03b3e	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	750000.00	400000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10da-71f0-b520-62da23d23949	01a1e226-10c4-7073-8e56-b9aa07f03b3e	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	850000.00	400000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10e7-720f-8394-e3f6e338d07a	01a1e226-10e0-7194-b67e-29d29cb09ef8	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	70000.00	45000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10ee-720c-b9d7-5e5aaa4cd56a	01a1e226-10e0-7194-b67e-29d29cb09ef8	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	85000.00	45000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10f3-7121-96d0-786743cdb84b	01a1e226-10e0-7194-b67e-29d29cb09ef8	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	70000.00	45000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-10f9-7241-80c1-9e217baf285b	01a1e226-10e0-7194-b67e-29d29cb09ef8	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	85000.00	45000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-1103-7284-8796-af9ad56a9cb8	01a1e226-10fe-71f8-a7b1-772f7b63485c	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	15500.00	12500.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-1109-700e-aaf0-c75a68aac32d	01a1e226-10fe-71f8-a7b1-772f7b63485c	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	16000.00	12500.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-110e-7339-91c8-70a071e83cef	01a1e226-10fe-71f8-a7b1-772f7b63485c	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	15500.00	12500.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-1113-7195-9fd1-38d987b9dfaf	01a1e226-10fe-71f8-a7b1-772f7b63485c	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	16000.00	12500.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-111f-7057-869e-f2a391a6c989	01a1e226-1119-715e-b051-f887c20c7671	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	1000000.00	600000.00	2026-11-16 09:18:27	2026-11-16 09:18:27
01a1e226-1124-7282-9f15-e1f66d97209b	01a1e226-1119-715e-b051-f887c20c7671	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	1200000.00	600000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-112a-706c-b044-3cd3c2671787	01a1e226-1119-715e-b051-f887c20c7671	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	1000000.00	600000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-1131-711e-aa9f-d3f373c1c66d	01a1e226-1119-715e-b051-f887c20c7671	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	1200000.00	600000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-113d-7043-a671-6715a8b40588	01a1e226-1138-7081-96b7-ec8cb8254f7d	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	4800000.00	3200000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-1143-703d-8667-7d774d732e5d	01a1e226-1138-7081-96b7-ec8cb8254f7d	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	4800000.00	3200000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-114f-7162-8a76-138dbda6b4a4	01a1e226-1138-7081-96b7-ec8cb8254f7d	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	4800000.00	3200000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-1159-725d-b5de-c1cc479fc57d	01a1e226-1138-7081-96b7-ec8cb8254f7d	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	4800000.00	3200000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-1166-70e0-9260-20262cb040b9	01a1e226-115f-7268-bfe3-2f2d334bb72e	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	18500000.00	18500000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-116e-708c-b43b-4792ab316250	01a1e226-115f-7268-bfe3-2f2d334bb72e	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	14200000.00	18500000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-1175-7373-be0c-8d54bcda9184	01a1e226-115f-7268-bfe3-2f2d334bb72e	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	18500000.00	18500000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-117b-7204-b987-c39ce63fec08	01a1e226-115f-7268-bfe3-2f2d334bb72e	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	14200000.00	18500000.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-1186-738c-8781-eb518bd3d155	01a1e226-1180-72d1-b4a3-edab9f74c8e3	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	0.00	0.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-118c-7072-9969-deb720c159cc	01a1e226-1180-72d1-b4a3-edab9f74c8e3	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	0.00	0.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-1195-73db-a5d1-6cc77fe03b6a	01a1e226-1180-72d1-b4a3-edab9f74c8e3	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	0.00	0.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-11a0-7371-814e-768aab3b14af	01a1e226-1180-72d1-b4a3-edab9f74c8e3	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	0.00	0.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-11ae-70c4-9cd7-eb45120b13e0	01a1e226-11a7-7315-bb4d-d2a865a467e6	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	0.00	0.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-11b3-70db-b884-bf8061d6186d	01a1e226-11a7-7315-bb4d-d2a865a467e6	01a1e226-0fc8-72a8-abd4-f3c41b279249	Labuh	0.00	0.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-11ba-72a6-84b8-8b425d148c2b	01a1e226-11a7-7315-bb4d-d2a865a467e6	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	0.00	0.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1e226-11c0-7135-9e31-ec84e604d9be	01a1e226-11a7-7315-bb4d-d2a865a467e6	01a1e226-0fd7-71f4-8765-93e220b0df4c	Labuh	0.00	0.00	2026-11-16 09:18:28	2026-11-16 09:18:28
01a1f198-6f3a-707f-9324-c51046147343	01a1f198-6f32-72a6-9e09-0d12ebaaee31	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	Sandar	0.00	100000.00	2026-11-19 09:17:41	2026-11-19 09:17:41
01a1f198-6f3f-7112-a4d4-fc9c2da18dc9	01a1f198-6f32-72a6-9e09-0d12ebaaee31	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	0.00	100000.00	2026-11-19 09:17:41	2026-11-19 09:17:41
01a1f198-6f42-73ad-933c-68c0b144fd8b	01a1f198-6f32-72a6-9e09-0d12ebaaee31	01a1e226-0fe1-70d2-93ea-f83d7b999235	Sandar	0.00	100000.00	2026-11-19 09:17:41	2026-11-19 09:17:41
01a1f198-6f46-7353-8777-c1b6c2e6b3dc	01a1f198-6f32-72a6-9e09-0d12ebaaee31	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	0.00	100000.00	2026-11-19 09:17:41	2026-11-19 09:17:41
01a1f742-e58d-73f5-85fd-014c2379d159	01a1f742-e585-7005-b502-8d63c4318f35	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	Sandar	0.00	1000000.00	2026-11-20 11:41:58	2026-11-20 11:41:58
01a1f742-e591-72f4-a6bb-0aea2d392b9a	01a1f742-e585-7005-b502-8d63c4318f35	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	0.00	1000000.00	2026-11-20 11:41:58	2026-11-20 11:41:58
01a1f742-e595-71c4-a487-012d4b87e16f	01a1f742-e585-7005-b502-8d63c4318f35	01a1e226-0fe1-70d2-93ea-f83d7b999235	Sandar	0.00	1000000.00	2026-11-20 11:41:58	2026-11-20 11:41:58
01a1f742-e598-72b5-9fd0-3260e4b721a4	01a1f742-e585-7005-b502-8d63c4318f35	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	0.00	1000000.00	2026-11-20 11:41:58	2026-11-20 11:41:58
01a23432-8e84-7359-8fec-7dac020e7e82	01a23432-8e7d-72da-8cae-ffccdd0fc085	01a22a6b-7170-718e-b4e5-374a3fc10bf8	Sandar	0.00	200000.00	2026-12-02 07:40:58	2026-12-02 07:40:58
01a23432-8e8e-709b-bbbf-7e8a7fce3573	01a23432-8e7d-72da-8cae-ffccdd0fc085	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	Sandar	0.00	200000.00	2026-12-02 07:40:58	2026-12-02 07:40:58
01a23432-8e92-7020-a8ea-9623ac03173f	01a23432-8e7d-72da-8cae-ffccdd0fc085	01a1e226-0fc8-72a8-abd4-f3c41b279249	Sandar	0.00	200000.00	2026-12-02 07:40:58	2026-12-02 07:40:58
01a23432-8e97-734e-9d98-7755d58f8bab	01a23432-8e7d-72da-8cae-ffccdd0fc085	01a1e226-0fe1-70d2-93ea-f83d7b999235	Sandar	0.00	200000.00	2026-12-02 07:40:58	2026-12-02 07:40:58
01a23432-8e9b-7304-ab0f-9b250ee75241	01a23432-8e7d-72da-8cae-ffccdd0fc085	01a1e226-0fd7-71f4-8765-93e220b0df4c	Sandar	0.00	200000.00	2026-12-02 07:40:58	2026-12-02 07:40:58
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.products (id, code, name, category, item_type, unit, hpp_default, selling_price_default, vendor_id, price_sandar, price_labuh, tax_rate, image, description, is_active, created_at, updated_at, deleted_at) FROM stdin;
01a1e226-104e-715a-b179-29156a7f32a1	PRD-AGY	Jasa Keagenan Kapal (Agency Fee)	Jasa Keagenan	jasa	Paket	1500000.00	3500000.00	\N	3500000.00	2800000.00	2.00	\N	Jasa pengurusan izin keagenan kapal dan administrasi pelabuhan.	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-1070-7331-8aa5-f0d698396856	PRD-CLR	Clearance In / Out (Syahbandar & Karantina)	Clearance	jasa	Paket	2500000.00	4200000.00	\N	4200000.00	3800000.00	2.00	\N	Pengurusan dokumen izin kedatangan (Clearance In) dan keberangkatan (Clearance Out).	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-1090-70b6-9a42-1c99c149e3a5	PRD-SDR	Jasa Sandar & Tambat Dermaga	Jasa Keagenan	jasa	Kegiatan	3000000.00	5000000.00	\N	5000000.00	0.00	2.00	\N	Jasa koordinasi pemanduan dan penyandaran kapal di dermaga.	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-10a8-7344-b190-1b43476dc753	PRD-LBH	Jasa Labuh Jangkar & Pengawasan	Jasa Keagenan	jasa	Hari	1800000.00	3000000.00	\N	0.00	3000000.00	2.00	\N	Jasa keagenan pemantauan kapal selama berada di area labuh jangkar.	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-10c4-7073-8e56-b9aa07f03b3e	PRD-CREW	Crew Transport & Airport Handling	Crew Transport	jasa	Orang	400000.00	750000.00	\N	750000.00	850000.00	2.00	\N	Transportasi dan pengurusan sertifikat sign on/sign off kru kapal.	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-10e0-7194-b67e-29d29cb09ef8	PRD-FW	Air Tawar Kapal (Fresh Water Supply)	Air	non_jasa	Ton	45000.00	70000.00	01a1e226-102b-7054-8f6a-f12638cca89c	70000.00	85000.00	0.00	\N	Pengisian air tawar berkualitas untuk kebutuhan awak kapal via pipa/tongkang air.	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-10fe-71f8-a7b1-772f7b63485c	PRD-MGO	Bahan Bakar Kapal (MGO Fuel Bunker)	Bahan Bakar	non_jasa	Liter	12500.00	15500.00	01a1e226-1020-72f7-999d-cdad688132e7	15500.00	16000.00	0.00	\N	Pengisian bahan bakar solar industri Marine Gas Oil resmi Pertamina.	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-1119-715e-b051-f887c20c7671	PRD-PRH	Perahu Motor Pandu / Motor Boat Penyeberangan	Perahu	non_jasa	Trip	600000.00	1000000.00	01a1e226-103f-7268-bba0-40931cd3f1e2	1000000.00	1200000.00	0.00	\N	Sewa perahu motor untuk antar jemput dokumen dan kru antar darat dan kapal.	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-1138-7081-96b7-ec8cb8254f7d	PRD-ROPE	Tali Tambat (Mooring Line Polypropylene 8-Strand)	Sparepart	non_jasa	Roll	3200000.00	4800000.00	01a1e226-1035-7115-b2c6-2871e159ba1f	4800000.00	4800000.00	0.00	\N	Tali tambat kapal standar maritim internasional dengan sertifikasi beban tarik.	t	2026-11-16 09:18:28	2026-11-16 09:18:28	\N
01a1e226-115f-7268-bfe3-2f2d334bb72e	PRD-PLD-ARR	Jasa Pelindo Kedatangan (Clearance In Pilotage & Towage)	Pelindo Resmi	non_jasa	Kegiatan	18500000.00	18500000.00	01a1e226-1017-7135-9f03-d74bfaed3932	18500000.00	14200000.00	0.00	\N	Tagihan resmi Pelindo untuk biaya pandu, tunda, dan tambat awal kedatangan kapal (Wajib dibayar di awal).	t	2026-11-16 09:18:28	2026-11-16 09:18:28	\N
01a1e226-1180-72d1-b4a3-edab9f74c8e3	PRD-PLD-TAKTIS	Taktis Penyandaran	Jasa Keagenan	jasa	Kegiatan	0.00	0.00	\N	0.00	0.00	2.00	\N	Biaya taktis internal untuk persiapan dan pelaksanaan penyandaran kapal. Vendor dapat dikosongkan. Hanya digunakan pada pengajuan Clearance In dengan target Sandar.	t	2026-11-16 09:18:28	2026-11-16 09:18:28	\N
01a1e226-11a7-7315-bb4d-d2a865a467e6	PRD-PLD-EPB	Pembayaran EPB (Pandu Tunda)	Jasa Keagenan	jasa	Kegiatan	0.00	0.00	01a1e226-1017-7135-9f03-d74bfaed3932	0.00	0.00	2.00	\N	Pembayaran EPB Pelindo untuk layanan pandu dan tunda kapal. Hanya digunakan pada pengajuan Clearance In dengan target Sandar.	t	2026-11-16 09:18:28	2026-11-16 09:18:28	\N
01a1f198-6f32-72a6-9e09-0d12ebaaee31	PRD-414	Perahu	Jasa Keagenan	non_jasa	Paket	100000.00	0.00	\N	0.00	0.00	0.00	\N	\N	t	2026-11-19 09:17:41	2026-11-19 09:17:41	\N
01a1f742-e585-7005-b502-8d63c4318f35	PRD-354	Pandu Naik + PKK + SPOG	Jasa Keagenan	jasa	Paket	1000000.00	0.00	\N	0.00	0.00	2.00	\N	\N	t	2026-11-20 11:41:58	2026-11-20 11:41:58	\N
01a23432-8e7d-72da-8cae-ffccdd0fc085	PRD-998	Kapal Patroli	Jasa Keagenan	non_jasa	Kali	200000.00	0.00	\N	0.00	0.00	0.00	\N	\N	t	2026-12-02 07:40:58	2026-12-02 07:40:58	\N
\.


--
-- Data for Name: push_subscriptions; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.push_subscriptions (id, user_id, token, platform, device_name, user_agent, last_seen_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: report_exports; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.report_exports (id, user_id, report_type, format, status, filename, file_path, error_message, parameters, job_number, completed_at, created_at, updated_at) FROM stdin;
01a2078e-907d-704f-a5dd-77b189561ba1	2	vessel_daily_expenses	pdf	completed	laporan-pengeluaran-kapal-job-185armkbmxi2026.pdf	exports/757d0d2e-d7a8-460e-aba5-99e29a65fca5-laporan-pengeluaran-kapal-job-185armkbmxi2026.pdf	\N	{"from":"2026-11-01","to":"2026-11-30","company_id":null,"ship_id":null,"job":"JOB-185\\/ARM\\/KBM\\/XI\\/2026","status":"all","search":null,"subview":"all"}	JOB-185/ARM/KBM/XI/2026	2026-11-23 15:38:34	2026-11-23 15:38:33	2026-11-23 15:38:34
01a23222-a3b6-71ba-b2c5-6e3a9354f580	2	expenses	pdf	failed	menyiapkan-laporan.pdf	\N	Undefined array key "columns"	{"from":"2026-12-01","to":"2026-12-31","company_id":null,"ship_id":null,"job":null,"status":"all","search":null,"subview":"all"}	\N	\N	2026-12-01 22:04:20	2026-12-01 22:04:21
01a23222-af92-72ad-9465-5e42358276c2	2	expenses	xlsx	failed	menyiapkan-laporan.xlsx	\N	Undefined array key "columns"	{"from":"2026-12-01","to":"2026-12-31","company_id":null,"ship_id":null,"job":null,"status":"all","search":null,"subview":"all"}	\N	\N	2026-12-01 22:04:23	2026-12-01 22:04:24
01a25ee1-9bc9-735f-93cd-59c81e0a8e45	3	requests	xlsx	completed	laporan-pengajuan-2026-11-01-sd-2026-12-31.xlsx	exports/e9a688a2-461e-4225-91c4-294de31cabb9-laporan-pengajuan-2026-11-01-sd-2026-12-31.xlsx	\N	{"from":"2026-11-01","to":"2026-12-31","search":null,"status":"all","company_id":null,"ship_id":"01a1eca3-786c-7230-bd66-8858f58662a3","job":null}	\N	2026-12-10 14:36:14	2026-12-10 14:36:13	2026-12-10 14:36:14
\.


--
-- Data for Name: request_histories; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.request_histories (id, request_id, user_id, actor_name, actor_role, action, title, notes, submission_date, action_date, items_snapshot, created_at, updated_at) FROM stdin;
01a1ecb8-41fb-727c-b963-67861aa2901c	01a1eca5-239a-7105-b405-1e692884513a	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-18	2026-11-18 10:34:20	[{"item_id":"01a1eca5-239e-71c5-85a6-d0da4c6b5a54","item_name":"Clearance In (Syahbandar & Karantina)","quantity":1,"unit":"Dokumen","hpp_price":1241977,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-18 10:34:20	2026-11-18 10:34:20
01a1ecc3-f33d-71e9-9a71-edd3a7738df1	01a1ecb7-705b-70d1-abbc-ae1c7a12c76d	2	Pak Ryan	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-18	2026-11-18 10:47:07	[{"item_id":"01a1ecb7-7069-7283-afc3-c6e61847e7a7","item_name":"Tambahan Biaya Taktis (Clearance In (Syahbandar & Karantina))","quantity":1,"unit":"Kegiatan","hpp_price":1000000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-18 10:47:07	2026-11-18 10:47:07
01a1ecc3-f34f-723e-a012-cb35b0e65848	01a1eca5-239a-7105-b405-1e692884513a	2	Pak Ryan	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-18	2026-11-18 10:47:07	[{"item_id":"01a1eca5-239e-71c5-85a6-d0da4c6b5a54","item_name":"Clearance In (Syahbandar & Karantina)","quantity":1,"unit":"Dokumen","hpp_price":1241977,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-18 10:47:07	2026-11-18 10:47:07
01a1f205-d4ec-70c7-a83d-5117e04f9ac2	01a1f19e-dd9c-73be-b373-50f4462328a9	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-19	2026-11-19 11:17:10	[{"item_id":"01a1f19e-dd9f-7322-899e-9705ea8f4563","item_name":"Perahu","quantity":1,"unit":"kali","hpp_price":100000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-19 11:17:10	2026-11-19 11:17:10
01a1f206-a841-7381-9c58-b18cc3b94857	01a1f19e-dd9c-73be-b373-50f4462328a9	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-19	2026-11-19 11:18:04	[{"item_id":"01a1f19e-dd9f-7322-899e-9705ea8f4563","item_name":"Perahu","quantity":1,"unit":"kali","hpp_price":100000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-19 11:18:04	2026-11-19 11:18:04
01a20680-8393-718c-ae9e-4a5ac4e2e14e	01a20658-89f0-7004-97d4-ae0da811d3da	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-23	2026-11-23 10:43:35	[{"item_id":"01a20658-89f5-72c3-a27e-e7bc7116879c","item_name":"Ijin Las","quantity":1,"unit":"Unit","hpp_price":1500000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-23 10:43:35	2026-11-23 10:43:35
01a206bf-599b-70a7-9734-a88d7d88b106	01a20658-89f0-7004-97d4-ae0da811d3da	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-23	2026-11-23 11:52:13	[{"item_id":"01a20658-89f5-72c3-a27e-e7bc7116879c","item_name":"Ijin Las","quantity":1,"unit":"Unit","hpp_price":1500000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-23 11:52:13	2026-11-23 11:52:13
01a20ba2-42e9-72a6-8b2e-6e3f7ed76448	01a20ba1-36f1-7120-a61a-43612c14ba7f	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-24	2026-11-24 10:38:33	[{"item_id":"01a20ba1-36f6-7399-9183-3269b9c7e87d","item_name":"Kekurangan Ijin Las","quantity":1,"unit":"KALI","hpp_price":200000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-24 10:38:33	2026-11-24 10:38:33
01a210f7-c6d5-717f-ac2b-4d9fdcd157cd	01a210ef-2302-7052-a018-e8498cc09da1	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-25	2026-11-25 11:30:03	[{"item_id":"01a210ef-2306-72b0-bb0c-d553b15be627","item_name":"PERPANJANGAN SERTIFIKAT NTR","quantity":1,"unit":"Unit","hpp_price":7500000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-25 11:30:03	2026-11-25 11:30:03
01a210f7-c6f6-7087-8aa3-d1cff8c10117	01a210ef-7ba4-7132-8f8f-0211bf1f55e6	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-25	2026-11-25 11:30:03	[{"item_id":"01a210ef-7ba7-714e-9712-cc721b126677","item_name":"PERPANJANGAN SERTIFIKAT SAFE MANNING","quantity":1,"unit":"Unit","hpp_price":1500000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-25 11:30:03	2026-11-25 11:30:03
01a210f7-c711-7074-aadc-f632c0839beb	01a210ef-d1ad-700b-b725-13ae295a13e2	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-25	2026-11-25 11:30:03	[{"item_id":"01a210ef-d1b1-72de-a354-50ab158332fa","item_name":"PERPANJANGAN SERTIFIKAT DERRATING","quantity":1,"unit":"Unit","hpp_price":1800000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-25 11:30:03	2026-11-25 11:30:03
01a21710-6d07-723c-afab-dd84589ad13b	01a210ef-d1ad-700b-b725-13ae295a13e2	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-26	2026-11-26 15:54:42	[{"item_id":"01a210ef-d1b1-72de-a354-50ab158332fa","item_name":"PERPANJANGAN SERTIFIKAT DERRATING","quantity":1,"unit":"Unit","hpp_price":1800000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-26 15:54:42	2026-11-26 15:54:42
01a21710-6d15-73d7-be88-0fcde7d90441	01a210ef-7ba4-7132-8f8f-0211bf1f55e6	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-26	2026-11-26 15:54:42	[{"item_id":"01a210ef-7ba7-714e-9712-cc721b126677","item_name":"PERPANJANGAN SERTIFIKAT SAFE MANNING","quantity":1,"unit":"Unit","hpp_price":1500000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-26 15:54:42	2026-11-26 15:54:42
01a21710-6d22-7296-b707-e1406539f079	01a210ef-2302-7052-a018-e8498cc09da1	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-26	2026-11-26 15:54:42	[{"item_id":"01a210ef-2306-72b0-bb0c-d553b15be627","item_name":"PERPANJANGAN SERTIFIKAT NTR","quantity":1,"unit":"Unit","hpp_price":7500000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-26 15:54:42	2026-11-26 15:54:42
01a21710-6d2d-718e-8a01-cd6e43a2d710	01a20ba1-36f1-7120-a61a-43612c14ba7f	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-26	2026-11-26 15:54:42	[{"item_id":"01a20ba1-36f6-7399-9183-3269b9c7e87d","item_name":"Kekurangan Ijin Las","quantity":1,"unit":"KALI","hpp_price":200000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-26 15:54:42	2026-11-26 15:54:42
01a22b56-76ad-7150-b7c4-0ec429ecc5b6	01a22aae-96d2-72f7-bb79-07f436722c2f	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-30	2026-11-30 14:23:36	[{"item_id":"01a22aae-96d7-70a8-8233-1fb3cd5a9d4b","item_name":"Pandu Naik + PKK + SPOG","quantity":1,"unit":"Paket","hpp_price":1000000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a22aae-96dc-73f0-82cb-2a75877a3151","item_name":"Pembayaran EPB (Pandu Tunda)","quantity":1,"unit":"Kegiatan","hpp_price":1713185,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-30 14:23:36	2026-11-30 14:23:36
01a22b56-76c5-71b4-951d-3f01ea2a887a	01a22aae-96f3-73ce-a078-e25f96d53109	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-11-30	2026-11-30 14:23:36	[{"item_id":"01a22aae-96f5-7290-9dfc-c74972e956c9","item_name":"Air Tawar Kapal (Fresh Water Supply)","quantity":30,"unit":"Ton","hpp_price":70000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-11-30 14:23:36	2026-11-30 14:23:36
01a22b8d-7d81-7315-b7eb-df6aeef3dfdb	01a22aae-96d2-72f7-bb79-07f436722c2f	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	2 item disetujui	2026-11-30	2026-11-30 15:23:42	[{"item_id":"01a22aae-96d7-70a8-8233-1fb3cd5a9d4b","item_name":"Pandu Naik + PKK + SPOG","quantity":1,"unit":"Paket","hpp_price":1000000,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a22aae-96dc-73f0-82cb-2a75877a3151","item_name":"Pembayaran EPB (Pandu Tunda)","quantity":1,"unit":"Kegiatan","hpp_price":1713185,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-30 15:23:42	2026-11-30 15:23:42
01a22b8d-7d91-7011-91d1-c47ba583e133	01a22aae-96f3-73ce-a078-e25f96d53109	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-11-30	2026-11-30 15:23:42	[{"item_id":"01a22aae-96f5-7290-9dfc-c74972e956c9","item_name":"Air Tawar Kapal (Fresh Water Supply)","quantity":30,"unit":"Ton","hpp_price":70000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-11-30 15:23:42	2026-11-30 15:23:42
01a23573-48d3-7266-96a9-35b22e31b412	01a2343a-cb38-7143-9684-2f108a9b2f8d	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-02	2026-12-02 13:31:17	[{"item_id":"01a2343a-cb3c-713f-a5af-a6c13e700080","item_name":"Kapal Patroli","quantity":1,"unit":"Kali","hpp_price":200000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a2343a-cb3f-70ed-b21a-20e930f08f96","item_name":"Perahu","quantity":1,"unit":"Paket","hpp_price":100000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-02 13:31:17	2026-12-02 13:31:17
01a23573-48e8-7380-a23f-5bde2728348c	01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-02	2026-12-02 13:31:17	[{"item_id":"01a2343a-cb54-716c-b9a0-9c774cf245bc","item_name":"Clearance Out (Syahbandar & Karantina)","quantity":1,"unit":"Paket","hpp_price":3000000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-02 13:31:17	2026-12-02 13:31:17
01a23573-48f8-7023-bd05-e1bf248de1a6	01a2343d-7e16-703e-9856-640cba4765f6	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-02	2026-12-02 13:31:17	[{"item_id":"01a2343d-7e1a-710e-a0e8-9c37c0835f14","item_name":"Perahu","quantity":1,"unit":"Paket","hpp_price":200000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-02 13:31:17	2026-12-02 13:31:17
01a23573-4914-73f8-93f9-8f4840eb5b78	01a234e0-ad5b-7182-a04b-2cbb4af732b6	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-02	2026-12-02 13:31:17	[{"item_id":"01a234e0-ad62-70e5-b516-989eb38133d4","item_name":"Kekurangan Perpanjangan Ntr","quantity":1,"unit":"Unit","hpp_price":3760000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a234e0-ad66-73ab-bd3e-e747e623b234","item_name":"Kekurangan Clearence","quantity":1,"unit":"Unit","hpp_price":2467434,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a234e0-ad68-73b1-88ba-c405f3945ccf","item_name":"Taktis temuan kecoa","quantity":1,"unit":"Unit","hpp_price":1250000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-02 13:31:17	2026-12-02 13:31:17
01a236d8-4ec3-708a-9af2-ccb2194d0aaa	01a234e0-ad5b-7182-a04b-2cbb4af732b6	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	3 item disetujui	2026-12-02	2026-12-02 20:01:15	[{"item_id":"01a234e0-ad62-70e5-b516-989eb38133d4","item_name":"Kekurangan Perpanjangan Ntr","quantity":1,"unit":"Unit","hpp_price":3760000,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a234e0-ad66-73ab-bd3e-e747e623b234","item_name":"Kekurangan Clearence","quantity":1,"unit":"Unit","hpp_price":2467434,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a234e0-ad68-73b1-88ba-c405f3945ccf","item_name":"Taktis temuan kecoa","quantity":1,"unit":"Unit","hpp_price":1250000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-02 20:01:15	2026-12-02 20:01:15
01a236d8-4ece-7173-b75d-27efa865a922	01a2343d-7e16-703e-9856-640cba4765f6	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-12-02	2026-12-02 20:01:15	[{"item_id":"01a2343d-7e1a-710e-a0e8-9c37c0835f14","item_name":"Perahu","quantity":1,"unit":"Paket","hpp_price":200000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-02 20:01:15	2026-12-02 20:01:15
01a236d8-4ed5-713a-bd45-03116f5c57d2	01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-12-02	2026-12-02 20:01:15	[{"item_id":"01a2343a-cb54-716c-b9a0-9c774cf245bc","item_name":"Clearance Out (Syahbandar & Karantina)","quantity":1,"unit":"Paket","hpp_price":3000000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-02 20:01:15	2026-12-02 20:01:15
01a236d8-79ad-729a-8c3c-7c9f5af35ea9	01a2343a-cb38-7143-9684-2f108a9b2f8d	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	2 item disetujui	2026-12-02	2026-12-02 20:01:26	[{"item_id":"01a2343a-cb3c-713f-a5af-a6c13e700080","item_name":"Kapal Patroli","quantity":1,"unit":"Kali","hpp_price":200000,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a2343a-cb3f-70ed-b21a-20e930f08f96","item_name":"Perahu","quantity":1,"unit":"Paket","hpp_price":100000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-02 20:01:26	2026-12-02 20:01:26
01a244e8-5a31-700f-bb54-472fa1ae6866	01a244e4-1f28-71ee-b348-09bf13d01d03	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-05	2026-12-05 13:33:27	[{"item_id":"01a244e4-1f3c-7343-af1b-1b14a18f02c7","item_name":"Air Tawar Kapal (Fresh Water Supply)","quantity":20,"unit":"Ton","hpp_price":70000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a244e4-1f49-72a9-8301-a3c0806991e1","item_name":"Penyandaran bongkar di wilmar","quantity":1,"unit":"Paket","hpp_price":1500000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a244e4-1f4c-7076-a710-1aef6f15b347","item_name":"Ijin bongkar CPO","quantity":1,"unit":"Unit","hpp_price":1500000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-05 13:33:27	2026-12-05 13:33:27
01a2450d-d26c-7145-a391-7c4ebb512b43	01a244e4-1f28-71ee-b348-09bf13d01d03	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	3 item disetujui	2026-12-05	2026-12-05 14:14:23	[{"item_id":"01a244e4-1f3c-7343-af1b-1b14a18f02c7","item_name":"Air Tawar Kapal (Fresh Water Supply)","quantity":20,"unit":"Ton","hpp_price":70000,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a244e4-1f49-72a9-8301-a3c0806991e1","item_name":"Penyandaran bongkar di wilmar","quantity":1,"unit":"Paket","hpp_price":1500000,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a244e4-1f4c-7076-a710-1aef6f15b347","item_name":"Ijin bongkar CPO","quantity":1,"unit":"Unit","hpp_price":1500000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-05 14:14:23	2026-12-05 14:14:23
01a259d9-1901-720f-b7cf-428cdedec0f6	01a24e2e-1ac5-7103-9056-f0b07caa7bcb	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-09	2026-12-09 15:08:49	[{"item_id":"01a24e2e-1aca-70f1-ad7a-137cc995c507","item_name":"Penyandaran Bongkar Wilmar","quantity":1,"unit":"Paket","hpp_price":1500000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-09 15:08:49	2026-12-09 15:08:49
01a259d9-1917-71db-adc1-ef699fc22207	01a24e2e-dbbb-7342-a83e-c9f53c00d98e	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-09	2026-12-09 15:08:49	[{"item_id":"01a24e2e-dbc1-70fe-8fab-90b069d0d851","item_name":"Ijin Bongkar CPO","quantity":1,"unit":"Unit","hpp_price":1500000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-09 15:08:49	2026-12-09 15:08:49
01a259d9-1927-71a4-8774-4ab3bcc3b1fb	01a259cf-eadb-7111-97b4-63e65a2130a6	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-09	2026-12-09 15:08:49	[{"item_id":"01a259cf-eae1-7305-9f56-63a96f97c874","item_name":"Pembayaran EPB (Pandu Tunda)","quantity":1,"unit":"Kegiatan","hpp_price":3684245,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-09 15:08:49	2026-12-09 15:08:49
01a25a3f-8657-72dd-b517-8e51a1141692	01a259cf-eadb-7111-97b4-63e65a2130a6	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-12-09	2026-12-09 17:00:42	[{"item_id":"01a259cf-eae1-7305-9f56-63a96f97c874","item_name":"Pembayaran EPB (Pandu Tunda)","quantity":1,"unit":"Kegiatan","hpp_price":3684245,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-09 17:00:42	2026-12-09 17:00:42
01a25a3f-8664-7198-bb40-11e20b079eca	01a24e2e-dbbb-7342-a83e-c9f53c00d98e	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-12-09	2026-12-09 17:00:42	[{"item_id":"01a24e2e-dbc1-70fe-8fab-90b069d0d851","item_name":"Ijin Bongkar CPO","quantity":1,"unit":"Unit","hpp_price":1500000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-09 17:00:42	2026-12-09 17:00:42
01a25a3f-866d-72f1-a5d8-e6df0f876cd4	01a24e2e-1ac5-7103-9056-f0b07caa7bcb	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-12-09	2026-12-09 17:00:42	[{"item_id":"01a24e2e-1aca-70f1-ad7a-137cc995c507","item_name":"Penyandaran Bongkar Wilmar","quantity":1,"unit":"Paket","hpp_price":1500000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-09 17:00:42	2026-12-09 17:00:42
01a25edf-d286-71d9-a397-415f263d1695	01a25edf-d26f-716f-9e8c-13933f6d8d82	3	Bu Titik	Admin	submitted_to_director	Pengajuan Kurang Bayar Nota Rampung ke Pak Ryan (Direktur)	Upload Nota Rampung Pelindo (040.12201.26.00051007R3) dan pengajuan kekurangan bayar sebesar Rp 1 ke Direktur.	2026-12-10	2026-12-10 14:34:16	[{"id":"01a25edf-d281-71ee-ad6d-ed4c702dbea3","item_name":"Kurang Bayar Nota Rampung Pelindo (040.12201.26.00051007R3)","quantity":1,"unit":"Dokumen","hpp_price":1,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-10 14:34:16	2026-12-10 14:34:16
01a25edf-d291-708e-9127-fa720235c80d	01a234e0-ad5b-7182-a04b-2cbb4af732b6	3	Bu Titik	Admin	submitted_to_director	Nota Rampung & Pengajuan Kurang Bayar Diterbitkan	Nota Rampung (040.12201.26.00051007R3) diunggah dan pengajuan kurang bayar Pelindo PGJ-2026-0036 (Rp 1) telah dikirim ke Pak Ryan (Direktur).	2026-12-10	2026-12-10 14:34:16	\N	2026-12-10 14:34:16	2026-12-10 14:34:16
01a25ee0-521a-7216-9323-79e67da81249	01a1eca5-239a-7105-b405-1e692884513a	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-523c-700e-9edf-ddbb916d7e6a	01a1ecb7-705b-70d1-abbc-ae1c7a12c76d	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-524a-72fd-9ab6-2d3d4b5d056e	01a1f19e-dd9c-73be-b373-50f4462328a9	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-525a-7287-9773-c4f852335451	01a20658-89f0-7004-97d4-ae0da811d3da	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-52ab-711d-9cde-c4d8b90c4004	01a20ba1-36f1-7120-a61a-43612c14ba7f	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-52b8-7024-8cbc-3a44fc16699a	01a210ef-2302-7052-a018-e8498cc09da1	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-52c9-7041-8fea-18c53feacb6f	01a210ef-7ba4-7132-8f8f-0211bf1f55e6	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-52dc-7269-848d-812071617ab2	01a210ef-d1ad-700b-b725-13ae295a13e2	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-52ef-73e0-9aa1-67f45273d5f4	01a22aae-96f3-73ce-a078-e25f96d53109	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-5301-71b1-9534-01200bce02aa	01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-530d-7214-985b-cb08b298e0ad	01a2343d-7e16-703e-9856-640cba4765f6	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25ee0-5319-7034-a47c-09193365a737	01a234e0-ad5b-7182-a04b-2cbb4af732b6	3	Bu Titik	Admin	completed	Item Pengajuan Telah Diselesaikan	Admin menandai pemenuhan item yang telah disetujui Direktur selesai.	2026-12-10	2026-12-10 14:34:49	\N	2026-12-10 14:34:49	2026-12-10 14:34:49
01a25f11-dbf5-7227-b04c-71cb64678b24	01a25f05-9b39-72af-a5b7-b3df6675737f	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-10	2026-12-10 15:28:55	[{"item_id":"01a25f05-9b3d-72c7-951b-b6d11355f939","item_name":"Pandu Naik + PKK + SPOG","quantity":1,"unit":"Paket","hpp_price":1000000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a25f05-9b40-71af-afd4-3d93269595f8","item_name":"Pembayaran EPB (Pandu Tunda)","quantity":1,"unit":"Kegiatan","hpp_price":1394944,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-10 15:28:55	2026-12-10 15:28:55
01a25f11-dc0e-729d-a949-7edf2e8adbce	01a25f05-9b50-7257-b16c-6614d5d9eb8c	3	Bu Titik	Admin	submitted_to_director	Pengajuan Dikirim ke Pak Ryan (Direktur)	\N	2026-12-10	2026-12-10 15:28:55	[{"item_id":"01a25f05-9b52-7277-9c06-b302fe18d97c","item_name":"Pandu Naik + PKK + SPOG","quantity":1,"unit":"Paket","hpp_price":1000000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a25f05-9b54-72dd-9e63-c5849bb75824","item_name":"Pembayaran EPB (Pandu Tunda)","quantity":1,"unit":"Kegiatan","hpp_price":1421317,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null},{"item_id":"01a25f05-9b56-73d3-99de-0290a66b88b0","item_name":"Ijin Las","quantity":1,"unit":"Paket","hpp_price":1500000,"status":"diajukan_ke_direktur","director_status":"pending","director_notes":null}]	2026-12-10 15:28:55	2026-12-10 15:28:55
01a268ee-d73f-7142-b7b4-c6b39221316a	01a25f05-9b39-72af-a5b7-b3df6675737f	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	2 item disetujui	2026-12-12	2026-12-12 13:26:52	[{"item_id":"01a25f05-9b3d-72c7-951b-b6d11355f939","item_name":"Pandu Naik + PKK + SPOG","quantity":1,"unit":"Paket","hpp_price":1000000,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a25f05-9b40-71af-afd4-3d93269595f8","item_name":"Pembayaran EPB (Pandu Tunda)","quantity":1,"unit":"Kegiatan","hpp_price":1394944,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-12 13:26:52	2026-12-12 13:26:52
01a268ee-d74e-72d9-9948-4e95ae0e677c	01a25f05-9b50-7257-b16c-6614d5d9eb8c	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	3 item disetujui	2026-12-12	2026-12-12 13:26:52	[{"item_id":"01a25f05-9b52-7277-9c06-b302fe18d97c","item_name":"Pandu Naik + PKK + SPOG","quantity":1,"unit":"Paket","hpp_price":1000000,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a25f05-9b54-72dd-9e63-c5849bb75824","item_name":"Pembayaran EPB (Pandu Tunda)","quantity":1,"unit":"Kegiatan","hpp_price":1421317,"status":"disetujui","director_status":"approved","director_notes":null},{"item_id":"01a25f05-9b56-73d3-99de-0290a66b88b0","item_name":"Ijin Las","quantity":1,"unit":"Paket","hpp_price":1500000,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-12 13:26:52	2026-12-12 13:26:52
01a268ee-d75c-7272-8d2d-53d3820a3320	01a25edf-d26f-716f-9e8c-13933f6d8d82	2	Cak Rian	Direktur	director_approved	Disetujui Penuh oleh Pak Ryan (Direktur)	1 item disetujui	2026-12-12	2026-12-12 13:26:52	[{"item_id":"01a25edf-d281-71ee-ad6d-ed4c702dbea3","item_name":"Kurang Bayar Nota Rampung Pelindo (040.12201.26.00051007R3)","quantity":1,"unit":"Dokumen","hpp_price":1,"status":"disetujui","director_status":"approved","director_notes":null}]	2026-12-12 13:26:52	2026-12-12 13:26:52
\.


--
-- Data for Name: request_items; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.request_items (id, request_id, product_id, service_id, item_type, item_name, unit, quantity, required_date, required_time, hpp_price, selling_price, status, is_urgent, notes, created_at, updated_at, vendor_id, attachment_path, director_status, director_notes, is_invoiced, supplier_invoice_number, supplier_invoice_date, supplier_invoice_received_date, supplier_invoice_due_date, supplier_invoice_path, supplier_invoice_uploaded_by, surplus_source_item_id, surplus_amount, original_hpp_price) FROM stdin;
01a259cf-eae1-7305-9f56-63a96f97c874	01a259cf-eadb-7111-97b4-63e65a2130a6	01a1e226-11a7-7315-bb4d-d2a865a467e6	\N	jasa	Pembayaran EPB (Pandu Tunda)	Kegiatan	1.00	2026-12-09	10:00	3684245.00	0.00	disetujui	f	EPB Penyandaran	2026-12-09 14:58:48	2026-12-09 17:00:42	01a1e226-1017-7135-9f03-d74bfaed3932	\N	approved	\N	f	000	2026-12-09	2026-12-09	\N	sja/vendor-invoices/B83R9P6iyD0aHof0vMj7BxRsD6ZuNgOjWfEX2MlO.pdf	3	\N	0.00	3684245.00
01a24e2e-1aca-70f1-ad7a-137cc995c507	01a24e2e-1ac5-7103-9056-f0b07caa7bcb	01a1e226-1070-7331-8aa5-f0d698396856	\N	jasa	Penyandaran Bongkar Wilmar	Paket	1.00	2026-12-07	10:00	1500000.00	0.00	disetujui	f	\N	2026-12-07 08:46:14	2026-12-09 17:00:42	\N	\N	approved	\N	f	000	2026-12-09	2026-12-09	\N	sja/vendor-invoices/K265rG4aDql3A2XEsTlHPrQnII7gaxBs8Slv3a5A.pdf	3	\N	0.00	1500000.00
01a1ecb7-7069-7283-afc3-c6e61847e7a7	01a1ecb7-705b-70d1-abbc-ae1c7a12c76d	01a1e226-1180-72d1-b4a3-edab9f74c8e3	\N	jasa	Tambahan Biaya Taktis (Clearance In (Syahbandar & Karantina))	Kegiatan	1.00	2026-11-18	\N	1000000.00	0.00	selesai	f	Kekurangan realisasi biaya taktis Rp 1.000.000 | Aktualisasi: Pandu naik + pkk + spog	2026-11-18 10:33:27	2026-12-10 14:34:49	\N	\N	approved	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	1000000.00
01a1eca5-239e-71c5-85a6-d0da4c6b5a54	01a1eca5-239a-7105-b405-1e692884513a	01a1e226-1070-7331-8aa5-f0d698396856	\N	jasa	Clearance In (Syahbandar & Karantina)	Dokumen	1.00	2026-11-18	\N	1241977.00	0.00	selesai	t	\N	2026-11-18 10:13:27	2026-12-10 14:34:49	01a1e226-1017-7135-9f03-d74bfaed3932	\N	approved	\N	f	PK3313000007 / PKK.DN.IDGRE.2611.000440	2026-11-18	2026-11-18	\N	sja/vendor-invoices/lnTxH7IEcsjEQywGfVj3DEOnLkx7ZlOdmStCLlyC.pdf	3	\N	0.00	1241977.00
01a1f19e-dd9f-7322-899e-9705ea8f4563	01a1f19e-dd9c-73be-b373-50f4462328a9	01a1f198-6f32-72a6-9e09-0d12ebaaee31	\N	non_jasa	Perahu	kali	1.00	2026-11-19	10:00	100000.00	0.00	selesai	f	\N	2026-11-19 09:24:42	2026-12-10 14:34:49	\N	\N	approved	\N	f	001	2026-11-19	2026-11-19	\N	sja/vendor-invoices/eVUgaTRWs6p6qn4A62dNtM1bOLQdTg7okJGJxpZw.jpg	3	\N	0.00	100000.00
01a210e8-3c13-7287-9919-e6d9997e3a8a	01a210e8-3c09-706c-afe1-cfdfa6d6fc08	\N	\N	jasa	Perpanjangan Surat / Endors Surat Laut	Paket	1.00	2026-11-25	10:00	0.00	0.00	pending	f	Layanan Perpanjangan Surat / Endors Surat Laut armada KM SURYA PESONA	2026-11-25 11:13:04	2026-11-25 11:13:04	\N	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a210e9-a203-72e9-af61-ce9d315fd794	01a210e9-a1fd-70b5-919b-b36a43f35f77	\N	\N	jasa	Perpanjangan Surat / Endors Surat Laut	Paket	1.00	2026-11-25	10:00	0.00	0.00	pending	f	Layanan Perpanjangan Surat / Endors Surat Laut armada KM PUTRA KUSUMA	2026-11-25 11:14:36	2026-11-25 11:14:36	\N	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a210e9-ebd4-7251-a000-83355445cd7a	01a210e9-ebce-7220-9e15-936a92f36945	\N	\N	jasa	Perpanjangan Surat / Endors Surat Laut	Paket	1.00	2026-11-25	10:00	0.00	0.00	pending	f	Layanan Perpanjangan Surat / Endors Surat Laut armada KM PUTRA KUSUMA	2026-11-25 11:14:55	2026-11-25 11:14:55	\N	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a22a79-b9da-7318-a64d-b1e2dadad4d2	01a22a79-b9cf-7003-96d6-d0c3bf27e930	01a1e226-1070-7331-8aa5-f0d698396856	\N	jasa	Clearance In (Syahbandar & Karantina)	Paket	1.00	2026-11-30	10:00	2500000.00	0.00	pending	t	\N	2026-11-30 10:22:30	2026-11-30 10:22:30	\N	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a26803-42aa-7138-9ee2-a2588b4ceb63	01a26803-42a6-7088-8952-62ccb7a44d35	01a1e226-1090-70b6-9a42-1c99c149e3a5	\N	jasa	Jasa Sandar & Tambat Dermaga	Kegiatan	1.00	2026-12-12	10:00	1500000.00	0.00	pending	f	\N	2026-12-12 09:09:33	2026-12-12 09:09:33	\N	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a2685e-43a7-738c-80c0-f50652fec1c6	01a2685e-43a2-7034-aedd-22bae6827169	01a1e226-10e0-7194-b67e-29d29cb09ef8	\N	non_jasa	Air Tawar Kapal (Fresh Water Supply)	Ton	30.00	2026-12-12	10:00	70000.00	0.00	pending	f	Air saat labuh	2026-12-12 10:48:57	2026-12-12 10:48:57	01a1e226-102b-7054-8f6a-f12638cca89c	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a2685e-43bf-7346-b6b8-8cf81a628bc4	01a2685e-43bc-7035-bafd-eb0f6d14a15c	\N	\N	non_jasa	Kekurangan Ijin Las	Unit	1.00	2026-12-12	10:00	200000.00	0.00	pending	f	\N	2026-12-12 10:48:57	2026-12-12 10:48:57	\N	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a26864-d4b8-7142-a107-d8376f574cd8	01a26864-d4b3-7087-a534-1e867af391c4	01a1e226-10e0-7194-b67e-29d29cb09ef8	\N	non_jasa	Air Tawar Kapal (Fresh Water Supply)	Ton	30.00	2026-12-12	10:00	70000.00	0.00	pending	f	Air tawar saat labuh	2026-12-12 10:56:08	2026-12-12 10:56:08	01a1e226-102b-7054-8f6a-f12638cca89c	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a22aae-96d7-70a8-8233-1fb3cd5a9d4b	01a22aae-96d2-72f7-bb79-07f436722c2f	01a1f742-e585-7005-b502-8d63c4318f35	\N	jasa	Pandu Naik + PKK + SPOG	Paket	1.00	2026-11-30	10:00	1000000.00	0.00	disetujui	f	\N	2026-11-30 11:20:14	2026-11-30 15:23:42	\N	\N	approved	\N	f	001	2026-11-30	2026-11-30	\N	sja/vendor-invoices/xi13uaZQhjU5iZX5IkzgIaDrahHaSziIMMD1ODs5.jpg	3	\N	0.00	1000000.00
01a22aae-96dc-73f0-82cb-2a75877a3151	01a22aae-96d2-72f7-bb79-07f436722c2f	01a1e226-11a7-7315-bb4d-d2a865a467e6	\N	jasa	Pembayaran EPB (Pandu Tunda)	Kegiatan	1.00	2026-11-30	10:00	1713185.00	0.00	disetujui	f	Uper Pandu	2026-11-30 11:20:14	2026-11-30 15:23:42	01a1e226-1017-7135-9f03-d74bfaed3932	\N	approved	\N	f	081	2026-11-30	2026-11-30	\N	sja/vendor-invoices/3hTtJpSdWNQYGciwDpsNDvqQg99kZOhb3pCH7GX2.pdf	3	\N	0.00	1713185.00
01a25f05-9b3d-72c7-951b-b6d11355f939	01a25f05-9b39-72af-a5b7-b3df6675737f	01a1f742-e585-7005-b502-8d63c4318f35	\N	jasa	Pandu Naik + PKK + SPOG	Paket	1.00	2026-12-10	10:00	1000000.00	0.00	disetujui	f	\N	2026-12-10 15:15:32	2026-12-12 13:26:52	\N	\N	approved	\N	f	-	2026-12-10	2026-12-10	\N	sja/vendor-invoices/jWHuEpNUlPKYF9yesIDWDze7BVHXeJWcro9dgTMF.pdf	3	\N	0.00	1000000.00
01a25f05-9b40-71af-afd4-3d93269595f8	01a25f05-9b39-72af-a5b7-b3df6675737f	01a1e226-11a7-7315-bb4d-d2a865a467e6	\N	jasa	Pembayaran EPB (Pandu Tunda)	Kegiatan	1.00	2026-12-10	10:00	1394944.00	0.00	disetujui	f	Uper pandu	2026-12-10 15:15:32	2026-12-12 13:26:52	01a1e226-1017-7135-9f03-d74bfaed3932	\N	approved	\N	f	-	2026-12-10	2026-12-10	\N	sja/vendor-invoices/P4gkAN4msvWLQnjjkL86vYfnlZw4anJS5LDG8OTZ.pdf	3	\N	0.00	1394944.00
01a25f05-9b52-7277-9c06-b302fe18d97c	01a25f05-9b50-7257-b16c-6614d5d9eb8c	01a1f742-e585-7005-b502-8d63c4318f35	\N	jasa	Pandu Naik + PKK + SPOG	Paket	1.00	2026-12-10	10:00	1000000.00	0.00	disetujui	f	\N	2026-12-10 15:15:32	2026-12-12 13:26:52	\N	\N	approved	\N	f	-	2026-12-10	2026-12-10	\N	sja/vendor-invoices/IbDZNDgl26AKHpag4aEz4kN3GOOxeHAJvBop8nF3.pdf	3	\N	0.00	1000000.00
01a25f05-9b54-72dd-9e63-c5849bb75824	01a25f05-9b50-7257-b16c-6614d5d9eb8c	01a1e226-11a7-7315-bb4d-d2a865a467e6	\N	jasa	Pembayaran EPB (Pandu Tunda)	Kegiatan	1.00	2026-12-10	10:00	1421317.00	0.00	disetujui	f	Uper Pandu	2026-12-10 15:15:32	2026-12-12 13:26:52	01a1e226-1017-7135-9f03-d74bfaed3932	\N	approved	\N	f	-	2026-12-10	2026-12-10	\N	sja/vendor-invoices/4qn7t9PibSRqnw1XGPGH5mGTfbZ5sxK05S9z7qmv.pdf	3	\N	0.00	1421317.00
01a2343a-cb3c-713f-a5af-a6c13e700080	01a2343a-cb38-7143-9684-2f108a9b2f8d	01a23432-8e7d-72da-8cae-ffccdd0fc085	\N	non_jasa	Kapal Patroli	Kali	1.00	2026-12-02	10:00	200000.00	0.00	disetujui	f	Kamla	2026-12-02 07:49:58	2026-12-02 20:01:26	\N	\N	approved	\N	f	000	2026-12-02	2026-12-02	\N	sja/vendor-invoices/wAqDEP64TjE7kfQ9IHblU0iJIK2ZkOl3a4MueP2V.jpg	3	\N	0.00	200000.00
01a2343a-cb3f-70ed-b21a-20e930f08f96	01a2343a-cb38-7143-9684-2f108a9b2f8d	01a1f198-6f32-72a6-9e09-0d12ebaaee31	\N	non_jasa	Perahu	Paket	1.00	2026-12-02	10:00	100000.00	0.00	disetujui	f	\N	2026-12-02 07:49:58	2026-12-02 20:01:26	\N	\N	approved	\N	f	000	2026-12-02	2026-12-02	\N	sja/vendor-invoices/t2q2W52YPTozaGOp2u6QTWqlwz7p2dcfo52dxdmM.jpg	3	\N	0.00	100000.00
01a244e4-1f3c-7343-af1b-1b14a18f02c7	01a244e4-1f28-71ee-b348-09bf13d01d03	01a1e226-10e0-7194-b67e-29d29cb09ef8	\N	non_jasa	Air Tawar Kapal (Fresh Water Supply)	Ton	20.00	2026-12-05	10:00	70000.00	0.00	disetujui	f	Air 20 ton saat labuh	2026-12-05 13:28:50	2026-12-05 14:14:23	\N	\N	approved	\N	f	000	2026-12-05	2026-12-05	\N	sja/vendor-invoices/V6n65XYjZpPnGhpeyBxKyg5Mg7lBEdxHI8RE2XuG.jpg	3	\N	0.00	70000.00
01a244e4-1f49-72a9-8301-a3c0806991e1	01a244e4-1f28-71ee-b348-09bf13d01d03	\N	\N	non_jasa	Penyandaran bongkar di wilmar	Paket	1.00	2026-12-05	10:00	1500000.00	0.00	disetujui	f	\N	2026-12-05 13:28:50	2026-12-05 14:14:23	\N	\N	approved	\N	f	000	2026-12-05	2026-12-05	\N	sja/vendor-invoices/1MDY0Kuxg2yJXtlQ5UOe3EdHkSZ9dNMdcZ642eRf.pdf	3	\N	0.00	1500000.00
01a244e4-1f4c-7076-a710-1aef6f15b347	01a244e4-1f28-71ee-b348-09bf13d01d03	\N	\N	non_jasa	Ijin bongkar CPO	Unit	1.00	2026-12-05	10:00	1500000.00	0.00	disetujui	f	\N	2026-12-05 13:28:50	2026-12-05 14:14:23	\N	\N	approved	\N	f	000	2026-12-05	2026-12-05	\N	sja/vendor-invoices/bzyfKv1pElap4QXttPveoCyKyfx6ZZ4ZUSwoxV26.pdf	3	\N	0.00	1500000.00
01a24e2e-dbc1-70fe-8fab-90b069d0d851	01a24e2e-dbbb-7342-a83e-c9f53c00d98e	\N	\N	non_jasa	Ijin Bongkar CPO	Unit	1.00	2026-12-07	10:00	1500000.00	0.00	disetujui	f	\N	2026-12-07 08:47:03	2026-12-09 17:00:42	\N	\N	approved	\N	f	000	2026-12-09	2026-12-09	\N	sja/vendor-invoices/gHWIspMfW6yc1dMijPiDuq3ZrPjdy02lpwMjcNwE.pdf	3	\N	0.00	1500000.00
01a20658-89f5-72c3-a27e-e7bc7116879c	01a20658-89f0-7004-97d4-ae0da811d3da	\N	\N	non_jasa	Ijin Las	Unit	1.00	2026-11-23	10:00	1500000.00	0.00	selesai	f	Pengelasan pintu dan dudukan crane	2026-11-23 09:59:55	2026-12-10 14:34:49	\N	\N	approved	\N	f	080/SJA/BO/XI/26	2026-11-23	2026-11-23	\N	sja/vendor-invoices/OTsQhgDEuKakhdV10AcY0fSJDTyCiTkqQVOW1AGF.jpg	3	\N	0.00	1500000.00
01a210ef-d1b1-72de-a354-50ab158332fa	01a210ef-d1ad-700b-b725-13ae295a13e2	\N	\N	non_jasa	PERPANJANGAN SERTIFIKAT DERRATING	Unit	1.00	2026-11-25	10:00	1800000.00	0.00	selesai	f	\N	2026-11-25 11:21:21	2026-12-10 14:34:49	\N	\N	approved	\N	f	-	2026-11-25	2026-11-25	\N	sja/vendor-invoices/dLiYPSu3r00umeHTnczmNM8cLEyxOQYku2xlxNvy.jpg	3	\N	0.00	1800000.00
01a210ef-7ba7-714e-9712-cc721b126677	01a210ef-7ba4-7132-8f8f-0211bf1f55e6	\N	\N	non_jasa	PERPANJANGAN SERTIFIKAT SAFE MANNING	Unit	1.00	2026-11-25	10:00	1500000.00	0.00	selesai	f	\N	2026-11-25 11:20:59	2026-12-10 14:34:49	\N	\N	approved	\N	f	-	2026-11-25	2026-11-25	\N	sja/vendor-invoices/cLkgCsm5Mrn2PFgW4twZCFyl136piJBjEArqSiNu.jpg	3	\N	0.00	1500000.00
01a210ef-2306-72b0-bb0c-d553b15be627	01a210ef-2302-7052-a018-e8498cc09da1	\N	\N	non_jasa	PERPANJANGAN SERTIFIKAT NTR	Unit	1.00	2026-11-25	10:00	7500000.00	0.00	selesai	f	\N	2026-11-25 11:20:37	2026-12-10 14:34:49	\N	\N	approved	\N	f	-	2026-11-25	2026-11-25	\N	sja/vendor-invoices/cGAsrKdsFYzT3mxTi7yZ1jryPN2YvcnbzHHHkfla.jpg	3	\N	0.00	7500000.00
01a20ba1-36f6-7399-9183-3269b9c7e87d	01a20ba1-36f1-7120-a61a-43612c14ba7f	\N	\N	non_jasa	Kekurangan Ijin Las	KALI	1.00	2026-11-24	10:00	200000.00	0.00	selesai	f	\N	2026-11-24 10:37:24	2026-12-10 14:34:49	\N	\N	approved	\N	f	-	2026-11-24	2026-11-24	\N	sja/vendor-invoices/yzc6mvjiCeOc7lJtjhg6dyh24MWA1tRXu2vN0JgE.pdf	3	\N	0.00	200000.00
01a22aae-96f5-7290-9dfc-c74972e956c9	01a22aae-96f3-73ce-a078-e25f96d53109	01a1e226-10e0-7194-b67e-29d29cb09ef8	\N	non_jasa	Air Tawar Kapal (Fresh Water Supply)	Ton	30.00	2026-11-30	10:00	70000.00	0.00	selesai	f	Air 30 ton saat labuh	2026-11-30 11:20:14	2026-12-10 14:34:49	\N	\N	approved	\N	f	000	2026-11-30	2026-11-30	\N	sja/vendor-invoices/PTkWYQwGY5NAXWJSRVZOhS6HkBDMt85Gf09uXs3q.jpg	3	\N	0.00	70000.00
01a234e0-ad62-70e5-b516-989eb38133d4	01a234e0-ad5b-7182-a04b-2cbb4af732b6	\N	\N	non_jasa	Kekurangan Perpanjangan Ntr	Unit	1.00	2026-12-02	10:00	3760000.00	0.00	selesai	f	\N	2026-12-02 10:51:09	2026-12-10 14:34:49	\N	\N	approved	\N	f	-	2026-12-02	2026-12-02	\N	sja/vendor-invoices/VWPjkAvFCNsZ7l678OtZHDZPqzPDd3q6SYw1Zv6q.pdf	3	\N	0.00	3760000.00
01a234e0-ad66-73ab-bd3e-e747e623b234	01a234e0-ad5b-7182-a04b-2cbb4af732b6	\N	\N	non_jasa	Kekurangan Clearence	Unit	1.00	2026-12-02	10:00	2467434.00	0.00	selesai	f	\N	2026-12-02 10:51:09	2026-12-10 14:34:49	\N	\N	approved	\N	f	-	2026-12-02	2026-12-02	\N	sja/vendor-invoices/FEJFF03MzUaigAkrfiLMFqGHoVdqpUOwKrgYs7Lg.pdf	3	\N	0.00	2467434.00
01a2343d-7e1a-710e-a0e8-9c37c0835f14	01a2343d-7e16-703e-9856-640cba4765f6	01a1f198-6f32-72a6-9e09-0d12ebaaee31	\N	non_jasa	Perahu	Paket	1.00	2026-12-02	10:00	200000.00	0.00	selesai	f	Perahu survey perpanjangan surat	2026-12-02 07:52:54	2026-12-10 14:34:49	\N	\N	approved	\N	f	000	2026-12-02	2026-12-02	\N	sja/vendor-invoices/hvAZ4gJfe0yNZvPy65FkP2uJ8FYuDlEbg7izAARu.jpg	3	\N	0.00	200000.00
01a2343a-cb54-716c-b9a0-9c774cf245bc	01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c	01a1e226-1070-7331-8aa5-f0d698396856	\N	jasa	Clearance Out (Syahbandar & Karantina)	Paket	1.00	2026-12-02	10:00	3000000.00	0.00	selesai	t	\N	2026-12-02 07:49:58	2026-12-10 14:34:49	\N	\N	approved	\N	f	000	2026-12-02	2026-12-02	\N	sja/vendor-invoices/ijPgu6TvhPjQH7AoouURMFMDZejkDjqOWtTDrepe.jpg	3	\N	0.00	3000000.00
01a234e0-ad68-73b1-88ba-c405f3945ccf	01a234e0-ad5b-7182-a04b-2cbb4af732b6	01a1e226-1180-72d1-b4a3-edab9f74c8e3	\N	jasa	Taktis temuan kecoa	Unit	1.00	2026-12-02	10:00	1250000.00	0.00	selesai	f	\N	2026-12-02 10:51:09	2026-12-10 14:34:49	\N	\N	approved	\N	f	-	2026-12-02	2026-12-02	\N	sja/vendor-invoices/2vUGCjU6XFjYqLLj4fmB5hxvQ2cafAmuO0eeqNnU.jpg	3	\N	0.00	1250000.00
01a26802-9ea0-73cd-a75d-f930ddbafaa0	01a26802-9e99-73e6-88d9-2a867bf4cf20	01a1e226-1070-7331-8aa5-f0d698396856	\N	jasa	Clearance Out (Syahbandar & Karantina)	Paket	1.00	2026-12-12	10:00	2500000.00	0.00	pending	t	\N	2026-12-12 09:08:51	2026-12-12 09:08:51	\N	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a26803-db97-7338-9ac9-e03fba980f76	01a26803-db94-70ac-a1fa-2dd784f2ae65	\N	\N	non_jasa	perpanjangan ijin las	Unit	1.00	2026-12-12	10:00	1299000.00	0.00	pending	f	\N	2026-12-12 09:10:13	2026-12-12 09:10:13	\N	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a2685f-f435-7358-85c8-594b2e67f04c	01a2685f-f431-727c-9c47-8ba7a2784f93	01a1e226-11a7-7315-bb4d-d2a865a467e6	\N	jasa	Pembayaran EPB (Pandu Tunda)	Kegiatan	1.00	2026-12-12	10:00	3472084.00	0.00	pending	f	EPB Penyandaran	2026-12-12 10:50:48	2026-12-12 10:50:48	01a1e226-1017-7135-9f03-d74bfaed3932	\N	pending	\N	f	\N	\N	\N	\N	\N	\N	\N	0.00	\N
01a25f05-9b56-73d3-99de-0290a66b88b0	01a25f05-9b50-7257-b16c-6614d5d9eb8c	\N	\N	non_jasa	Ijin Las	Paket	1.00	2026-12-10	10:00	1500000.00	0.00	disetujui	f	Ijin Perngelasan	2026-12-10 15:15:32	2026-12-12 13:26:52	\N	\N	approved	\N	f	-	2026-12-10	2026-12-10	\N	sja/vendor-invoices/r689EgAwlMPIYJ7aDqTz2yOVoDEBL2JeuD1NOZbB.pdf	3	\N	0.00	1500000.00
01a25edf-d281-71ee-ad6d-ed4c702dbea3	01a25edf-d26f-716f-9e8c-13933f6d8d82	01a1e226-115f-7268-bfe3-2f2d334bb72e	\N	jasa	Kurang Bayar Nota Rampung Pelindo (040.12201.26.00051007R3)	Dokumen	1.00	2026-12-10	\N	1.00	0.00	disetujui	t	Kekurangan bayar Nota Rampung Pelindo: Rp 1	2026-12-10 14:34:16	2026-12-12 13:26:52	01a1e226-1017-7135-9f03-d74bfaed3932	sja/completion-notes/8ruUn4NzKYiNHiHrAQeekcg2R9bvIwR2ud4gygbd.pdf	approved	\N	f	040.12201.26.00051007R3	2026-12-10	2026-12-10	2026-12-17	sja/completion-notes/8ruUn4NzKYiNHiHrAQeekcg2R9bvIwR2ud4gygbd.pdf	3	\N	0.00	1.00
\.


--
-- Data for Name: requests; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.requests (id, request_number, ship_id, created_by, status, request_date, notes, completed_at, cancelled_at, port_call_id, created_at, updated_at, deleted_at, port_id, service_type, company_id, forwarded_to_director_at, director_reviewed_at, requested_port_call_status, operational_occurred_at, batch_number, admin_forward_notes) FROM stdin;
01a210e8-3c09-706c-afe1-cfdfa6d6fc08	PGJ-2026-0019	01a1ec9a-f215-734c-8007-fb16912cb79d	4	Menunggu Approval	2026-11-25	Pengajuan Perpanjangan Surat / Endors Surat Laut (Bagian: Deck) Pemesan: YUYUN — Catatan Bu Titik: PERMOHONAN PERPANJANGAN SERTIFIKAT NTR	\N	\N	01a210d1-dc00-7005-8d12-c9b8b045800d	2026-11-25 11:13:04	2026-11-25 11:13:04	\N	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	Perpanjangan Surat / Endors Surat Laut	01a1ec99-ae08-730b-bb56-ac8bd6acf3a7	\N	\N	\N	\N	PGJ-2026-0019	\N
01a210e9-a1fd-70b5-919b-b36a43f35f77	PGJ-2026-0020	01a1eca3-786c-7230-bd66-8858f58662a3	4	Menunggu Approval	2026-11-25	Pengajuan Perpanjangan Surat / Endors Surat Laut (Bagian: Deck) Pemesan: IWAN — Catatan Bu Titik: PERPANJANGAN SAFE MANNING	\N	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-25 11:14:36	2026-11-25 11:14:36	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Perpanjangan Surat / Endors Surat Laut	01a1eca1-502d-73f6-beb9-91a598ddb902	\N	\N	\N	\N	PGJ-2026-0020	\N
01a210e9-ebce-7220-9e15-936a92f36945	PGJ-2026-0021	01a1eca3-786c-7230-bd66-8858f58662a3	4	Menunggu Approval	2026-11-25	Pengajuan Perpanjangan Surat / Endors Surat Laut (Bagian: Deck) Pemesan: IWAN — Catatan Bu Titik: PERPANJANGAN SERTIFIKAT DERRATING	\N	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-25 11:14:55	2026-11-25 11:14:55	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Perpanjangan Surat / Endors Surat Laut	01a1eca1-502d-73f6-beb9-91a598ddb902	\N	\N	\N	\N	PGJ-2026-0021	\N
01a22a79-b9cf-7003-96d6-d0c3bf27e930	PGJ-2026-0025	01a22a6a-92d2-7220-a4c8-d7f644de0f07	4	Menunggu Approval	2026-11-30	Pengajuan Kedatangan (Clearance In) (Bagian: Deck) Pemesan: LINA	\N	\N	01a22a6d-8578-7263-8314-f743281da9a0	2026-11-30 10:22:30	2026-11-30 10:22:30	\N	01a22a6b-7170-718e-b4e5-374a3fc10bf8	clearance_in	01a22a68-13dd-70cc-9c1b-0922abe70ef5	\N	\N	anchored	2026-11-28 00:00:00	PGJ-2026-0025	\N
01a22aae-96d2-72f7-bb79-07f436722c2f	PGJ-2026-0026	01a22a6a-92d2-7220-a4c8-d7f644de0f07	3	Disetujui	2026-11-30	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: LINA	\N	\N	01a22a6d-8578-7263-8314-f743281da9a0	2026-11-30 11:20:14	2026-11-30 15:23:42	\N	01a22a6b-7170-718e-b4e5-374a3fc10bf8	Kebutuhan Kapal	01a22a68-13dd-70cc-9c1b-0922abe70ef5	2026-11-30 14:23:36	2026-11-30 15:23:42	\N	\N	PGJ-2026-0026	\N
01a2343a-cb38-7143-9684-2f108a9b2f8d	PGJ-2026-0028	01a22a6a-92d2-7220-a4c8-d7f644de0f07	3	Disetujui	2026-12-02	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: LINA	\N	\N	01a22a6d-8578-7263-8314-f743281da9a0	2026-12-02 07:49:58	2026-12-02 20:01:26	\N	01a22a6b-7170-718e-b4e5-374a3fc10bf8	Kebutuhan Kapal	01a22a68-13dd-70cc-9c1b-0922abe70ef5	2026-12-02 13:31:17	2026-12-02 20:01:26	\N	\N	PGJ-2026-0028	\N
01a244e4-1f28-71ee-b348-09bf13d01d03	PGJ-2026-0032	01a22a6a-92d2-7220-a4c8-d7f644de0f07	3	Disetujui	2026-12-05	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: LINA	\N	\N	01a22a6d-8578-7263-8314-f743281da9a0	2026-12-05 13:28:50	2026-12-05 14:14:23	\N	01a22a6b-7170-718e-b4e5-374a3fc10bf8	Kebutuhan Kapal	01a22a68-13dd-70cc-9c1b-0922abe70ef5	2026-12-05 13:33:27	2026-12-05 14:14:23	\N	\N	PGJ-2026-0032	\N
01a259cf-eadb-7111-97b4-63e65a2130a6	PGJ-2026-0035	01a22a6a-92d2-7220-a4c8-d7f644de0f07	3	Disetujui	2026-12-09	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: LINA	\N	\N	01a22a6d-8578-7263-8314-f743281da9a0	2026-12-09 14:58:48	2026-12-09 17:00:42	\N	01a22a6b-7170-718e-b4e5-374a3fc10bf8	Kebutuhan Kapal	01a22a68-13dd-70cc-9c1b-0922abe70ef5	2026-12-09 15:08:49	2026-12-09 17:00:42	\N	\N	PGJ-2026-0035	\N
01a24e2e-dbbb-7342-a83e-c9f53c00d98e	PGJ-2026-0034	01a22a6a-92d2-7220-a4c8-d7f644de0f07	4	Disetujui	2026-12-07	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: LINA	\N	\N	01a22a6d-8578-7263-8314-f743281da9a0	2026-12-07 08:47:03	2026-12-09 17:00:42	\N	01a22a6b-7170-718e-b4e5-374a3fc10bf8	Kebutuhan Kapal	01a22a68-13dd-70cc-9c1b-0922abe70ef5	2026-12-09 15:08:49	2026-12-09 17:00:42	\N	\N	PGJ-2026-0034	\N
01a24e2e-1ac5-7103-9056-f0b07caa7bcb	PGJ-2026-0033	01a22a6a-92d2-7220-a4c8-d7f644de0f07	4	Disetujui	2026-12-07	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: LINA	\N	\N	01a22a6d-8578-7263-8314-f743281da9a0	2026-12-07 08:46:14	2026-12-09 17:00:42	\N	01a22a6b-7170-718e-b4e5-374a3fc10bf8	Kebutuhan Kapal	01a22a68-13dd-70cc-9c1b-0922abe70ef5	2026-12-09 15:08:49	2026-12-09 17:00:42	\N	\N	PGJ-2026-0033	\N
01a1eca5-239a-7105-b405-1e692884513a	REQ-CIN-26-0001	01a1eca3-786c-7230-bd66-8858f58662a3	3	Selesai	2026-11-18	Pengajuan Clearance In untuk kapal KM PUTRA KUSUMA (JOB-185/ARM/KBM/XI/2026)	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-18 10:13:27	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	clearance_in	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-18 10:34:20	2026-11-18 10:47:07	anchored	2026-11-18 00:00:00	\N	\N
01a1ecb7-705b-70d1-abbc-ae1c7a12c76d	PGJ-2026-0015	01a1eca3-786c-7230-bd66-8858f58662a3	3	Selesai	2026-11-18	Pengajuan Tambahan Biaya Taktis (Kekurangan Realisasi). Ref: REQ-CIN-26-0001. [Catatan Aktualisasi Riil: Pandu naik + pkk + spog]	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-18 10:33:27	2026-12-10 14:34:49	\N	\N	clearance_in	\N	2026-11-18 10:33:27	2026-11-18 10:47:07	anchored	2026-11-18 00:00:00	\N	Pengajuan tambahan kekurangan biaya taktis clearance.
01a1f19e-dd9c-73be-b373-50f4462328a9	PGJ-2026-0016	01a1eca3-786c-7230-bd66-8858f58662a3	3	Selesai	2026-11-19	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-19 09:24:42	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-19 11:17:10	2026-11-19 11:18:04	\N	\N	PGJ-2026-0016	\N
01a25edf-d26f-716f-9e8c-13933f6d8d82	PGJ-2026-0036	01a1eca3-786c-7230-bd66-8858f58662a3	3	Disetujui	2026-12-10	Pengajuan Kurang Bayar Nota Rampung Pelindo (040.12201.26.00051007R3). Ref: PGJ-2026-0031.	\N	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-12-10 14:34:16	2026-12-12 13:26:52	\N	\N	Kebutuhan Kapal	\N	2026-12-10 14:34:16	2026-12-12 13:26:52	departed	2026-12-10 14:34:16	\N	Pengajuan kekurangan bayar Nota Rampung Pelindo ke Pak Ryan (Direktur).
01a20658-89f0-7004-97d4-ae0da811d3da	PGJ-2026-0017	01a1eca3-786c-7230-bd66-8858f58662a3	4	Selesai	2026-11-23	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-23 09:59:55	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-23 10:43:35	2026-11-23 11:52:13	\N	\N	PGJ-2026-0017	\N
01a20ba1-36f1-7120-a61a-43612c14ba7f	PGJ-2026-0018	01a1eca3-786c-7230-bd66-8858f58662a3	3	Selesai	2026-11-24	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-24 10:37:24	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-24 10:38:33	2026-11-26 15:54:42	\N	\N	PGJ-2026-0018	\N
01a210ef-2302-7052-a018-e8498cc09da1	PGJ-2026-0022	01a1eca3-786c-7230-bd66-8858f58662a3	4	Selesai	2026-11-25	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-25 11:20:37	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-25 11:30:03	2026-11-26 15:54:42	\N	\N	PGJ-2026-0022	\N
01a210ef-7ba4-7132-8f8f-0211bf1f55e6	PGJ-2026-0023	01a1eca3-786c-7230-bd66-8858f58662a3	4	Selesai	2026-11-25	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-25 11:20:59	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-25 11:30:03	2026-11-26 15:54:42	\N	\N	PGJ-2026-0023	\N
01a210ef-d1ad-700b-b725-13ae295a13e2	PGJ-2026-0024	01a1eca3-786c-7230-bd66-8858f58662a3	4	Selesai	2026-11-25	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-25 11:21:21	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-25 11:30:03	2026-11-26 15:54:42	\N	\N	PGJ-2026-0024	\N
01a22aae-96f3-73ce-a078-e25f96d53109	PGJ-2026-0027	01a1eca3-786c-7230-bd66-8858f58662a3	3	Selesai	2026-11-30	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-11-30 11:20:14	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-30 14:23:36	2026-11-30 15:23:42	\N	\N	PGJ-2026-0026	\N
01a2343a-cb51-71cf-a4a9-d4dae5f5ce9c	PGJ-2026-0029	01a1eca3-786c-7230-bd66-8858f58662a3	3	Selesai	2026-12-02	Pengajuan Keberangkatan (Clearance Out) (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-12-02 07:49:58	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	clearance_out	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-12-02 13:31:17	2026-12-02 20:01:15	departed	2026-12-02 00:00:00	PGJ-2026-0028	\N
01a2343d-7e16-703e-9856-640cba4765f6	PGJ-2026-0030	01a1eca3-786c-7230-bd66-8858f58662a3	3	Selesai	2026-12-02	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-12-02 07:52:54	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-12-02 13:31:17	2026-12-02 20:01:15	\N	\N	PGJ-2026-0030	\N
01a234e0-ad5b-7182-a04b-2cbb4af732b6	PGJ-2026-0031	01a1eca3-786c-7230-bd66-8858f58662a3	3	Selesai	2026-12-02	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: IWAN	2026-12-10 14:34:49	\N	01a1eca4-e494-73fd-830a-a898f8d36815	2026-12-02 10:51:09	2026-12-10 14:34:49	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-12-02 13:31:17	2026-12-02 20:01:15	\N	\N	PGJ-2026-0031	\N
01a26802-9e99-73e6-88d9-2a867bf4cf20	PGJ-2026-0039	01a22a6a-92d2-7220-a4c8-d7f644de0f07	4	Menunggu Approval	2026-12-12	Pengajuan Keberangkatan (Clearance Out) (Bagian: Deck) Pemesan: LINA	\N	\N	01a22a6d-8578-7263-8314-f743281da9a0	2026-12-12 09:08:51	2026-12-12 09:08:51	\N	01a22a6b-7170-718e-b4e5-374a3fc10bf8	clearance_out	01a22a68-13dd-70cc-9c1b-0922abe70ef5	\N	\N	departed	2026-12-12 00:00:00	PGJ-2026-0039	\N
01a26803-42a6-7088-8952-62ccb7a44d35	PGJ-2026-0040	01a25edc-aadd-7058-a6e9-84e0a936e361	4	Menunggu Approval	2026-12-12	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: Doni Aprianto	\N	\N	01a25edd-4209-7198-a6ec-075e72bbf73f	2026-12-12 09:09:33	2026-12-12 09:09:33	\N	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	Kebutuhan Kapal	01a25ed9-8237-708a-b8b3-b419a11ffe9f	\N	\N	\N	\N	PGJ-2026-0040	\N
01a26803-db94-70ac-a1fa-2dd784f2ae65	PGJ-2026-0041	01a25ed9-8c61-71e6-8440-905051cb3ced	4	Menunggu Approval	2026-12-12	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: Doni Aprianto	\N	\N	01a25eda-460f-71e5-8ce9-e47eff4e61b7	2026-12-12 09:10:13	2026-12-12 09:10:13	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a25ed9-8237-708a-b8b3-b419a11ffe9f	\N	\N	\N	\N	PGJ-2026-0041	\N
01a2685e-43a2-7034-aedd-22bae6827169	PGJ-2026-0042	01a25edc-aadd-7058-a6e9-84e0a936e361	3	Menunggu Approval	2026-12-12	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: Doni Aprianto	\N	\N	01a25edd-4209-7198-a6ec-075e72bbf73f	2026-12-12 10:48:57	2026-12-12 10:48:57	\N	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	Kebutuhan Kapal	01a25ed9-8237-708a-b8b3-b419a11ffe9f	\N	\N	\N	\N	PGJ-2026-0042	\N
01a2685e-43bc-7035-bafd-eb0f6d14a15c	PGJ-2026-0043	01a25ed9-8c61-71e6-8440-905051cb3ced	3	Menunggu Approval	2026-12-12	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: Doni Aprianto	\N	\N	01a25eda-460f-71e5-8ce9-e47eff4e61b7	2026-12-12 10:48:57	2026-12-12 10:48:57	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a25ed9-8237-708a-b8b3-b419a11ffe9f	\N	\N	\N	\N	PGJ-2026-0042	\N
01a2685f-f431-727c-9c47-8ba7a2784f93	PGJ-2026-0044	01a25edc-aadd-7058-a6e9-84e0a936e361	3	Menunggu Approval	2026-12-12	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: Doni Aprianto	\N	\N	01a25edd-4209-7198-a6ec-075e72bbf73f	2026-12-12 10:50:48	2026-12-12 10:50:48	\N	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	Kebutuhan Kapal	01a25ed9-8237-708a-b8b3-b419a11ffe9f	\N	\N	\N	\N	PGJ-2026-0044	\N
01a26864-d4b3-7087-a534-1e867af391c4	PGJ-2026-0045	01a25ed9-8c61-71e6-8440-905051cb3ced	3	Menunggu Approval	2026-12-12	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: Doni Aprianto	\N	\N	01a25eda-460f-71e5-8ce9-e47eff4e61b7	2026-12-12 10:56:08	2026-12-12 10:56:08	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a25ed9-8237-708a-b8b3-b419a11ffe9f	\N	\N	\N	\N	PGJ-2026-0045	\N
01a25f05-9b39-72af-a5b7-b3df6675737f	PGJ-2026-0037	01a25edc-aadd-7058-a6e9-84e0a936e361	3	Disetujui	2026-12-10	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: Doni Aprianto	\N	\N	01a25edd-4209-7198-a6ec-075e72bbf73f	2026-12-10 15:15:32	2026-12-12 13:26:52	\N	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	Kebutuhan Kapal	01a25ed9-8237-708a-b8b3-b419a11ffe9f	2026-12-10 15:28:55	2026-12-12 13:26:52	\N	\N	PGJ-2026-0037	\N
01a25f05-9b50-7257-b16c-6614d5d9eb8c	PGJ-2026-0038	01a25ed9-8c61-71e6-8440-905051cb3ced	3	Disetujui	2026-12-10	Pengajuan Kebutuhan Kapal (Bagian: Deck) Pemesan: Doni Aprianto	\N	\N	01a25eda-460f-71e5-8ce9-e47eff4e61b7	2026-12-10 15:15:32	2026-12-12 13:26:52	\N	01a1e226-0fc8-72a8-abd4-f3c41b279249	Kebutuhan Kapal	01a25ed9-8237-708a-b8b3-b419a11ffe9f	2026-12-10 15:28:55	2026-12-12 13:26:52	\N	\N	PGJ-2026-0037	\N
\.


--
-- Data for Name: role_has_permissions; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.role_has_permissions (permission_id, role_id) FROM stdin;
1	1
2	1
3	1
4	1
5	1
6	1
7	1
8	1
9	1
10	1
11	1
12	1
13	1
14	1
15	1
16	1
17	1
18	1
19	1
20	1
21	1
1	2
2	2
22	2
23	2
3	2
24	2
4	2
25	2
26	2
5	2
27	2
6	2
7	2
28	2
29	2
8	2
30	2
9	2
31	2
10	2
32	2
33	2
34	2
11	2
12	2
13	2
14	2
15	2
16	2
17	2
18	2
35	2
36	2
21	2
1	3
2	3
3	3
4	3
5	3
6	3
7	3
37	3
8	3
38	3
9	3
10	3
11	3
12	3
13	3
14	3
15	3
16	3
17	3
21	3
1	4
2	4
22	4
39	4
3	4
4	4
25	4
26	4
5	4
27	4
40	4
41	4
42	4
43	4
28	4
44	4
45	4
21	4
35	4
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.roles (id, name, guard_name, created_at, updated_at) FROM stdin;
1	Owner	web	2026-11-16 09:18:26	2026-11-16 09:18:26
2	Admin	web	2026-11-16 09:18:26	2026-11-16 09:18:26
3	Direktur	web	2026-11-16 09:18:26	2026-11-16 09:18:26
4	Lapangan	web	2026-11-16 09:18:26	2026-11-16 09:18:26
\.


--
-- Data for Name: service_types; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.service_types (id, code, name, description, is_default, is_active, created_at, updated_at, deleted_at) FROM stdin;
01a1e226-0ff8-7129-b42f-e221eb367984	SDR	Sandar	Kegiatan kapal bersandar di dermaga pelabuhan.	t	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-1000-70ca-a065-16c476c20644	LBH	Labuh	Kegiatan kapal berlabuh jangkar di area perairan / anchorage.	t	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-1006-72ed-b8a9-d683abaa59e5	BM	Bongkar Muat	Kegiatan bongkar muat kargo atau muatan curah/kontainer.	f	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-100e-7391-838c-f1cbf9d06bf3	BNK	Bunkering	Kegiatan pengisian bahan bakar kapal di perairan / dermaga.	f	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.sessions (id, user_id, ip_address, user_agent, payload, last_activity) FROM stdin;
\.


--
-- Data for Name: ship_companies; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.ship_companies (id, code, name, address, phone, email, is_active, created_at, updated_at, deleted_at) FROM stdin;
01a1ec99-ae08-730b-bb56-ac8bd6acf3a7	LL	PT LUAS LINE	Jl SAWAHAN BARU 2 /72 A (PACUAN KUDA) SURABAYA	082132774115	luaslinesby@yahoo.co.id	t	2026-11-18 10:00:56	2026-11-18 10:00:56	\N
01a1eca1-502d-73f6-beb9-91a598ddb902	PKBM	PT PELAYARAN KARYA BERKAT MAKMUR	Waterpalace Residence A22 - 02\nJl Pakuwon Indah Lontar Timur No 3 - 5 Surabaya	081332196724	\N	t	2026-11-18 10:09:17	2026-11-18 10:09:17	\N
01a22a68-13dd-70cc-9c1b-0922abe70ef5	PTI	PT. INDO SHIPPING OPERATOR	\N	\N	\N	t	2026-11-30 10:03:13	2026-11-30 10:03:13	\N
01a25ed9-8237-708a-b8b3-b419a11ffe9f	PTI	PT. INTAN BORNEO WISESA	\N	\N	\N	t	2026-12-10 14:27:22	2026-12-10 14:27:22	\N
\.


--
-- Data for Name: ships; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.ships (id, ship_company_id, imo_number, name, call_sign, flag, ship_type, gross_tonnage, status, eta, agent_name, image, is_active, created_at, updated_at, deleted_at, port_id, length, captain_name, captain_phone, arrival_notes, created_by) FROM stdin;
01a1ec9a-f215-734c-8007-fb16912cb79d	01a1ec99-ae08-730b-bb56-ac8bd6acf3a7	\N	KM SURYA PESONA	PNVX	Indonesia	CARGO	1969	Akan Datang	\N	\N	\N	t	2026-11-18 10:02:19	2026-11-18 10:02:19	\N	\N	83.20	\N	\N	\N	3
01a25ed9-8c61-71e6-8440-905051cb3ced	01a25ed9-8237-708a-b8b3-b419a11ffe9f	8858908	KM. KARYA NUSANTARA 88	POEE	Indonesia	General Cargo	1466	Akan Datang	\N	\N	/storage/sja/vessels/fH0cuywUk8EU1XvmaWRAWOlgcbMueYJ0trrAxZf6.jpg	t	2026-12-10 14:27:25	2026-12-10 14:27:25	\N	\N	\N	\N	\N	\N	4
01a25edc-aadd-7058-a6e9-84e0a936e361	01a25ed9-8237-708a-b8b3-b419a11ffe9f	9083990	KM. GRESIK NIAGA	JZHO	Indonesia	General Cargo	1345	Akan Datang	\N	\N	/storage/sja/vessels/dcv6hoNjlO6dy6ETIYi9uojRlOIIeuUVbEUZtEJr.jpg	t	2026-12-10 14:30:49	2026-12-10 14:30:49	\N	\N	\N	\N	\N	\N	4
01a22a6a-92d2-7220-a4c8-d7f644de0f07	01a22a68-13dd-70cc-9c1b-0922abe70ef5	9269362	MT. NAKAEI	YDTB2	Indonesia	Tanker	2795	Akan Datang	\N	\N	/storage/sja/vessels/QQDXq0e3K6JIh3QEW23HAoJkEqiQINPOl22qcAaf.webp	t	2026-11-30 10:05:57	2026-12-10 14:32:46	\N	\N	\N	\N	\N	\N	4
01a1eca3-786c-7230-bd66-8858f58662a3	01a1eca1-502d-73f6-beb9-91a598ddb902	\N	KM PUTRA KUSUMA	YHAT	Indonesia	CARGO	651	Akan Datang	\N	\N	/storage/sja/vessels/qJjpkJrlYIAKGpZG1tirDTpyELRAxXTWW3PzYMFJ.jpg	t	2026-11-18 10:11:38	2026-12-10 14:33:11	\N	\N	55.50	SULARJO	\N	\N	3
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.users (id, name, email, email_verified_at, password, remember_token, created_at, updated_at, employee_id, phone, job_title, is_active, deleted_at, account_status, invitation_sent_at, activated_at, last_login_at) FROM stdin;
2	Cak Rian	cakrian@gmail.com	2026-11-16 09:18:27	$2y$12$trpQcA0oe9nD5PQVFl3jUeur2n68WNCd85GdiE1VdILFd8MAJMQ3C	E1pw0qlcAwCrEE8V9eyrvitsSPrUA9VrHqWZmL48LM3dv6oc9ZShdTToph6P	2026-11-16 09:18:27	2026-11-19 11:09:23	\N	\N	\N	t	\N	active	\N	2026-11-18 10:41:24	2026-11-19 11:09:23
1	Owner SJA	ownersja@gmail.com	2026-11-16 09:18:27	$2y$12$XxzERbqb.8qv6hJdKRcTUecWdG0yW4OU0e3qgtrSdsnqkiO3t4S8y	IKIAu7emWFVWOVDlMfbbxElot5oLE8JYdT2GaaqXl2L38jAkW4jrLiZ9hmae	2026-11-16 09:18:27	2026-11-20 11:00:27	\N	\N	\N	t	\N	active	\N	2026-11-18 11:09:08	2026-11-20 11:00:27
4	Pak Prima	prima@gmail.com	2026-11-16 09:18:27	$2y$12$gjSoyRFut7gUx1L//EhDgOQDHLj5D/SB5xLIplmrMT3N6HiMgMwNW	G3EK2JysNWeRfW3TvY3nWVvWDv0enXMS0GRKi9bGEifDGE0W6Rhw6bc1xoQf	2026-11-16 09:18:27	2026-12-09 12:07:56	\N	\N	\N	t	\N	active	\N	2026-11-18 10:57:06	2026-12-09 12:07:56
3	Bu Titik	titik@gmail.com	2026-11-16 09:18:27	$2y$12$svsSBnTWu4pDfkRoyqUJXe.5QtionwrYAo/AG6tuioQG3mynv8yg6	\N	2026-11-16 09:18:27	2026-12-12 10:33:44	\N	\N	\N	t	\N	active	\N	2026-11-16 09:20:39	2026-12-12 10:33:44
\.


--
-- Data for Name: vendors; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.vendors (id, code, name, email, phone, address, is_active, created_at, updated_at, deleted_at) FROM stdin;
01a1e226-1017-7135-9f03-d74bfaed3932	VND-PELINDO	PT Pelabuhan Indonesia (Persero)	pelayanan@pelindo.co.id	031-3298631	Jl. Tanjung Perak Timur No. 610, Surabaya	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-1020-72f7-999d-cdad688132e7	VND-PERTAMINA	PT Pertamina Patra Niaga	bunker@pertamina.com	135	Jl. Perak Barat No. 277, Surabaya	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-102b-7054-8f6a-f12638cca89c	VND-TIRTA	PT Tirta Samudra Suplai	order@tirtasamudra.co.id	031-7992144	Kawasan Pelabuhan Gresik Kav. 12	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-1035-7115-b2c6-2871e159ba1f	VND-BAHARI	CV Bahari Perkasa Marine Supply	sales@bahariperkasa.co.id	081234567890	Jl. Kalimas Baru No. 88, Surabaya	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
01a1e226-103f-7268-bba0-40931cd3f1e2	VND-NELAYAN	Koperasi Motor Boat Mandiri	info@boatmandiri.id	081399887766	Dermaga Rakyat Manyar, Gresik	t	2026-11-16 09:18:27	2026-11-16 09:18:27	\N
\.


--
-- Data for Name: work_order_items; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.work_order_items (id, work_order_id, service_id, name, description, created_at, updated_at) FROM stdin;
01a1eca4-e489-7209-b4b7-1c2d9856413a	01a1eca4-e482-7245-b871-6a00d3a739b3	\N	Muat Semen	\N	2026-11-18 10:13:11	2026-11-18 10:13:11
01a210d1-dbf8-7149-b470-b1262400844c	01a210d1-dbf3-702a-ac04-88b7f486026a	\N	MUAT	MUAT BATU KAPUR / 2600 TON	2026-11-25 10:48:38	2026-11-25 10:48:38
01a22a6d-856b-70a3-aeac-23f31c2209d4	01a22a6d-8562-714c-adb4-b76c10b2c9fa	\N	BONGKAR	Bongkar Crude Palm Oil (CPO) - 3.650.71 Ton	2026-11-30 10:09:10	2026-11-30 10:09:10
01a25eda-4609-7301-ae48-1b7f07a6cdfd	01a25eda-4605-725f-94d0-e751c49bd7b6	\N	MUAT	MUAT PUPUK / 2.300 TON\r\nSANDAR PELABUHAN UMUM GRESIK	2026-12-10 14:28:12	2026-12-10 14:28:12
01a25edd-4204-72be-b97c-0feb67b63bea	01a25edd-4200-7283-803c-0deb9db2cb36	\N	MUAT PUPUK / 2.100 TON	MUAT PUPUK / 2.100 TON\r\nSANDAR DERMAGA PETROKIMIA	2026-12-10 14:31:28	2026-12-10 14:31:28
\.


--
-- Data for Name: work_orders; Type: TABLE DATA; Schema: public; Owner: idtotech
--

COPY public.work_orders (id, system_number, client_number, company_id, document_date, received_at, source, status, revision_reason, document_path, client_pic_name, client_pic_contact, created_by, assigned_to, reviewed_by, submitted_at, reviewed_at, planned_ship_id, planned_port_id, planned_eta_at, planned_etd_at, created_at, updated_at, deleted_at, operational_completed_at, closed_at) FROM stdin;
01a210d1-dbf3-702a-ac04-88b7f486026a	SPK-SJA-261125-K1YME7	181/LL/SBY/VI-2026	01a1ec99-ae08-730b-bb56-ac8bd6acf3a7	2026-11-25	2026-11-25 10:46:00	manual	active	\N	sja/spk/Djg5OrFUt6JID8AU7VxZiWSoUl6zNsnCmw2E8V0U.jpg	YUYUN	\N	4	4	\N	2026-11-25 10:48:38	\N	01a1ec9a-f215-734c-8007-fb16912cb79d	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	2026-11-26	2026-12-03	2026-11-25 10:48:38	2026-11-25 10:48:38	\N	\N	\N
01a22a6d-8562-714c-adb4-b76c10b2c9fa	SPK-SJA-261130-YRCJLV	AGEN/022-ISO/XI/2026 V-043	01a22a68-13dd-70cc-9c1b-0922abe70ef5	2026-11-25	2026-11-30 10:06:00	manual	active	\N	sja/spk/LWuTRfUbsIyW3ysZO6Gro2HvB3s8x2fOGvSnsIIR.pdf	LINA	08195488800	4	4	\N	2026-11-30 10:09:10	\N	01a22a6a-92d2-7220-a4c8-d7f644de0f07	01a22a6b-7170-718e-b4e5-374a3fc10bf8	2026-11-28	2026-12-10	2026-11-30 10:09:10	2026-11-30 10:09:10	\N	\N	\N
01a1eca4-e482-7245-b871-6a00d3a739b3	SPK-SJA-261118-F3C5U0	185/ARM/KBM/XI/2026	01a1eca1-502d-73f6-beb9-91a598ddb902	2026-11-16	2026-11-17 10:11:00	manual	completed	\N	sja/spk/F86G7EzJNEFbtEOnFn7LPk48yOQ922hUNI4GRx9m.pdf	IWAN	081252080719	3	4	\N	2026-11-18 10:13:11	\N	01a1eca3-786c-7230-bd66-8858f58662a3	01a1e226-0fc8-72a8-abd4-f3c41b279249	2026-11-18	\N	2026-11-18 10:13:11	2026-12-09 15:03:15	\N	2026-12-09 15:03:15	2026-12-09 15:03:15
01a25edd-4200-7283-803c-0deb9db2cb36	SPK-SJA-261210-RIV4WH	09/SPK/IBW/XII/2026	01a25ed9-8237-708a-b8b3-b419a11ffe9f	2026-12-09	2026-12-10 14:28:00	manual	active	\N	sja/spk/a40BuPSKlaH16tcbhKDlFJIXObjRrTu2ZSR8Apyt.pdf	Doni Aprianto	081325064287	4	4	\N	2026-12-10 14:31:28	\N	01a25edc-aadd-7058-a6e9-84e0a936e361	01a1e226-0fec-72cb-8aaf-4c8f4b0c0d88	2026-12-11	2026-12-16	2026-12-10 14:31:28	2026-12-10 15:15:32	\N	\N	\N
01a25eda-4605-725f-94d0-e751c49bd7b6	SPK-SJA-261210-VKIJOT	SPK/04/IBW/XII/2026	01a25ed9-8237-708a-b8b3-b419a11ffe9f	2026-12-08	2026-12-10 14:20:00	manual	active	\N	sja/spk/S9LKmE9VmnB2RCt7j1mtHsJmhcSb7kPQLBh2BHe0.pdf	Doni Aprianto	081325064287	4	4	\N	2026-12-10 14:28:12	\N	01a25ed9-8c61-71e6-8440-905051cb3ced	01a1e226-0fc8-72a8-abd4-f3c41b279249	2026-12-09	2026-12-22	2026-12-10 14:28:12	2026-12-10 15:15:32	\N	\N	\N
\.


--
-- Name: activity_log_id_seq; Type: SEQUENCE SET; Schema: public; Owner: idtotech
--

SELECT pg_catalog.setval('public.activity_log_id_seq', 129, true);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: idtotech
--

SELECT pg_catalog.setval('public.failed_jobs_id_seq', 2, true);


--
-- Name: jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: idtotech
--

SELECT pg_catalog.setval('public.jobs_id_seq', 1, false);


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: idtotech
--

SELECT pg_catalog.setval('public.migrations_id_seq', 42, true);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: idtotech
--

SELECT pg_catalog.setval('public.permissions_id_seq', 45, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: idtotech
--

SELECT pg_catalog.setval('public.roles_id_seq', 4, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: idtotech
--

SELECT pg_catalog.setval('public.users_id_seq', 4, true);


--
-- Name: activity_log activity_log_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.activity_log
    ADD CONSTRAINT activity_log_pkey PRIMARY KEY (id);


--
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- Name: client_receipt_allocations client_receipt_allocations_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.client_receipt_allocations
    ADD CONSTRAINT client_receipt_allocations_pkey PRIMARY KEY (id);


--
-- Name: client_receipt_allocations client_receipt_invoice_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.client_receipt_allocations
    ADD CONSTRAINT client_receipt_invoice_unique UNIQUE (client_receipt_id, invoice_id);


--
-- Name: client_receipts client_receipts_bank_reference_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.client_receipts
    ADD CONSTRAINT client_receipts_bank_reference_unique UNIQUE (bank_reference);


--
-- Name: client_receipts client_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.client_receipts
    ADD CONSTRAINT client_receipts_pkey PRIMARY KEY (id);


--
-- Name: completion_notes completion_notes_document_number_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.completion_notes
    ADD CONSTRAINT completion_notes_document_number_unique UNIQUE (document_number);


--
-- Name: completion_notes completion_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.completion_notes
    ADD CONSTRAINT completion_notes_pkey PRIMARY KEY (id);


--
-- Name: completion_notes completion_notes_port_call_id_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.completion_notes
    ADD CONSTRAINT completion_notes_port_call_id_unique UNIQUE (port_call_id);


--
-- Name: cost_document_items cost_document_items_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_document_items
    ADD CONSTRAINT cost_document_items_pkey PRIMARY KEY (id);


--
-- Name: cost_document_items cost_document_items_request_item_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_document_items
    ADD CONSTRAINT cost_document_items_request_item_unique UNIQUE (request_item_id);


--
-- Name: cost_documents cost_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_documents
    ADD CONSTRAINT cost_documents_pkey PRIMARY KEY (id);


--
-- Name: cost_documents cost_documents_vendor_number_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_documents
    ADD CONSTRAINT cost_documents_vendor_number_unique UNIQUE (vendor_id, document_number);


--
-- Name: cost_reconciliations cost_reconciliations_completion_note_id_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_reconciliations
    ADD CONSTRAINT cost_reconciliations_completion_note_id_unique UNIQUE (completion_note_id);


--
-- Name: cost_reconciliations cost_reconciliations_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_reconciliations
    ADD CONSTRAINT cost_reconciliations_pkey PRIMARY KEY (id);


--
-- Name: cost_reconciliations cost_reconciliations_port_call_id_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_reconciliations
    ADD CONSTRAINT cost_reconciliations_port_call_id_unique UNIQUE (port_call_id);


--
-- Name: daily_reports daily_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.daily_reports
    ADD CONSTRAINT daily_reports_pkey PRIMARY KEY (id);


--
-- Name: expense_request_items expense_request_items_cost_item_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_request_items
    ADD CONSTRAINT expense_request_items_cost_item_unique UNIQUE (cost_document_item_id);


--
-- Name: expense_request_items expense_request_items_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_request_items
    ADD CONSTRAINT expense_request_items_pkey PRIMARY KEY (id);


--
-- Name: expense_request_items expense_request_items_request_item_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_request_items
    ADD CONSTRAINT expense_request_items_request_item_unique UNIQUE (request_item_id);


--
-- Name: expense_requests expense_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_requests
    ADD CONSTRAINT expense_requests_pkey PRIMARY KEY (id);


--
-- Name: expense_requests expense_requests_request_number_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_requests
    ADD CONSTRAINT expense_requests_request_number_unique UNIQUE (request_number);


--
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- Name: funding_receipts funding_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_receipts
    ADD CONSTRAINT funding_receipts_pkey PRIMARY KEY (id);


--
-- Name: funding_receipts funding_receipts_reference_number_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_receipts
    ADD CONSTRAINT funding_receipts_reference_number_unique UNIQUE (reference_number);


--
-- Name: funding_requests funding_requests_expense_request_id_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_requests
    ADD CONSTRAINT funding_requests_expense_request_id_unique UNIQUE (expense_request_id);


--
-- Name: funding_requests funding_requests_kopra_reference_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_requests
    ADD CONSTRAINT funding_requests_kopra_reference_unique UNIQUE (kopra_reference);


--
-- Name: funding_requests funding_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_requests
    ADD CONSTRAINT funding_requests_pkey PRIMARY KEY (id);


--
-- Name: invoice_document_settings invoice_document_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_document_settings
    ADD CONSTRAINT invoice_document_settings_pkey PRIMARY KEY (id);


--
-- Name: invoice_document_settings invoice_document_settings_setting_key_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_document_settings
    ADD CONSTRAINT invoice_document_settings_setting_key_unique UNIQUE (setting_key);


--
-- Name: invoice_item_sources invoice_item_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_item_sources
    ADD CONSTRAINT invoice_item_sources_pkey PRIMARY KEY (id);


--
-- Name: invoice_items invoice_items_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_items
    ADD CONSTRAINT invoice_items_pkey PRIMARY KEY (id);


--
-- Name: invoice_item_sources invoice_line_source_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_item_sources
    ADD CONSTRAINT invoice_line_source_unique UNIQUE (invoice_item_id, request_item_id);


--
-- Name: invoices invoices_invoice_number_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_invoice_number_unique UNIQUE (invoice_number);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: model_has_permissions model_has_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.model_has_permissions
    ADD CONSTRAINT model_has_permissions_pkey PRIMARY KEY (permission_id, model_id, model_type);


--
-- Name: model_has_roles model_has_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.model_has_roles
    ADD CONSTRAINT model_has_roles_pkey PRIMARY KEY (role_id, model_id, model_type);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: operational_activities operational_activities_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.operational_activities
    ADD CONSTRAINT operational_activities_pkey PRIMARY KEY (id);


--
-- Name: outgoing_payment_allocations outgoing_payment_allocations_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.outgoing_payment_allocations
    ADD CONSTRAINT outgoing_payment_allocations_pkey PRIMARY KEY (id);


--
-- Name: outgoing_payments outgoing_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.outgoing_payments
    ADD CONSTRAINT outgoing_payments_pkey PRIMARY KEY (id);


--
-- Name: outgoing_payments outgoing_payments_reference_number_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.outgoing_payments
    ADD CONSTRAINT outgoing_payments_reference_number_unique UNIQUE (reference_number);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- Name: outgoing_payment_allocations payment_cost_document_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.outgoing_payment_allocations
    ADD CONSTRAINT payment_cost_document_unique UNIQUE (outgoing_payment_id, cost_document_id);


--
-- Name: permissions permissions_name_guard_name_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_name_guard_name_unique UNIQUE (name, guard_name);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: port_calls port_calls_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.port_calls
    ADD CONSTRAINT port_calls_pkey PRIMARY KEY (id);


--
-- Name: ports ports_code_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.ports
    ADD CONSTRAINT ports_code_unique UNIQUE (code);


--
-- Name: ports ports_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.ports
    ADD CONSTRAINT ports_pkey PRIMARY KEY (id);


--
-- Name: product_port_prices product_port_prices_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.product_port_prices
    ADD CONSTRAINT product_port_prices_pkey PRIMARY KEY (id);


--
-- Name: products products_code_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_code_unique UNIQUE (code);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: push_subscriptions push_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.push_subscriptions
    ADD CONSTRAINT push_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: push_subscriptions push_subscriptions_token_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.push_subscriptions
    ADD CONSTRAINT push_subscriptions_token_unique UNIQUE (token);


--
-- Name: report_exports report_exports_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.report_exports
    ADD CONSTRAINT report_exports_pkey PRIMARY KEY (id);


--
-- Name: request_histories request_histories_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.request_histories
    ADD CONSTRAINT request_histories_pkey PRIMARY KEY (id);


--
-- Name: request_items request_items_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_pkey PRIMARY KEY (id);


--
-- Name: requests requests_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.requests
    ADD CONSTRAINT requests_pkey PRIMARY KEY (id);


--
-- Name: role_has_permissions role_has_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.role_has_permissions
    ADD CONSTRAINT role_has_permissions_pkey PRIMARY KEY (permission_id, role_id);


--
-- Name: roles roles_name_guard_name_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_guard_name_unique UNIQUE (name, guard_name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: service_types service_types_code_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.service_types
    ADD CONSTRAINT service_types_code_unique UNIQUE (code);


--
-- Name: service_types service_types_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.service_types
    ADD CONSTRAINT service_types_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: ship_companies ship_companies_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.ship_companies
    ADD CONSTRAINT ship_companies_pkey PRIMARY KEY (id);


--
-- Name: ships ships_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.ships
    ADD CONSTRAINT ships_pkey PRIMARY KEY (id);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_employee_id_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_employee_id_unique UNIQUE (employee_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: vendors vendors_code_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.vendors
    ADD CONSTRAINT vendors_code_unique UNIQUE (code);


--
-- Name: vendors vendors_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.vendors
    ADD CONSTRAINT vendors_pkey PRIMARY KEY (id);


--
-- Name: work_order_items work_order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.work_order_items
    ADD CONSTRAINT work_order_items_pkey PRIMARY KEY (id);


--
-- Name: work_orders work_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.work_orders
    ADD CONSTRAINT work_orders_pkey PRIMARY KEY (id);


--
-- Name: work_orders work_orders_system_number_unique; Type: CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.work_orders
    ADD CONSTRAINT work_orders_system_number_unique UNIQUE (system_number);


--
-- Name: activity_log_log_name_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX activity_log_log_name_index ON public.activity_log USING btree (log_name);


--
-- Name: cache_expiration_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX cache_expiration_index ON public.cache USING btree (expiration);


--
-- Name: cache_locks_expiration_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX cache_locks_expiration_index ON public.cache_locks USING btree (expiration);


--
-- Name: causer; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX causer ON public.activity_log USING btree (causer_type, causer_id);


--
-- Name: client_receipt_allocations_invoice_id_amount_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX client_receipt_allocations_invoice_id_amount_index ON public.client_receipt_allocations USING btree (invoice_id, amount);


--
-- Name: completion_notes_due_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX completion_notes_due_at_index ON public.completion_notes USING btree (due_at);


--
-- Name: completion_notes_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX completion_notes_status_index ON public.completion_notes USING btree (status);


--
-- Name: cost_documents_document_type_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX cost_documents_document_type_index ON public.cost_documents USING btree (document_type);


--
-- Name: cost_documents_payment_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX cost_documents_payment_status_index ON public.cost_documents USING btree (payment_status);


--
-- Name: cost_documents_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX cost_documents_status_index ON public.cost_documents USING btree (status);


--
-- Name: cost_reconciliations_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX cost_reconciliations_status_index ON public.cost_reconciliations USING btree (status);


--
-- Name: expense_requests_category_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX expense_requests_category_index ON public.expense_requests USING btree (category);


--
-- Name: expense_requests_scope_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX expense_requests_scope_index ON public.expense_requests USING btree (scope);


--
-- Name: expense_requests_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX expense_requests_status_index ON public.expense_requests USING btree (status);


--
-- Name: failed_jobs_connection_queue_failed_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX failed_jobs_connection_queue_failed_at_index ON public.failed_jobs USING btree (connection, queue, failed_at);


--
-- Name: funding_requests_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX funding_requests_status_index ON public.funding_requests USING btree (status);


--
-- Name: invoice_items_invoice_id_created_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX invoice_items_invoice_id_created_at_index ON public.invoice_items USING btree (invoice_id, created_at);


--
-- Name: invoice_source_request_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX invoice_source_request_index ON public.invoice_item_sources USING btree (request_item_id, invoice_item_id);


--
-- Name: invoices_company_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX invoices_company_id_index ON public.invoices USING btree (company_id);


--
-- Name: invoices_due_date_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX invoices_due_date_index ON public.invoices USING btree (due_date);


--
-- Name: invoices_invoice_date_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX invoices_invoice_date_index ON public.invoices USING btree (invoice_date);


--
-- Name: invoices_port_call_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX invoices_port_call_id_index ON public.invoices USING btree (port_call_id);


--
-- Name: invoices_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX invoices_status_index ON public.invoices USING btree (status);


--
-- Name: jobs_queue_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX jobs_queue_index ON public.jobs USING btree (queue);


--
-- Name: model_has_permissions_model_id_model_type_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX model_has_permissions_model_id_model_type_index ON public.model_has_permissions USING btree (model_id, model_type);


--
-- Name: model_has_roles_model_id_model_type_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX model_has_roles_model_id_model_type_index ON public.model_has_roles USING btree (model_id, model_type);


--
-- Name: notifications_notifiable_type_notifiable_id_created_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX notifications_notifiable_type_notifiable_id_created_at_index ON public.notifications USING btree (notifiable_type, notifiable_id, created_at);


--
-- Name: notifications_notifiable_type_notifiable_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX notifications_notifiable_type_notifiable_id_index ON public.notifications USING btree (notifiable_type, notifiable_id);


--
-- Name: notifications_notifiable_type_notifiable_id_read_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX notifications_notifiable_type_notifiable_id_read_at_index ON public.notifications USING btree (notifiable_type, notifiable_id, read_at);


--
-- Name: operational_activities_activity_date_created_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX operational_activities_activity_date_created_at_index ON public.operational_activities USING btree (activity_date, created_at);


--
-- Name: operational_activities_ship_id_activity_date_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX operational_activities_ship_id_activity_date_index ON public.operational_activities USING btree (ship_id, activity_date);


--
-- Name: outgoing_payment_allocations_cost_document_id_amount_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX outgoing_payment_allocations_cost_document_id_amount_index ON public.outgoing_payment_allocations USING btree (cost_document_id, amount);


--
-- Name: outgoing_payments_beneficiary_user_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX outgoing_payments_beneficiary_user_id_index ON public.outgoing_payments USING btree (beneficiary_user_id);


--
-- Name: outgoing_payments_funding_request_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX outgoing_payments_funding_request_id_index ON public.outgoing_payments USING btree (funding_request_id);


--
-- Name: outgoing_payments_payment_destination_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX outgoing_payments_payment_destination_index ON public.outgoing_payments USING btree (payment_destination);


--
-- Name: port_calls_completion_note_due_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX port_calls_completion_note_due_at_index ON public.port_calls USING btree (completion_note_due_at);


--
-- Name: port_calls_job_number_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX port_calls_job_number_index ON public.port_calls USING btree (job_number);


--
-- Name: port_calls_port_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX port_calls_port_id_index ON public.port_calls USING btree (port_id);


--
-- Name: port_calls_ship_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX port_calls_ship_id_index ON public.port_calls USING btree (ship_id);


--
-- Name: port_calls_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX port_calls_status_index ON public.port_calls USING btree (status);


--
-- Name: port_calls_work_order_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX port_calls_work_order_id_index ON public.port_calls USING btree (work_order_id);


--
-- Name: ports_is_active_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX ports_is_active_index ON public.ports USING btree (is_active);


--
-- Name: ports_name_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX ports_name_index ON public.ports USING btree (name);


--
-- Name: product_port_prices_port_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX product_port_prices_port_id_index ON public.product_port_prices USING btree (port_id);


--
-- Name: product_port_prices_product_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX product_port_prices_product_id_index ON public.product_port_prices USING btree (product_id);


--
-- Name: product_port_prices_service_type_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX product_port_prices_service_type_index ON public.product_port_prices USING btree (service_type);


--
-- Name: products_item_type_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX products_item_type_index ON public.products USING btree (item_type);


--
-- Name: products_vendor_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX products_vendor_id_index ON public.products USING btree (vendor_id);


--
-- Name: push_subscriptions_user_id_last_seen_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX push_subscriptions_user_id_last_seen_at_index ON public.push_subscriptions USING btree (user_id, last_seen_at);


--
-- Name: report_exports_report_type_created_at_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX report_exports_report_type_created_at_index ON public.report_exports USING btree (report_type, created_at);


--
-- Name: report_exports_user_id_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX report_exports_user_id_status_index ON public.report_exports USING btree (user_id, status);


--
-- Name: request_histories_action_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX request_histories_action_index ON public.request_histories USING btree (action);


--
-- Name: request_items_director_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX request_items_director_status_index ON public.request_items USING btree (director_status);


--
-- Name: request_items_product_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX request_items_product_id_index ON public.request_items USING btree (product_id);


--
-- Name: request_items_request_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX request_items_request_id_index ON public.request_items USING btree (request_id);


--
-- Name: request_items_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX request_items_status_index ON public.request_items USING btree (status);


--
-- Name: request_items_supplier_invoice_lookup; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX request_items_supplier_invoice_lookup ON public.request_items USING btree (vendor_id, supplier_invoice_number);


--
-- Name: request_items_vendor_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX request_items_vendor_id_index ON public.request_items USING btree (vendor_id);


--
-- Name: requests_batch_number_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_batch_number_index ON public.requests USING btree (batch_number);


--
-- Name: requests_company_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_company_id_index ON public.requests USING btree (company_id);


--
-- Name: requests_created_by_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_created_by_index ON public.requests USING btree (created_by);


--
-- Name: requests_port_call_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_port_call_id_index ON public.requests USING btree (port_call_id);


--
-- Name: requests_port_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_port_id_index ON public.requests USING btree (port_id);


--
-- Name: requests_request_date_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_request_date_index ON public.requests USING btree (request_date);


--
-- Name: requests_request_number_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_request_number_index ON public.requests USING btree (request_number);


--
-- Name: requests_service_type_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_service_type_index ON public.requests USING btree (service_type);


--
-- Name: requests_ship_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_ship_id_index ON public.requests USING btree (ship_id);


--
-- Name: requests_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX requests_status_index ON public.requests USING btree (status);


--
-- Name: sessions_last_activity_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX sessions_last_activity_index ON public.sessions USING btree (last_activity);


--
-- Name: sessions_user_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX sessions_user_id_index ON public.sessions USING btree (user_id);


--
-- Name: ship_companies_is_active_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX ship_companies_is_active_index ON public.ship_companies USING btree (is_active);


--
-- Name: ship_companies_name_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX ship_companies_name_index ON public.ship_companies USING btree (name);


--
-- Name: ships_imo_number_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX ships_imo_number_index ON public.ships USING btree (imo_number);


--
-- Name: ships_is_active_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX ships_is_active_index ON public.ships USING btree (is_active);


--
-- Name: ships_name_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX ships_name_index ON public.ships USING btree (name);


--
-- Name: ships_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX ships_status_index ON public.ships USING btree (status);


--
-- Name: subject; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX subject ON public.activity_log USING btree (subject_type, subject_id);


--
-- Name: users_account_status_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX users_account_status_index ON public.users USING btree (account_status);


--
-- Name: users_is_active_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX users_is_active_index ON public.users USING btree (is_active);


--
-- Name: vendors_is_active_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX vendors_is_active_index ON public.vendors USING btree (is_active);


--
-- Name: vendors_name_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX vendors_name_index ON public.vendors USING btree (name);


--
-- Name: work_order_items_service_id_index; Type: INDEX; Schema: public; Owner: idtotech
--

CREATE INDEX work_order_items_service_id_index ON public.work_order_items USING btree (service_id);


--
-- Name: client_receipt_allocations client_receipt_allocations_client_receipt_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.client_receipt_allocations
    ADD CONSTRAINT client_receipt_allocations_client_receipt_id_foreign FOREIGN KEY (client_receipt_id) REFERENCES public.client_receipts(id) ON DELETE CASCADE;


--
-- Name: client_receipt_allocations client_receipt_allocations_invoice_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.client_receipt_allocations
    ADD CONSTRAINT client_receipt_allocations_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE RESTRICT;


--
-- Name: completion_notes completion_notes_port_call_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.completion_notes
    ADD CONSTRAINT completion_notes_port_call_id_foreign FOREIGN KEY (port_call_id) REFERENCES public.port_calls(id) ON DELETE CASCADE;


--
-- Name: completion_notes completion_notes_uploaded_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.completion_notes
    ADD CONSTRAINT completion_notes_uploaded_by_foreign FOREIGN KEY (uploaded_by) REFERENCES public.users(id);


--
-- Name: completion_notes completion_notes_verified_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.completion_notes
    ADD CONSTRAINT completion_notes_verified_by_foreign FOREIGN KEY (verified_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: cost_document_items cost_document_items_cost_document_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_document_items
    ADD CONSTRAINT cost_document_items_cost_document_id_foreign FOREIGN KEY (cost_document_id) REFERENCES public.cost_documents(id) ON DELETE CASCADE;


--
-- Name: cost_document_items cost_document_items_request_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_document_items
    ADD CONSTRAINT cost_document_items_request_item_id_foreign FOREIGN KEY (request_item_id) REFERENCES public.request_items(id) ON DELETE SET NULL;


--
-- Name: cost_documents cost_documents_port_call_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_documents
    ADD CONSTRAINT cost_documents_port_call_id_foreign FOREIGN KEY (port_call_id) REFERENCES public.port_calls(id) ON DELETE CASCADE;


--
-- Name: cost_documents cost_documents_recorded_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_documents
    ADD CONSTRAINT cost_documents_recorded_by_foreign FOREIGN KEY (recorded_by) REFERENCES public.users(id);


--
-- Name: cost_documents cost_documents_vendor_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_documents
    ADD CONSTRAINT cost_documents_vendor_id_foreign FOREIGN KEY (vendor_id) REFERENCES public.vendors(id) ON DELETE SET NULL;


--
-- Name: cost_documents cost_documents_verified_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_documents
    ADD CONSTRAINT cost_documents_verified_by_foreign FOREIGN KEY (verified_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: cost_reconciliations cost_reconciliations_completion_note_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_reconciliations
    ADD CONSTRAINT cost_reconciliations_completion_note_id_foreign FOREIGN KEY (completion_note_id) REFERENCES public.completion_notes(id) ON DELETE RESTRICT;


--
-- Name: cost_reconciliations cost_reconciliations_port_call_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_reconciliations
    ADD CONSTRAINT cost_reconciliations_port_call_id_foreign FOREIGN KEY (port_call_id) REFERENCES public.port_calls(id) ON DELETE CASCADE;


--
-- Name: cost_reconciliations cost_reconciliations_reconciled_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.cost_reconciliations
    ADD CONSTRAINT cost_reconciliations_reconciled_by_foreign FOREIGN KEY (reconciled_by) REFERENCES public.users(id);


--
-- Name: expense_request_items expense_request_items_cost_document_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_request_items
    ADD CONSTRAINT expense_request_items_cost_document_item_id_foreign FOREIGN KEY (cost_document_item_id) REFERENCES public.cost_document_items(id) ON DELETE SET NULL;


--
-- Name: expense_request_items expense_request_items_expense_request_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_request_items
    ADD CONSTRAINT expense_request_items_expense_request_id_foreign FOREIGN KEY (expense_request_id) REFERENCES public.expense_requests(id) ON DELETE CASCADE;


--
-- Name: expense_request_items expense_request_items_request_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_request_items
    ADD CONSTRAINT expense_request_items_request_item_id_foreign FOREIGN KEY (request_item_id) REFERENCES public.request_items(id) ON DELETE SET NULL;


--
-- Name: expense_requests expense_requests_created_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_requests
    ADD CONSTRAINT expense_requests_created_by_foreign FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: expense_requests expense_requests_port_call_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_requests
    ADD CONSTRAINT expense_requests_port_call_id_foreign FOREIGN KEY (port_call_id) REFERENCES public.port_calls(id) ON DELETE CASCADE;


--
-- Name: expense_requests expense_requests_realized_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_requests
    ADD CONSTRAINT expense_requests_realized_by_foreign FOREIGN KEY (realized_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: expense_requests expense_requests_reviewed_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.expense_requests
    ADD CONSTRAINT expense_requests_reviewed_by_foreign FOREIGN KEY (reviewed_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: funding_receipts funding_receipts_funding_request_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_receipts
    ADD CONSTRAINT funding_receipts_funding_request_id_foreign FOREIGN KEY (funding_request_id) REFERENCES public.funding_requests(id) ON DELETE CASCADE;


--
-- Name: funding_receipts funding_receipts_recorded_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_receipts
    ADD CONSTRAINT funding_receipts_recorded_by_foreign FOREIGN KEY (recorded_by) REFERENCES public.users(id);


--
-- Name: funding_requests funding_requests_authorized_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_requests
    ADD CONSTRAINT funding_requests_authorized_by_foreign FOREIGN KEY (authorized_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: funding_requests funding_requests_created_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_requests
    ADD CONSTRAINT funding_requests_created_by_foreign FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: funding_requests funding_requests_expense_request_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.funding_requests
    ADD CONSTRAINT funding_requests_expense_request_id_foreign FOREIGN KEY (expense_request_id) REFERENCES public.expense_requests(id) ON DELETE CASCADE;


--
-- Name: invoice_document_settings invoice_document_settings_updated_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_document_settings
    ADD CONSTRAINT invoice_document_settings_updated_by_foreign FOREIGN KEY (updated_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: invoice_item_sources invoice_item_sources_invoice_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_item_sources
    ADD CONSTRAINT invoice_item_sources_invoice_item_id_foreign FOREIGN KEY (invoice_item_id) REFERENCES public.invoice_items(id) ON DELETE CASCADE;


--
-- Name: invoice_item_sources invoice_item_sources_request_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_item_sources
    ADD CONSTRAINT invoice_item_sources_request_item_id_foreign FOREIGN KEY (request_item_id) REFERENCES public.request_items(id) ON DELETE RESTRICT;


--
-- Name: invoice_items invoice_items_invoice_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_items
    ADD CONSTRAINT invoice_items_invoice_id_foreign FOREIGN KEY (invoice_id) REFERENCES public.invoices(id) ON DELETE CASCADE;


--
-- Name: invoice_items invoice_items_request_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.invoice_items
    ADD CONSTRAINT invoice_items_request_item_id_foreign FOREIGN KEY (request_item_id) REFERENCES public.request_items(id) ON DELETE RESTRICT;


--
-- Name: model_has_permissions model_has_permissions_permission_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.model_has_permissions
    ADD CONSTRAINT model_has_permissions_permission_id_foreign FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: model_has_roles model_has_roles_role_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.model_has_roles
    ADD CONSTRAINT model_has_roles_role_id_foreign FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: operational_activities operational_activities_created_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.operational_activities
    ADD CONSTRAINT operational_activities_created_by_foreign FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: operational_activities operational_activities_port_call_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.operational_activities
    ADD CONSTRAINT operational_activities_port_call_id_foreign FOREIGN KEY (port_call_id) REFERENCES public.port_calls(id) ON DELETE SET NULL;


--
-- Name: operational_activities operational_activities_request_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.operational_activities
    ADD CONSTRAINT operational_activities_request_id_foreign FOREIGN KEY (request_id) REFERENCES public.requests(id) ON DELETE SET NULL;


--
-- Name: operational_activities operational_activities_ship_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.operational_activities
    ADD CONSTRAINT operational_activities_ship_id_foreign FOREIGN KEY (ship_id) REFERENCES public.ships(id) ON DELETE SET NULL;


--
-- Name: outgoing_payment_allocations outgoing_payment_allocations_cost_document_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.outgoing_payment_allocations
    ADD CONSTRAINT outgoing_payment_allocations_cost_document_id_foreign FOREIGN KEY (cost_document_id) REFERENCES public.cost_documents(id) ON DELETE RESTRICT;


--
-- Name: outgoing_payment_allocations outgoing_payment_allocations_outgoing_payment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.outgoing_payment_allocations
    ADD CONSTRAINT outgoing_payment_allocations_outgoing_payment_id_foreign FOREIGN KEY (outgoing_payment_id) REFERENCES public.outgoing_payments(id) ON DELETE CASCADE;


--
-- Name: push_subscriptions push_subscriptions_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.push_subscriptions
    ADD CONSTRAINT push_subscriptions_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: report_exports report_exports_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.report_exports
    ADD CONSTRAINT report_exports_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: request_histories request_histories_request_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.request_histories
    ADD CONSTRAINT request_histories_request_id_foreign FOREIGN KEY (request_id) REFERENCES public.requests(id) ON DELETE CASCADE;


--
-- Name: request_histories request_histories_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.request_histories
    ADD CONSTRAINT request_histories_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: request_items request_items_supplier_invoice_uploaded_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_supplier_invoice_uploaded_by_foreign FOREIGN KEY (supplier_invoice_uploaded_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: request_items request_items_surplus_source_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_surplus_source_item_id_foreign FOREIGN KEY (surplus_source_item_id) REFERENCES public.request_items(id) ON DELETE SET NULL;


--
-- Name: role_has_permissions role_has_permissions_permission_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.role_has_permissions
    ADD CONSTRAINT role_has_permissions_permission_id_foreign FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: role_has_permissions role_has_permissions_role_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.role_has_permissions
    ADD CONSTRAINT role_has_permissions_role_id_foreign FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: ships ships_created_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.ships
    ADD CONSTRAINT ships_created_by_foreign FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: ships ships_port_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.ships
    ADD CONSTRAINT ships_port_id_foreign FOREIGN KEY (port_id) REFERENCES public.ports(id) ON DELETE SET NULL;


--
-- Name: work_order_items work_order_items_work_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: idtotech
--

ALTER TABLE ONLY public.work_order_items
    ADD CONSTRAINT work_order_items_work_order_id_foreign FOREIGN KEY (work_order_id) REFERENCES public.work_orders(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict a0bwkcSvzFEr73yABPgjkYRqBpWxz2Gr2JIShQb29tLczDdUAeQhA5zZDtn4ER0

