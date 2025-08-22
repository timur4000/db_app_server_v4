CREATE TABLE xc.c_gender (
    id_object integer NOT NULL,
    id_parent integer,
    id_reg bigint DEFAULT 0 NOT NULL,
    f_code text NOT NULL,
    f_rank text DEFAULT 'R000'::text NOT NULL,
    f_tag text DEFAULT ''::text NOT NULL,
    CONSTRAINT c_gender_check CHECK ((id_object <> id_parent))
);
 
ALTER TABLE ONLY xc.c_gender
    ADD CONSTRAINT c_gender_f_code_key UNIQUE (f_code);
 
ALTER TABLE ONLY xc.c_gender
    ADD CONSTRAINT c_gender_id_reg_key UNIQUE (id_reg);
 
ALTER TABLE ONLY xc.c_gender
    ADD CONSTRAINT c_gender_pkey PRIMARY KEY (id_object);
 
CREATE INDEX idx_c_gender_id_parent ON xc.c_gender USING btree (id_parent);
 
CREATE INDEX idx_c_gender_rank ON xc.c_gender USING btree (f_rank);
 
ALTER TABLE ONLY xc.c_gender
    ADD CONSTRAINT c_gender_id_parent_fkey FOREIGN KEY (id_parent) REFERENCES xc.c_gender(id_object);
 
ALTER TABLE ONLY xc.c_gender
    ADD CONSTRAINT c_gender_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg);