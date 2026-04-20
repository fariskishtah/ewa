--
-- PostgreSQL database dump
--

\restrict Em31hP7DNCigOCkORjGKi9MMf8cXdisEq3V4n90IMzkEfrXkC0MNfFWIgyCy8ad

-- Dumped from database version 16.13
-- Dumped by pg_dump version 16.13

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
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: ewa
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO ewa;

--
-- Name: approval_requests; Type: TABLE; Schema: public; Owner: ewa
--

CREATE TABLE public.approval_requests (
    run_id uuid NOT NULL,
    step_run_id uuid NOT NULL,
    status character varying(50) NOT NULL,
    required_role character varying(50),
    assigned_to_user_id uuid,
    prompt_message text NOT NULL,
    context_snapshot jsonb,
    decided_by uuid,
    decided_at timestamp with time zone,
    decision_note text,
    expires_at timestamp with time zone,
    id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


ALTER TABLE public.approval_requests OWNER TO ewa;

--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: ewa
--

CREATE TABLE public.audit_logs (
    action character varying(100) NOT NULL,
    entity_type character varying(100) NOT NULL,
    entity_id character varying(36),
    actor_id uuid,
    actor_email character varying(320),
    before_state jsonb,
    after_state jsonb,
    metadata jsonb,
    run_id uuid,
    id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


ALTER TABLE public.audit_logs OWNER TO ewa;

--
-- Name: step_runs; Type: TABLE; Schema: public; Owner: ewa
--

CREATE TABLE public.step_runs (
    run_id uuid NOT NULL,
    step_id character varying(100) NOT NULL,
    step_name character varying(200) NOT NULL,
    step_type character varying(50) NOT NULL,
    status character varying(50) NOT NULL,
    config_snapshot jsonb NOT NULL,
    input_data jsonb,
    output_data jsonb,
    error_message text,
    error_detail jsonb,
    attempt_number integer NOT NULL,
    max_attempts integer NOT NULL,
    started_at timestamp with time zone,
    completed_at timestamp with time zone,
    id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


ALTER TABLE public.step_runs OWNER TO ewa;

--
-- Name: users; Type: TABLE; Schema: public; Owner: ewa
--

CREATE TABLE public.users (
    email character varying(320) NOT NULL,
    full_name character varying(200) NOT NULL,
    password_hash character varying(200) NOT NULL,
    role character varying(50) NOT NULL,
    is_active boolean NOT NULL,
    is_verified boolean NOT NULL,
    id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


ALTER TABLE public.users OWNER TO ewa;

--
-- Name: workflow_definitions; Type: TABLE; Schema: public; Owner: ewa
--

CREATE TABLE public.workflow_definitions (
    name character varying(200) NOT NULL,
    slug character varying(100) NOT NULL,
    description text,
    version integer NOT NULL,
    is_active boolean NOT NULL,
    created_by uuid,
    definition jsonb NOT NULL,
    tags character varying[],
    id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


ALTER TABLE public.workflow_definitions OWNER TO ewa;

--
-- Name: workflow_runs; Type: TABLE; Schema: public; Owner: ewa
--

CREATE TABLE public.workflow_runs (
    definition_id uuid NOT NULL,
    status character varying(50) NOT NULL,
    triggered_by uuid,
    context jsonb NOT NULL,
    current_step_id character varying(100),
    status_message text,
    completed_at timestamp with time zone,
    arq_job_id character varying(200),
    id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


ALTER TABLE public.workflow_runs OWNER TO ewa;

--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: ewa
--

COPY public.alembic_version (version_num) FROM stdin;
81f79e77ace2
\.


--
-- Data for Name: approval_requests; Type: TABLE DATA; Schema: public; Owner: ewa
--

COPY public.approval_requests (run_id, step_run_id, status, required_role, assigned_to_user_id, prompt_message, context_snapshot, decided_by, decided_at, decision_note, expires_at, id, created_at, updated_at) FROM stdin;
61244aa2-0f3d-44ed-9d20-ae35aead6573	035c521a-79b4-40c2-b1b8-ff6553c16998	APPROVED	APPROVER	\N	Approve this request	{"source": "worker_test", "request_id": "REQ-003", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-19 20:18:42.317672+00	Approved for workflow continuation	2026-04-21 20:16:17.404195+00	7eddf4d2-5bc1-41e8-8ec7-4a278ec10c06	2026-04-19 20:16:17.405657+00	2026-04-19 20:18:42.321366+00
9416cde8-abd6-4500-987e-9dc82d970668	af1556ef-d9bd-4922-9f41-17d198fa9e1b	REJECTED	APPROVER	\N	Approve this request	{"source": "reject_test", "request_id": "REQ-004", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 00:17:27.2031+00	Rejected during testing	2026-04-21 22:31:17.13072+00	b51ac916-ec1c-4a51-a1c3-8ac024ea3431	2026-04-19 22:31:17.133305+00	2026-04-20 00:17:27.22512+00
b49f2466-dc0d-4a0c-922d-3b8eb6334efc	e7e96749-6917-42f8-adf5-7ffba99a9d4b	APPROVED	APPROVER	\N	Approve this request	{"source": "manual_test_2", "request_id": "REQ-002", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 00:34:36.820891+00	Approved from dedicated approvals router	2026-04-21 01:10:23.527486+00	814f9d45-037d-40b2-8fbe-a95095d15d5c	2026-04-19 01:10:23.528153+00	2026-04-20 00:34:36.829814+00
2f99a34f-09cc-4094-8863-398fe61e135b	4785fd1b-9085-4855-91c3-bec2053d85a0	APPROVED	APPROVER	\N	Approve this request	{"source": "cleanup_test", "request_id": "REQ-005", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 00:38:42.483829+00	Cleanup test approval	2026-04-22 00:38:34.470012+00	ad07c6e0-fa51-4d79-9d05-820798a12de0	2026-04-20 00:38:34.471859+00	2026-04-20 00:38:42.49541+00
b0017eed-c027-4518-a053-54ca30ffc139	aa86bee2-404f-4ed0-a47a-b7b37e0b83a9	APPROVED	APPROVER	\N	Approve this request	{"source": "slack_factory_test", "request_id": "REQ-006", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 00:40:49.681706+00	Slack factory integration test	2026-04-22 00:40:39.805025+00	696332a1-530a-4064-af25-90815966c336	2026-04-20 00:40:39.806493+00	2026-04-20 00:40:49.692727+00
a715b8a4-248c-4a3d-8106-f9b203b87673	1cbebcc6-a287-40a1-b8f4-4d3ec4f5cb15	APPROVED	APPROVER	\N	Approve Jira creation	{"source": "jira_factory_test", "request_id": "REQ-007", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 00:52:25.201081+00	Approve Jira flow test	2026-04-22 00:52:18.740027+00	e41cddb0-3e53-4fb9-b864-94126ba26f58	2026-04-20 00:52:18.741341+00	2026-04-20 00:52:25.212446+00
496aa307-aa9a-4f54-8afd-9127f145c3c4	bb869ebb-0bc0-4af6-bd3a-611690b6eef8	APPROVED	APPROVER	\N	Approve Email sending	{"source": "email_factory_test", "request_id": "REQ-008", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 00:54:39.275497+00	Approve Email flow test	2026-04-22 00:54:32.976939+00	26bf41a3-b2ae-486d-abdf-0e25172041a0	2026-04-20 00:54:32.979564+00	2026-04-20 00:54:39.289674+00
194c6236-fcb4-4cf9-af63-a25ecf8b7903	017b8b38-6c5a-4dde-bcba-e07f7d9aed7a	APPROVED	APPROVER	\N	Approve HTTP call	{"source": "http_factory_test", "request_id": "REQ-009", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 00:56:14.131346+00	Approve HTTP flow test	2026-04-22 00:56:08.37018+00	535308c1-ae11-4021-8cee-5850ef933ca1	2026-04-20 00:56:08.372372+00	2026-04-20 00:56:14.140514+00
5efa6a4f-8893-4597-bc53-fc193e33850a	f1bacd1f-c7fb-4354-b1cb-87ab41701d0a	APPROVED	APPROVER	\N	Approve HTTP call	{"source": "metrics_test", "request_id": "REQ-010", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 00:57:27.836789+00	Metrics flow test	2026-04-22 00:57:20.870993+00	cc804375-a3be-4e13-9708-dcdf3eb424f7	2026-04-20 00:57:20.871984+00	2026-04-20 00:57:27.844342+00
29339d1f-16ba-403e-bd97-78e3c06f791b	aac303af-415a-47c1-a9d6-4e4b99f465f6	APPROVED	APPROVER	\N	Approve HTTP call	{"source": "metrics_multiproc_test", "request_id": "REQ-011", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 01:00:56.928486+00	Multiprocess metrics test	2026-04-22 01:00:49.81181+00	ea91c45f-c0c5-40c1-a667-064c68277358	2026-04-20 01:00:49.813183+00	2026-04-20 01:00:56.936159+00
162ed4c9-61a1-459e-b669-1fb00111958f	10678192-2c85-4cbd-8b87-ccf34659a005	APPROVED	APPROVER	\N	Approve HTTP call	{"source": "observability_hardening_test", "request_id": "REQ-014", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 01:11:31.92017+00	Observability hardening test	2026-04-22 01:11:25.255658+00	aac9ade3-b8cb-43a7-af37-b93bd3cb6490	2026-04-20 01:11:25.257357+00	2026-04-20 01:11:31.930955+00
01e554ae-115b-4d44-901d-99f904de5092	c5a510b6-dd85-495a-ab1c-3e3cd7120681	APPROVED	APPROVER	\N	Approve this request	{"source": "cancel_test", "request_id": "REQ-012", "requested_by": "admin@example.com"}	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-20 01:31:10.03292+00		2026-04-22 01:02:53.093258+00	ac97eaae-d9d7-44d2-9d70-2e08eb857b63	2026-04-20 01:02:53.094622+00	2026-04-20 01:31:10.050424+00
b8f56dbc-0e1d-42af-aac9-f77d3c36e933	c3294631-756c-41fc-9521-197c0b9ea40e	PENDING	APPROVER	\N	Approve this request	{"source": "manual_test", "request_id": "REQ-001", "requested_by": "admin@example.com"}	\N	\N	\N	2026-04-22 01:37:08.510211+00	2ab0f29e-9a12-4c7f-a49e-b283c169bdf7	2026-04-20 01:37:08.51387+00	2026-04-20 01:37:08.513871+00
58c21a11-3b79-4340-aaf0-f9438f6db9a9	4673ae96-8a6f-47c7-b132-4a9fd1a17a51	PENDING	APPROVER	\N	Approve Email sending	{"source": "ui_trigger", "request_id": "REQ-1776650183413", "requested_by": "admin@example.com"}	\N	\N	\N	2026-04-22 01:56:24.008297+00	55772d45-0943-4dbd-91a9-23990d1ebf59	2026-04-20 01:56:24.009511+00	2026-04-20 01:56:24.009512+00
e8bf0371-9256-4bbf-8db0-f9deb1da845a	9e36a8c0-74c4-4616-89b4-20b3e3eea7d0	PENDING	APPROVER	\N	Approve HTTP call	{"source": "finance_console", "priority": "high", "department": "finance", "request_id": "REQ-1776689385582", "amount_band": "mid", "requested_by": "admin@example.com", "approval_scope": "payment-release"}	\N	\N	\N	2026-04-22 12:49:52.011071+00	037e2284-1056-41c4-9aec-a2a06e633d49	2026-04-20 12:49:52.013284+00	2026-04-20 12:49:52.013285+00
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: ewa
--

COPY public.audit_logs (action, entity_type, entity_id, actor_id, actor_email, before_state, after_state, metadata, run_id, id, created_at, updated_at) FROM stdin;
WORKFLOW_TRIGGERED	workflow_run	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	\N	{"status": "PENDING", "current_step_id": "approve_step"}	\N	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	38751500-ad5a-4713-a9b6-d6a9e1cca06c	2026-04-19 01:10:23.529444+00	2026-04-19 01:10:23.529445+00
STEP_STARTED	step_run	e7e96749-6917-42f8-adf5-7ffba99a9d4b	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	\N	{"status": "WAITING", "step_id": "approve_step", "step_type": "APPROVAL"}	\N	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	729677cb-0888-41d3-a0dd-21dd5b24f18b	2026-04-19 01:10:23.529448+00	2026-04-19 01:10:23.529448+00
APPROVAL_REQUESTED	approval_request	\N	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	\N	{"status": "PENDING", "expires_at": "2026-04-21T01:10:23.527486+00:00", "required_role": "APPROVER"}	\N	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	cc8c2880-1178-4b46-9edd-4737e99ab6ab	2026-04-19 01:10:23.52945+00	2026-04-19 01:10:23.52945+00
STEP_STARTED	step_run	035c521a-79b4-40c2-b1b8-ff6553c16998	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	be2bb475-af10-4323-b654-5e33ea82975a	2026-04-19 20:16:17.403389+00	2026-04-19 20:16:17.403389+00
APPROVAL_REQUESTED	approval_request	7eddf4d2-5bc1-41e8-8ec7-4a278ec10c06	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "61244aa2-0f3d-44ed-9d20-ae35aead6573", "status": "PENDING", "expires_at": "2026-04-21T20:16:17.404195+00:00", "step_run_id": "035c521a-79b4-40c2-b1b8-ff6553c16998", "required_role": "APPROVER"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	1a087587-6d4a-4d25-bf2b-dab380113610	2026-04-19 20:16:17.406441+00	2026-04-19 20:16:17.406442+00
APPROVAL_DECIDED	approval_request	7eddf4d2-5bc1-41e8-8ec7-4a278ec10c06	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Approved for workflow continuation", "run_id": "61244aa2-0f3d-44ed-9d20-ae35aead6573", "decision": "APPROVED", "step_run_id": "035c521a-79b4-40c2-b1b8-ff6553c16998"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	93aabd75-33be-44f4-8e27-7117c41e5db5	2026-04-19 20:18:42.318808+00	2026-04-19 20:18:42.318809+00
STEP_COMPLETED	step_run	035c521a-79b4-40c2-b1b8-ff6553c16998	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	4e4cb840-cdc3-4c94-a95b-37678ee77dcb	2026-04-19 20:18:42.322639+00	2026-04-19 20:18:42.32264+00
STEP_STARTED	step_run	86b79b36-9257-4da0-a7a3-b74e53c36c7b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "notify_step", "step_type": "SLACK_MESSAGE"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	2e95b436-253d-4192-9a08-599813c9f494	2026-04-19 20:23:10.685278+00	2026-04-19 20:23:10.685279+00
STEP_COMPLETED	step_run	86b79b36-9257-4da0-a7a3-b74e53c36c7b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}, "status": "COMPLETED", "step_type": "SLACK_MESSAGE"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	348845e9-25cd-4e71-860f-8dce481770d4	2026-04-19 20:23:10.68694+00	2026-04-19 20:23:10.686941+00
STEP_COMPLETED	step_run	86b79b36-9257-4da0-a7a3-b74e53c36c7b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}, "status": "COMPLETED", "step_id": "notify_step", "step_type": "SLACK_MESSAGE"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	92c30242-3979-4216-80f1-d600d2f56a93	2026-04-19 20:23:10.687337+00	2026-04-19 20:23:10.687338+00
STEP_STARTED	step_run	609b0630-ccd5-4592-9310-f4152d24fc60	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	f940e2e8-d65d-4290-8758-7eb1d39bc4f2	2026-04-19 20:23:10.689723+00	2026-04-19 20:23:10.689723+00
STEP_COMPLETED	step_run	609b0630-ccd5-4592-9310-f4152d24fc60	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_type": "TRANSFORM"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	4986b88a-2c24-4425-920a-fdc949a636ea	2026-04-19 20:23:10.690952+00	2026-04-19 20:23:10.690952+00
STEP_COMPLETED	step_run	609b0630-ccd5-4592-9310-f4152d24fc60	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	e2c03d0d-1403-4cba-8c15-9ef71f6b70dd	2026-04-19 20:23:10.691313+00	2026-04-19 20:23:10.691314+00
WORKFLOW_COMPLETED	workflow_run	61244aa2-0f3d-44ed-9d20-ae35aead6573	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-19T20:23:10.691697+00:00"}	null	61244aa2-0f3d-44ed-9d20-ae35aead6573	13ecddd9-b393-43b4-8782-e1880f77d39f	2026-04-19 20:23:10.691863+00	2026-04-19 20:23:10.691864+00
STEP_STARTED	step_run	af1556ef-d9bd-4922-9f41-17d198fa9e1b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	9416cde8-abd6-4500-987e-9dc82d970668	78597a24-aadb-4255-8e31-b14c88098499	2026-04-19 22:31:17.128823+00	2026-04-19 22:31:17.128824+00
APPROVAL_REQUESTED	approval_request	b51ac916-ec1c-4a51-a1c3-8ac024ea3431	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "9416cde8-abd6-4500-987e-9dc82d970668", "status": "PENDING", "expires_at": "2026-04-21T22:31:17.130720+00:00", "step_run_id": "af1556ef-d9bd-4922-9f41-17d198fa9e1b", "required_role": "APPROVER"}	null	9416cde8-abd6-4500-987e-9dc82d970668	8fb70921-aca5-47ec-8b3d-76e73c7e3f28	2026-04-19 22:31:17.137282+00	2026-04-19 22:31:17.137284+00
APPROVAL_DECIDED	approval_request	b51ac916-ec1c-4a51-a1c3-8ac024ea3431	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Rejected during testing", "run_id": "9416cde8-abd6-4500-987e-9dc82d970668", "decision": "REJECTED", "step_run_id": "af1556ef-d9bd-4922-9f41-17d198fa9e1b"}	null	9416cde8-abd6-4500-987e-9dc82d970668	f9c5c46b-3d5e-4a9c-86c4-ac51d9d310c2	2026-04-20 00:17:27.207633+00	2026-04-20 00:17:27.207635+00
STEP_STARTED	step_run	00450b1c-573e-4823-962f-c1e21f1da38d	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	9416cde8-abd6-4500-987e-9dc82d970668	973fba43-ea69-41a7-9259-b81cd725ed6c	2026-04-20 00:17:27.717817+00	2026-04-20 00:17:27.717818+00
STEP_FAILED	step_run	af1556ef-d9bd-4922-9f41-17d198fa9e1b	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "FAILED", "step_id": "approve_step", "decision": "REJECTED"}	null	9416cde8-abd6-4500-987e-9dc82d970668	f5eefce1-5092-4520-b863-2540b7cb49f3	2026-04-20 00:17:27.227114+00	2026-04-20 00:17:27.227115+00
STEP_COMPLETED	step_run	00450b1c-573e-4823-962f-c1e21f1da38d	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_type": "TRANSFORM"}	null	9416cde8-abd6-4500-987e-9dc82d970668	85fe5544-3158-4bef-a09d-e584fafeef45	2026-04-20 00:17:27.72126+00	2026-04-20 00:17:27.721261+00
STEP_COMPLETED	step_run	00450b1c-573e-4823-962f-c1e21f1da38d	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	9416cde8-abd6-4500-987e-9dc82d970668	481a5a08-aac2-41f8-ac61-30a31dc1db31	2026-04-20 00:17:27.722681+00	2026-04-20 00:17:27.722681+00
WORKFLOW_COMPLETED	workflow_run	9416cde8-abd6-4500-987e-9dc82d970668	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:17:27.723927+00:00"}	null	9416cde8-abd6-4500-987e-9dc82d970668	ff9eaf54-3b87-41f0-bdb3-550d6c5e9157	2026-04-20 00:17:27.724216+00	2026-04-20 00:17:27.724217+00
APPROVAL_DECIDED	approval_request	814f9d45-037d-40b2-8fbe-a95095d15d5c	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Approved from dedicated approvals router", "run_id": "b49f2466-dc0d-4a0c-922d-3b8eb6334efc", "decision": "APPROVED", "step_run_id": "e7e96749-6917-42f8-adf5-7ffba99a9d4b"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	0ba0309d-01a0-462c-af2c-ef53d991a1c3	2026-04-20 00:34:36.823525+00	2026-04-20 00:34:36.823555+00
STEP_COMPLETED	step_run	e7e96749-6917-42f8-adf5-7ffba99a9d4b	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	ccc8b453-d2e1-458b-b2b7-505179b60591	2026-04-20 00:34:36.830849+00	2026-04-20 00:34:36.830851+00
STEP_STARTED	step_run	24139d05-f3d0-4a85-ad13-5a83cce3471d	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "notify_step", "step_type": "SLACK_MESSAGE"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	4d65c69f-d937-4773-ac1f-4ced2f9368b6	2026-04-20 00:34:36.985605+00	2026-04-20 00:34:36.985606+00
STEP_COMPLETED	step_run	24139d05-f3d0-4a85-ad13-5a83cce3471d	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}, "status": "COMPLETED", "step_type": "SLACK_MESSAGE"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	799b3299-b32a-4e0f-baab-29584a38da00	2026-04-20 00:34:36.986705+00	2026-04-20 00:34:36.986706+00
STEP_COMPLETED	step_run	24139d05-f3d0-4a85-ad13-5a83cce3471d	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}, "status": "COMPLETED", "step_id": "notify_step", "step_type": "SLACK_MESSAGE"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	a091bc71-720a-4dd4-bf92-b2f1d460ab4e	2026-04-20 00:34:36.987191+00	2026-04-20 00:34:36.987192+00
STEP_STARTED	step_run	1bc1068a-11d0-4f91-bfad-497e85a07bd9	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	afbf9c73-c123-45a6-9426-f45800d05abb	2026-04-20 00:34:36.990435+00	2026-04-20 00:34:36.990435+00
STEP_COMPLETED	step_run	1bc1068a-11d0-4f91-bfad-497e85a07bd9	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_type": "TRANSFORM"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	30af639f-67f8-4e9d-842b-b5cb6eaa84d6	2026-04-20 00:34:36.991278+00	2026-04-20 00:34:36.991278+00
STEP_COMPLETED	step_run	1bc1068a-11d0-4f91-bfad-497e85a07bd9	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	5fdca969-8eca-47bd-be5c-47a9ae8945f7	2026-04-20 00:34:36.991654+00	2026-04-20 00:34:36.991654+00
WORKFLOW_COMPLETED	workflow_run	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:34:36.992129+00:00"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	9eb23ea1-8bd7-4476-8f4b-4cf0ea090f11	2026-04-20 00:34:36.99271+00	2026-04-20 00:34:36.992711+00
WORKFLOW_COMPLETED	workflow_run	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:35:24.473228+00:00"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	637d955e-3ee2-4f8a-83c9-c598fad5f881	2026-04-20 00:35:24.474835+00	2026-04-20 00:35:24.474838+00
WORKFLOW_COMPLETED	workflow_run	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:35:27.992697+00:00"}	null	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	4957d81a-0a7d-4079-b5bc-e6056bea134b	2026-04-20 00:35:27.993807+00	2026-04-20 00:35:27.993814+00
STEP_STARTED	step_run	4785fd1b-9085-4855-91c3-bec2053d85a0	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	37acf021-cc83-42df-b5fc-a8e3816e7194	2026-04-20 00:38:34.468436+00	2026-04-20 00:38:34.468438+00
APPROVAL_REQUESTED	approval_request	ad07c6e0-fa51-4d79-9d05-820798a12de0	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "2f99a34f-09cc-4094-8863-398fe61e135b", "status": "PENDING", "expires_at": "2026-04-22T00:38:34.470012+00:00", "step_run_id": "4785fd1b-9085-4855-91c3-bec2053d85a0", "required_role": "APPROVER"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	a979d18d-9438-418b-a77a-1be7ab4d2824	2026-04-20 00:38:34.473231+00	2026-04-20 00:38:34.473231+00
APPROVAL_DECIDED	approval_request	ad07c6e0-fa51-4d79-9d05-820798a12de0	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Cleanup test approval", "run_id": "2f99a34f-09cc-4094-8863-398fe61e135b", "decision": "APPROVED", "step_run_id": "4785fd1b-9085-4855-91c3-bec2053d85a0"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	25e6114b-5927-4065-9079-cb44b7297125	2026-04-20 00:38:42.488693+00	2026-04-20 00:38:42.488696+00
STEP_COMPLETED	step_run	4785fd1b-9085-4855-91c3-bec2053d85a0	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	7810f0ab-22d3-4522-8d5a-0cbe6d940405	2026-04-20 00:38:42.496478+00	2026-04-20 00:38:42.496479+00
STEP_STARTED	step_run	f73d919d-1374-4c9f-b150-c32128db213f	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "notify_step", "step_type": "SLACK_MESSAGE"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	3fa963d9-0ef4-4617-aedf-8088c452640b	2026-04-20 00:38:42.936076+00	2026-04-20 00:38:42.936077+00
STEP_COMPLETED	step_run	f73d919d-1374-4c9f-b150-c32128db213f	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}, "status": "COMPLETED", "step_id": "notify_step", "step_type": "SLACK_MESSAGE"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	0299db46-031e-46bf-ab7f-3a16097fedd7	2026-04-20 00:38:42.937754+00	2026-04-20 00:38:42.937755+00
STEP_STARTED	step_run	608d22b3-b63e-4ad4-9b3d-7e04164a7175	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	ebd0524c-75cd-450e-b6ea-177be49eceea	2026-04-20 00:38:42.940694+00	2026-04-20 00:38:42.940695+00
STEP_COMPLETED	step_run	608d22b3-b63e-4ad4-9b3d-7e04164a7175	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	20e6473f-a94b-4157-907f-5d0069bb3bd7	2026-04-20 00:38:42.944027+00	2026-04-20 00:38:42.944029+00
WORKFLOW_COMPLETED	workflow_run	2f99a34f-09cc-4094-8863-398fe61e135b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:38:42.944943+00:00"}	null	2f99a34f-09cc-4094-8863-398fe61e135b	b3f2acd6-0bf5-4ab5-b847-cc0337b68c1c	2026-04-20 00:38:42.945168+00	2026-04-20 00:38:42.945169+00
STEP_STARTED	step_run	aa86bee2-404f-4ed0-a47a-b7b37e0b83a9	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	b0017eed-c027-4518-a053-54ca30ffc139	eac9ebd6-3c62-44bb-a58b-70d9e29ee3a2	2026-04-20 00:40:39.804132+00	2026-04-20 00:40:39.804133+00
APPROVAL_REQUESTED	approval_request	696332a1-530a-4064-af25-90815966c336	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "b0017eed-c027-4518-a053-54ca30ffc139", "status": "PENDING", "expires_at": "2026-04-22T00:40:39.805025+00:00", "step_run_id": "aa86bee2-404f-4ed0-a47a-b7b37e0b83a9", "required_role": "APPROVER"}	null	b0017eed-c027-4518-a053-54ca30ffc139	6fa67f0d-f3de-46f9-8e56-895d81572690	2026-04-20 00:40:39.807411+00	2026-04-20 00:40:39.807411+00
STEP_STARTED	step_run	c87db910-7853-4748-9140-bd333f5fd3da	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "notify_step", "step_type": "SLACK_MESSAGE"}	null	b0017eed-c027-4518-a053-54ca30ffc139	42bf60aa-1874-4dca-8f16-2146f21d40dc	2026-04-20 00:40:49.821063+00	2026-04-20 00:40:49.821064+00
APPROVAL_DECIDED	approval_request	696332a1-530a-4064-af25-90815966c336	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Slack factory integration test", "run_id": "b0017eed-c027-4518-a053-54ca30ffc139", "decision": "APPROVED", "step_run_id": "aa86bee2-404f-4ed0-a47a-b7b37e0b83a9"}	null	b0017eed-c027-4518-a053-54ca30ffc139	df564924-665c-4b49-9d6e-cdb2c87babc1	2026-04-20 00:40:49.687415+00	2026-04-20 00:40:49.687417+00
STEP_COMPLETED	step_run	aa86bee2-404f-4ed0-a47a-b7b37e0b83a9	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	b0017eed-c027-4518-a053-54ca30ffc139	d4579d48-50b2-405c-9d29-6bb643de5a69	2026-04-20 00:40:49.693597+00	2026-04-20 00:40:49.693598+00
STEP_COMPLETED	step_run	c87db910-7853-4748-9140-bd333f5fd3da	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}, "status": "COMPLETED", "step_id": "notify_step", "step_type": "SLACK_MESSAGE"}	null	b0017eed-c027-4518-a053-54ca30ffc139	a6f3b29c-c764-47a0-a4ed-39c02b6d9ff8	2026-04-20 00:40:49.823124+00	2026-04-20 00:40:49.823124+00
STEP_STARTED	step_run	849bf357-0234-42e6-aae6-226e9d20fa7f	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	b0017eed-c027-4518-a053-54ca30ffc139	cc468905-6cb0-4f21-9863-8c18dc932729	2026-04-20 00:40:49.828398+00	2026-04-20 00:40:49.828399+00
STEP_COMPLETED	step_run	849bf357-0234-42e6-aae6-226e9d20fa7f	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	b0017eed-c027-4518-a053-54ca30ffc139	7af4c101-f54f-4955-b238-09caaa486ce5	2026-04-20 00:40:49.829622+00	2026-04-20 00:40:49.829622+00
WORKFLOW_COMPLETED	workflow_run	b0017eed-c027-4518-a053-54ca30ffc139	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:40:49.830057+00:00"}	null	b0017eed-c027-4518-a053-54ca30ffc139	34a0ea42-26b2-4a36-9316-7c68d6bded41	2026-04-20 00:40:49.830216+00	2026-04-20 00:40:49.830217+00
STEP_STARTED	step_run	1cbebcc6-a287-40a1-b8f4-4d3ec4f5cb15	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	b258f95d-1f4e-42b9-a00e-d6fca0dc6011	2026-04-20 00:52:18.738886+00	2026-04-20 00:52:18.738887+00
APPROVAL_REQUESTED	approval_request	e41cddb0-3e53-4fb9-b864-94126ba26f58	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "a715b8a4-248c-4a3d-8106-f9b203b87673", "status": "PENDING", "expires_at": "2026-04-22T00:52:18.740027+00:00", "step_run_id": "1cbebcc6-a287-40a1-b8f4-4d3ec4f5cb15", "required_role": "APPROVER"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	a7c42522-1aea-46ed-8a8a-0c27862a34b2	2026-04-20 00:52:18.742207+00	2026-04-20 00:52:18.742208+00
APPROVAL_DECIDED	approval_request	e41cddb0-3e53-4fb9-b864-94126ba26f58	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Approve Jira flow test", "run_id": "a715b8a4-248c-4a3d-8106-f9b203b87673", "decision": "APPROVED", "step_run_id": "1cbebcc6-a287-40a1-b8f4-4d3ec4f5cb15"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	e45d1925-516d-4274-b0ac-bdb468b3d0a9	2026-04-20 00:52:25.203667+00	2026-04-20 00:52:25.203669+00
STEP_COMPLETED	step_run	1cbebcc6-a287-40a1-b8f4-4d3ec4f5cb15	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	30788c27-98ff-4f22-8860-ff18c0a92091	2026-04-20 00:52:25.213569+00	2026-04-20 00:52:25.21357+00
STEP_STARTED	step_run	b2ffeade-af0f-4bba-b672-f6e1d5a0e1b2	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "jira_step", "step_type": "JIRA_TICKET"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	4b8f32cf-8923-49b1-bd92-1df516486f02	2026-04-20 00:52:25.679013+00	2026-04-20 00:52:25.679014+00
STEP_COMPLETED	step_run	b2ffeade-af0f-4bba-b672-f6e1d5a0e1b2	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"created": true, "summary": "Incident REQ-007", "provider": "mock_jira", "issue_type": "Task", "ticket_key": "OPS-43C1AE2E", "description": "Triggered by admin@example.com from jira_factory_test", "project_key": "OPS"}, "status": "COMPLETED", "step_id": "jira_step", "step_type": "JIRA_TICKET"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	be57a64e-44f6-407b-8413-28be02d1a301	2026-04-20 00:52:25.680309+00	2026-04-20 00:52:25.68031+00
STEP_STARTED	step_run	d4f0f4af-90b7-4573-9b95-b53c1bcb338b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	994363a8-5db2-40af-bb49-ca3275044b15	2026-04-20 00:52:25.689335+00	2026-04-20 00:52:25.689336+00
STEP_COMPLETED	step_run	d4f0f4af-90b7-4573-9b95-b53c1bcb338b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "jira_done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	934f1956-ea84-4e53-8145-8ea6d82efd53	2026-04-20 00:52:25.690707+00	2026-04-20 00:52:25.690707+00
WORKFLOW_COMPLETED	workflow_run	a715b8a4-248c-4a3d-8106-f9b203b87673	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:52:25.691336+00:00"}	null	a715b8a4-248c-4a3d-8106-f9b203b87673	85e85c42-2bb8-422c-bbc3-568961e37290	2026-04-20 00:52:25.69153+00	2026-04-20 00:52:25.691531+00
STEP_STARTED	step_run	bb869ebb-0bc0-4af6-bd3a-611690b6eef8	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	b0fb1439-a9b7-4191-a50d-b00c83ef8b0f	2026-04-20 00:54:32.976045+00	2026-04-20 00:54:32.976046+00
APPROVAL_REQUESTED	approval_request	26bf41a3-b2ae-486d-abdf-0e25172041a0	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "496aa307-aa9a-4f54-8afd-9127f145c3c4", "status": "PENDING", "expires_at": "2026-04-22T00:54:32.976939+00:00", "step_run_id": "bb869ebb-0bc0-4af6-bd3a-611690b6eef8", "required_role": "APPROVER"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	0782b63e-049a-4534-ac1e-3859248ac4ea	2026-04-20 00:54:32.980889+00	2026-04-20 00:54:32.98089+00
APPROVAL_DECIDED	approval_request	26bf41a3-b2ae-486d-abdf-0e25172041a0	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Approve Email flow test", "run_id": "496aa307-aa9a-4f54-8afd-9127f145c3c4", "decision": "APPROVED", "step_run_id": "bb869ebb-0bc0-4af6-bd3a-611690b6eef8"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	103e3756-bb06-43b3-bbd5-12cd473a0cc5	2026-04-20 00:54:39.279092+00	2026-04-20 00:54:39.279094+00
STEP_COMPLETED	step_run	bb869ebb-0bc0-4af6-bd3a-611690b6eef8	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	02ff04e5-ec17-40c4-85ee-b8171a8934e3	2026-04-20 00:54:39.290835+00	2026-04-20 00:54:39.290836+00
STEP_STARTED	step_run	08d6dd5d-e7b6-4df3-aefa-cd797acbd031	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "email_step", "step_type": "EMAIL"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	2870af37-44fb-4b53-9b0e-19bfdfb8160c	2026-04-20 00:54:39.46473+00	2026-04-20 00:54:39.464731+00
STEP_COMPLETED	step_run	08d6dd5d-e7b6-4df3-aefa-cd797acbd031	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"cc": null, "to": "admin@example.com", "bcc": null, "body": "Hello, your workflow REQ-008 was approved from email_factory_test.", "sent": true, "subject": "Workflow REQ-008 approved", "provider": "mock_email", "message_id": "mock-email-83152cbe-cc6b-4288-bd20-513a10fac965"}, "status": "COMPLETED", "step_id": "email_step", "step_type": "EMAIL"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	386e6857-cea7-4716-829b-7450e18e06e3	2026-04-20 00:54:39.467501+00	2026-04-20 00:54:39.467502+00
STEP_STARTED	step_run	d9954d39-918d-4fb6-9ad8-7c0d504fcf43	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	5c9b2f87-d8ef-48f7-b384-4bb97d2f5d9b	2026-04-20 00:54:39.473319+00	2026-04-20 00:54:39.47332+00
STEP_COMPLETED	step_run	d9954d39-918d-4fb6-9ad8-7c0d504fcf43	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "email_done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	b55627ba-4b49-4d94-a587-e5029424edaf	2026-04-20 00:54:39.475227+00	2026-04-20 00:54:39.475228+00
WORKFLOW_COMPLETED	workflow_run	496aa307-aa9a-4f54-8afd-9127f145c3c4	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:54:39.475708+00:00"}	null	496aa307-aa9a-4f54-8afd-9127f145c3c4	82409577-306e-4027-be7c-68a308a57624	2026-04-20 00:54:39.475903+00	2026-04-20 00:54:39.475904+00
STEP_STARTED	step_run	017b8b38-6c5a-4dde-bcba-e07f7d9aed7a	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	7a030f8a-292d-49c0-b033-f6e1f51d1524	2026-04-20 00:56:08.368741+00	2026-04-20 00:56:08.368743+00
APPROVAL_REQUESTED	approval_request	535308c1-ae11-4021-8cee-5850ef933ca1	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "194c6236-fcb4-4cf9-af63-a25ecf8b7903", "status": "PENDING", "expires_at": "2026-04-22T00:56:08.370180+00:00", "step_run_id": "017b8b38-6c5a-4dde-bcba-e07f7d9aed7a", "required_role": "APPROVER"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	7b8851a6-f964-4182-9ed0-041d32b01fb3	2026-04-20 00:56:08.374547+00	2026-04-20 00:56:08.374548+00
STEP_STARTED	step_run	b2d289ba-5fc6-4d7a-a4ba-b47f60937b9c	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "http_step", "step_type": "HTTP_CALL"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	d0557c0b-ce89-4232-a8b4-df515ac85645	2026-04-20 00:56:14.322415+00	2026-04-20 00:56:14.322417+00
APPROVAL_DECIDED	approval_request	535308c1-ae11-4021-8cee-5850ef933ca1	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Approve HTTP flow test", "run_id": "194c6236-fcb4-4cf9-af63-a25ecf8b7903", "decision": "APPROVED", "step_run_id": "017b8b38-6c5a-4dde-bcba-e07f7d9aed7a"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	370b4956-8208-4703-afc3-2e34429e6be4	2026-04-20 00:56:14.134041+00	2026-04-20 00:56:14.134043+00
STEP_COMPLETED	step_run	017b8b38-6c5a-4dde-bcba-e07f7d9aed7a	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	f2bf1cd3-0758-4fc9-8591-751272948b41	2026-04-20 00:56:14.141764+00	2026-04-20 00:56:14.141765+00
STEP_COMPLETED	step_run	b2d289ba-5fc6-4d7a-a4ba-b47f60937b9c	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"url": "https://example.com/webhook/REQ-009", "method": "POST", "headers": {"X-Workflow-Source": "http_factory_test"}, "payload": {"request_id": "REQ-009", "requested_by": "admin@example.com"}, "executed": true, "provider": "mock_http", "response": {"ok": true}, "status_code": 200}, "status": "COMPLETED", "step_id": "http_step", "step_type": "HTTP_CALL"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	60435776-4613-4327-893e-d39479ec362e	2026-04-20 00:56:14.324773+00	2026-04-20 00:56:14.324774+00
STEP_STARTED	step_run	ea5bef8f-2201-4cdf-abba-e35a7ad6a0e8	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	b0584f58-9680-407f-a1c1-4420c6776f25	2026-04-20 00:56:14.328864+00	2026-04-20 00:56:14.328865+00
STEP_COMPLETED	step_run	ea5bef8f-2201-4cdf-abba-e35a7ad6a0e8	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "http_done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	1692febe-6540-43a3-af83-d19f453f70c9	2026-04-20 00:56:14.330686+00	2026-04-20 00:56:14.330687+00
WORKFLOW_COMPLETED	workflow_run	194c6236-fcb4-4cf9-af63-a25ecf8b7903	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:56:14.331122+00:00"}	null	194c6236-fcb4-4cf9-af63-a25ecf8b7903	dc57a327-97fb-4e19-a3ec-c6f5cea7f4fe	2026-04-20 00:56:14.331322+00	2026-04-20 00:56:14.331323+00
STEP_STARTED	step_run	f1bacd1f-c7fb-4354-b1cb-87ab41701d0a	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	44efa612-9445-422f-9074-56e113d609f5	2026-04-20 00:57:20.87054+00	2026-04-20 00:57:20.870542+00
APPROVAL_REQUESTED	approval_request	cc804375-a3be-4e13-9708-dcdf3eb424f7	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "5efa6a4f-8893-4597-bc53-fc193e33850a", "status": "PENDING", "expires_at": "2026-04-22T00:57:20.870993+00:00", "step_run_id": "f1bacd1f-c7fb-4354-b1cb-87ab41701d0a", "required_role": "APPROVER"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	99fcc527-ffa7-4c66-ae7d-8b7c1196cd93	2026-04-20 00:57:20.872574+00	2026-04-20 00:57:20.872575+00
APPROVAL_DECIDED	approval_request	cc804375-a3be-4e13-9708-dcdf3eb424f7	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Metrics flow test", "run_id": "5efa6a4f-8893-4597-bc53-fc193e33850a", "decision": "APPROVED", "step_run_id": "f1bacd1f-c7fb-4354-b1cb-87ab41701d0a"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	c3ecd0dc-ef05-4689-b4bc-55b22ca759f1	2026-04-20 00:57:27.839495+00	2026-04-20 00:57:27.839498+00
STEP_COMPLETED	step_run	f1bacd1f-c7fb-4354-b1cb-87ab41701d0a	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	92ecb015-899b-4744-a054-8c931c1afb11	2026-04-20 00:57:27.845167+00	2026-04-20 00:57:27.845167+00
STEP_STARTED	step_run	68e4310e-b865-4572-b601-10d7ac076213	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "http_step", "step_type": "HTTP_CALL"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	4632b3b7-629f-4ae8-aac2-3a9a309eb9a4	2026-04-20 00:57:27.940541+00	2026-04-20 00:57:27.940542+00
STEP_COMPLETED	step_run	68e4310e-b865-4572-b601-10d7ac076213	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"url": "https://example.com/webhook/REQ-010", "method": "POST", "headers": {"X-Workflow-Source": "metrics_test"}, "payload": {"request_id": "REQ-010", "requested_by": "admin@example.com"}, "executed": true, "provider": "mock_http", "response": {"ok": true}, "status_code": 200}, "status": "COMPLETED", "step_id": "http_step", "step_type": "HTTP_CALL"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	3bcc6ae8-1ec2-406b-9e29-afd77adc383d	2026-04-20 00:57:27.942347+00	2026-04-20 00:57:27.942348+00
STEP_STARTED	step_run	0e7fbe7d-2509-44be-b2bb-cc83871a0a98	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	b7f36c28-0f07-4089-8399-61d73cbe3b20	2026-04-20 00:57:27.944423+00	2026-04-20 00:57:27.944424+00
STEP_COMPLETED	step_run	0e7fbe7d-2509-44be-b2bb-cc83871a0a98	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "http_done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	f26450d8-0d76-4ee5-94ce-22e6db5fe2cc	2026-04-20 00:57:27.945294+00	2026-04-20 00:57:27.945295+00
WORKFLOW_COMPLETED	workflow_run	5efa6a4f-8893-4597-bc53-fc193e33850a	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T00:57:27.945633+00:00"}	null	5efa6a4f-8893-4597-bc53-fc193e33850a	0d1d6310-f083-4be8-a66e-6850f6c34fbc	2026-04-20 00:57:27.945791+00	2026-04-20 00:57:27.945792+00
STEP_STARTED	step_run	aac303af-415a-47c1-a9d6-4e4b99f465f6	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	5086dc9d-7325-4f8e-91cf-be21ceb2c0a9	2026-04-20 01:00:49.81095+00	2026-04-20 01:00:49.810951+00
APPROVAL_REQUESTED	approval_request	ea91c45f-c0c5-40c1-a667-064c68277358	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "29339d1f-16ba-403e-bd97-78e3c06f791b", "status": "PENDING", "expires_at": "2026-04-22T01:00:49.811810+00:00", "step_run_id": "aac303af-415a-47c1-a9d6-4e4b99f465f6", "required_role": "APPROVER"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	a5692e0d-fb70-4346-ad7d-36925df3f7a0	2026-04-20 01:00:49.813994+00	2026-04-20 01:00:49.813995+00
APPROVAL_DECIDED	approval_request	ea91c45f-c0c5-40c1-a667-064c68277358	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Multiprocess metrics test", "run_id": "29339d1f-16ba-403e-bd97-78e3c06f791b", "decision": "APPROVED", "step_run_id": "aac303af-415a-47c1-a9d6-4e4b99f465f6"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	8ca266e8-fb41-4934-b3d7-382054558a65	2026-04-20 01:00:56.931833+00	2026-04-20 01:00:56.931836+00
STEP_COMPLETED	step_run	aac303af-415a-47c1-a9d6-4e4b99f465f6	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	78ba7557-3557-4337-bc49-1a4bb1b2b1bf	2026-04-20 01:00:56.936874+00	2026-04-20 01:00:56.936875+00
STEP_STARTED	step_run	bb0621b6-7473-4e6e-b0f7-e038eff1268d	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "http_step", "step_type": "HTTP_CALL"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	b719ebdf-eeb0-4b86-bf9b-210f84d7b1e4	2026-04-20 01:00:57.274675+00	2026-04-20 01:00:57.274677+00
STEP_COMPLETED	step_run	bb0621b6-7473-4e6e-b0f7-e038eff1268d	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"url": "https://example.com/webhook/REQ-011", "method": "POST", "headers": {"X-Workflow-Source": "metrics_multiproc_test"}, "payload": {"request_id": "REQ-011", "requested_by": "admin@example.com"}, "executed": true, "provider": "mock_http", "response": {"ok": true}, "status_code": 200}, "status": "COMPLETED", "step_id": "http_step", "step_type": "HTTP_CALL"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	0130cdd8-12a3-460a-9764-30deb95b8f5e	2026-04-20 01:00:57.277095+00	2026-04-20 01:00:57.277097+00
STEP_STARTED	step_run	62687bb4-20f9-4954-af3e-21204fc4b073	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	0bd0b175-2368-466a-911e-2442491b1d90	2026-04-20 01:00:57.284199+00	2026-04-20 01:00:57.2842+00
STEP_COMPLETED	step_run	62687bb4-20f9-4954-af3e-21204fc4b073	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "http_done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	48e50cfb-3fbe-4f0b-8312-cf7731f1b855	2026-04-20 01:00:57.285935+00	2026-04-20 01:00:57.285935+00
WORKFLOW_COMPLETED	workflow_run	29339d1f-16ba-403e-bd97-78e3c06f791b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T01:00:57.286502+00:00"}	null	29339d1f-16ba-403e-bd97-78e3c06f791b	69946405-25da-4e32-8fde-b28498e75aaf	2026-04-20 01:00:57.286792+00	2026-04-20 01:00:57.286793+00
STEP_STARTED	step_run	c5a510b6-dd85-495a-ab1c-3e3cd7120681	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL"}	null	01e554ae-115b-4d44-901d-99f904de5092	4997ec12-a367-457e-998a-3c564414f1a7	2026-04-20 01:02:53.092683+00	2026-04-20 01:02:53.092684+00
APPROVAL_REQUESTED	approval_request	ac97eaae-d9d7-44d2-9d70-2e08eb857b63	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "01e554ae-115b-4d44-901d-99f904de5092", "status": "PENDING", "expires_at": "2026-04-22T01:02:53.093258+00:00", "step_run_id": "c5a510b6-dd85-495a-ab1c-3e3cd7120681", "required_role": "APPROVER"}	null	01e554ae-115b-4d44-901d-99f904de5092	c7d0128f-fb6f-405f-bc44-1b6adf71ec72	2026-04-20 01:02:53.095321+00	2026-04-20 01:02:53.095322+00
WORKFLOW_CANCELLED	workflow_run	01e554ae-115b-4d44-901d-99f904de5092	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "CANCELLED", "completed_at": "2026-04-20T01:02:59.455838+00:00", "status_message": "Cancelled by operator"}	null	01e554ae-115b-4d44-901d-99f904de5092	556c4cd3-1ad4-4aa4-bcb2-3e8d6101236f	2026-04-20 01:02:59.457905+00	2026-04-20 01:02:59.457907+00
STEP_STARTED	step_run	a3a5bfa6-d27b-4c6f-acfc-361f7b6a4e12	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "fail_step", "step_type": "FAIL_TEST", "max_attempts": 2, "attempt_number": 1}	null	f1dedf76-a662-4ae1-b33c-842287245da3	3fc77f6c-c7f7-48aa-82fb-5417a770e504	2026-04-20 01:07:08.924978+00	2026-04-20 01:07:08.924979+00
STEP_FAILED	step_run	a3a5bfa6-d27b-4c6f-acfc-361f7b6a4e12	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "FAILED", "step_id": "fail_step", "step_type": "FAIL_TEST", "max_attempts": 2, "error_message": "Intentional failure for retry/on_failure test", "attempt_number": 1}	null	f1dedf76-a662-4ae1-b33c-842287245da3	26ad62f6-8d47-49bf-ad91-0663729d2a79	2026-04-20 01:07:08.926173+00	2026-04-20 01:07:08.926174+00
STEP_RETRIED	step_run	a3a5bfa6-d27b-4c6f-acfc-361f7b6a4e12	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"step_id": "fail_step", "max_attempts": 2, "attempt_number": 2}	null	f1dedf76-a662-4ae1-b33c-842287245da3	bbcdbb38-f3b0-46de-a921-45d1d2f76eb6	2026-04-20 01:07:08.92707+00	2026-04-20 01:07:08.927071+00
STEP_STARTED	step_run	a3a5bfa6-d27b-4c6f-acfc-361f7b6a4e12	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "fail_step", "step_type": "FAIL_TEST", "max_attempts": 2, "attempt_number": 2}	null	f1dedf76-a662-4ae1-b33c-842287245da3	c60a7cac-9388-4b17-b4be-8890034ca4a0	2026-04-20 01:07:08.929437+00	2026-04-20 01:07:08.929439+00
STEP_FAILED	step_run	a3a5bfa6-d27b-4c6f-acfc-361f7b6a4e12	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "FAILED", "step_id": "fail_step", "step_type": "FAIL_TEST", "max_attempts": 2, "error_message": "Intentional failure for retry/on_failure test", "attempt_number": 2}	null	f1dedf76-a662-4ae1-b33c-842287245da3	3154be7e-a0a6-45f0-bde1-7112685e36b0	2026-04-20 01:07:08.929828+00	2026-04-20 01:07:08.929829+00
STEP_STARTED	step_run	939fc461-b54a-42e9-b1ce-04600fb1d2d0	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "recovery_step", "step_type": "TRANSFORM", "max_attempts": 1, "attempt_number": 1}	null	f1dedf76-a662-4ae1-b33c-842287245da3	30b90ec0-9fd4-41fe-8b3a-89133bd2cab9	2026-04-20 01:07:08.932014+00	2026-04-20 01:07:08.932015+00
STEP_COMPLETED	step_run	939fc461-b54a-42e9-b1ce-04600fb1d2d0	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "recovered_after_failure"}, "transformed": true}, "status": "COMPLETED", "step_id": "recovery_step", "step_type": "TRANSFORM", "max_attempts": 1, "attempt_number": 1}	null	f1dedf76-a662-4ae1-b33c-842287245da3	8030122d-ee65-49d1-902e-601157205a81	2026-04-20 01:07:08.93345+00	2026-04-20 01:07:08.933451+00
WORKFLOW_COMPLETED	workflow_run	f1dedf76-a662-4ae1-b33c-842287245da3	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T01:07:08.934593+00:00"}	null	f1dedf76-a662-4ae1-b33c-842287245da3	d1075b8f-1c23-40df-ba70-70a53f5ecad3	2026-04-20 01:07:08.934778+00	2026-04-20 01:07:08.934778+00
STEP_STARTED	step_run	10678192-2c85-4cbd-8b87-ccf34659a005	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL", "max_attempts": 1, "attempt_number": 1}	null	162ed4c9-61a1-459e-b669-1fb00111958f	749642fc-8859-4457-a808-6e69635639e6	2026-04-20 01:11:25.254639+00	2026-04-20 01:11:25.254641+00
APPROVAL_REQUESTED	approval_request	aac9ade3-b8cb-43a7-af37-b93bd3cb6490	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "162ed4c9-61a1-459e-b669-1fb00111958f", "status": "PENDING", "expires_at": "2026-04-22T01:11:25.255658+00:00", "step_run_id": "10678192-2c85-4cbd-8b87-ccf34659a005", "required_role": "APPROVER"}	null	162ed4c9-61a1-459e-b669-1fb00111958f	92d93272-757e-42d2-ac0d-4bbb79b823eb	2026-04-20 01:11:25.258335+00	2026-04-20 01:11:25.258336+00
APPROVAL_DECIDED	approval_request	aac9ade3-b8cb-43a7-af37-b93bd3cb6490	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "Observability hardening test", "run_id": "162ed4c9-61a1-459e-b669-1fb00111958f", "decision": "APPROVED", "step_run_id": "10678192-2c85-4cbd-8b87-ccf34659a005"}	null	162ed4c9-61a1-459e-b669-1fb00111958f	b0484c2b-d64e-4b55-868c-a8f7b9b2a903	2026-04-20 01:11:31.925212+00	2026-04-20 01:11:31.925214+00
STEP_COMPLETED	step_run	10678192-2c85-4cbd-8b87-ccf34659a005	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	162ed4c9-61a1-459e-b669-1fb00111958f	93f87341-50d5-4ad4-8d58-b39ebcbe3a41	2026-04-20 01:11:31.931841+00	2026-04-20 01:11:31.931842+00
STEP_STARTED	step_run	813e6b4a-2144-4aec-a782-fa586ffc7a8a	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "http_step", "step_type": "HTTP_CALL", "max_attempts": 1, "attempt_number": 1}	null	162ed4c9-61a1-459e-b669-1fb00111958f	ec7f2f95-7f55-4b7f-8fb8-80a4cce0209e	2026-04-20 01:11:32.24906+00	2026-04-20 01:11:32.249061+00
STEP_COMPLETED	step_run	813e6b4a-2144-4aec-a782-fa586ffc7a8a	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"url": "https://example.com/webhook/REQ-014", "method": "POST", "headers": {"X-Workflow-Source": "observability_hardening_test"}, "payload": {"request_id": "REQ-014", "requested_by": "admin@example.com"}, "executed": true, "provider": "mock_http", "response": {"ok": true}, "status_code": 200}, "status": "COMPLETED", "step_id": "http_step", "step_type": "HTTP_CALL", "max_attempts": 1, "attempt_number": 1}	null	162ed4c9-61a1-459e-b669-1fb00111958f	e3e0e9ae-ffb6-40e1-8eda-ec674ac6b010	2026-04-20 01:11:32.252538+00	2026-04-20 01:11:32.252539+00
STEP_STARTED	step_run	6b3e2b62-282f-43e7-b9ac-d24745d62c9b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM", "max_attempts": 1, "attempt_number": 1}	null	162ed4c9-61a1-459e-b669-1fb00111958f	f62154a4-2265-4145-8b3a-eb3199dce8d7	2026-04-20 01:11:32.259134+00	2026-04-20 01:11:32.259134+00
STEP_COMPLETED	step_run	6b3e2b62-282f-43e7-b9ac-d24745d62c9b	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "http_done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM", "max_attempts": 1, "attempt_number": 1}	null	162ed4c9-61a1-459e-b669-1fb00111958f	eff41feb-b116-43a0-8af1-f3ccdb164b96	2026-04-20 01:11:32.260891+00	2026-04-20 01:11:32.260892+00
WORKFLOW_COMPLETED	workflow_run	162ed4c9-61a1-459e-b669-1fb00111958f	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T01:11:32.261870+00:00"}	null	162ed4c9-61a1-459e-b669-1fb00111958f	9b06a0ba-3731-4637-8c25-d400a05bfffe	2026-04-20 01:11:32.262296+00	2026-04-20 01:11:32.262297+00
APPROVAL_DECIDED	approval_request	ac97eaae-d9d7-44d2-9d70-2e08eb857b63	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"note": "", "run_id": "01e554ae-115b-4d44-901d-99f904de5092", "decision": "APPROVED", "step_run_id": "c5a510b6-dd85-495a-ab1c-3e3cd7120681"}	null	01e554ae-115b-4d44-901d-99f904de5092	3a8d2320-c3a8-4395-9a06-e6a5d19616c5	2026-04-20 01:31:10.042183+00	2026-04-20 01:31:10.042187+00
STEP_COMPLETED	step_run	c5a510b6-dd85-495a-ab1c-3e3cd7120681	7d19872d-041d-4b7b-b1a1-b50be7defe89	admin@example.com	null	{"status": "COMPLETED", "step_id": "approve_step", "decision": "APPROVED"}	null	01e554ae-115b-4d44-901d-99f904de5092	fbd1d45c-0935-4dcf-bc27-75db46f4e5c3	2026-04-20 01:31:10.051332+00	2026-04-20 01:31:10.051333+00
STEP_STARTED	step_run	5c1ac9c1-51f8-416f-a057-c89b865285bf	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "notify_step", "step_type": "SLACK_MESSAGE", "max_attempts": 1, "attempt_number": 1}	null	01e554ae-115b-4d44-901d-99f904de5092	261a518e-de91-4c21-a0b0-e3a2a4a00c0d	2026-04-20 01:31:10.524166+00	2026-04-20 01:31:10.524168+00
STEP_COMPLETED	step_run	5c1ac9c1-51f8-416f-a057-c89b865285bf	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}, "status": "COMPLETED", "step_id": "notify_step", "step_type": "SLACK_MESSAGE", "max_attempts": 1, "attempt_number": 1}	null	01e554ae-115b-4d44-901d-99f904de5092	a604c73c-d65a-492b-b44d-7e62b0f6278f	2026-04-20 01:31:10.5281+00	2026-04-20 01:31:10.5281+00
STEP_STARTED	step_run	18362924-aa1a-4eef-8a00-4975ffb29d49	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "end_step", "step_type": "TRANSFORM", "max_attempts": 1, "attempt_number": 1}	null	01e554ae-115b-4d44-901d-99f904de5092	e0365821-daf9-4252-b710-cb656a0e4f89	2026-04-20 01:31:10.530605+00	2026-04-20 01:31:10.530605+00
STEP_COMPLETED	step_run	18362924-aa1a-4eef-8a00-4975ffb29d49	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"output": {"data": {"result": "done"}, "transformed": true}, "status": "COMPLETED", "step_id": "end_step", "step_type": "TRANSFORM", "max_attempts": 1, "attempt_number": 1}	null	01e554ae-115b-4d44-901d-99f904de5092	c5414913-a1c1-43c2-9c4a-fc34ced56a34	2026-04-20 01:31:10.531794+00	2026-04-20 01:31:10.531795+00
WORKFLOW_COMPLETED	workflow_run	01e554ae-115b-4d44-901d-99f904de5092	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "COMPLETED", "completed_at": "2026-04-20T01:31:10.532823+00:00"}	null	01e554ae-115b-4d44-901d-99f904de5092	d58c0ce8-3cc9-4e98-ae1b-4f78f76d7dca	2026-04-20 01:31:10.534342+00	2026-04-20 01:31:10.534344+00
STEP_STARTED	step_run	c3294631-756c-41fc-9521-197c0b9ea40e	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL", "max_attempts": 1, "attempt_number": 1}	null	b8f56dbc-0e1d-42af-aac9-f77d3c36e933	bd547f3c-b904-45d1-bc2d-b7eab6e72be0	2026-04-20 01:37:08.507629+00	2026-04-20 01:37:08.507631+00
APPROVAL_REQUESTED	approval_request	2ab0f29e-9a12-4c7f-a49e-b283c169bdf7	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "b8f56dbc-0e1d-42af-aac9-f77d3c36e933", "status": "PENDING", "expires_at": "2026-04-22T01:37:08.510211+00:00", "step_run_id": "c3294631-756c-41fc-9521-197c0b9ea40e", "required_role": "APPROVER"}	null	b8f56dbc-0e1d-42af-aac9-f77d3c36e933	0412e1a7-d7c5-45bb-b52d-e0d0a2c13bbc	2026-04-20 01:37:08.516728+00	2026-04-20 01:37:08.516728+00
STEP_STARTED	step_run	4673ae96-8a6f-47c7-b132-4a9fd1a17a51	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL", "max_attempts": 1, "attempt_number": 1}	null	58c21a11-3b79-4340-aaf0-f9438f6db9a9	dbd57830-1462-47e4-95e4-103f3449cd76	2026-04-20 01:56:24.006664+00	2026-04-20 01:56:24.006665+00
APPROVAL_REQUESTED	approval_request	55772d45-0943-4dbd-91a9-23990d1ebf59	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "58c21a11-3b79-4340-aaf0-f9438f6db9a9", "status": "PENDING", "expires_at": "2026-04-22T01:56:24.008297+00:00", "step_run_id": "4673ae96-8a6f-47c7-b132-4a9fd1a17a51", "required_role": "APPROVER"}	null	58c21a11-3b79-4340-aaf0-f9438f6db9a9	5d343ae0-8652-4be2-b3e5-93372fc8cdcf	2026-04-20 01:56:24.011396+00	2026-04-20 01:56:24.011397+00
STEP_STARTED	step_run	9e36a8c0-74c4-4616-89b4-20b3e3eea7d0	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"status": "RUNNING", "step_id": "approve_step", "step_type": "APPROVAL", "max_attempts": 1, "attempt_number": 1}	null	e8bf0371-9256-4bbf-8db0-f9deb1da845a	b244129a-da2e-418a-bf29-8e4316b005b2	2026-04-20 12:49:52.009829+00	2026-04-20 12:49:52.00983+00
APPROVAL_REQUESTED	approval_request	037e2284-1056-41c4-9aec-a2a06e633d49	7d19872d-041d-4b7b-b1a1-b50be7defe89	\N	null	{"run_id": "e8bf0371-9256-4bbf-8db0-f9deb1da845a", "status": "PENDING", "expires_at": "2026-04-22T12:49:52.011071+00:00", "step_run_id": "9e36a8c0-74c4-4616-89b4-20b3e3eea7d0", "required_role": "APPROVER"}	null	e8bf0371-9256-4bbf-8db0-f9deb1da845a	64cfd026-01bb-4ac8-809c-6e600d07ea99	2026-04-20 12:49:52.01464+00	2026-04-20 12:49:52.014641+00
\.


