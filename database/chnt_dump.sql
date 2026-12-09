--
-- PostgreSQL database dump
--

\restrict 9odWuekglMIaJN0KX8ilhoGdw68qzCVo9vFvjT26XITQGt4pxUAZiTmxcN6IEju

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.7

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.wishlist_items DROP CONSTRAINT IF EXISTS wishlist_items_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.wishlist_items DROP CONSTRAINT IF EXISTS wishlist_items_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.store_reviews DROP CONSTRAINT IF EXISTS store_reviews_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.store_reviews DROP CONSTRAINT IF EXISTS store_reviews_order_id_fkey;
ALTER TABLE IF EXISTS ONLY public.reviews DROP CONSTRAINT IF EXISTS reviews_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.reviews DROP CONSTRAINT IF EXISTS reviews_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_category_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_images DROP CONSTRAINT IF EXISTS product_images_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_order_id_fkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_item_reviews DROP CONSTRAINT IF EXISTS order_item_reviews_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_item_reviews DROP CONSTRAINT IF EXISTS order_item_reviews_order_item_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_details DROP CONSTRAINT IF EXISTS order_details_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_details DROP CONSTRAINT IF EXISTS order_details_order_id_fkey;
ALTER TABLE IF EXISTS ONLY public.messages DROP CONSTRAINT IF EXISTS messages_sender_id_fkey;
ALTER TABLE IF EXISTS ONLY public.messages DROP CONSTRAINT IF EXISTS messages_conversation_id_fkey;
ALTER TABLE IF EXISTS ONLY public.inventory_transactions DROP CONSTRAINT IF EXISTS inventory_transactions_staff_id_fkey;
ALTER TABLE IF EXISTS ONLY public.inventory_transactions DROP CONSTRAINT IF EXISTS inventory_transactions_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.curated_collection_products DROP CONSTRAINT IF EXISTS curated_collection_products_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.conversations DROP CONSTRAINT IF EXISTS conversations_staff_id_fkey;
ALTER TABLE IF EXISTS ONLY public.conversations DROP CONSTRAINT IF EXISTS conversations_customer_id_fkey;
ALTER TABLE IF EXISTS ONLY public.collection_products DROP CONSTRAINT IF EXISTS collection_products_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.collection_products DROP CONSTRAINT IF EXISTS collection_products_collection_id_fkey;
ALTER TABLE IF EXISTS ONLY public.carts DROP CONSTRAINT IF EXISTS carts_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS cart_items_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS cart_items_cart_id_fkey;
DROP INDEX IF EXISTS public.uq_orders_user_promo;
DROP INDEX IF EXISTS public.ix_newsletter_subscribers_email;
DROP INDEX IF EXISTS public.ix_curated_collection_products_collection_slug;
DROP INDEX IF EXISTS public.idx_reviews_product;
DROP INDEX IF EXISTS public.idx_products_name;
DROP INDEX IF EXISTS public.idx_products_category;
DROP INDEX IF EXISTS public.idx_orders_user;
DROP INDEX IF EXISTS public.idx_orders_status;
DROP INDEX IF EXISTS public.idx_order_details_order;
DROP INDEX IF EXISTS public.idx_messages_conversation;
DROP INDEX IF EXISTS public.idx_inventory_product;
ALTER TABLE IF EXISTS ONLY public.wishlist_items DROP CONSTRAINT IF EXISTS wishlist_items_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_email_key;
ALTER TABLE IF EXISTS ONLY public.store_reviews DROP CONSTRAINT IF EXISTS uq_store_review_order;
ALTER TABLE IF EXISTS ONLY public.order_item_reviews DROP CONSTRAINT IF EXISTS uq_review_order_item;
ALTER TABLE IF EXISTS ONLY public.curated_collection_products DROP CONSTRAINT IF EXISTS uq_collection_product;
ALTER TABLE IF EXISTS ONLY public.store_reviews DROP CONSTRAINT IF EXISTS store_reviews_pkey;
ALTER TABLE IF EXISTS ONLY public.reviews DROP CONSTRAINT IF EXISTS reviews_user_id_product_id_key;
ALTER TABLE IF EXISTS ONLY public.reviews DROP CONSTRAINT IF EXISTS reviews_pkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.product_images DROP CONSTRAINT IF EXISTS product_images_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_pkey;
ALTER TABLE IF EXISTS ONLY public.payments DROP CONSTRAINT IF EXISTS payments_order_id_key;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_pkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_order_code_key;
ALTER TABLE IF EXISTS ONLY public.order_item_reviews DROP CONSTRAINT IF EXISTS order_item_reviews_pkey;
ALTER TABLE IF EXISTS ONLY public.order_details DROP CONSTRAINT IF EXISTS order_details_pkey;
ALTER TABLE IF EXISTS ONLY public.newsletter_subscribers DROP CONSTRAINT IF EXISTS newsletter_subscribers_pkey;
ALTER TABLE IF EXISTS ONLY public.messages DROP CONSTRAINT IF EXISTS messages_pkey;
ALTER TABLE IF EXISTS ONLY public.inventory_transactions DROP CONSTRAINT IF EXISTS inventory_transactions_pkey;
ALTER TABLE IF EXISTS ONLY public.curated_collection_products DROP CONSTRAINT IF EXISTS curated_collection_products_pkey;
ALTER TABLE IF EXISTS ONLY public.conversations DROP CONSTRAINT IF EXISTS conversations_pkey;
ALTER TABLE IF EXISTS ONLY public.collections DROP CONSTRAINT IF EXISTS collections_pkey;
ALTER TABLE IF EXISTS ONLY public.collection_products DROP CONSTRAINT IF EXISTS collection_products_pkey;
ALTER TABLE IF EXISTS ONLY public.categories DROP CONSTRAINT IF EXISTS categories_pkey;
ALTER TABLE IF EXISTS ONLY public.categories DROP CONSTRAINT IF EXISTS categories_name_key;
ALTER TABLE IF EXISTS ONLY public.carts DROP CONSTRAINT IF EXISTS carts_user_id_key;
ALTER TABLE IF EXISTS ONLY public.carts DROP CONSTRAINT IF EXISTS carts_pkey;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS cart_items_pkey;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS cart_items_cart_id_product_id_key;
ALTER TABLE IF EXISTS public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.store_reviews ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.reviews ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.products ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.product_images ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.payments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.orders ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.order_item_reviews ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.order_details ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.newsletter_subscribers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.messages ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.inventory_transactions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.curated_collection_products ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.conversations ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.collections ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.categories ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.carts ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.cart_items ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.wishlist_items;
DROP SEQUENCE IF EXISTS public.users_id_seq;
DROP TABLE IF EXISTS public.users;
DROP SEQUENCE IF EXISTS public.store_reviews_id_seq;
DROP TABLE IF EXISTS public.store_reviews;
DROP SEQUENCE IF EXISTS public.reviews_id_seq;
DROP TABLE IF EXISTS public.reviews;
DROP SEQUENCE IF EXISTS public.products_id_seq;
DROP TABLE IF EXISTS public.products;
DROP SEQUENCE IF EXISTS public.product_images_id_seq;
DROP TABLE IF EXISTS public.product_images;
DROP SEQUENCE IF EXISTS public.payments_id_seq;
DROP TABLE IF EXISTS public.payments;
DROP SEQUENCE IF EXISTS public.orders_id_seq;
DROP TABLE IF EXISTS public.orders;
DROP SEQUENCE IF EXISTS public.order_item_reviews_id_seq;
DROP TABLE IF EXISTS public.order_item_reviews;
DROP SEQUENCE IF EXISTS public.order_details_id_seq;
DROP TABLE IF EXISTS public.order_details;
DROP SEQUENCE IF EXISTS public.newsletter_subscribers_id_seq;
DROP TABLE IF EXISTS public.newsletter_subscribers;
DROP SEQUENCE IF EXISTS public.messages_id_seq;
DROP TABLE IF EXISTS public.messages;
DROP SEQUENCE IF EXISTS public.inventory_transactions_id_seq;
DROP TABLE IF EXISTS public.inventory_transactions;
DROP SEQUENCE IF EXISTS public.curated_collection_products_id_seq;
DROP TABLE IF EXISTS public.curated_collection_products;
DROP SEQUENCE IF EXISTS public.conversations_id_seq;
DROP TABLE IF EXISTS public.conversations;
DROP SEQUENCE IF EXISTS public.collections_id_seq;
DROP TABLE IF EXISTS public.collections;
DROP TABLE IF EXISTS public.collection_products;
DROP SEQUENCE IF EXISTS public.categories_id_seq;
DROP TABLE IF EXISTS public.categories;
DROP SEQUENCE IF EXISTS public.carts_id_seq;
DROP TABLE IF EXISTS public.carts;
DROP SEQUENCE IF EXISTS public.cart_items_id_seq;
DROP TABLE IF EXISTS public.cart_items;
DROP TYPE IF EXISTS public.user_role;
DROP TYPE IF EXISTS public.payment_status;
DROP TYPE IF EXISTS public.payment_method;
DROP TYPE IF EXISTS public.order_status;
DROP TYPE IF EXISTS public.inventory_type;
DROP TYPE IF EXISTS public.conversation_status;
--
-- Name: conversation_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.conversation_status AS ENUM (
    'OPEN',
    'CLOSED'
);


--
-- Name: inventory_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.inventory_type AS ENUM (
    'IMPORT',
    'EXPORT'
);


--
-- Name: order_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_status AS ENUM (
    'PENDING',
    'CONFIRMED',
    'SHIPPING',
    'COMPLETED',
    'CANCELLED'
);


--
-- Name: payment_method; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_method AS ENUM (
    'COD',
    'BANK',
    'QR'
);


--
-- Name: payment_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_status AS ENUM (
    'PENDING',
    'SUCCESS',
    'FAILED',
    'REFUNDED'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'CUSTOMER',
    'STAFF',
    'ADMIN'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: cart_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cart_items (
    id integer NOT NULL,
    cart_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    price numeric(15,2) NOT NULL,
    CONSTRAINT cart_items_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT cart_items_quantity_check CHECK ((quantity > 0))
);


--
-- Name: cart_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cart_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cart_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cart_items_id_seq OWNED BY public.cart_items.id;


--
-- Name: carts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.carts (
    id integer NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: carts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.carts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: carts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.carts_id_seq OWNED BY public.carts.id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    image_url text,
    status boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: collection_products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.collection_products (
    collection_id integer NOT NULL,
    product_id integer NOT NULL
);


--
-- Name: collections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.collections (
    id integer NOT NULL,
    name character varying(150) NOT NULL,
    room_type character varying(100),
    description text,
    cover_image text,
    status boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: collections_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.collections_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: collections_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.collections_id_seq OWNED BY public.collections.id;


--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    id integer NOT NULL,
    customer_id integer NOT NULL,
    staff_id integer,
    status public.conversation_status DEFAULT 'OPEN'::public.conversation_status NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: conversations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conversations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conversations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conversations_id_seq OWNED BY public.conversations.id;


--
-- Name: curated_collection_products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.curated_collection_products (
    id integer NOT NULL,
    collection_slug character varying(100) NOT NULL,
    product_id integer NOT NULL,
    "position" integer NOT NULL,
    hotspot_x double precision,
    hotspot_y double precision
);


--
-- Name: curated_collection_products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.curated_collection_products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: curated_collection_products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.curated_collection_products_id_seq OWNED BY public.curated_collection_products.id;


--
-- Name: inventory_transactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventory_transactions (
    id integer NOT NULL,
    product_id integer NOT NULL,
    staff_id integer,
    type public.inventory_type NOT NULL,
    quantity integer NOT NULL,
    note text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT inventory_transactions_quantity_check CHECK ((quantity > 0))
);


--
-- Name: inventory_transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inventory_transactions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inventory_transactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inventory_transactions_id_seq OWNED BY public.inventory_transactions.id;


--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    id integer NOT NULL,
    conversation_id integer NOT NULL,
    sender_id integer,
    content text NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    sent_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.messages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.messages_id_seq OWNED BY public.messages.id;


--
-- Name: newsletter_subscribers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.newsletter_subscribers (
    id integer NOT NULL,
    email character varying(254) NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: newsletter_subscribers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.newsletter_subscribers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: newsletter_subscribers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.newsletter_subscribers_id_seq OWNED BY public.newsletter_subscribers.id;


--
-- Name: order_details; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_details (
    id integer NOT NULL,
    order_id integer NOT NULL,
    product_id integer,
    product_name character varying(150) NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(15,2) NOT NULL,
    subtotal numeric(15,2) NOT NULL,
    CONSTRAINT order_details_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT order_details_subtotal_check CHECK ((subtotal >= (0)::numeric)),
    CONSTRAINT order_details_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


--
-- Name: order_details_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_details_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: order_details_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.order_details_id_seq OWNED BY public.order_details.id;


--
-- Name: order_item_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_item_reviews (
    id integer NOT NULL,
    user_id integer NOT NULL,
    order_item_id integer NOT NULL,
    rating integer NOT NULL,
    content text NOT NULL,
    image_url text,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT order_item_reviews_content_check CHECK (((length(TRIM(BOTH FROM content)) >= 1) AND (length(content) <= 2000))),
    CONSTRAINT order_item_reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: order_item_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_item_reviews_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: order_item_reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.order_item_reviews_id_seq OWNED BY public.order_item_reviews.id;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id integer NOT NULL,
    user_id integer,
    order_code character varying(50) NOT NULL,
    receiver_name character varying(100) NOT NULL,
    receiver_phone character varying(20) NOT NULL,
    shipping_address text NOT NULL,
    total_amount numeric(15,2) NOT NULL,
    status public.order_status DEFAULT 'PENDING'::public.order_status NOT NULL,
    payment_status public.payment_status DEFAULT 'PENDING'::public.payment_status NOT NULL,
    note text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    payment_method character varying(10) DEFAULT 'COD'::character varying NOT NULL,
    promo_code character varying(30),
    cancel_reason character varying(300),
    refund_amount numeric(15,2),
    return_status character varying(10),
    return_note character varying(500),
    return_evidence text,
    return_response character varying(300),
    CONSTRAINT orders_total_amount_check CHECK ((total_amount >= (0)::numeric))
);


--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.orders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id integer NOT NULL,
    order_id integer NOT NULL,
    method public.payment_method NOT NULL,
    amount numeric(15,2) NOT NULL,
    status public.payment_status DEFAULT 'PENDING'::public.payment_status NOT NULL,
    transaction_code character varying(100),
    paid_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT payments_amount_check CHECK ((amount >= (0)::numeric))
);


--
-- Name: payments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.payments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.payments_id_seq OWNED BY public.payments.id;


--
-- Name: product_images; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_images (
    id integer NOT NULL,
    product_id integer NOT NULL,
    image_url text NOT NULL,
    is_primary boolean DEFAULT false NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: product_images_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_images_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_images_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_images_id_seq OWNED BY public.product_images.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id integer NOT NULL,
    category_id integer,
    name character varying(150) NOT NULL,
    description text,
    price numeric(15,2) NOT NULL,
    material character varying(100),
    color character varying(100),
    dimensions character varying(100),
    stock_quantity integer DEFAULT 0 NOT NULL,
    status boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT products_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT products_stock_quantity_check CHECK ((stock_quantity >= 0))
);


--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reviews (
    id integer NOT NULL,
    user_id integer NOT NULL,
    product_id integer NOT NULL,
    rating integer NOT NULL,
    comment text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.reviews_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.reviews_id_seq OWNED BY public.reviews.id;


--
-- Name: store_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.store_reviews (
    id integer NOT NULL,
    user_id integer NOT NULL,
    order_id integer NOT NULL,
    rating integer NOT NULL,
    content text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT store_reviews_content_check CHECK (((length(TRIM(BOTH FROM content)) >= 1) AND (length(content) <= 2000))),
    CONSTRAINT store_reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: store_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.store_reviews_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: store_reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.store_reviews_id_seq OWNED BY public.store_reviews.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    password_hash character varying(255) NOT NULL,
    phone character varying(20),
    address text,
    role public.user_role DEFAULT 'CUSTOMER'::public.user_role NOT NULL,
    status boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    avatar_url text
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: wishlist_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.wishlist_items (
    user_id integer NOT NULL,
    product_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: cart_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items ALTER COLUMN id SET DEFAULT nextval('public.cart_items_id_seq'::regclass);


--
-- Name: carts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts ALTER COLUMN id SET DEFAULT nextval('public.carts_id_seq'::regclass);


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: collections id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collections ALTER COLUMN id SET DEFAULT nextval('public.collections_id_seq'::regclass);


--
-- Name: conversations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations ALTER COLUMN id SET DEFAULT nextval('public.conversations_id_seq'::regclass);


--
-- Name: curated_collection_products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curated_collection_products ALTER COLUMN id SET DEFAULT nextval('public.curated_collection_products_id_seq'::regclass);


--
-- Name: inventory_transactions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_transactions ALTER COLUMN id SET DEFAULT nextval('public.inventory_transactions_id_seq'::regclass);


--
-- Name: messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages ALTER COLUMN id SET DEFAULT nextval('public.messages_id_seq'::regclass);


--
-- Name: newsletter_subscribers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.newsletter_subscribers ALTER COLUMN id SET DEFAULT nextval('public.newsletter_subscribers_id_seq'::regclass);


--
-- Name: order_details id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_details ALTER COLUMN id SET DEFAULT nextval('public.order_details_id_seq'::regclass);


--
-- Name: order_item_reviews id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item_reviews ALTER COLUMN id SET DEFAULT nextval('public.order_item_reviews_id_seq'::regclass);


--
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- Name: payments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments ALTER COLUMN id SET DEFAULT nextval('public.payments_id_seq'::regclass);


--
-- Name: product_images id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_images ALTER COLUMN id SET DEFAULT nextval('public.product_images_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: reviews id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews ALTER COLUMN id SET DEFAULT nextval('public.reviews_id_seq'::regclass);


--
-- Name: store_reviews id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.store_reviews ALTER COLUMN id SET DEFAULT nextval('public.store_reviews_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: cart_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cart_items (id, cart_id, product_id, quantity, price) FROM stdin;
3	1	33	1	24900000.00
82	2	40	1	5600000.00
83	2	39	1	3800000.00
84	2	38	1	1900000.00
85	2	37	1	4500000.00
\.


--
-- Data for Name: carts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.carts (id, user_id, created_at, updated_at) FROM stdin;
1	4	2026-11-10 14:20:40.403968	2026-11-10 14:20:54.781981
6	8	2026-12-04 11:26:12.273207	2026-12-04 11:54:24.900189
3	5	2026-12-01 09:50:57.301482	2026-12-01 09:52:24.023834
5	7	2026-12-04 07:30:45.752252	2026-12-04 12:08:40.704342
7	9	2026-12-09 10:41:27.47576	2026-12-09 10:41:52.980324
4	6	2026-12-04 07:18:02.414248	2026-12-09 12:54:22.802639
2	2	2026-11-11 08:24:08.499749	2026-12-09 12:59:06.708612
\.


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.categories (id, name, description, image_url, status, created_at) FROM stdin;
1	Sofa	Các sản phẩm sofa phòng khách	\N	t	2026-10-08 10:21:17.362698
2	Bàn	Các loại bàn nội thất	\N	t	2026-10-08 10:21:17.362698
3	Ghế	Các loại ghế	\N	t	2026-10-08 10:21:17.362698
4	Giường	Sản phẩm giường ngủ	\N	t	2026-10-08 10:21:17.362698
5	Tủ	Tủ quần áo và tủ trang trí	\N	t	2026-10-08 10:21:17.362698
6	Đèn	Đèn trang trí nội thất	\N	t	2026-10-08 10:21:17.362698
\.


--
-- Data for Name: collection_products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.collection_products (collection_id, product_id) FROM stdin;
\.


--
-- Data for Name: collections; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.collections (id, name, room_type, description, cover_image, status, created_at) FROM stdin;
1	Phòng khách hiện đại	LIVING_ROOM	Bộ sưu tập nội thất phòng khách hiện đại	\N	t	2026-10-08 10:21:17.362698
2	Phòng ngủ tối giản	BEDROOM	Bộ sưu tập nội thất phòng ngủ tối giản	\N	t	2026-10-08 10:21:17.362698
3	Không gian làm việc	WORKSPACE	Bộ sưu tập dành cho phòng làm việc	\N	t	2026-10-08 10:21:17.362698
\.


--
-- Data for Name: conversations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.conversations (id, customer_id, staff_id, status, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: curated_collection_products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.curated_collection_products (id, collection_slug, product_id, "position", hotspot_x, hotspot_y) FROM stdin;
76	phong-khach-bac-au	6	0	42	70
77	phong-khach-bac-au	7	1	64	76
78	phong-khach-bac-au	8	2	22	64
79	phong-khach-bac-au	17	3	80	46
80	phong-khach-bac-au	12	4	90	70
81	phong-ngu-japandi-zen	9	0	50	68
82	phong-ngu-japandi-zen	18	1	20	65
83	phong-ngu-japandi-zen	29	2	22	50
84	phong-ngu-japandi-zen	23	3	82	60
85	phong-ngu-japandi-zen	40	4	\N	\N
86	phong-an-bac-au-nordic-dining	10	0	48	68
87	phong-an-bac-au-nordic-dining	11	1	30	72
88	phong-an-bac-au-nordic-dining	21	2	50	32
89	phong-an-bac-au-nordic-dining	36	3	\N	\N
90	phong-an-bac-au-nordic-dining	28	4	85	60
91	phong-lam-viec-studio-creative	13	0	45	64
92	phong-lam-viec-studio-creative	19	1	55	70
93	phong-lam-viec-studio-creative	20	2	82	45
94	phong-lam-viec-studio-creative	30	3	\N	\N
95	phong-lam-viec-studio-creative	24	4	20	40
96	phong-bep-nordic-island	36	0	50	62
97	phong-bep-nordic-island	28	1	35	75
98	phong-bep-nordic-island	21	2	50	30
99	phong-bep-nordic-island	10	3	\N	\N
100	phong-khach-co-dien-heritage	25	0	45	68
101	phong-khach-co-dien-heritage	35	1	68	74
102	phong-khach-co-dien-heritage	14	2	20	65
103	phong-khach-co-dien-heritage	34	3	80	62
104	phong-ngu-master-modern-haven	15	0	48	68
105	phong-ngu-master-modern-haven	16	1	82	55
106	phong-ngu-master-modern-haven	23	2	18	62
107	phong-ngu-master-modern-haven	17	3	\N	\N
108	phong-ngu-master-modern-haven	18	4	\N	\N
109	san-vuon-outdoor-oasis	37	0	45	68
110	san-vuon-outdoor-oasis	39	1	70	72
111	san-vuon-outdoor-oasis	38	2	30	75
\.


--
-- Data for Name: inventory_transactions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.inventory_transactions (id, product_id, staff_id, type, quantity, note, created_at) FROM stdin;
\.


--
-- Data for Name: messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.messages (id, conversation_id, sender_id, content, is_read, sent_at) FROM stdin;
\.


--
-- Data for Name: newsletter_subscribers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.newsletter_subscribers (id, email, created_at) FROM stdin;
1	htien4230@gmail.com	2026-12-01 09:55:12.01084
2	23050157@student.bdu.edu.vn	2026-12-09 02:22:40.559445
\.


--
-- Data for Name: order_details; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_details (id, order_id, product_id, product_name, quantity, unit_price, subtotal) FROM stdin;
1	1	3	Ghế Luna	1	2800000.00	2800000.00
2	2	3	Ghế Luna	1	2800000.00	2800000.00
3	3	33	Sofa Góc Modular 5 Module Cấu Hình Tự Do	1	24900000.00	24900000.00
4	4	33	Sofa Góc Modular 5 Module Cấu Hình Tự Do	1	24900000.00	24900000.00
5	5	33	Sofa Góc Modular 5 Module Cấu Hình Tự Do	1	24900000.00	24900000.00
6	6	40	Tủ Ngăn Kéo Gỗ Tần Bì 5 Tầng	1	5600000.00	5600000.00
7	7	40	Tủ Ngăn Kéo Gỗ Tần Bì 5 Tầng	1	5600000.00	5600000.00
8	8	38	Bàn Trà Ban Công Gỗ Teak Xếp Gọn	1	1900000.00	1900000.00
9	9	40	Tủ Ngăn Kéo Gỗ Tần Bì 5 Tầng	1	5600000.00	5600000.00
10	10	39	Ghế Ngoài Trời Gỗ Teak Thư Giãn	1	3800000.00	3800000.00
11	11	40	Tủ Ngăn Kéo Gỗ Tần Bì 5 Tầng	1	5600000.00	5600000.00
12	12	29	Đèn Ngủ Để Bàn Ceramic Table Lamp Gốm Thủ Công	1	1250000.00	1250000.00
13	13	9	Giường Ngủ Nhật Bản Muji Zen Minimalist	1	15900000.00	15900000.00
14	13	29	Đèn Ngủ Để Bàn Ceramic Table Lamp Gốm Thủ Công	1	1250000.00	1250000.00
15	14	38	Bàn Trà Ban Công Gỗ Teak Xếp Gọn	1	1900000.00	1900000.00
16	15	38	Bàn Trà Ban Công Gỗ Teak Xếp Gọn	1	1900000.00	1900000.00
17	16	38	Bàn Trà Ban Công Gỗ Teak Xếp Gọn	1	1900000.00	1900000.00
18	17	34	Ghế Bành Tân Cổ Điển Chần Nút	1	7900000.00	7900000.00
\.


--
-- Data for Name: order_item_reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_item_reviews (id, user_id, order_item_id, rating, content, image_url, created_at) FROM stdin;
2	2	2	5	đồ dùng đẹp	\N	2026-11-11 08:24:25.195833
3	2	1	5	tốt	\N	2026-12-01 09:58:31.76966
4	9	18	5	Đồ đẹp	https://images.unsplash.com/photo-1601366533287-5ee4c763ae4e?auto=format&fit=crop&w=1000&q=80	2026-12-09 10:42:10.852389
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (id, user_id, order_code, receiver_name, receiver_phone, shipping_address, total_amount, status, payment_status, note, created_at, updated_at, payment_method, promo_code, cancel_reason, refund_amount, return_status, return_note, return_evidence, return_response) FROM stdin;
1	2	DEMO-C8FB617FBE274ACF8DA28333FD113A51	Duy Hoàng	0965478945	123456789	2800000.00	PENDING	SUCCESS	\N	2026-10-18 01:45:48.545134	2026-10-18 01:45:48.545134	COD	\N	\N	\N	\N	\N	\N	\N
2	2	DEMO-6052A9BD734649949C565463B5CA5542	Duy Hoàng	aef	saegsgts	2800000.00	PENDING	SUCCESS	\N	2026-10-18 02:17:11.091478	2026-10-18 02:17:11.091478	COD	\N	\N	\N	\N	\N	\N	\N
3	4	CHNT-B75F99784FFD4532A3563D8E12BC5090	Khách Thử Nghiệm	0900000000	123 Đường Thử, Quận 1, TP.HCM	24900000.00	CANCELLED	FAILED	\N	2026-11-10 14:01:25.672617	2026-11-10 14:01:25.672617	COD	\N	\N	\N	\N	\N	\N	\N
4	4	CHNT-3F0115F9063B4C90A9267B859486A7F4	Khách Thử Nghiệm	0900000000	123 Đường Thử, Quận 1, TP.HCM	24900000.00	CANCELLED	FAILED	\N	2026-11-10 14:21:07.544084	2026-11-10 14:21:07.544084	COD	\N	\N	\N	\N	\N	\N	\N
5	4	CHNT-AD5E6BE81C1B4686A2B332226E85C7F9	Khách Thử Nghiệm	0900000000	123 Đường Thử, Quận 1, TP.HCM	24900000.00	CANCELLED	FAILED	\N	2026-11-10 14:21:45.226061	2026-11-10 14:21:45.226061	COD	\N	\N	\N	\N	\N	\N	\N
17	9	CHNT-2BC11AB409995F6E84075C6326D7ADEF	văn A	0976543426	HCM	7900000.00	PENDING	SUCCESS	\N	2026-12-09 10:41:52.335322	2026-12-09 10:41:52.335322	CARD	\N	\N	\N	\N	\N	\N	\N
7	2	CHNT-21FB907983FD5190A1FE56E5CCED18A9	hoàng duy khánh	0963176945	tmb bình dương	5600000.00	COMPLETED	SUCCESS	\N	2026-12-04 07:27:58.273796	2026-12-04 07:27:58.273796	CARD	\N	\N	\N	\N	\N	\N	\N
6	2	CHNT-99D4527A1BFD51A8996EF70363127222	hoàng duy khanh	0963176945	tbm bình dương	5600000.00	COMPLETED	SUCCESS	\N	2026-12-04 07:23:53.912009	2026-12-04 07:23:53.912009	CARD	\N	\N	\N	\N	\N	\N	\N
8	7	CHNT-E128904B9DE55724A1C1976ACFC150CF	Hoàng Duy Khánh	0963176945	akfalkf	2050000.00	CANCELLED	FAILED	\N	2026-12-04 11:21:47.045705	2026-12-04 11:21:47.045705	CARD	\N	\N	\N	\N	\N	\N	\N
9	7	CHNT-824FCF6FB34752C1ADABBAE4315B856D	Tiến	0365296367	BD	5600000.00	CANCELLED	REFUNDED	\N	2026-12-04 11:23:25.719858	2026-12-04 11:23:25.719858	CARD	\N	\N	\N	\N	\N	\N	\N
10	7	CHNT-08BA2F7D748B55E396811DF1F23E13F2	tiến	0635214789	bn	3800000.00	CANCELLED	FAILED	\N	2026-12-04 11:24:30.633498	2026-12-04 11:24:30.633498	CARD	\N	\N	\N	\N	\N	\N	\N
11	8	CHNT-1C37CF7AE7915F8A85AF68B97C36CB47	hdk	0963176945	bd	5600000.00	PENDING	SUCCESS	\N	2026-12-04 11:54:24.258655	2026-12-04 11:54:24.258655	CARD	\N	\N	\N	\N	\N	\N	\N
13	7	CHNT-24953C900266548EAA2FA8ACD5DA7190	hdk	0963176945	bd	17150000.00	CANCELLED	REFUNDED	\N	2026-12-04 12:08:40.072931	2026-12-04 12:08:40.072931	CARD	\N	Khách hàng tự hủy đơn.	\N	\N	\N	\N	\N
12	7	CHNT-F08FDD2CF7105953809ACD30F2D39169	Hoàng Duy Khah	0963176945	bd	1400000.00	CANCELLED	REFUNDED	\N	2026-12-04 12:07:07.608032	2026-12-04 12:07:07.608032	CARD	\N	Khách hàng tự hủy đơn.	\N	\N	\N	\N	\N
14	2	CHNT-EC4AE2E034A3538DB62A44934980DB70	Nguyễn Văn A	0963176945	Thủ Dầu Một, Bình Dương	2050000.00	COMPLETED	SUCCESS	\N	2026-12-09 02:08:09.216236	2026-12-09 02:08:09.216236	CARD	\N	\N	\N	\N	\N	\N	\N
15	2	CHNT-39B7BC7BBD9B5E28905B1DA9B855FDF7	Nguyễn Văn A	0963176945	Thủ Dầu Một, Bình Dương	2050000.00	CANCELLED	REFUNDED	\N	2026-12-09 02:11:00.066515	2026-12-09 02:11:00.066515	CARD	\N	Khách hàng tự hủy đơn.	615000.00	\N	\N	\N	\N
16	2	CHNT-5C3C3377C8945FABBD6C01BE7B0B83AC	Nguyễn Văn A	0963176945	Thủ Dầu Một, Bình Dương	2050000.00	PENDING	SUCCESS	\N	2026-12-09 02:15:21.209814	2026-12-09 02:15:21.209814	CARD	\N	\N	\N	\N	\N	\N	\N
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.payments (id, order_id, method, amount, status, transaction_code, paid_at, created_at) FROM stdin;
\.


--
-- Data for Name: product_images; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_images (id, product_id, image_url, is_primary, sort_order, created_at) FROM stdin;
36	22	https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?auto=format&fit=crop&w=1000&q=80	t	0	2026-10-18 02:15:14.85294
37	22	https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=1000&q=80	f	1	2026-10-18 02:15:14.85294
44	26	https://images.unsplash.com/photo-1533090161767-e6ffed986c88?auto=format&fit=crop&w=1000&q=80	t	0	2026-10-18 02:15:14.85294
45	26	https://images.unsplash.com/photo-1532372320572-cda25653a26d?auto=format&fit=crop&w=1000&q=80	f	1	2026-10-18 02:15:14.85294
46	27	https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?auto=format&fit=crop&w=1000&q=80	t	0	2026-10-18 02:15:14.85294
47	27	https://images.unsplash.com/photo-1565183997392-2f6f122e5912?auto=format&fit=crop&w=1000&q=80	f	1	2026-10-18 02:15:14.85294
56	32	https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=1000&q=80	t	0	2026-10-18 02:15:14.85294
57	32	https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=1000&q=80	f	1	2026-10-18 02:15:14.85294
103	6	https://images.unsplash.com/photo-1759722665610-e13e59aa117b?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
104	7	https://images.unsplash.com/photo-1692262089751-7e26b69ad8d1?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
105	7	https://images.unsplash.com/photo-1652452083348-5c9611f8ada5?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
106	8	https://images.unsplash.com/photo-1774927475366-7c4d31588d98?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
107	8	https://images.unsplash.com/photo-1716762260024-bc2238f971ea?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
108	9	https://images.unsplash.com/photo-1688384452844-8364c3e2fc28?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
109	9	https://images.unsplash.com/photo-1688383454669-9f5cc5991778?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
110	10	https://images.unsplash.com/photo-1758977404039-6e834be8eca8?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
111	10	https://images.unsplash.com/photo-1758977403865-f79e156415b3?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
112	11	https://images.unsplash.com/photo-1774294067819-91abcd349372?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
113	12	https://images.unsplash.com/photo-1730131434819-084da0348b25?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
114	13	https://images.unsplash.com/photo-1611269154421-4e27233ac5c7?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
115	13	https://images.unsplash.com/photo-1784012980517-005c26585344?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
116	14	https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
117	14	https://images.unsplash.com/photo-1623353283172-2518d7e6f5ab?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
118	15	https://images.unsplash.com/photo-1582582621959-48d27397dc69?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
119	15	https://images.unsplash.com/photo-1588046130717-0eb0c9a3ba15?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
120	16	https://images.unsplash.com/photo-1662454419622-a41092ecd245?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
121	16	https://images.unsplash.com/photo-1672137233327-37b0c1049e77?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
122	17	https://images.unsplash.com/photo-1606425288528-4cebbfc69de7?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
123	17	https://images.unsplash.com/photo-1718049720099-a035f05e539a?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
124	18	https://images.unsplash.com/photo-1652155205433-52179159a15e?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
125	18	https://images.unsplash.com/photo-1771287490579-afd6e8d3c09a?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
126	19	https://images.unsplash.com/photo-1505797149-43b0069ec26b?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
127	19	https://images.unsplash.com/photo-1612372606404-0ab33e7187ee?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
128	20	https://images.unsplash.com/photo-1766047125688-49929e2fb131?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
129	20	https://images.unsplash.com/photo-1766047125625-7d271a7238e9?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
130	21	https://images.unsplash.com/photo-1585128903994-9788298932a6?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
131	23	https://images.unsplash.com/photo-1529031748770-4b25f079ee22?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
132	24	https://images.unsplash.com/photo-1592178036823-ccb0e0e67562?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
133	24	https://images.unsplash.com/photo-1588111948296-83a8e036e004?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
134	25	https://images.unsplash.com/photo-1691480152351-4b3f2c89ccff?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
135	25	https://images.unsplash.com/photo-1784675582465-3f7d3685dcb7?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
136	28	https://images.unsplash.com/photo-1782898623036-203c18390257?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
137	28	https://images.unsplash.com/photo-1639690326854-5a0d86eec2ab?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
138	29	https://images.unsplash.com/photo-1667312939978-64cf31718a6e?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
139	29	https://images.unsplash.com/photo-1580130281320-0ef0754f2bf7?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
140	30	https://images.unsplash.com/photo-1622126755582-16754165dce8?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
141	30	https://images.unsplash.com/photo-1622126647566-f0c834e4b78e?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
142	31	https://images.unsplash.com/photo-1786886382297-b3d20435bc20?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
143	31	https://images.unsplash.com/photo-1683181181300-44c0c991a2cf?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
144	33	https://images.unsplash.com/photo-1651764126724-5af9b63ec825?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
145	33	https://images.unsplash.com/photo-1649185885618-4bda573fc4b4?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
146	34	https://images.unsplash.com/photo-1601366533287-5ee4c763ae4e?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
147	34	https://images.unsplash.com/photo-1575806980151-1078f5578718?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
148	35	https://images.unsplash.com/photo-1643558544531-bff73bbffc28?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
149	35	https://images.unsplash.com/photo-1649011327045-624a1bd2c3e7?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
150	36	https://images.unsplash.com/photo-1668365211003-732c0273a174?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
151	36	https://images.unsplash.com/photo-1631939889878-65c156255241?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
152	37	https://images.unsplash.com/photo-1590361232060-61b9a025a068?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
153	38	https://images.unsplash.com/photo-1773916755745-e7cb058fc402?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
154	38	https://images.unsplash.com/photo-1775972342629-f074b62f1795?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
155	39	https://images.unsplash.com/photo-1621939938486-7a21d605c2d9?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
156	39	https://images.unsplash.com/photo-1752688447340-630e07000672?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
157	40	https://images.unsplash.com/photo-1721742117113-81c88a5e4384?auto=format&fit=crop&w=1000&q=80	t	0	2026-12-01 09:29:25.953225
158	40	https://images.unsplash.com/photo-1603112089080-3ef8f7bb9dcf?auto=format&fit=crop&w=1000&q=80	f	1	2026-12-01 09:29:25.953225
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (id, category_id, name, description, price, material, color, dimensions, stock_quantity, status, created_at, updated_at) FROM stdin;
6	1	Sofa Góc L-Shape Scandinavia Nord	Sofa góc Scandinavia Nord sở hữu đường nét tinh tế, đệm mút D40 êm ái chống xẹp lún kết hợp vải bọc linen cao cấp thoáng khí. Khung gỗ sồi nhập khẩu đã qua xử lý chống mối mọt tối ưu.	18500000.00	Vải linen	Trắng kem	D260 x R160 x C82 cm	12	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
10	2	Bàn Ăn Mở Rộng Bắc Âu OAK Nature	Bàn ăn thông minh kéo dài nhẹ nhàng từ 4 chỗ lên 8 chỗ phục vụ tiệc gia đình. Ray trượt thép không gỉ êm ái, mặt bàn xử lý dầu sáp thực vật thân thiện an toàn sức khỏe.	13500000.00	Gỗ tự nhiên	Vàng cát	D160 - 210 x R90 x C75 cm (4-8 người)	14	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
12	5	Tủ Kệ Tivi Gỗ Óc Chó Walnut Floating Console	Kệ tivi dáng văng hiện đại với 3 ngăn kéo đẩy nhẹ ray giảm chấn Hafele Đức. Tích hợp lỗ luồn dây điện thông minh giấu dây thẩm mỹ cho không gian phòng khách gọn gàng.	9900000.00	Gỗ tự nhiên	Nâu gỗ	D200 x R40 x C45 cm	9	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
13	2	Bàn Làm Việc Studio Desk Gỗ Sồi Có Ngăn Kéo	Chiếc bàn làm việc tối giản tạo cảm hứng sáng tạo mỗi ngày. Mặt bàn rộng rãi gỗ sồi thanh lịch kết hợp ngăn kéo chìm lưu trữ laptop, sổ tay ngăn nắp.	7500000.00	Gỗ tự nhiên	Vàng cát	D140 x R70 x C75 cm	15	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
16	5	Tủ Quần Áo Cánh Kính Khung Nhôm Minimalist	Hệ tủ quần áo module cánh kính màu trà cường lực, tích hợp đèn LED cảm biến chuyển động tự động bật sáng lung linh khi mở cửa tủ.	24500000.00	Kim loại	Đen mun	D220 x R60 x C240 cm	3	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
18	5	Tủ Đầu Giường Gỗ Tần Bì Có Ngăn Khóa Nightstand	Nhỏ gọn nhưng tiện dụng với 2 ngăn kéo mộng gỗ truyền thống. Mặt bàn đủ chỗ cho đèn ngủ, sách và ly nước đầu giường.	2800000.00	Gỗ tự nhiên	Nâu gỗ	D45 x R40 x C50 cm	16	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
24	5	Kệ Trang Trí Floating Wall Shelf Gỗ Tần Bì 3 Tầng	Bộ 3 kệ nổi treo tường gỗ tần bì sáng màu, dễ lắp đặt không cần khoan nhiều lỗ. Chịu tải 15kg mỗi tầng, phù hợp trưng bày sách, cây cảnh nhỏ và đồ trang trí.	2200000.00	Gỗ tự nhiên	Nâu gỗ	D80 x R22 x C8 cm (mỗi tầng)	30	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
11	3	Bộ 4 Ghế Ăn Tựa Cong Bọc Đệm	Ghế ăn gỗ tự nhiên dáng gọn. Lưng tựa uốn cong nâng đỡ cột sống hoàn hảo, đệm mút bọc da mềm chống bám bẩn dễ lau chùi sau bữa ăn.	5200000.00	Gỗ tự nhiên	Nâu gỗ	D54 x R47 x C75 cm	25	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
3	3	Ghế Luna	Ghế thư giãn phòng khách	2800000.00	Vải và gỗ	Xám	70 x 75 x 90 cm	15	f	2026-10-08 10:21:17.362698	2026-10-08 10:21:17.362698
7	2	Bàn Trà Tròn Đôi Slate Marble & Walnut	Thiết kế bàn lồng thông minh tăng diện tích sử dụng linh hoạt. Mặt đá cẩm thạch trắng vân mây chống ố, chống xước cùng chân gỗ óc chó vát cạnh tinh xảo.	6800000.00	Đá cẩm thạch	Nâu gỗ	Bàn lớn đường kính 80 x C45cm, Bàn nhỏ đường kính 55 x C40cm	18	t	2026-10-18 02:15:14.85294	2026-12-01 09:44:47.798963
17	6	Đèn Cây Đứng Nordic Arc Brass Floor Lamp	Thân đèn uốn cong tinh xảo bằng đồng mạ bóng mờ chống gỉ sét, chân đế bằng đá cẩm thạch tự nhiên chống lật. Tích hợp bóng LED 3 chế độ sáng ấm áp.	3600000.00	Kim loại	Vàng cát	Cao 185 cm, Vươn rộng 90 cm, Đế đường kính 35 cm	22	t	2026-10-18 02:15:14.85294	2026-12-01 09:44:47.798963
9	4	Giường Ngủ Nhật Bản Muji Zen Minimalist	Giường ngủ phong cách Zen Nhật Bản hạ thấp tâm giường, tạo cảm giác phòng ngủ rộng rãi, thông thoáng. Nan giường cong chịu lực đàn hồi tốt và hỗ trợ cột sống.	15900000.00	Gỗ tự nhiên	Nâu gỗ	D215 x R185 x C75 cm (Đệm 1m8 x 2m)	10	t	2026-10-18 02:15:14.85294	2026-12-04 12:10:27.272869
25	1	Sofa 3 Chỗ Bọc Da Ý Premium Leather Milano	Sofa da bò Ý full-grain 100% nhập khẩu, khung gỗ cứng chuẩn châu Âu. Đường may thủ công tỉ mỉ, đệm lò xo túi độc lập 8 vòng chịu tải vượt trội theo thời gian.	28500000.00	Da thật	Nâu gỗ	D230 x R95 x C85 cm	4	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
30	2	Bàn Làm Việc Đứng Điều Chỉnh Điện Standing Desk	Bàn làm việc đứng điều chỉnh chiều cao bằng motor điện êm ái, nhớ 4 vị trí yêu thích. Mặt bàn gỗ MDF phủ veneer sồi dày 25mm, chân thép sơn tĩnh điện chịu tải 80kg.	12500000.00	Kim loại	Đen mun	D140 x R70 x C72-120 cm (điều chỉnh)	10	t	2026-10-18 02:15:14.85294	2026-10-18 02:15:14.85294
26	2	Bàn Cà Phê Gỗ Tái Chế Reclaimed Wood Coffee Table	Bàn cà phê làm từ gỗ tái chế 100% thân thiện môi trường, vân gỗ độc đáo không trùng lặp. Chân thép lắp ghép kiểu công nghiệp, mặt bàn phủ dầu thực vật tự nhiên.	4500000.00	Gỗ tự nhiên	Nâu gỗ	D120 x R60 x C42 cm	12	f	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
27	5	Tủ Bếp Trên Dưới Hiện Đại Kitchen Cabinet Set	Bộ tủ bếp đóng theo yêu cầu phủ Acrylic bóng cao cấp chống ẩm, chống trầy xước. Bản lề Blum Thụy Sĩ đóng mở êm ái 100.000 lần, ray hộc Tandem chống bị kéo tuột.	22000000.00	Gỗ tự nhiên	Trắng kem	D300 x R60 x C220 cm (trên + dưới)	6	f	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
28	3	Ghế Bar Cao Chân Gỗ Bọc Da PU Counter Stool	Ghế bar bọc da PU dễ vệ sinh, chân gỗ bền chắc, hợp quầy bếp hoặc bàn bar.	1850000.00	Da PU	Nâu gỗ	D42 x R42 x C75 cm	20	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
29	6	Đèn Ngủ Để Bàn Ceramic Table Lamp Gốm Thủ Công	Đèn ngủ thân gốm Nhật Bản thủ công với chụp vải lanh tự nhiên tạo ánh sáng ấm dịu. Dây nguồn kết cấu bện vải 1.5m có công tắc inline tiện lợi.	1250000.00	Gốm	Xám tro	Đế đường kính 16cm, Cao 38cm	28	t	2026-10-18 02:15:14.85294	2026-12-04 12:12:44.490632
33	1	Sofa Góc Modular 5 Module Cấu Hình Tự Do	Sofa modular 5 module linh hoạt thay đổi cấu hình theo không gian. Vải linen organic chống mòn độ bền cao, đệm foam thoát khí D45 không xẹp, chân kim loại sơn tĩnh điện mờ.	24900000.00	Vải linen	Xám tro	Tuỳ chọn cấu hình, mỗi module D90 x R90 cm	5	t	2026-10-18 02:15:14.85294	2026-11-10 14:22:19.819368
31	5	Tủ Giày Cánh Kín Lối Vào	Tủ giày cánh kín dáng mảnh cho lối vào, giữ giày dép gọn gàng, mặt tủ bày đồ trang trí.	5800000.00	Gỗ tự nhiên	Trắng kem	D100 x R35 x C100 cm	11	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
32	3	Ghế Xích Đu Trong Nhà Rattan Swing Chair Boho	Ghế xích đu mây tự nhiên phong cách Boho đan tay tỉ mỉ, đệm ngồi bông polyester dày 8cm kèm gối lưng. Dây treo tải 150kg, phù hợp góc phòng khách hoặc ban công rộng.	3900000.00	Gỗ tự nhiên	Vàng cát	Đường kính 90 x Cao 190 cm (kể cả thanh treo)	7	f	2026-10-18 02:15:14.85294	2026-12-01 09:44:47.798963
8	3	Ghế Thư Giãn Da Kèm Đôn	Biểu tượng của sự sang trọng và tiện nghi thư giãn. Độ nghiêng 15 độ ôm trọn lưng, đệm bọc da bò tự nhiên êm ái cùng đôn kê chân mang lại phút giây nghỉ ngơi tuyệt đối.	14200000.00	Da thật	Đen mun	D85 x R85 x C82 cm	8	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
14	1	Sofa Văng Đôi 2 Chỗ Cozy Velvet Green	Điểm nhấn quý phái với gam màu xanh rêu thanh lịch. Lớp vải nhung tuyết mềm mịn chống bám bụi và đệm lò xo độc lập đàn hồi cao.	11200000.00	Vải nhung	Xanh rêu	D180 x R88 x C80 cm	7	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
15	4	Giường Ngủ Bọc Vải Nệm Cloud King Size	Tựa đầu giường uốn lượn tựa như đám mây bồng bềnh, bọc vải nỉ xám kháng khuẩn. Khung thép hộp sơn tĩnh điện kết hợp nan gỗ cong chịu lực đến 500kg.	17800000.00	Vải nỉ	Xám tro	D220 x R195 x C95 cm (Đệm 1m8 x 2m)	5	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
19	3	Ghế Công Thái Học Bọc Da	Trợ thủ đắc lực cho người làm việc nhiều giờ liền. Đệm đỡ thắt lưng điều chỉnh đa điểm, tay vịn 3D và piston thủy lực chuẩn cấp 4 chịu tải cao.	8900000.00	Da thật	Nâu gỗ	D65 x R65 x C110-120 cm	11	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
20	5	Kệ Sách Khung Thép Gỗ Sồi	Kệ sách khung thép sơn tĩnh điện đen kết hợp lưng và đợt gỗ, gắn tường tiết kiệm diện tích, bày sách và đồ trang trí.	4900000.00	Kim loại	Đen mun	D60 x R20 x C80 cm	0	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
22	3	Sofa Đơn Accent Chair Bọc Nhung Blush Pink	Ghế accent nhung mềm mịn phong cách tân cổ điển với chân gỗ óc chó vát cạnh tinh xảo. Điểm nhấn thanh lịch cho góc đọc sách hay góc phòng khách.	6900000.00	Vải linen	Xám tro	D80 x R78 x C90 cm	9	f	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
23	2	Bàn Trang Điểm Gỗ Kèm Gương	Bàn trang điểm gỗ dáng thanh mảnh đi cùng gương treo chữ nhật, mặt bàn đủ đặt mỹ phẩm và đèn nhỏ.	8400000.00	Gỗ tự nhiên	Nâu gỗ	D100 x R45 x C140 cm (kể cả gương)	8	t	2026-10-18 02:15:14.85294	2026-12-01 09:29:25.953225
36	2	Bàn Đảo Bếp Di Động Gỗ Sồi	Đảo bếp rời khung gỗ có kệ và ngăn kéo, dùng làm bàn sơ chế hoặc quầy ăn nhẹ. Giao nguyên chiếc, không cần thi công theo căn bếp.	6500000.00	Gỗ tự nhiên	Nâu gỗ	D120 x R60 x C90 cm	8	t	2026-12-01 09:29:25.953225	2026-12-01 09:29:25.953225
21	6	Đèn Thả Bàn Ăn Chao Kim Loại	Đèn thả chao kim loại đen cho ánh sáng vàng ấm tập trung xuống bàn ăn, dễ phối với bàn gỗ.	3200000.00	Kim loại	Đen mun	Chụp đèn đường kính 30 cm, dây treo điều chỉnh	13	t	2026-10-18 02:15:14.85294	2026-12-01 09:44:47.798963
35	2	Bàn Trà Tân Cổ Điển Mặt Đá Chân Mạ Vàng	Bộ đôi bàn trà tròn lồng nhau mặt đá trắng, khung kim loại mạ vàng. Xếp gọn hoặc tách rời tùy không gian tiếp khách.	8200000.00	Đá cẩm thạch	Trắng kem	Bàn lớn đường kính 75 x C48 cm, Bàn nhỏ đường kính 55 x C40 cm	10	t	2026-12-01 09:29:25.953225	2026-12-01 09:44:47.798963
37	3	Ghế Xích Đu Ngoài Trời Mây Nhựa PE	Ghế xích đu dáng tổ chim đan mây nhựa PE trên khung thép sơn tĩnh điện, kèm đệm ngồi. Dùng cho ban công hoặc sân vườn.	4500000.00	Mây nhựa	Vàng cát	Đường kính 105 x Cao 195 cm (kể cả khung treo)	7	t	2026-12-01 09:29:25.953225	2026-12-01 09:44:47.798963
38	2	Bàn Trà Ban Công Gỗ Teak Xếp Gọn	Bàn nhỏ gỗ teak chân xếp, gấp gọn khi không dùng. Phù hợp uống cà phê ngoài ban công hoặc sân vườn.	1900000.00	Gỗ tự nhiên	Nâu gỗ	D60 x R60 x C70 cm	13	t	2026-12-01 09:29:25.953225	2026-12-09 02:15:21.209814
34	3	Ghế Bành Tân Cổ Điển Chần Nút	Ghế bành tân cổ điển bọc nhung nâu chần nút thủ công, khung và chân gỗ chạm khắc. Tựa cao ôm lưng, hợp góc đọc sách trong phòng khách cổ điển.	7900000.00	Vải nhung	Nâu gỗ	D85 x R80 x C100 cm	5	t	2026-12-01 09:29:25.953225	2026-12-09 10:41:52.335322
39	3	Ghế Ngoài Trời Gỗ Teak Thư Giãn	Ghế đạo diễn khung gỗ teak xếp gọn, mặt ngồi và tựa lưng bằng vải dày. Nhẹ, dễ mang ra ban công hay sân vườn.	3800000.00	Gỗ tự nhiên	Nâu gỗ	D58 x R52 x C88 cm	12	t	2026-12-01 09:29:25.953225	2026-12-04 11:24:47.661214
40	5	Tủ Ngăn Kéo Gỗ Tần Bì 5 Tầng	Tủ ngăn kéo gỗ tần bì lưu trữ quần áo gấp và đồ cá nhân, ray trượt êm, mặt tủ đặt được đèn và đồ trang trí.	5600000.00	Gỗ tự nhiên	Nâu gỗ	D80 x R45 x C110 cm	6	t	2026-12-01 09:29:25.953225	2026-12-04 11:54:24.258655
\.


--
-- Data for Name: reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reviews (id, user_id, product_id, rating, comment, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: store_reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.store_reviews (id, user_id, order_id, rating, content, created_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, full_name, email, password_hash, phone, address, role, status, created_at, updated_at, avatar_url) FROM stdin;
2	duykhanh	duykhanh1911@gmail.com	$2b$12$tRj.AhWMOHWW7/dAGNsJ7Ork8rxgpl0P4aOOaEPKDd53pGkqI.NTe	0473726475	HCM	CUSTOMER	t	2026-10-09 08:03:24.707156	2026-10-15 02:17:18.521655	\N
4	Khách Thử Nghiệm	khach.thu@example.com	$2b$12$4aLYUMn1CEBXAfZTfpP7Bezw2thHbu/DkhOOjUHBofXR6xwZoRrqq	0900000000	\N	CUSTOMER	t	2026-11-10 14:01:19.389795	2026-11-10 14:09:35.366691	\N
5	Thanh Tiến	htien4230@gmail.com	$2b$12$Tmoit5MbYKYzaxlvMO0Ig.PAZ/82T1j6roOnNPhnOPVXa6GQ7sYry	09752148	BD	CUSTOMER	t	2026-12-01 09:50:51.56537	2026-12-01 09:50:51.56537	\N
3	Admin HDK	admin@gmail.com	$2b$12$3UDDZV7cbhMX1hdcap46hu.7q2a1CAZ2dEWR/AFz6lTLThO2AVZ8m	0987654321	Trụ sở FurniHome	ADMIN	t	2026-10-14 15:21:07.390926	2026-12-04 07:17:14.252203	\N
6	Quản Trị Viên Hệ Thống	adminhdk@gmail.com	$2b$12$dU7143JhE2Xui7V/oEETgOGm16lwwCdmzRTX2wHp.1B5oGXFcYtZu	0987654321	Hệ thống quản trị CHNT	CUSTOMER	t	2026-12-03 10:36:05.923748	2026-12-04 07:17:14.252203	\N
7	dkhanh	dkhanh1911@gmail.com	$2b$12$zZvGrJynJcb0GWo37FFMpuY9PahRkZeKUU3S0Qno2ZMGL0ukBUVdG	0963176945	123 tdm bình dương	CUSTOMER	t	2026-12-04 07:30:29.064787	2026-12-04 07:30:29.064787	\N
8	hdkhanh	dkhanh19@gmail.com	$2b$12$.5E6gZ.ByriwGSsS.sy3c.cv2TXjxLctpU2SaKTlEO0PM30UbMa/O	0963456789	1234 tdm bình dương	CUSTOMER	t	2026-12-04 11:25:48.451473	2026-12-04 11:25:48.451473	\N
9	Nguyễn Văn A	vana123@gmail.com	$2b$12$U1.19RiMR6tpb1cUjRvUEeQAlhQ.QBrtM.sueEVVO.Dj6j3rkJ3Ze	0965454578	HCM	CUSTOMER	t	2026-12-09 10:41:15.338913	2026-12-09 10:41:15.338913	\N
\.


--
-- Data for Name: wishlist_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.wishlist_items (user_id, product_id, created_at) FROM stdin;
4	33	2026-11-10 14:20:54.782107
2	31	2026-12-09 12:55:29.533481
2	37	2026-12-09 12:55:29.533481
2	38	2026-12-09 12:55:29.533481
2	39	2026-12-09 12:55:29.533481
2	40	2026-12-09 12:55:29.533481
\.


--
-- Name: cart_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cart_items_id_seq', 85, true);


--
-- Name: carts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.carts_id_seq', 7, true);


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.categories_id_seq', 6, true);


--
-- Name: collections_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.collections_id_seq', 3, true);


--
-- Name: conversations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.conversations_id_seq', 1, false);


--
-- Name: curated_collection_products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.curated_collection_products_id_seq', 111, true);


--
-- Name: inventory_transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.inventory_transactions_id_seq', 1, false);


--
-- Name: messages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.messages_id_seq', 1, false);


--
-- Name: newsletter_subscribers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.newsletter_subscribers_id_seq', 2, true);


--
-- Name: order_details_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_details_id_seq', 18, true);


--
-- Name: order_item_reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_item_reviews_id_seq', 4, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.orders_id_seq', 17, true);


--
-- Name: payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.payments_id_seq', 1, false);


--
-- Name: product_images_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_images_id_seq', 159, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.products_id_seq', 41, true);


--
-- Name: reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.reviews_id_seq', 1, false);


--
-- Name: store_reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.store_reviews_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 9, true);


--
-- Name: cart_items cart_items_cart_id_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_cart_id_product_id_key UNIQUE (cart_id, product_id);


--
-- Name: cart_items cart_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_pkey PRIMARY KEY (id);


--
-- Name: carts carts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_pkey PRIMARY KEY (id);


--
-- Name: carts carts_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_user_id_key UNIQUE (user_id);


--
-- Name: categories categories_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_key UNIQUE (name);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: collection_products collection_products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collection_products
    ADD CONSTRAINT collection_products_pkey PRIMARY KEY (collection_id, product_id);


--
-- Name: collections collections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collections
    ADD CONSTRAINT collections_pkey PRIMARY KEY (id);


--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (id);


--
-- Name: curated_collection_products curated_collection_products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curated_collection_products
    ADD CONSTRAINT curated_collection_products_pkey PRIMARY KEY (id);


--
-- Name: inventory_transactions inventory_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_transactions
    ADD CONSTRAINT inventory_transactions_pkey PRIMARY KEY (id);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id);


--
-- Name: newsletter_subscribers newsletter_subscribers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.newsletter_subscribers
    ADD CONSTRAINT newsletter_subscribers_pkey PRIMARY KEY (id);


--
-- Name: order_details order_details_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_details
    ADD CONSTRAINT order_details_pkey PRIMARY KEY (id);


--
-- Name: order_item_reviews order_item_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item_reviews
    ADD CONSTRAINT order_item_reviews_pkey PRIMARY KEY (id);


--
-- Name: orders orders_order_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_code_key UNIQUE (order_code);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: payments payments_order_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_order_id_key UNIQUE (order_id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: product_images product_images_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_images
    ADD CONSTRAINT product_images_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);


--
-- Name: reviews reviews_user_id_product_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_user_id_product_id_key UNIQUE (user_id, product_id);


--
-- Name: store_reviews store_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.store_reviews
    ADD CONSTRAINT store_reviews_pkey PRIMARY KEY (id);


--
-- Name: curated_collection_products uq_collection_product; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curated_collection_products
    ADD CONSTRAINT uq_collection_product UNIQUE (collection_slug, product_id);


--
-- Name: order_item_reviews uq_review_order_item; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item_reviews
    ADD CONSTRAINT uq_review_order_item UNIQUE (order_item_id);


--
-- Name: store_reviews uq_store_review_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.store_reviews
    ADD CONSTRAINT uq_store_review_order UNIQUE (order_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: wishlist_items wishlist_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlist_items
    ADD CONSTRAINT wishlist_items_pkey PRIMARY KEY (user_id, product_id);


--
-- Name: idx_inventory_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inventory_product ON public.inventory_transactions USING btree (product_id);


--
-- Name: idx_messages_conversation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_messages_conversation ON public.messages USING btree (conversation_id);


--
-- Name: idx_order_details_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_order_details_order ON public.order_details USING btree (order_id);


--
-- Name: idx_orders_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_status ON public.orders USING btree (status);


--
-- Name: idx_orders_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_orders_user ON public.orders USING btree (user_id);


--
-- Name: idx_products_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_category ON public.products USING btree (category_id);


--
-- Name: idx_products_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_products_name ON public.products USING btree (name);


--
-- Name: idx_reviews_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_reviews_product ON public.reviews USING btree (product_id);


--
-- Name: ix_curated_collection_products_collection_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_curated_collection_products_collection_slug ON public.curated_collection_products USING btree (collection_slug);


--
-- Name: ix_newsletter_subscribers_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_newsletter_subscribers_email ON public.newsletter_subscribers USING btree (email);


--
-- Name: uq_orders_user_promo; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_orders_user_promo ON public.orders USING btree (user_id, promo_code) WHERE ((promo_code IS NOT NULL) AND (status <> 'CANCELLED'::public.order_status));


--
-- Name: cart_items cart_items_cart_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_cart_id_fkey FOREIGN KEY (cart_id) REFERENCES public.carts(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: carts carts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: collection_products collection_products_collection_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collection_products
    ADD CONSTRAINT collection_products_collection_id_fkey FOREIGN KEY (collection_id) REFERENCES public.collections(id) ON DELETE CASCADE;


--
-- Name: collection_products collection_products_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.collection_products
    ADD CONSTRAINT collection_products_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: conversations conversations_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: conversations conversations_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: curated_collection_products curated_collection_products_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.curated_collection_products
    ADD CONSTRAINT curated_collection_products_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: inventory_transactions inventory_transactions_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_transactions
    ADD CONSTRAINT inventory_transactions_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: inventory_transactions inventory_transactions_staff_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_transactions
    ADD CONSTRAINT inventory_transactions_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: messages messages_conversation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE CASCADE;


--
-- Name: messages messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: order_details order_details_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_details
    ADD CONSTRAINT order_details_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_details order_details_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_details
    ADD CONSTRAINT order_details_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: order_item_reviews order_item_reviews_order_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item_reviews
    ADD CONSTRAINT order_item_reviews_order_item_id_fkey FOREIGN KEY (order_item_id) REFERENCES public.order_details(id);


--
-- Name: order_item_reviews order_item_reviews_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item_reviews
    ADD CONSTRAINT order_item_reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: orders orders_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: payments payments_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: product_images product_images_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_images
    ADD CONSTRAINT product_images_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: reviews reviews_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: reviews reviews_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: store_reviews store_reviews_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.store_reviews
    ADD CONSTRAINT store_reviews_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: store_reviews store_reviews_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.store_reviews
    ADD CONSTRAINT store_reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: wishlist_items wishlist_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlist_items
    ADD CONSTRAINT wishlist_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: wishlist_items wishlist_items_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.wishlist_items
    ADD CONSTRAINT wishlist_items_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict 9odWuekglMIaJN0KX8ilhoGdw68qzCVo9vFvjT26XITQGt4pxUAZiTmxcN6IEju

