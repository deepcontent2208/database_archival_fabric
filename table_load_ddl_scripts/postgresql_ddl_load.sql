create table customers (
    cust_id bigint,
    cust_name varchar(100),
    cust_addr varchar(200),
    cust_type varchar(60),
    cust_email varchar(100),
    cust_phone varchar(20),
    card_no varchar(30),
    acc_no varchar(100),
    paypal_acc varchar(100)
);

create table invoices (
    ordr_id varchar(100),
    cust_id bigint,
    prod_id varchar(100),
    qty integer
);

create table products (
    prod_id varchar(100),
    prod_desc varchar(100),
    prod_catg varchar(100),
    prod_price decimal(18,2),
    tot_qty_in_stock int,
    tot_cust_rvw_count int,
    avg_rvw_stars decimal(3,2),
    offer_1 varchar(100),
    offer_2 varchar(100),
    offer_3 varchar(100),
    offer_4 varchar(100),
    model_no varchar(100),
    processor varchar(100)
);

create table orders (
    ordr_id varchar(100),
    cust_id bigint,
    ordr_date date,
    pmt_meth varchar(100)
);


-- COPY command to load PostgreSQL tables
-- Make sure to use single quotes ('') around file-location

\copy customers from '<file-location>' WITH (FORMAT csv, HEADER true);
\copy orders from '<file-location>' WITH (FORMAT csv, HEADER true);
\copy invoices from '<file-location>' WITH (FORMAT csv, HEADER true);
\copy products from '<file-location>' WITH (FORMAT csv, HEADER true);


-- Execute the following SQL commands after loading the tables

create index cust_ix1_cust_id on customers(cust_id);
create index invc_ix1_ordr_id on invoices(ordr_id);
create index invc_ix1_cust_id on invoices(cust_id);
create index prod_ix1_ordr_id on products(prod_id);
create index order_ix1_ordr_id on orders(ordr_id);
create index order_ix2_cust_id on orders(cust_id);
create index order_ix3_ordr_dt on orders(ordr_date);

analyze customers;
analyze invoices;
analyze orders;
analyze products;
