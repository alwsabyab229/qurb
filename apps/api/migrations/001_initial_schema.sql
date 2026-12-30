-- Applied by the Qurb migration runner; keep this migration immutable after release.
-- Qurb initial PostgreSQL schema. Amounts are integer YER, never floating point.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE user_role AS ENUM ('customer','merchant','driver','admin');
CREATE TYPE record_status AS ENUM ('active','inactive','suspended');
CREATE TYPE order_status AS ENUM ('pending_payment','paid','store_accepted','preparing','ready_for_pickup','picked_up','on_the_way','delivered','store_rejected','cancelled','delivery_failed','refund_pending','refunded');
CREATE TYPE payment_status AS ENUM ('created','pending','paid','failed','refund_pending','refunded','manual_review');
CREATE TYPE payment_method AS ENUM ('jeeb','jawali','other_wallet');

CREATE TABLE delivery_zones (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name varchar(120) NOT NULL,
 city varchar(100) NOT NULL DEFAULT 'إب', boundary_geojson jsonb,
 is_active boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE users (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), phone_e164 varchar(20) NOT NULL UNIQUE,
 full_name varchar(120), role user_role NOT NULL DEFAULT 'customer',
 status record_status NOT NULL DEFAULT 'active', created_at timestamptz NOT NULL DEFAULT now(),
 updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE addresses (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL REFERENCES users(id),
 label varchar(60), address_text text NOT NULL, landmark text,
 latitude numeric(10,7) NOT NULL, longitude numeric(10,7) NOT NULL,
 zone_id uuid REFERENCES delivery_zones(id), is_default boolean NOT NULL DEFAULT false,
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_addresses_user ON addresses(user_id);
CREATE TABLE stores (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), owner_user_id uuid NOT NULL REFERENCES users(id),
 name varchar(160) NOT NULL, description text, status record_status NOT NULL DEFAULT 'inactive',
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_stores_owner ON stores(owner_user_id);
CREATE TABLE store_branches (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), store_id uuid NOT NULL REFERENCES stores(id),
 name varchar(160) NOT NULL, address_text text NOT NULL, latitude numeric(10,7) NOT NULL,
 longitude numeric(10,7) NOT NULL, zone_id uuid NOT NULL REFERENCES delivery_zones(id),
 is_open boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_branches_zone_open ON store_branches(zone_id,is_open);
CREATE TABLE categories (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), parent_id uuid REFERENCES categories(id),
 name_ar varchar(100) NOT NULL, sort_order integer NOT NULL DEFAULT 0,
 is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE products (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), branch_id uuid NOT NULL REFERENCES store_branches(id),
 category_id uuid REFERENCES categories(id), name_ar varchar(180) NOT NULL,
 description_ar text, price_yer bigint NOT NULL CHECK(price_yer >= 0), image_key text,
 is_available boolean NOT NULL DEFAULT true, created_at timestamptz NOT NULL DEFAULT now(),
 updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_products_branch_available ON products(branch_id,is_available);
CREATE TABLE product_options (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), product_id uuid NOT NULL REFERENCES products(id) ON DELETE CASCADE,
 name_ar varchar(120) NOT NULL, price_delta_yer bigint NOT NULL DEFAULT 0,
 is_required boolean NOT NULL DEFAULT false, is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE carts (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), customer_id uuid NOT NULL UNIQUE REFERENCES users(id),
 branch_id uuid REFERENCES store_branches(id), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE cart_items (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), cart_id uuid NOT NULL REFERENCES carts(id) ON DELETE CASCADE,
 product_id uuid NOT NULL REFERENCES products(id), quantity integer NOT NULL CHECK(quantity BETWEEN 1 AND 99),
 selected_options jsonb NOT NULL DEFAULT '[]'::jsonb, created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(cart_id,product_id)
);
CREATE TABLE drivers (
 user_id uuid PRIMARY KEY REFERENCES users(id), is_online boolean NOT NULL DEFAULT false,
 current_zone_id uuid REFERENCES delivery_zones(id), vehicle_type varchar(40),
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE driver_locations (
 id bigserial PRIMARY KEY, driver_id uuid NOT NULL REFERENCES drivers(user_id),
 latitude numeric(10,7) NOT NULL, longitude numeric(10,7) NOT NULL,
 recorded_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_driver_locations_latest ON driver_locations(driver_id,recorded_at DESC);
CREATE TABLE delivery_fees (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), zone_id uuid NOT NULL REFERENCES delivery_zones(id),
 base_fee_yer bigint NOT NULL CHECK(base_fee_yer >= 0), is_active boolean NOT NULL DEFAULT true,
 valid_from timestamptz NOT NULL DEFAULT now(), valid_until timestamptz
);
CREATE INDEX idx_delivery_fees_zone_active ON delivery_fees(zone_id,is_active);
CREATE TABLE coupons (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code varchar(40) NOT NULL UNIQUE,
 discount_type varchar(20) NOT NULL CHECK(discount_type IN ('fixed','percent')),
 discount_value bigint NOT NULL CHECK(discount_value > 0), max_discount_yer bigint,
 starts_at timestamptz, ends_at timestamptz, usage_limit integer,
 used_count integer NOT NULL DEFAULT 0, is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE orders (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), order_number bigserial UNIQUE,
 customer_id uuid NOT NULL REFERENCES users(id), branch_id uuid NOT NULL REFERENCES store_branches(id),
 address_id uuid NOT NULL REFERENCES addresses(id), zone_id uuid NOT NULL REFERENCES delivery_zones(id),
 driver_id uuid REFERENCES drivers(user_id), status order_status NOT NULL DEFAULT 'pending_payment',
 subtotal_yer bigint NOT NULL CHECK(subtotal_yer >= 0),
 delivery_fee_yer bigint NOT NULL CHECK(delivery_fee_yer >= 0),
 discount_yer bigint NOT NULL DEFAULT 0 CHECK(discount_yer >= 0),
 total_yer bigint NOT NULL CHECK(total_yer >= 0), customer_note text,
 idempotency_key varchar(100) NOT NULL, created_at timestamptz NOT NULL DEFAULT now(),
 updated_at timestamptz NOT NULL DEFAULT now(), UNIQUE(customer_id,idempotency_key)
);
CREATE INDEX idx_orders_customer_created ON orders(customer_id,created_at DESC);
CREATE INDEX idx_orders_branch_status ON orders(branch_id,status,created_at DESC);
CREATE INDEX idx_orders_driver_status ON orders(driver_id,status);
CREATE TABLE order_items (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
 product_id uuid REFERENCES products(id), product_name_snapshot varchar(180) NOT NULL,
 unit_price_yer bigint NOT NULL CHECK(unit_price_yer >= 0),
 quantity integer NOT NULL CHECK(quantity BETWEEN 1 AND 99),
 options_snapshot jsonb NOT NULL DEFAULT '[]'::jsonb,
 line_total_yer bigint NOT NULL CHECK(line_total_yer >= 0)
);
CREATE TABLE order_status_history (
 id bigserial PRIMARY KEY, order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
 from_status order_status, to_status order_status NOT NULL, changed_by uuid REFERENCES users(id),
 note text, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_order_history_order ON order_status_history(order_id,created_at);
CREATE TABLE payments (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), order_id uuid NOT NULL UNIQUE REFERENCES orders(id),
 method payment_method NOT NULL, status payment_status NOT NULL DEFAULT 'created',
 amount_yer bigint NOT NULL CHECK(amount_yer > 0), currency char(3) NOT NULL DEFAULT 'YER',
 provider_reference varchar(160) UNIQUE, idempotency_key varchar(100) NOT NULL UNIQUE,
 provider_payload jsonb, paid_at timestamptz, created_at timestamptz NOT NULL DEFAULT now(),
 updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_payments_status_created ON payments(status,created_at);
CREATE TABLE notifications (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL REFERENCES users(id),
 title varchar(160) NOT NULL, body text NOT NULL, data jsonb NOT NULL DEFAULT '{}'::jsonb,
 sent_at timestamptz, read_at timestamptz, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_notifications_user_created ON notifications(user_id,created_at DESC);
CREATE TABLE audit_logs (
 id bigserial PRIMARY KEY, actor_user_id uuid REFERENCES users(id), action varchar(100) NOT NULL,
 entity_type varchar(80) NOT NULL, entity_id varchar(100), metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
 ip_address inet, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_audit_entity ON audit_logs(entity_type,entity_id,created_at DESC);
CREATE INDEX idx_audit_actor ON audit_logs(actor_user_id,created_at DESC);
