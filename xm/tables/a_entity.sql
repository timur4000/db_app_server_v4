CREATE TABLE xm.a_entity (
    id_entity integer NOT NULL,
    max_nesting integer DEFAULT 0 NOT NULL,
    f_rank text DEFAULT ''::text NOT NULL,
    f_code text NOT NULL,
    f_group text DEFAULT 'Unknown'::text NOT NULL,
    f_section text DEFAULT ''::text NOT NULL,
    f_table text NOT NULL,
    f_tag text DEFAULT ''::text NOT NULL,
    f_read_only text DEFAULT ''::text NOT NULL,
    f_desc text DEFAULT ''::text NOT NULL,
    f_service text DEFAULT ''::text NOT NULL,
    flag_insert boolean DEFAULT true NOT NULL,
    flag_update boolean DEFAULT true NOT NULL,
    flag_delete boolean DEFAULT true NOT NULL
);
 
ALTER TABLE ONLY xm.a_entity
    ADD CONSTRAINT a_entity_f_code_key UNIQUE (f_code);
 
ALTER TABLE ONLY xm.a_entity
    ADD CONSTRAINT a_entity_f_table_key UNIQUE (f_table);
 
ALTER TABLE ONLY xm.a_entity
    ADD CONSTRAINT a_entity_pkey PRIMARY KEY (id_entity);