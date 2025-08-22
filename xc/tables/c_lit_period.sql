CREATE TABLE xc.c_lit_period (
    id_object integer NOT NULL,
    id_parent integer,
    id_reg bigint DEFAULT 0 NOT NULL,
    f_code text NOT NULL,
    f_rank text DEFAULT 'R000'::text NOT NULL,
    f_tag text DEFAULT ''::text NOT NULL,
    CONSTRAINT c_lit_period_check CHECK ((id_object <> id_parent))
);
 
ALTER TABLE ONLY xc.c_lit_period
    ADD CONSTRAINT c_lit_period_f_code_key UNIQUE (f_code);
 
ALTER TABLE ONLY xc.c_lit_period
    ADD CONSTRAINT c_lit_period_id_reg_key UNIQUE (id_reg);
 
ALTER TABLE ONLY xc.c_lit_period
    ADD CONSTRAINT c_lit_period_pkey PRIMARY KEY (id_object);
 
CREATE INDEX idx_c_lit_period_id_parent ON xc.c_lit_period USING btree (id_parent);
 
CREATE INDEX idx_c_lit_period_rank ON xc.c_lit_period USING btree (f_rank);
 
ALTER TABLE ONLY xc.c_lit_period
    ADD CONSTRAINT c_lit_period_id_parent_fkey FOREIGN KEY (id_parent) REFERENCES xc.c_lit_period(id_object);
 
ALTER TABLE ONLY xc.c_lit_period
    ADD CONSTRAINT c_lit_period_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg);