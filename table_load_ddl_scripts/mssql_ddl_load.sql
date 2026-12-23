create table dbo.customers (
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

create table dbo.invoices (
    ordr_id varchar(100),
    cust_id bigint,
    prod_id varchar(100),
    qty integer
);

create table dbo.products (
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

create table dbo.orders (
    ordr_id varchar(100),
    cust_id bigint,
    ordr_date date,
    pmt_meth varchar(100)
);


-- BCP command to load SQL Server tables

bcp dbo.customers in "<customers-file-location>" -S "<azure-sql-endpoint>,<port>" -d "retaildb" -U "<user>" -c -t "," -F 2
bcp dbo.invoices in "<invoices-file-location>" -S "<azure-sql-endpoint>,<port>" -d "retaildb" -U "<user>" -c -t "," -F 2
bcp dbo.products in "<products-file-location>" -S "<azure-sql-endpoint>,<port>" -d "retaildb" -U "<user>" -c -t "," -F 2
bcp dbo.orders in "<orders-file-location>" -S "<azure-sql-endpoint>,<port>" -d "retaildb" -U "<user>" -c -t "," -F 2


-- Execute the following SQL commands after loading the tables

create index cust_ix1_cust_id on dbo.customers (cust_id);
create index invc_ix1_ordr_id on dbo.invoices (ordr_id);
create index invc_ix1_cust_id on dbo.invoices (cust_id);
create index prod_ix1_ordr_id on dbo.products (prod_id);
create index order_ix1_ordr_id on dbo.orders (ordr_id);
create index order_ix2_cust_id on dbo.orders (cust_id);
create index order_ix3_ordr_dt on dbo.orders (ordr_date);

update statistics dbo.customers;
update statistics dbo.analyze invoices;
update statistics dbo.analyze orders;
update statistics dbo.analyze products;
