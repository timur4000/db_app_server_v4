CREATE TABLE xm.a_entity_aor (
    f_code text NOT NULL,
    flag_hr boolean DEFAULT false NOT NULL,
    flag_wms boolean DEFAULT false NOT NULL,
    flag_lib boolean DEFAULT false NOT NULL
);
 
ALTER TABLE ONLY xm.a_entity_aor
    ADD CONSTRAINT a_entity_aor_pkey PRIMARY KEY (f_code);
 
ALTER TABLE ONLY xm.a_entity_aor
    ADD CONSTRAINT a_entity_aor_f_code_fkey FOREIGN KEY (f_code) REFERENCES xm.a_entity(f_code) ON UPDATE CASCADE ON DELETE CASCADE;