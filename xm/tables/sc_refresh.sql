CREATE TABLE xm.sc_refresh (
    id_event bigint NOT NULL,
    d_event timestamp(0) without time zone DEFAULT now() NOT NULL,
    k_old_access text NOT NULL,
    k_old_refresh text NOT NULL,
    k_new_access text NOT NULL,
    k_new_refresh text NOT NULL
);
 
ALTER TABLE ONLY xm.sc_refresh
    ADD CONSTRAINT sc_refresh_k_new_access_key UNIQUE (k_new_access);
 
ALTER TABLE ONLY xm.sc_refresh
    ADD CONSTRAINT sc_refresh_k_new_refresh_key UNIQUE (k_new_refresh);
 
ALTER TABLE ONLY xm.sc_refresh
    ADD CONSTRAINT sc_refresh_k_old_access_key UNIQUE (k_old_access);
 
ALTER TABLE ONLY xm.sc_refresh
    ADD CONSTRAINT sc_refresh_k_old_refresh_key UNIQUE (k_old_refresh);
 
ALTER TABLE ONLY xm.sc_refresh
    ADD CONSTRAINT sc_refresh_pkey PRIMARY KEY (id_event);
 
CREATE INDEX index_security_access_date_event ON xm.sc_refresh USING btree (d_event);