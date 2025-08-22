CREATE TABLE pr.c_invoice (
    id_object integer NOT NULL,
    id_user integer NOT NULL,
    d_update timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    id_currency integer NOT NULL,
    price numeric(19,4) NOT NULL,
    CONSTRAINT cn_price_policy_check_invoice_price CHECK ((price >= (0)::numeric))
);
 
ALTER TABLE ONLY pr.c_invoice
    ADD CONSTRAINT c_invoice_pkey PRIMARY KEY (id_object);
 
ALTER TABLE ONLY pr.c_invoice
    ADD CONSTRAINT c_invoice_id_currency_fkey FOREIGN KEY (id_currency) REFERENCES xc.c_currency(id_object);
 
ALTER TABLE ONLY pr.c_invoice
    ADD CONSTRAINT c_invoice_id_object_fkey FOREIGN KEY (id_object) REFERENCES xc.c_invoice(id_object) ON DELETE CASCADE;