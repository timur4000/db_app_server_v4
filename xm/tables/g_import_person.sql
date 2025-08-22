CREATE TABLE xm.g_import_person (
    id_import integer NOT NULL,
    d_event timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    d_exec timestamp(0) without time zone,
    id_invoker integer NOT NULL,
    row_count integer DEFAULT 0 NOT NULL,
    status_exec integer DEFAULT 0 NOT NULL,
    file_size bigint DEFAULT 0 NOT NULL,
    file_hash text DEFAULT ''::text NOT NULL,
    file_name text DEFAULT ''::text NOT NULL,
    f_import text DEFAULT ''::text NOT NULL,
    f_exec text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE xm.g_import_person ALTER COLUMN id_import ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.g_import_person_id_import_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.g_import_person
    ADD CONSTRAINT g_import_person_pkey PRIMARY KEY (id_import);
 
ALTER TABLE ONLY xm.g_import_person
    ADD CONSTRAINT g_import_person_id_invoker_fkey FOREIGN KEY (id_invoker) REFERENCES xm.h_person(id_person);