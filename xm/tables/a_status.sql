CREATE TABLE xm.a_status (
    id_object integer NOT NULL,
    f_code text NOT NULL,
    f_rank text DEFAULT ''::text NOT NULL,
    f_tag text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_status
    ADD CONSTRAINT a_status_f_code_key UNIQUE (f_code);
 
ALTER TABLE ONLY xm.a_status
    ADD CONSTRAINT a_status_pkey PRIMARY KEY (id_object);