--
-- Data for Name: step_runs; Type: TABLE DATA; Schema: public; Owner: ewa
--

COPY public.step_runs (run_id, step_id, step_name, step_type, status, config_snapshot, input_data, output_data, error_message, error_detail, attempt_number, max_attempts, started_at, completed_at, id, created_at, updated_at) FROM stdin;
01e554ae-115b-4d44-901d-99f904de5092	notify_step	Notify channel	SLACK_MESSAGE	COMPLETED	{"id": "notify_step", "name": "Notify channel", "type": "SLACK_MESSAGE", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"channel": "ops-alerts", "message": "Approved and proceeding"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "cancel_test", "request_id": "REQ-012", "requested_by": "admin@example.com"}	{"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}	\N	\N	1	1	2026-04-20 01:31:10.519491+00	2026-04-20 01:31:10.527366+00	5c1ac9c1-51f8-416f-a057-c89b865285bf	2026-04-20 01:31:10.521423+00	2026-04-20 01:31:10.52899+00
61244aa2-0f3d-44ed-9d20-ae35aead6573	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve this request"}, "on_reject": "end_step", "on_approve": "notify_step", "on_failure": null, "on_success": null}	{"source": "worker_test", "request_id": "REQ-003", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-19 20:16:17.400214+00	2026-04-19 20:18:42.317682+00	035c521a-79b4-40c2-b1b8-ff6553c16998	2026-04-19 20:16:17.401266+00	2026-04-19 20:18:42.320744+00
61244aa2-0f3d-44ed-9d20-ae35aead6573	notify_step	Notify channel	SLACK_MESSAGE	COMPLETED	{"id": "notify_step", "name": "Notify channel", "type": "SLACK_MESSAGE", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"channel": "ops-alerts", "message": "Approved and proceeding"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "worker_test", "request_id": "REQ-003", "requested_by": "admin@example.com"}	{"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}	\N	\N	1	1	2026-04-19 20:23:10.680863+00	2026-04-19 20:23:10.687178+00	86b79b36-9257-4da0-a7a3-b74e53c36c7b	2026-04-19 20:23:10.682005+00	2026-04-19 20:23:10.687664+00
61244aa2-0f3d-44ed-9d20-ae35aead6573	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "worker_test", "request_id": "REQ-003", "requested_by": "admin@example.com"}	{"data": {"result": "done"}, "transformed": true}	\N	\N	1	1	2026-04-19 20:23:10.688888+00	2026-04-19 20:23:10.691157+00	609b0630-ccd5-4592-9310-f4152d24fc60	2026-04-19 20:23:10.689086+00	2026-04-19 20:23:10.691526+00
9416cde8-abd6-4500-987e-9dc82d970668	approve_step	Manager approval	APPROVAL	FAILED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve this request"}, "on_reject": "end_step", "on_approve": "notify_step", "on_failure": null, "on_success": null}	{"source": "reject_test", "request_id": "REQ-004", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-19 22:31:17.12226+00	2026-04-20 00:17:27.203117+00	af1556ef-d9bd-4922-9f41-17d198fa9e1b	2026-04-19 22:31:17.124458+00	2026-04-20 00:17:27.223481+00
9416cde8-abd6-4500-987e-9dc82d970668	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "reject_test", "request_id": "REQ-004", "requested_by": "admin@example.com"}	{"data": {"result": "done"}, "transformed": true}	\N	\N	1	1	2026-04-20 00:17:27.703433+00	2026-04-20 00:17:27.721572+00	00450b1c-573e-4823-962f-c1e21f1da38d	2026-04-20 00:17:27.707153+00	2026-04-20 00:17:27.722993+00
b49f2466-dc0d-4a0c-922d-3b8eb6334efc	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve this request"}, "on_reject": "end_step", "on_approve": "notify_step", "on_failure": null, "on_success": null}	{"source": "manual_test_2", "request_id": "REQ-002", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	\N	2026-04-20 00:34:36.820914+00	e7e96749-6917-42f8-adf5-7ffba99a9d4b	2026-04-19 01:10:23.526396+00	2026-04-20 00:34:36.828549+00
b49f2466-dc0d-4a0c-922d-3b8eb6334efc	notify_step	Notify channel	SLACK_MESSAGE	COMPLETED	{"id": "notify_step", "name": "Notify channel", "type": "SLACK_MESSAGE", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"channel": "ops-alerts", "message": "Approved and proceeding"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "manual_test_2", "request_id": "REQ-002", "requested_by": "admin@example.com"}	{"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}	\N	\N	1	1	2026-04-20 00:34:36.982412+00	2026-04-20 00:34:36.986955+00	24139d05-f3d0-4a85-ad13-5a83cce3471d	2026-04-20 00:34:36.983384+00	2026-04-20 00:34:36.987392+00
b49f2466-dc0d-4a0c-922d-3b8eb6334efc	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "manual_test_2", "request_id": "REQ-002", "requested_by": "admin@example.com"}	{"data": {"result": "done"}, "transformed": true}	\N	\N	1	1	2026-04-20 00:34:36.989636+00	2026-04-20 00:34:36.991512+00	1bc1068a-11d0-4f91-bfad-497e85a07bd9	2026-04-20 00:34:36.989796+00	2026-04-20 00:34:36.991914+00
2f99a34f-09cc-4094-8863-398fe61e135b	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve this request"}, "on_reject": "end_step", "on_approve": "notify_step", "on_failure": null, "on_success": null}	{"source": "cleanup_test", "request_id": "REQ-005", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 00:38:34.463894+00	2026-04-20 00:38:42.483858+00	4785fd1b-9085-4855-91c3-bec2053d85a0	2026-04-20 00:38:34.465117+00	2026-04-20 00:38:42.494486+00
2f99a34f-09cc-4094-8863-398fe61e135b	notify_step	Notify channel	SLACK_MESSAGE	COMPLETED	{"id": "notify_step", "name": "Notify channel", "type": "SLACK_MESSAGE", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"channel": "ops-alerts", "message": "Approved and proceeding"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "cleanup_test", "request_id": "REQ-005", "requested_by": "admin@example.com"}	{"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}	\N	\N	1	1	2026-04-20 00:38:42.933061+00	2026-04-20 00:38:42.937479+00	f73d919d-1374-4c9f-b150-c32128db213f	2026-04-20 00:38:42.933928+00	2026-04-20 00:38:42.938134+00
2f99a34f-09cc-4094-8863-398fe61e135b	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "cleanup_test", "request_id": "REQ-005", "requested_by": "admin@example.com"}	{"data": {"result": "done"}, "transformed": true}	\N	\N	1	1	2026-04-20 00:38:42.939671+00	2026-04-20 00:38:42.943797+00	608d22b3-b63e-4ad4-9b3d-7e04164a7175	2026-04-20 00:38:42.939821+00	2026-04-20 00:38:42.944369+00
b0017eed-c027-4518-a053-54ca30ffc139	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve this request"}, "on_reject": "end_step", "on_approve": "notify_step", "on_failure": null, "on_success": null}	{"source": "slack_factory_test", "request_id": "REQ-006", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 00:40:39.800602+00	2026-04-20 00:40:49.681724+00	aa86bee2-404f-4ed0-a47a-b7b37e0b83a9	2026-04-20 00:40:39.80188+00	2026-04-20 00:40:49.69209+00
01e554ae-115b-4d44-901d-99f904de5092	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "cancel_test", "request_id": "REQ-012", "requested_by": "admin@example.com"}	{"data": {"result": "done"}, "transformed": true}	\N	\N	1	1	2026-04-20 01:31:10.529843+00	2026-04-20 01:31:10.531645+00	18362924-aa1a-4eef-8a00-4975ffb29d49	2026-04-20 01:31:10.529963+00	2026-04-20 01:31:10.532101+00
b0017eed-c027-4518-a053-54ca30ffc139	notify_step	Notify channel	SLACK_MESSAGE	COMPLETED	{"id": "notify_step", "name": "Notify channel", "type": "SLACK_MESSAGE", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"channel": "ops-alerts", "message": "Approved and proceeding"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "slack_factory_test", "request_id": "REQ-006", "requested_by": "admin@example.com"}	{"channel": "ops-alerts", "message": "Approved and proceeding", "provider": "mock_slack", "delivered": true}	\N	\N	1	1	2026-04-20 00:40:49.815156+00	2026-04-20 00:40:49.822837+00	c87db910-7853-4748-9140-bd333f5fd3da	2026-04-20 00:40:49.815968+00	2026-04-20 00:40:49.8238+00
b0017eed-c027-4518-a053-54ca30ffc139	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "slack_factory_test", "request_id": "REQ-006", "requested_by": "admin@example.com"}	{"data": {"result": "done"}, "transformed": true}	\N	\N	1	1	2026-04-20 00:40:49.827486+00	2026-04-20 00:40:49.8295+00	849bf357-0234-42e6-aae6-226e9d20fa7f	2026-04-20 00:40:49.827612+00	2026-04-20 00:40:49.829835+00
b8f56dbc-0e1d-42af-aac9-f77d3c36e933	approve_step	Manager approval	APPROVAL	WAITING	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve this request"}, "on_reject": "end_step", "on_approve": "notify_step", "on_failure": null, "on_success": null}	{"source": "manual_test", "request_id": "REQ-001", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 01:37:08.502823+00	\N	c3294631-756c-41fc-9521-197c0b9ea40e	2026-04-20 01:37:08.504255+00	2026-04-20 01:37:08.512927+00
a715b8a4-248c-4a3d-8106-f9b203b87673	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve Jira creation"}, "on_reject": "end_step", "on_approve": "jira_step", "on_failure": null, "on_success": null}	{"source": "jira_factory_test", "request_id": "REQ-007", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 00:52:18.735076+00	2026-04-20 00:52:25.20111+00	1cbebcc6-a287-40a1-b8f4-4d3ec4f5cb15	2026-04-20 00:52:18.736307+00	2026-04-20 00:52:25.211557+00
a715b8a4-248c-4a3d-8106-f9b203b87673	jira_step	Create Jira ticket	JIRA_TICKET	COMPLETED	{"id": "jira_step", "name": "Create Jira ticket", "type": "JIRA_TICKET", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"summary": "Incident {{context.request_id}}", "issue_type": "Task", "description": "Triggered by {{context.requested_by}} from {{context.source}}", "project_key": "OPS"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "jira_factory_test", "request_id": "REQ-007", "requested_by": "admin@example.com"}	{"created": true, "summary": "Incident REQ-007", "provider": "mock_jira", "issue_type": "Task", "ticket_key": "OPS-43C1AE2E", "description": "Triggered by admin@example.com from jira_factory_test", "project_key": "OPS"}	\N	\N	1	1	2026-04-20 00:52:25.676365+00	2026-04-20 00:52:25.680148+00	b2ffeade-af0f-4bba-b672-f6e1d5a0e1b2	2026-04-20 00:52:25.676881+00	2026-04-20 00:52:25.680638+00
a715b8a4-248c-4a3d-8106-f9b203b87673	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "jira_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "jira_factory_test", "request_id": "REQ-007", "requested_by": "admin@example.com"}	{"data": {"result": "jira_done"}, "transformed": true}	\N	\N	1	1	2026-04-20 00:52:25.688361+00	2026-04-20 00:52:25.690541+00	d4f0f4af-90b7-4573-9b95-b53c1bcb338b	2026-04-20 00:52:25.688535+00	2026-04-20 00:52:25.690934+00
496aa307-aa9a-4f54-8afd-9127f145c3c4	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve Email sending"}, "on_reject": "end_step", "on_approve": "email_step", "on_failure": null, "on_success": null}	{"source": "email_factory_test", "request_id": "REQ-008", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 00:54:32.970096+00	2026-04-20 00:54:39.275536+00	bb869ebb-0bc0-4af6-bd3a-611690b6eef8	2026-04-20 00:54:32.973347+00	2026-04-20 00:54:39.288753+00
496aa307-aa9a-4f54-8afd-9127f145c3c4	email_step	Send email	EMAIL	COMPLETED	{"id": "email_step", "name": "Send email", "type": "EMAIL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"to": "{{context.requested_by}}", "body": "Hello, your workflow {{context.request_id}} was approved from {{context.source}}.", "subject": "Workflow {{context.request_id}} approved"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "email_factory_test", "request_id": "REQ-008", "requested_by": "admin@example.com"}	{"cc": null, "to": "admin@example.com", "bcc": null, "body": "Hello, your workflow REQ-008 was approved from email_factory_test.", "sent": true, "subject": "Workflow REQ-008 approved", "provider": "mock_email", "message_id": "mock-email-83152cbe-cc6b-4288-bd20-513a10fac965"}	\N	\N	1	1	2026-04-20 00:54:39.460305+00	2026-04-20 00:54:39.467232+00	08d6dd5d-e7b6-4df3-aefa-cd797acbd031	2026-04-20 00:54:39.46114+00	2026-04-20 00:54:39.467854+00
496aa307-aa9a-4f54-8afd-9127f145c3c4	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "email_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "email_factory_test", "request_id": "REQ-008", "requested_by": "admin@example.com"}	{"data": {"result": "email_done"}, "transformed": true}	\N	\N	1	1	2026-04-20 00:54:39.471901+00	2026-04-20 00:54:39.475066+00	d9954d39-918d-4fb6-9ad8-7c0d504fcf43	2026-04-20 00:54:39.47213+00	2026-04-20 00:54:39.475475+00
58c21a11-3b79-4340-aaf0-f9438f6db9a9	approve_step	Manager approval	APPROVAL	WAITING	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve Email sending"}, "on_reject": "end_step", "on_approve": "email_step", "on_failure": null, "on_success": null}	{"source": "ui_trigger", "request_id": "REQ-1776650183413", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 01:56:24.002678+00	\N	4673ae96-8a6f-47c7-b132-4a9fd1a17a51	2026-04-20 01:56:24.004016+00	2026-04-20 01:56:24.008973+00
194c6236-fcb4-4cf9-af63-a25ecf8b7903	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve HTTP call"}, "on_reject": "end_step", "on_approve": "http_step", "on_failure": null, "on_success": null}	{"source": "http_factory_test", "request_id": "REQ-009", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 00:56:08.356358+00	2026-04-20 00:56:14.131379+00	017b8b38-6c5a-4dde-bcba-e07f7d9aed7a	2026-04-20 00:56:08.358894+00	2026-04-20 00:56:14.139537+00
194c6236-fcb4-4cf9-af63-a25ecf8b7903	http_step	Call webhook	HTTP_CALL	COMPLETED	{"id": "http_step", "name": "Call webhook", "type": "HTTP_CALL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"url": "https://example.com/webhook/{{context.request_id}}", "json": {"request_id": "{{context.request_id}}", "requested_by": "{{context.requested_by}}"}, "method": "POST", "headers": {"X-Workflow-Source": "{{context.source}}"}}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "http_factory_test", "request_id": "REQ-009", "requested_by": "admin@example.com"}	{"url": "https://example.com/webhook/REQ-009", "method": "POST", "headers": {"X-Workflow-Source": "http_factory_test"}, "payload": {"request_id": "REQ-009", "requested_by": "admin@example.com"}, "executed": true, "provider": "mock_http", "response": {"ok": true}, "status_code": 200}	\N	\N	1	1	2026-04-20 00:56:14.314179+00	2026-04-20 00:56:14.324404+00	b2d289ba-5fc6-4d7a-a4ba-b47f60937b9c	2026-04-20 00:56:14.319108+00	2026-04-20 00:56:14.325305+00
e8bf0371-9256-4bbf-8db0-f9deb1da845a	approve_step	Manager approval	APPROVAL	WAITING	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve HTTP call"}, "on_reject": "end_step", "on_approve": "http_step", "on_failure": null, "on_success": null}	{"source": "finance_console", "priority": "high", "department": "finance", "request_id": "REQ-1776689385582", "amount_band": "mid", "requested_by": "admin@example.com", "approval_scope": "payment-release"}	\N	\N	\N	1	1	2026-04-20 12:49:52.001447+00	\N	9e36a8c0-74c4-4616-89b4-20b3e3eea7d0	2026-04-20 12:49:52.005136+00	2026-04-20 12:49:52.012937+00
194c6236-fcb4-4cf9-af63-a25ecf8b7903	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "http_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "http_factory_test", "request_id": "REQ-009", "requested_by": "admin@example.com"}	{"data": {"result": "http_done"}, "transformed": true}	\N	\N	1	1	2026-04-20 00:56:14.328084+00	2026-04-20 00:56:14.330538+00	ea5bef8f-2201-4cdf-abba-e35a7ad6a0e8	2026-04-20 00:56:14.328204+00	2026-04-20 00:56:14.330909+00
5efa6a4f-8893-4597-bc53-fc193e33850a	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve HTTP call"}, "on_reject": "end_step", "on_approve": "http_step", "on_failure": null, "on_success": null}	{"source": "metrics_test", "request_id": "REQ-010", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 00:57:20.868219+00	2026-04-20 00:57:27.83683+00	f1bacd1f-c7fb-4354-b1cb-87ab41701d0a	2026-04-20 00:57:20.869027+00	2026-04-20 00:57:27.84365+00
5efa6a4f-8893-4597-bc53-fc193e33850a	http_step	Call webhook	HTTP_CALL	COMPLETED	{"id": "http_step", "name": "Call webhook", "type": "HTTP_CALL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"url": "https://example.com/webhook/{{context.request_id}}", "json": {"request_id": "{{context.request_id}}", "requested_by": "{{context.requested_by}}"}, "method": "POST", "headers": {"X-Workflow-Source": "{{context.source}}"}}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "metrics_test", "request_id": "REQ-010", "requested_by": "admin@example.com"}	{"url": "https://example.com/webhook/REQ-010", "method": "POST", "headers": {"X-Workflow-Source": "metrics_test"}, "payload": {"request_id": "REQ-010", "requested_by": "admin@example.com"}, "executed": true, "provider": "mock_http", "response": {"ok": true}, "status_code": 200}	\N	\N	1	1	2026-04-20 00:57:27.934129+00	2026-04-20 00:57:27.942174+00	68e4310e-b865-4572-b601-10d7ac076213	2026-04-20 00:57:27.93604+00	2026-04-20 00:57:27.942644+00
5efa6a4f-8893-4597-bc53-fc193e33850a	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "http_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "metrics_test", "request_id": "REQ-010", "requested_by": "admin@example.com"}	{"data": {"result": "http_done"}, "transformed": true}	\N	\N	1	1	2026-04-20 00:57:27.943608+00	2026-04-20 00:57:27.945179+00	0e7fbe7d-2509-44be-b2bb-cc83871a0a98	2026-04-20 00:57:27.943732+00	2026-04-20 00:57:27.945455+00
29339d1f-16ba-403e-bd97-78e3c06f791b	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve HTTP call"}, "on_reject": "end_step", "on_approve": "http_step", "on_failure": null, "on_success": null}	{"source": "metrics_multiproc_test", "request_id": "REQ-011", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 01:00:49.807841+00	2026-04-20 01:00:56.928539+00	aac303af-415a-47c1-a9d6-4e4b99f465f6	2026-04-20 01:00:49.808894+00	2026-04-20 01:00:56.935468+00
162ed4c9-61a1-459e-b669-1fb00111958f	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "http_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "observability_hardening_test", "request_id": "REQ-014", "requested_by": "admin@example.com"}	{"data": {"result": "http_done"}, "transformed": true}	\N	\N	1	1	2026-04-20 01:11:32.257943+00	2026-04-20 01:11:32.260521+00	6b3e2b62-282f-43e7-b9ac-d24745d62c9b	2026-04-20 01:11:32.258132+00	2026-04-20 01:11:32.261166+00
29339d1f-16ba-403e-bd97-78e3c06f791b	http_step	Call webhook	HTTP_CALL	COMPLETED	{"id": "http_step", "name": "Call webhook", "type": "HTTP_CALL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"url": "https://example.com/webhook/{{context.request_id}}", "json": {"request_id": "{{context.request_id}}", "requested_by": "{{context.requested_by}}"}, "method": "POST", "headers": {"X-Workflow-Source": "{{context.source}}"}}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "metrics_multiproc_test", "request_id": "REQ-011", "requested_by": "admin@example.com"}	{"url": "https://example.com/webhook/REQ-011", "method": "POST", "headers": {"X-Workflow-Source": "metrics_multiproc_test"}, "payload": {"request_id": "REQ-011", "requested_by": "admin@example.com"}, "executed": true, "provider": "mock_http", "response": {"ok": true}, "status_code": 200}	\N	\N	1	1	2026-04-20 01:00:57.270627+00	2026-04-20 01:00:57.276652+00	bb0621b6-7473-4e6e-b0f7-e038eff1268d	2026-04-20 01:00:57.271604+00	2026-04-20 01:00:57.28047+00
01e554ae-115b-4d44-901d-99f904de5092	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve this request"}, "on_reject": "end_step", "on_approve": "notify_step", "on_failure": null, "on_success": null}	{"source": "cancel_test", "request_id": "REQ-012", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 01:02:53.088962+00	2026-04-20 01:31:10.036212+00	c5a510b6-dd85-495a-ab1c-3e3cd7120681	2026-04-20 01:02:53.090648+00	2026-04-20 01:31:10.04928+00
29339d1f-16ba-403e-bd97-78e3c06f791b	end_step	Finish workflow	TRANSFORM	COMPLETED	{"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "http_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "metrics_multiproc_test", "request_id": "REQ-011", "requested_by": "admin@example.com"}	{"data": {"result": "http_done"}, "transformed": true}	\N	\N	1	1	2026-04-20 01:00:57.282871+00	2026-04-20 01:00:57.285667+00	62687bb4-20f9-4954-af3e-21204fc4b073	2026-04-20 01:00:57.283123+00	2026-04-20 01:00:57.286246+00
f1dedf76-a662-4ae1-b33c-842287245da3	fail_step	Intentional failure	FAIL_TEST	FAILED	{"id": "fail_step", "name": "Intentional failure", "type": "FAIL_TEST", "retry": {"max_attempts": 2, "backoff_seconds": 0}, "config": {}, "on_reject": null, "on_approve": null, "on_failure": "recovery_step", "on_success": null}	{"source": "failure_retry_test", "request_id": "REQ-013", "requested_by": "admin@example.com"}	\N	Intentional failure for retry/on_failure test	\N	2	2	2026-04-20 01:07:08.921586+00	2026-04-20 01:07:08.929694+00	a3a5bfa6-d27b-4c6f-acfc-361f7b6a4e12	2026-04-20 01:07:08.922673+00	2026-04-20 01:07:08.930187+00
f1dedf76-a662-4ae1-b33c-842287245da3	recovery_step	Recovery transform	TRANSFORM	COMPLETED	{"id": "recovery_step", "name": "Recovery transform", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "recovered_after_failure"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}	{"source": "failure_retry_test", "request_id": "REQ-013", "requested_by": "admin@example.com"}	{"data": {"result": "recovered_after_failure"}, "transformed": true}	\N	\N	1	1	2026-04-20 01:07:08.931237+00	2026-04-20 01:07:08.933287+00	939fc461-b54a-42e9-b1ce-04600fb1d2d0	2026-04-20 01:07:08.931348+00	2026-04-20 01:07:08.933756+00
162ed4c9-61a1-459e-b669-1fb00111958f	approve_step	Manager approval	APPROVAL	COMPLETED	{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve HTTP call"}, "on_reject": "end_step", "on_approve": "http_step", "on_failure": null, "on_success": null}	{"source": "observability_hardening_test", "request_id": "REQ-014", "requested_by": "admin@example.com"}	\N	\N	\N	1	1	2026-04-20 01:11:25.250977+00	2026-04-20 01:11:31.921697+00	10678192-2c85-4cbd-8b87-ccf34659a005	2026-04-20 01:11:25.252115+00	2026-04-20 01:11:31.930153+00
162ed4c9-61a1-459e-b669-1fb00111958f	http_step	Call webhook	HTTP_CALL	COMPLETED	{"id": "http_step", "name": "Call webhook", "type": "HTTP_CALL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"url": "https://example.com/webhook/{{context.request_id}}", "json": {"request_id": "{{context.request_id}}", "requested_by": "{{context.requested_by}}"}, "method": "POST", "headers": {"X-Workflow-Source": "{{context.source}}"}}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}	{"source": "observability_hardening_test", "request_id": "REQ-014", "requested_by": "admin@example.com"}	{"url": "https://example.com/webhook/REQ-014", "method": "POST", "headers": {"X-Workflow-Source": "observability_hardening_test"}, "payload": {"request_id": "REQ-014", "requested_by": "admin@example.com"}, "executed": true, "provider": "mock_http", "response": {"ok": true}, "status_code": 200}	\N	\N	1	1	2026-04-20 01:11:32.244711+00	2026-04-20 01:11:32.250956+00	813e6b4a-2144-4aec-a782-fa586ffc7a8a	2026-04-20 01:11:32.245864+00	2026-04-20 01:11:32.256164+00
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: ewa
--

COPY public.users (email, full_name, password_hash, role, is_active, is_verified, id, created_at, updated_at) FROM stdin;
admin@example.com	System Admin	$2b$12$Sdhgp3dshQ7olcfOmT8op.BATv6Y8pRE3vqJhtnhLjXSerKxEoBzi	ADMIN	t	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	2026-04-19 00:59:38.458128+00	2026-04-19 00:59:38.458132+00
\.


--
-- Data for Name: workflow_definitions; Type: TABLE DATA; Schema: public; Owner: ewa
--

COPY public.workflow_definitions (name, slug, description, version, is_active, created_by, definition, tags, id, created_at, updated_at) FROM stdin;
Simple approval flow	simple-approval-flow	First workflow definition for MVP	1	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve this request"}, "on_reject": "end_step", "on_approve": "notify_step", "on_failure": null, "on_success": null}, {"id": "notify_step", "name": "Notify channel", "type": "SLACK_MESSAGE", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"channel": "ops-alerts", "message": "Approved and proceeding"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}, {"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}], "entry_point": "approve_step"}	{mvp,approval}	bf7604fd-1c52-4317-b989-2feae15310a1	2026-04-19 01:04:42.787022+00	2026-04-19 01:04:42.787026+00
Jira approval flow	jira-approval-flow	Approval then Jira ticket then finish	1	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve Jira creation"}, "on_reject": "end_step", "on_approve": "jira_step", "on_failure": null, "on_success": null}, {"id": "jira_step", "name": "Create Jira ticket", "type": "JIRA_TICKET", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"summary": "Incident {{context.request_id}}", "issue_type": "Task", "description": "Triggered by {{context.requested_by}} from {{context.source}}", "project_key": "OPS"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}, {"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "jira_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}], "entry_point": "approve_step"}	{mvp,jira}	87d709db-d232-409f-8f2d-528d00c96da7	2026-04-20 00:52:08.339493+00	2026-04-20 00:52:08.339499+00
Email approval flow	email-approval-flow	Approval then email then finish	1	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve Email sending"}, "on_reject": "end_step", "on_approve": "email_step", "on_failure": null, "on_success": null}, {"id": "email_step", "name": "Send email", "type": "EMAIL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"to": "{{context.requested_by}}", "body": "Hello, your workflow {{context.request_id}} was approved from {{context.source}}.", "subject": "Workflow {{context.request_id}} approved"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}, {"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "email_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}], "entry_point": "approve_step"}	{mvp,email}	f1aef142-8410-41c1-bef3-50f834ee35d4	2026-04-20 00:54:24.941087+00	2026-04-20 00:54:24.94109+00
HTTP approval flow	http-approval-flow	Approval then HTTP call then finish	1	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve HTTP call"}, "on_reject": "end_step", "on_approve": "http_step", "on_failure": null, "on_success": null}, {"id": "http_step", "name": "Call webhook", "type": "HTTP_CALL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"url": "https://example.com/webhook/{{context.request_id}}", "json": {"request_id": "{{context.request_id}}", "requested_by": "{{context.requested_by}}"}, "method": "POST", "headers": {"X-Workflow-Source": "{{context.source}}"}}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}, {"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "http_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}], "entry_point": "approve_step"}	{mvp,http}	fb70fe20-7d17-4174-8a5d-ea78711d21d1	2026-04-20 00:55:57.468515+00	2026-04-20 00:55:57.468523+00
HTTP approval flow Copy	http-approval-flow-v2	Approval then HTTP call then finish	2	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve HTTP call"}, "on_reject": "end_step", "on_approve": "http_step", "on_failure": null, "on_success": null}, {"id": "http_step", "name": "Call webhook", "type": "HTTP_CALL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"url": "https://example.com/webhook/{{context.request_id}}", "json": {"request_id": "{{context.request_id}}", "requested_by": "{{context.requested_by}}"}, "method": "POST", "headers": {"X-Workflow-Source": "{{context.source}}"}}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": "end_step"}, {"id": "end_step", "name": "Finish workflow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "http_done"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}], "entry_point": "approve_step"}	{mvp,http}	0b722ac5-b0c0-47fe-b62b-4c3d930d2cdf	2026-04-20 02:24:07.146765+00	2026-04-20 02:24:07.146777+00
Incident Response Flow	incident-response-flow	Critical incident approval then notify then finish	1	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "approve_step", "name": "Manager approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve incident escalation"}, "on_reject": "end_step", "on_approve": "notify_step"}, {"id": "notify_step", "name": "Notify ops channel", "type": "SLACK_MESSAGE", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"channel": "ops-alerts", "message": "Incident approved"}, "on_success": "end_step"}, {"id": "end_step", "name": "Finish flow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "incident_done"}}], "entry_point": "approve_step"}	{demo,incident,ops}	3cb9b3c9-0aa3-4047-8542-6d244cd6f9b1	2026-04-20 16:01:00.790644+00	2026-04-20 16:01:00.790647+00
Failure retry flow	failure-retry-flow	Failing step with retry and failure path	1	f	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "fail_step", "name": "Intentional failure", "type": "FAIL_TEST", "retry": {"max_attempts": 2, "backoff_seconds": 0}, "config": {}, "on_reject": null, "on_approve": null, "on_failure": "recovery_step", "on_success": null}, {"id": "recovery_step", "name": "Recovery transform", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "recovered_after_failure"}, "on_reject": null, "on_approve": null, "on_failure": null, "on_success": null}], "entry_point": "fail_step"}	{mvp,failure,retry}	fbd73725-14db-476e-8379-e4cb7716cb01	2026-04-20 01:07:00.707715+00	2026-04-20 02:21:09.354561+00
Finance Release Flow	finance-release-flow	Finance approval then email then finish	1	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "approve_step", "name": "Finance approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve finance release"}, "on_reject": "end_step", "on_approve": "email_step"}, {"id": "email_step", "name": "Send finance email", "type": "EMAIL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"to": "finance@example.com", "body": "Finance request approved and ready.", "subject": "Finance release approved"}, "on_success": "end_step"}, {"id": "end_step", "name": "Finish flow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "finance_done"}}], "entry_point": "approve_step"}	{demo,finance}	075261b6-93c4-41b3-b38f-0eca0b680d77	2026-04-20 16:01:00.790651+00	2026-04-20 16:01:00.790652+00
Infra Deploy Flow	infra-deploy-flow	Approval then jira then http callback	1	t	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"steps": [{"id": "approve_step", "name": "Deploy approval", "type": "APPROVAL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"message": "Approve infra deployment"}, "on_reject": "end_step", "on_approve": "jira_step"}, {"id": "jira_step", "name": "Create deploy ticket", "type": "JIRA_TICKET", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"summary": "Deployment request", "issue_type": "Task", "description": "Deployment approved", "project_key": "OPS"}, "on_success": "http_step"}, {"id": "http_step", "name": "Call deploy hook", "type": "HTTP_CALL", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"url": "https://example.com/deploy", "method": "POST"}, "on_success": "end_step"}, {"id": "end_step", "name": "Finish flow", "type": "TRANSFORM", "retry": {"max_attempts": 1, "backoff_seconds": 0}, "config": {"result": "deploy_done"}}], "entry_point": "approve_step"}	{demo,infra,deploy}	3f2698a7-8612-4b77-83c6-58df97963e3d	2026-04-20 16:01:00.790654+00	2026-04-20 16:01:00.790655+00
\.


--
-- Data for Name: workflow_runs; Type: TABLE DATA; Schema: public; Owner: ewa
--

COPY public.workflow_runs (definition_id, status, triggered_by, context, current_step_id, status_message, completed_at, arq_job_id, id, created_at, updated_at) FROM stdin;
0b722ac5-b0c0-47fe-b62b-4c3d930d2cdf	WAITING_APPROVAL	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"source": "finance_console", "priority": "high", "department": "finance", "request_id": "REQ-1776689385582", "amount_band": "mid", "requested_by": "admin@example.com", "approval_scope": "payment-release"}	approve_step	Waiting for approval	\N	\N	e8bf0371-9256-4bbf-8db0-f9deb1da845a	2026-04-20 12:49:51.416394+00	2026-04-20 12:49:52.012433+00
bf7604fd-1c52-4317-b989-2feae15310a1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "done", "source": "cancel_test", "request_id": "REQ-012", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 01:31:10.532823+00	\N	01e554ae-115b-4d44-901d-99f904de5092	2026-04-20 01:02:52.648608+00	2026-04-20 01:31:10.534689+00
bf7604fd-1c52-4317-b989-2feae15310a1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "done", "source": "manual_test_2", "request_id": "REQ-002", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 00:35:27.992697+00	\N	b49f2466-dc0d-4a0c-922d-3b8eb6334efc	2026-04-19 01:10:23.524734+00	2026-04-20 00:35:27.995439+00
bf7604fd-1c52-4317-b989-2feae15310a1	WAITING_APPROVAL	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"source": "manual_test", "request_id": "REQ-001", "requested_by": "admin@example.com"}	approve_step	Waiting for approval	\N	\N	b8f56dbc-0e1d-42af-aac9-f77d3c36e933	2026-04-19 01:07:39.622625+00	2026-04-20 01:37:08.512389+00
f1aef142-8410-41c1-bef3-50f834ee35d4	WAITING_APPROVAL	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"source": "ui_trigger", "request_id": "REQ-1776650183413", "requested_by": "admin@example.com"}	approve_step	Waiting for approval	\N	\N	58c21a11-3b79-4340-aaf0-f9438f6db9a9	2026-04-20 01:56:23.445552+00	2026-04-20 01:56:24.008615+00
bf7604fd-1c52-4317-b989-2feae15310a1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "done", "source": "worker_test", "request_id": "REQ-003", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-19 20:23:10.691697+00	\N	61244aa2-0f3d-44ed-9d20-ae35aead6573	2026-04-19 20:16:16.867195+00	2026-04-19 20:23:10.692246+00
bf7604fd-1c52-4317-b989-2feae15310a1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "done", "source": "cleanup_test", "request_id": "REQ-005", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 00:38:42.944943+00	\N	2f99a34f-09cc-4094-8863-398fe61e135b	2026-04-20 00:38:34.005128+00	2026-04-20 00:38:42.945751+00
bf7604fd-1c52-4317-b989-2feae15310a1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "done", "source": "reject_test", "request_id": "REQ-004", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 00:17:27.723927+00	\N	9416cde8-abd6-4500-987e-9dc82d970668	2026-04-19 22:31:16.45397+00	2026-04-20 00:17:27.725078+00
fb70fe20-7d17-4174-8a5d-ea78711d21d1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "http_done", "source": "metrics_multiproc_test", "request_id": "REQ-011", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 01:00:57.286502+00	\N	29339d1f-16ba-403e-bd97-78e3c06f791b	2026-04-20 01:00:49.229131+00	2026-04-20 01:00:57.287272+00
fb70fe20-7d17-4174-8a5d-ea78711d21d1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "http_done", "source": "http_factory_test", "request_id": "REQ-009", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 00:56:14.331122+00	\N	194c6236-fcb4-4cf9-af63-a25ecf8b7903	2026-04-20 00:56:07.967482+00	2026-04-20 00:56:14.331675+00
87d709db-d232-409f-8f2d-528d00c96da7	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "jira_done", "source": "jira_factory_test", "request_id": "REQ-007", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 00:52:25.691336+00	\N	a715b8a4-248c-4a3d-8106-f9b203b87673	2026-04-20 00:52:18.327989+00	2026-04-20 00:52:25.69193+00
bf7604fd-1c52-4317-b989-2feae15310a1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "done", "source": "slack_factory_test", "request_id": "REQ-006", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 00:40:49.830057+00	\N	b0017eed-c027-4518-a053-54ca30ffc139	2026-04-20 00:40:39.625125+00	2026-04-20 00:40:49.830562+00
f1aef142-8410-41c1-bef3-50f834ee35d4	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "email_done", "source": "email_factory_test", "request_id": "REQ-008", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 00:54:39.475708+00	\N	496aa307-aa9a-4f54-8afd-9127f145c3c4	2026-04-20 00:54:32.569531+00	2026-04-20 00:54:39.476307+00
fb70fe20-7d17-4174-8a5d-ea78711d21d1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "http_done", "source": "metrics_test", "request_id": "REQ-010", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 00:57:27.945633+00	\N	5efa6a4f-8893-4597-bc53-fc193e33850a	2026-04-20 00:57:20.592235+00	2026-04-20 00:57:27.94596+00
fb70fe20-7d17-4174-8a5d-ea78711d21d1	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "http_done", "source": "observability_hardening_test", "request_id": "REQ-014", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 01:11:32.26187+00	\N	162ed4c9-61a1-459e-b669-1fb00111958f	2026-04-20 01:11:24.84863+00	2026-04-20 01:11:32.262712+00
fbd73725-14db-476e-8379-e4cb7716cb01	COMPLETED	7d19872d-041d-4b7b-b1a1-b50be7defe89	{"result": "recovered_after_failure", "source": "failure_retry_test", "request_id": "REQ-013", "requested_by": "admin@example.com"}	\N	Workflow completed	2026-04-20 01:07:08.934593+00	\N	f1dedf76-a662-4ae1-b33c-842287245da3	2026-04-20 01:07:08.347331+00	2026-04-20 01:07:08.935887+00
\.


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: approval_requests approval_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: step_runs step_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.step_runs
    ADD CONSTRAINT step_runs_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: workflow_definitions workflow_definitions_pkey; Type: CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.workflow_definitions
    ADD CONSTRAINT workflow_definitions_pkey PRIMARY KEY (id);


