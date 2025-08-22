CREATE TABLE xm.g_import_person_data (
    id_import integer NOT NULL,
    id_row bigint NOT NULL,
    flag_success integer DEFAULT 0 NOT NULL,
    uk_person text NOT NULL,
    id_unit integer DEFAULT 0 NOT NULL,
    id_staff integer DEFAULT 0 NOT NULL,
    id_position integer DEFAULT 0 NOT NULL,
    id_gender integer DEFAULT 0 NOT NULL,
    id_nat integer DEFAULT 0 NOT NULL,
    note_exec text DEFAULT ''::text NOT NULL,
    file_size integer DEFAULT 0 NOT NULL,
    file_name text DEFAULT ''::text NOT NULL,
    file_hash text DEFAULT ''::text NOT NULL,
    file_data bytea
);
 
ALTER TABLE xm.g_import_person_data ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.g_import_person_data_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.g_import_person_data
    ADD CONSTRAINT g_import_person_data_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY xm.g_import_person_data
    ADD CONSTRAINT g_import_person_data_uk_person_key UNIQUE (uk_person);
 
ALTER TABLE ONLY xm.g_import_person_data
    ADD CONSTRAINT g_import_person_data_id_import_fkey FOREIGN KEY (id_import) REFERENCES xm.g_import_person(id_import) ON DELETE CASCADE;