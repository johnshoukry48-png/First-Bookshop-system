-- =====================================================================
-- First-Bookshop-System — live schema snapshot
-- Supabase project piazsgeafoltwcialifs, generated from pg_catalog
-- on 2026-12-15. Structure only, no data.
--
-- Contents: 16 tables, 13 sequences, 54 constraints (PK/FK/CHECK),
-- 9 indexes, RLS enabled on all 16 tables, 44 policies, 9 SQL functions,
-- 17 triggers, table grants for anon/authenticated/service_role.
--
-- Run this against an EMPTY project to rebuild the structure. It is not
-- idempotent: every object is created unconditionally.
-- =====================================================================

CREATE TABLECREATE TABLE public.adjustments (
  id bigint NOT NULL,
  kind text NOT NULL,
  customer_id bigint,
  publisher_id bigint,
  direction text NOT NULL,
  amount numeric(14,2) NOT NULL DEFAULT 0,
  adj_date date NOT NULL DEFAULT CURRENT_DATE,
  term text NOT NULL DEFAULT 'الاول'::text,
  note text DEFAULT ''::text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE public.app_settings (
  key text NOT NULL,
  value text NOT NULL
);
CREATE TABLE public.audit_log (
  id bigint NOT NULL,
  at timestamp with time zone NOT NULL DEFAULT now(),
  user_id uuid DEFAULT auth.uid(),
  table_name text,
  action text,
  row_id text,
  old_data jsonb,
  new_data jsonb
);
CREATE TABLE public.customer_returns (
  id bigint NOT NULL,
  customer_id bigint NOT NULL,
  term text NOT NULL DEFAULT 'الاول'::text,
  amount numeric(14,2) NOT NULL DEFAULT 0,
  return_date date NOT NULL DEFAULT CURRENT_DATE,
  note text DEFAULT ''::text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE public.customers (
  id bigint NOT NULL,
  name text NOT NULL,
  type text NOT NULL DEFAULT 'اجل'::text,
  credit_limit numeric(14,2),
  show_in_balances boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE public.expenses (
  id bigint NOT NULL,
  category text NOT NULL DEFAULT 'أخرى'::text,
  amount numeric(14,2) NOT NULL DEFAULT 0,
  description text DEFAULT ''::text,
  expense_date date NOT NULL DEFAULT CURRENT_DATE,
  period text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  pay_method text NOT NULL DEFAULT 'نقدى'::text
);
CREATE TABLE public.installments (
  id bigint NOT NULL,
  customer_id bigint NOT NULL,
  seq integer NOT NULL DEFAULT 1,
  due_date date NOT NULL,
  amount numeric(14,2) NOT NULL DEFAULT 0,
  note text DEFAULT ''::text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  paid_amount numeric(14,2) NOT NULL DEFAULT 0,
  paid_to_treasury boolean NOT NULL DEFAULT false
);
CREATE TABLE public.pending_items (
  id bigint NOT NULL,
  month text NOT NULL,
  label text NOT NULL,
  kind text NOT NULL DEFAULT 'أخرى'::text,
  amount numeric(14,2) NOT NULL DEFAULT 0,
  carry boolean NOT NULL DEFAULT true,
  settled boolean NOT NULL DEFAULT false,
  settled_month text,
  sale_id bigint
);
CREATE TABLE public.profiles (
  id uuid NOT NULL,
  email text,
  full_name text DEFAULT ''::text,
  role text NOT NULL DEFAULT 'staff'::text,
  active boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE public.pub_schedule (
  id bigint NOT NULL,
  publisher_id bigint NOT NULL,
  due_date date NOT NULL,
  amount numeric(14,2) NOT NULL DEFAULT 0,
  note text DEFAULT ''::text,
  paid boolean NOT NULL DEFAULT false,
  paid_date date,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE public.publisher_returns (
  id bigint NOT NULL,
  publisher_id bigint NOT NULL,
  term text NOT NULL DEFAULT 'الاول'::text,
  amount numeric(14,2) NOT NULL DEFAULT 0,
  return_date date NOT NULL DEFAULT CURRENT_DATE,
  note text DEFAULT ''::text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE public.publishers (
  id bigint NOT NULL,
  name text NOT NULL,
  show_in_balances boolean NOT NULL DEFAULT true,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE public.purchases (
  id bigint NOT NULL,
  publisher_id bigint NOT NULL,
  cash_purchases numeric(14,2) NOT NULL DEFAULT 0,
  credit_purchases numeric(14,2) NOT NULL DEFAULT 0,
  payments numeric(14,2) NOT NULL DEFAULT 0,
  purchase_date date NOT NULL DEFAULT CURRENT_DATE,
  term text NOT NULL DEFAULT 'الاول'::text,
  period text,
  source text DEFAULT 'app'::text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  pay_method text DEFAULT ''::text
);
CREATE TABLE public.push_subscriptions (
  id bigint NOT NULL,
  user_id uuid NOT NULL,
  endpoint text NOT NULL,
  p256dh text NOT NULL,
  auth text NOT NULL,
  ua text DEFAULT ''::text,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);
CREATE TABLE public.sales (
  id bigint NOT NULL,
  invoice_no text NOT NULL DEFAULT ''::text,
  customer_id bigint NOT NULL,
  invoice_value numeric(14,2) NOT NULL DEFAULT 0,
  commission numeric(14,2) NOT NULL DEFAULT 0,
  credit numeric(14,2) NOT NULL DEFAULT 0,
  payments numeric(14,2) NOT NULL DEFAULT 0,
  sale_date date NOT NULL DEFAULT CURRENT_DATE,
  term text NOT NULL DEFAULT 'الاول'::text,
  period text,
  source text DEFAULT 'app'::text,
  created_by uuid DEFAULT auth.uid(),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  pay_method text DEFAULT ''::text,
  inv_type text NOT NULL DEFAULT 'اجل'::text,
  is_pending boolean NOT NULL DEFAULT false,
  note text
);
CREATE TABLE public.treasury_months (
  month text NOT NULL,
  opening_override numeric(14,2),
  cash_box numeric(14,2) NOT NULL DEFAULT 0,
  drawer numeric(14,2) NOT NULL DEFAULT 0,
  post numeric(14,2) NOT NULL DEFAULT 0,
  bank numeric(14,2) NOT NULL DEFAULT 0
);
CREATE SEQUENCE public.adjustments_id_seq;
CREATE SEQUENCE public.audit_log_id_seq;
CREATE SEQUENCE public.customer_returns_id_seq;
CREATE SEQUENCE public.customers_id_seq;
CREATE SEQUENCE public.expenses_id_seq;
CREATE SEQUENCE public.installments_id_seq;
CREATE SEQUENCE public.pending_items_id_seq;
CREATE SEQUENCE public.pub_schedule_id_seq;
CREATE SEQUENCE public.publisher_returns_id_seq;
CREATE SEQUENCE public.publishers_id_seq;
CREATE SEQUENCE public.purchases_id_seq;
CREATE SEQUENCE public.push_subscriptions_id_seq;
CREATE SEQUENCE public.sales_id_seq;
ALTER TABLE public.adjustments ADD CONSTRAINT adjustments_check CHECK ((((kind = 'c'::text) AND (customer_id IS NOT NULL) AND (publisher_id IS NULL)) OR ((kind = 'p'::text) AND (publisher_id IS NOT NULL) AND (customer_id IS NULL))));
ALTER TABLE public.adjustments ADD CONSTRAINT adjustments_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
ALTER TABLE public.adjustments ADD CONSTRAINT adjustments_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id);
ALTER TABLE public.adjustments ADD CONSTRAINT adjustments_direction_check CHECK ((direction = ANY (ARRAY['paid'::text, 'drawn'::text])));
ALTER TABLE public.adjustments ADD CONSTRAINT adjustments_kind_check CHECK ((kind = ANY (ARRAY['c'::text, 'p'::text])));
ALTER TABLE public.adjustments ADD CONSTRAINT adjustments_pkey PRIMARY KEY (id);
ALTER TABLE public.adjustments ADD CONSTRAINT adjustments_publisher_id_fkey FOREIGN KEY (publisher_id) REFERENCES publishers(id);
ALTER TABLE public.adjustments ADD CONSTRAINT adjustments_term_check CHECK ((term = ANY (ARRAY['الاول'::text, 'الثانى'::text])));
ALTER TABLE public.app_settings ADD CONSTRAINT app_settings_pkey PRIMARY KEY (key);
ALTER TABLE public.audit_log ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id);
ALTER TABLE public.customer_returns ADD CONSTRAINT customer_returns_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
ALTER TABLE public.customer_returns ADD CONSTRAINT customer_returns_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id);
ALTER TABLE public.customer_returns ADD CONSTRAINT customer_returns_pkey PRIMARY KEY (id);
ALTER TABLE public.customer_returns ADD CONSTRAINT customer_returns_term_check CHECK ((term = ANY (ARRAY['الاول'::text, 'الثانى'::text])));
ALTER TABLE public.customers ADD CONSTRAINT customers_name_key UNIQUE (name);
ALTER TABLE public.customers ADD CONSTRAINT customers_pkey PRIMARY KEY (id);
ALTER TABLE public.customers ADD CONSTRAINT customers_type_check CHECK ((type = ANY (ARRAY['اجل'::text, 'نقدى'::text])));
ALTER TABLE public.expenses ADD CONSTRAINT expenses_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
ALTER TABLE public.expenses ADD CONSTRAINT expenses_pay_method_check CHECK ((pay_method = ANY (ARRAY['نقدى'::text, 'بنك'::text, 'بريد'::text])));
ALTER TABLE public.expenses ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);
ALTER TABLE public.installments ADD CONSTRAINT installments_amount_check CHECK ((amount >= (0)::numeric));
ALTER TABLE public.installments ADD CONSTRAINT installments_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE;
ALTER TABLE public.installments ADD CONSTRAINT installments_pkey PRIMARY KEY (id);
ALTER TABLE public.pending_items ADD CONSTRAINT pending_items_month_fkey FOREIGN KEY (month) REFERENCES treasury_months(month) ON DELETE CASCADE;
ALTER TABLE public.pending_items ADD CONSTRAINT pending_items_pkey PRIMARY KEY (id);
ALTER TABLE public.pending_items ADD CONSTRAINT pending_items_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE;
ALTER TABLE public.profiles ADD CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.profiles ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);
ALTER TABLE public.profiles ADD CONSTRAINT profiles_role_check CHECK ((role = ANY (ARRAY['admin'::text, 'staff'::text, 'viewer'::text])));
ALTER TABLE public.pub_schedule ADD CONSTRAINT pub_schedule_amount_check CHECK ((amount >= (0)::numeric));
ALTER TABLE public.pub_schedule ADD CONSTRAINT pub_schedule_pkey PRIMARY KEY (id);
ALTER TABLE public.pub_schedule ADD CONSTRAINT pub_schedule_publisher_id_fkey FOREIGN KEY (publisher_id) REFERENCES publishers(id) ON DELETE CASCADE;
ALTER TABLE public.publisher_returns ADD CONSTRAINT publisher_returns_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
ALTER TABLE public.publisher_returns ADD CONSTRAINT publisher_returns_pkey PRIMARY KEY (id);
ALTER TABLE public.publisher_returns ADD CONSTRAINT publisher_returns_publisher_id_fkey FOREIGN KEY (publisher_id) REFERENCES publishers(id);
ALTER TABLE public.publisher_returns ADD CONSTRAINT publisher_returns_term_check CHECK ((term = ANY (ARRAY['الاول'::text, 'الثانى'::text])));
ALTER TABLE public.publishers ADD CONSTRAINT publishers_name_key UNIQUE (name);
ALTER TABLE public.publishers ADD CONSTRAINT publishers_pkey PRIMARY KEY (id);
ALTER TABLE public.purchases ADD CONSTRAINT purchases_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
ALTER TABLE public.purchases ADD CONSTRAINT purchases_pay_method_check CHECK ((pay_method = ANY (ARRAY[''::text, 'نقدى'::text, 'بنك'::text, 'بريد'::text])));
ALTER TABLE public.purchases ADD CONSTRAINT purchases_pkey PRIMARY KEY (id);
ALTER TABLE public.purchases ADD CONSTRAINT purchases_publisher_id_fkey FOREIGN KEY (publisher_id) REFERENCES publishers(id);
ALTER TABLE public.purchases ADD CONSTRAINT purchases_term_check CHECK ((term = ANY (ARRAY['الاول'::text, 'الثانى'::text])));
ALTER TABLE public.push_subscriptions ADD CONSTRAINT push_subscriptions_endpoint_key UNIQUE (endpoint);
ALTER TABLE public.push_subscriptions ADD CONSTRAINT push_subscriptions_pkey PRIMARY KEY (id);
ALTER TABLE public.push_subscriptions ADD CONSTRAINT push_subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
ALTER TABLE public.sales ADD CONSTRAINT sales_created_by_fkey FOREIGN KEY (created_by) REFERENCES auth.users(id);
ALTER TABLE public.sales ADD CONSTRAINT sales_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id);
ALTER TABLE public.sales ADD CONSTRAINT sales_inv_type_check CHECK ((inv_type = ANY (ARRAY['اجل'::text, 'نقدى'::text])));
ALTER TABLE public.sales ADD CONSTRAINT sales_pay_method_check CHECK ((pay_method = ANY (ARRAY[''::text, 'نقدى'::text, 'بنك'::text, 'بريد'::text])));
ALTER TABLE public.sales ADD CONSTRAINT sales_pkey PRIMARY KEY (id);
ALTER TABLE public.sales ADD CONSTRAINT sales_term_check CHECK ((term = ANY (ARRAY['الاول'::text, 'الثانى'::text])));
ALTER TABLE public.treasury_months ADD CONSTRAINT treasury_months_month_check CHECK ((month ~ '^\d{4}-\d{2}$'::text));
ALTER TABLE public.treasury_months ADD CONSTRAINT treasury_months_pkey PRIMARY KEY (month);
CREATE INDEX idx_adj_cust ON public.adjustments USING btree (customer_id);
CREATE INDEX idx_adj_pub ON public.adjustments USING btree (publisher_id);
CREATE INDEX idx_exp_period ON public.expenses USING btree (period);
CREATE INDEX idx_inst_cust ON public.installments USING btree (customer_id);
CREATE INDEX idx_pubsch_due ON public.pub_schedule USING btree (due_date) WHERE (NOT paid);
CREATE INDEX idx_purch_period ON public.purchases USING btree (period);
CREATE INDEX idx_purch_pub ON public.purchases USING btree (publisher_id);
CREATE INDEX idx_sales_cust ON public.sales USING btree (customer_id);
CREATE INDEX idx_sales_period ON public.sales USING btree (period);
ALTER TABLE public.adjustments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customer_returns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.installments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pending_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pub_schedule ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.publisher_returns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.publishers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.push_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.treasury_months ENABLE ROW LEVEL SECURITY;
CREATE POLICY p_adjustments_all ON public.adjustments AS PERMISSIVE FOR ALL TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_adjustments_view ON public.adjustments AS PERMISSIVE FOR SELECT TO public USING (can_read_all());
CREATE POLICY p_audit_sel ON public.audit_log AS PERMISSIVE FOR SELECT TO public USING (can_read_all());
CREATE POLICY p_customer_returns_del ON public.customer_returns AS PERMISSIVE FOR DELETE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval)))));
CREATE POLICY p_customer_returns_ins ON public.customer_returns AS PERMISSIVE FOR INSERT TO public WITH CHECK ((is_admin() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_customer_returns_sel ON public.customer_returns AS PERMISSIVE FOR SELECT TO public USING ((can_read_all() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_customer_returns_upd ON public.customer_returns AS PERMISSIVE FOR UPDATE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval))))) WITH CHECK ((is_admin() OR (created_by = auth.uid())));
CREATE POLICY p_customers_del ON public.customers AS PERMISSIVE FOR DELETE TO public USING (is_admin());
CREATE POLICY p_customers_ins ON public.customers AS PERMISSIVE FOR INSERT TO public WITH CHECK (is_writer());
CREATE POLICY p_customers_sel ON public.customers AS PERMISSIVE FOR SELECT TO public USING (is_active_user());
CREATE POLICY p_customers_upd ON public.customers AS PERMISSIVE FOR UPDATE TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_expenses_del ON public.expenses AS PERMISSIVE FOR DELETE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval)))));
CREATE POLICY p_expenses_ins ON public.expenses AS PERMISSIVE FOR INSERT TO public WITH CHECK ((is_admin() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_expenses_sel ON public.expenses AS PERMISSIVE FOR SELECT TO public USING ((can_read_all() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_expenses_upd ON public.expenses AS PERMISSIVE FOR UPDATE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval))))) WITH CHECK ((is_admin() OR (created_by = auth.uid())));
CREATE POLICY p_inst_all ON public.installments AS PERMISSIVE FOR ALL TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_inst_view ON public.installments AS PERMISSIVE FOR SELECT TO public USING (can_read_all());
CREATE POLICY p_pending_items_all ON public.pending_items AS PERMISSIVE FOR ALL TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_pending_items_ins ON public.pending_items AS PERMISSIVE FOR INSERT TO public WITH CHECK (is_writer());
CREATE POLICY p_pending_items_view ON public.pending_items AS PERMISSIVE FOR SELECT TO public USING (can_read_all());
CREATE POLICY p_prof_sel ON public.profiles AS PERMISSIVE FOR SELECT TO public USING (((id = auth.uid()) OR is_admin()));
CREATE POLICY p_prof_upd ON public.profiles AS PERMISSIVE FOR UPDATE TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_publisher_returns_del ON public.publisher_returns AS PERMISSIVE FOR DELETE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval)))));
CREATE POLICY p_publisher_returns_ins ON public.publisher_returns AS PERMISSIVE FOR INSERT TO public WITH CHECK ((is_admin() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_publisher_returns_sel ON public.publisher_returns AS PERMISSIVE FOR SELECT TO public USING ((can_read_all() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_publisher_returns_upd ON public.publisher_returns AS PERMISSIVE FOR UPDATE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval))))) WITH CHECK ((is_admin() OR (created_by = auth.uid())));
CREATE POLICY p_publishers_del ON public.publishers AS PERMISSIVE FOR DELETE TO public USING (is_admin());
CREATE POLICY p_publishers_ins ON public.publishers AS PERMISSIVE FOR INSERT TO public WITH CHECK (is_writer());
CREATE POLICY p_publishers_sel ON public.publishers AS PERMISSIVE FOR SELECT TO public USING (is_active_user());
CREATE POLICY p_publishers_upd ON public.publishers AS PERMISSIVE FOR UPDATE TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_pubsch_all ON public.pub_schedule AS PERMISSIVE FOR ALL TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_purchases_del ON public.purchases AS PERMISSIVE FOR DELETE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval)))));
CREATE POLICY p_purchases_ins ON public.purchases AS PERMISSIVE FOR INSERT TO public WITH CHECK ((is_admin() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_purchases_sel ON public.purchases AS PERMISSIVE FOR SELECT TO public USING ((can_read_all() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_purchases_upd ON public.purchases AS PERMISSIVE FOR UPDATE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval))))) WITH CHECK ((is_admin() OR (created_by = auth.uid())));
CREATE POLICY p_push_own ON public.push_subscriptions AS PERMISSIVE FOR ALL TO public USING ((user_id = auth.uid())) WITH CHECK ((user_id = auth.uid()));
CREATE POLICY p_sales_del ON public.sales AS PERMISSIVE FOR DELETE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval)))));
CREATE POLICY p_sales_ins ON public.sales AS PERMISSIVE FOR INSERT TO public WITH CHECK ((is_admin() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_sales_sel ON public.sales AS PERMISSIVE FOR SELECT TO public USING ((can_read_all() OR (is_writer() AND (created_by = auth.uid()))));
CREATE POLICY p_sales_upd ON public.sales AS PERMISSIVE FOR UPDATE TO public USING ((is_admin() OR (is_writer() AND (created_by = auth.uid()) AND (created_at > (now() - '24:00:00'::interval))))) WITH CHECK ((is_admin() OR (created_by = auth.uid())));
CREATE POLICY p_set_mod ON public.app_settings AS PERMISSIVE FOR ALL TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_set_sel ON public.app_settings AS PERMISSIVE FOR SELECT TO public USING (is_active_user());
CREATE POLICY p_treasury_months_all ON public.treasury_months AS PERMISSIVE FOR ALL TO public USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY p_treasury_months_view ON public.treasury_months AS PERMISSIVE FOR SELECT TO public USING (can_read_all());
CREATE OR REPLACE FUNCTION public.can_read_all()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select role in ('admin','viewer') and active from public.profiles where id = auth.uid()), false);
$function$

CREATE OR REPLACE FUNCTION public.fill_invoice_no()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if coalesce(new.invoice_no, '') = '' and coalesce(new.invoice_value, 0) <> 0 then
    perform pg_advisory_xact_lock(7301);
    new.invoice_no := public.next_invoice_no()::text;
  end if;
  return new;
end $function$

CREATE OR REPLACE FUNCTION public.fill_period()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if tg_table_name = 'sales' and new.period is null then new.period := to_char(new.sale_date,'YYYY-MM'); end if;
  if tg_table_name = 'purchases' and new.period is null then new.period := to_char(new.purchase_date,'YYYY-MM'); end if;
  if tg_table_name = 'expenses' and new.period is null then new.period := to_char(new.expense_date,'YYYY-MM'); end if;
  return new;
end $function$

CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into public.profiles (id, email, full_name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'full_name', ''))
  on conflict (id) do nothing;
  return new;
end $function$

CREATE OR REPLACE FUNCTION public.is_active_user()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select active from public.profiles where id = auth.uid()), false);
$function$

CREATE OR REPLACE FUNCTION public.is_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select role = 'admin' and active from public.profiles where id = auth.uid()), false);
$function$

CREATE OR REPLACE FUNCTION public.is_writer()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select role in ('admin','staff') and active from public.profiles where id = auth.uid()), false);
$function$