--
-- Name: workflow_runs workflow_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.workflow_runs
    ADD CONSTRAINT workflow_runs_pkey PRIMARY KEY (id);


--
-- Name: ix_approval_requests_expires_at; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_approval_requests_expires_at ON public.approval_requests USING btree (expires_at);


--
-- Name: ix_approval_requests_run_id; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_approval_requests_run_id ON public.approval_requests USING btree (run_id);


--
-- Name: ix_approval_requests_status; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_approval_requests_status ON public.approval_requests USING btree (status);


--
-- Name: ix_approval_requests_step_run_id; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_approval_requests_step_run_id ON public.approval_requests USING btree (step_run_id);


--
-- Name: ix_audit_logs_action; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_audit_logs_action ON public.audit_logs USING btree (action);


--
-- Name: ix_audit_logs_actor_id; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_audit_logs_actor_id ON public.audit_logs USING btree (actor_id);


--
-- Name: ix_audit_logs_entity_id; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_audit_logs_entity_id ON public.audit_logs USING btree (entity_id);


--
-- Name: ix_audit_logs_entity_type; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_audit_logs_entity_type ON public.audit_logs USING btree (entity_type);


--
-- Name: ix_audit_logs_run_id; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_audit_logs_run_id ON public.audit_logs USING btree (run_id);


--
-- Name: ix_step_runs_run_id; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_step_runs_run_id ON public.step_runs USING btree (run_id);


--
-- Name: ix_step_runs_status; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_step_runs_status ON public.step_runs USING btree (status);


--
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: ewa
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


--
-- Name: ix_workflow_definitions_created_by; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_workflow_definitions_created_by ON public.workflow_definitions USING btree (created_by);


--
-- Name: ix_workflow_definitions_slug; Type: INDEX; Schema: public; Owner: ewa
--

CREATE UNIQUE INDEX ix_workflow_definitions_slug ON public.workflow_definitions USING btree (slug);


--
-- Name: ix_workflow_runs_definition_id; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_workflow_runs_definition_id ON public.workflow_runs USING btree (definition_id);


--
-- Name: ix_workflow_runs_status; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_workflow_runs_status ON public.workflow_runs USING btree (status);


--
-- Name: ix_workflow_runs_triggered_by; Type: INDEX; Schema: public; Owner: ewa
--

CREATE INDEX ix_workflow_runs_triggered_by ON public.workflow_runs USING btree (triggered_by);


--
-- Name: approval_requests approval_requests_assigned_to_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_assigned_to_user_id_fkey FOREIGN KEY (assigned_to_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: approval_requests approval_requests_decided_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_decided_by_fkey FOREIGN KEY (decided_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: approval_requests approval_requests_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.workflow_runs(id) ON DELETE CASCADE;


--
-- Name: approval_requests approval_requests_step_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.approval_requests
    ADD CONSTRAINT approval_requests_step_run_id_fkey FOREIGN KEY (step_run_id) REFERENCES public.step_runs(id) ON DELETE CASCADE;


--
-- Name: audit_logs audit_logs_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: step_runs step_runs_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.step_runs
    ADD CONSTRAINT step_runs_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.workflow_runs(id) ON DELETE CASCADE;


--
-- Name: workflow_definitions workflow_definitions_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.workflow_definitions
    ADD CONSTRAINT workflow_definitions_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: workflow_runs workflow_runs_definition_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.workflow_runs
    ADD CONSTRAINT workflow_runs_definition_id_fkey FOREIGN KEY (definition_id) REFERENCES public.workflow_definitions(id) ON DELETE RESTRICT;


--
-- Name: workflow_runs workflow_runs_triggered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: ewa
--

ALTER TABLE ONLY public.workflow_runs
    ADD CONSTRAINT workflow_runs_triggered_by_fkey FOREIGN KEY (triggered_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict Em31hP7DNCigOCkORjGKi9MMf8cXdisEq3V4n90IMzkEfrXkC0MNfFWIgyCy8ad

