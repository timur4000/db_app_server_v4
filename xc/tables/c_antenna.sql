CREATE TABLE xc.c_antenna (
    id_object integer NOT NULL,
    id_parent integer,
    id_reg bigint DEFAULT 0 NOT NULL,
    f_code text NOT NULL,
    f_rank text DEFAULT 'R000'::text NOT NULL,
    f_tag text DEFAULT ''::text NOT NULL,
    CONSTRAINT c_antenna_check CHECK ((id_object <> id_parent))
);
 
ALTER TABLE ONLY xc.c_antenna
    ADD CONSTRAINT c_antenna_f_code_key UNIQUE (f_code);
 
ALTER TABLE ONLY xc.c_antenna
    ADD CONSTRAINT c_antenna_id_reg_key UNIQUE (id_reg);
 
ALTER TABLE ONLY xc.c_antenna
    ADD CONSTRAINT c_antenna_pkey PRIMARY KEY (id_object);
 
CREATE INDEX idx_c_antenna_id_parent ON xc.c_antenna USING btree (id_parent);
 
CREATE INDEX idx_c_antenna_rank ON xc.c_antenna USING btree (f_rank);
 
ALTER TABLE ONLY xc.c_antenna
    ADD CONSTRAINT c_antenna_id_parent_fkey FOREIGN KEY (id_parent) REFERENCES xc.c_antenna(id_object);
 
ALTER TABLE ONLY xc.c_antenna
    ADD CONSTRAINT c_antenna_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg);