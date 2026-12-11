CREATE TABLE public.user_roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role text NOT NULL CHECK (role = 'admin'),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, role)
);
GRANT SELECT ON public.user_roles TO authenticated;
GRANT ALL ON public.user_roles TO service_role;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
CREATE OR REPLACE FUNCTION public.has_role(_user_id uuid, _role text)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles
    WHERE user_id = _user_id AND role = _role
  );
$$;
REVOKE EXECUTE ON FUNCTION public.has_role(uuid, text) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.has_role(uuid, text) TO authenticated, service_role;
CREATE POLICY "Users can read their own store role"
  ON public.user_roles FOR SELECT TO authenticated
  USING ((select auth.uid()) = user_id);
CREATE OR REPLACE FUNCTION public.assign_store_admin_role()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF lower(coalesce(NEW.email, '')) = 'adarsh662007@gmail.com' THEN
    INSERT INTO public.user_roles (user_id, role)
    VALUES (NEW.id, 'admin')
    ON CONFLICT (user_id, role) DO NOTHING;
  END IF;
  RETURN NEW;
END;
$$;
CREATE TRIGGER assign_store_admin_on_signup
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.assign_store_admin_role();
INSERT INTO public.user_roles (user_id, role)
SELECT id, 'admin' FROM auth.users WHERE lower(coalesce(email, '')) = 'adarsh662007@gmail.com'
ON CONFLICT (user_id, role) DO NOTHING;

CREATE TABLE public.books (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text NOT NULL DEFAULT '',
  category text NOT NULL DEFAULT 'General',
  price_cents integer NOT NULL CHECK (price_cents >= 0),
  page_count integer NOT NULL DEFAULT 0 CHECK (page_count >= 0),
  cover_image_paths text[] NOT NULL DEFAULT ARRAY[]::text[],
  pdf_storage_path text,
  is_published boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.books TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.books TO authenticated;
GRANT ALL ON public.books TO service_role;
ALTER TABLE public.books ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Visitors can read published books"
  ON public.books FOR SELECT TO anon
  USING (is_published = true);
CREATE POLICY "Signed-in visitors can read published books and admins can read all books"
  ON public.books FOR SELECT TO authenticated
  USING (is_published = true OR (select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins can create books"
  ON public.books FOR INSERT TO authenticated
  WITH CHECK ((select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins can update books"
  ON public.books FOR UPDATE TO authenticated
  USING ((select public.has_role((select auth.uid()), 'admin')))
  WITH CHECK ((select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins can delete books"
  ON public.books FOR DELETE TO authenticated
  USING ((select public.has_role((select auth.uid()), 'admin')));
CREATE INDEX books_published_created_at_idx ON public.books (is_published, created_at DESC);

CREATE TABLE public.orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name text NOT NULL,
  customer_email text NOT NULL,
  total_cents integer NOT NULL CHECK (total_cents >= 0),
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'paid', 'failed')),
  razorpay_order_id text UNIQUE,
  razorpay_payment_id text UNIQUE,
  paid_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.orders TO authenticated;
GRANT ALL ON public.orders TO service_role;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins can read orders"
  ON public.orders FOR SELECT TO authenticated
  USING ((select public.has_role((select auth.uid()), 'admin')));
CREATE INDEX orders_created_at_idx ON public.orders (created_at DESC);

CREATE TABLE public.order_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
  book_id uuid REFERENCES public.books(id) ON DELETE SET NULL,
  book_title text NOT NULL,
  unit_price_cents integer NOT NULL CHECK (unit_price_cents >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.order_items TO authenticated;
GRANT ALL ON public.order_items TO service_role;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins can read order items"
  ON public.order_items FOR SELECT TO authenticated
  USING ((select public.has_role((select auth.uid()), 'admin')));
CREATE INDEX order_items_order_id_idx ON public.order_items (order_id);

CREATE POLICY "Anyone can view ebook covers"
  ON storage.objects FOR SELECT TO anon, authenticated
  USING (bucket_id = 'ebook-covers');
CREATE POLICY "Admins can upload ebook covers"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'ebook-covers' AND (select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins can update ebook covers"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'ebook-covers' AND (select public.has_role((select auth.uid()), 'admin')))
  WITH CHECK (bucket_id = 'ebook-covers' AND (select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins can delete ebook covers"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'ebook-covers' AND (select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins can upload private ebook PDFs"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'ebook-pdfs' AND (select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins can update private ebook PDFs"
  ON storage.objects FOR UPDATE TO authenticated
  USING (bucket_id = 'ebook-pdfs' AND (select public.has_role((select auth.uid()), 'admin')))
  WITH CHECK (bucket_id = 'ebook-pdfs' AND (select public.has_role((select auth.uid()), 'admin')));
CREATE POLICY "Admins can delete private ebook PDFs"
  ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'ebook-pdfs' AND (select public.has_role((select auth.uid()), 'admin')));