CREATE OR REPLACE FUNCTION public.log_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into public.audit_log(table_name, action, row_id, old_data, new_data)
  values (tg_table_name, tg_op,
          coalesce((case when tg_op='DELETE' then to_jsonb(old) else to_jsonb(new) end)->>'id',''),
          case when tg_op in ('UPDATE','DELETE') then to_jsonb(old) end,
          case when tg_op in ('INSERT','UPDATE') then to_jsonb(new) end);
  return coalesce(new, old);
end $function$

CREATE OR REPLACE FUNCTION public.next_invoice_no()
 RETURNS bigint
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(max(invoice_no::bigint), 0) + 1 from public.sales where invoice_no ~ '^\d{1,9}$';
$function$

CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.sales FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.purchases FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.customer_returns FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.publisher_returns FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.customers FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.publishers FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.treasury_months FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.pending_items FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.adjustments FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.app_settings FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.installments FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_audit AFTER INSERT OR DELETE OR UPDATE ON public.pub_schedule FOR EACH ROW EXECUTE FUNCTION log_change();
CREATE TRIGGER trg_invoice_no BEFORE INSERT ON public.sales FOR EACH ROW EXECUTE FUNCTION fill_invoice_no();
CREATE TRIGGER trg_period BEFORE INSERT OR UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION fill_period();
CREATE TRIGGER trg_period BEFORE INSERT OR UPDATE ON public.purchases FOR EACH ROW EXECUTE FUNCTION fill_period();
CREATE TRIGGER trg_period BEFORE INSERT OR UPDATE ON public.sales FOR EACH ROW EXECUTE FUNCTION fill_period();
GRANT DELETE, INSERT, SELECT, UPDATE ON public.adjustments TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.adjustments TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.adjustments TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.app_settings TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.app_settings TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.app_settings TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.audit_log TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.audit_log TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.audit_log TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.customer_returns TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.customer_returns TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.customer_returns TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.customers TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.customers TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.customers TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.expenses TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.expenses TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.expenses TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.installments TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.installments TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.installments TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.pending_items TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.pending_items TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.pending_items TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.profiles TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.profiles TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.profiles TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.pub_schedule TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.pub_schedule TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.pub_schedule TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.publisher_returns TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.publisher_returns TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.publisher_returns TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.publishers TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.publishers TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.publishers TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.purchases TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.purchases TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.purchases TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.push_subscriptions TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.push_subscriptions TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.push_subscriptions TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.sales TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.sales TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.sales TO service_role;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.treasury_months TO anon;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.treasury_months TO authenticated;
GRANT DELETE, INSERT, SELECT, UPDATE ON public.treasury_months TO service_role;
