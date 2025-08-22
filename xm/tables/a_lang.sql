CREATE TABLE xm.a_lang (
    id_object integer NOT NULL,
    f_code text NOT NULL,
    f_rank text DEFAULT ''::text NOT NULL,
    f_tag text DEFAULT ''::text NOT NULL,
    f_priority text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_lang
    ADD CONSTRAINT a_lang_f_code_key UNIQUE (f_code);
 
ALTER TABLE ONLY xm.a_lang
    ADD CONSTRAINT a_lang_pkey PRIMARY KEY (id_object);