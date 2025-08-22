CREATE TABLE pr.t_default_currency (
    code_entity text NOT NULL,
    id_currency integer NOT NULL,
    CONSTRAINT cn_price_policy_check_default_id_currency CHECK ((id_currency > 0))
);
 
ALTER TABLE ONLY pr.t_default_currency
    ADD CONSTRAINT t_default_currency_pkey PRIMARY KEY (code_entity);
 
ALTER TABLE ONLY pr.t_default_currency
    ADD CONSTRAINT t_default_currency_id_currency_fkey FOREIGN KEY (id_currency) REFERENCES xc.c_currency(id_object);