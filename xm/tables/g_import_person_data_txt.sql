CREATE TABLE xm.g_import_person_data_txt (
    id_lang integer NOT NULL,
    id_row bigint NOT NULL,
    id_import integer NOT NULL,
    uk_person text DEFAULT ''::text NOT NULL,
    f_login text DEFAULT ''::text NOT NULL,
    f_rfid text DEFAULT ''::text NOT NULL,
    f_bar text DEFAULT ''::text NOT NULL,
    f_passport text DEFAULT ''::text NOT NULL,
    d_birth date DEFAULT '1900-01-01'::date NOT NULL,
    person_sn text DEFAULT ''::text NOT NULL,
    person_fn text DEFAULT ''::text NOT NULL,
    person_pn text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.g_import_person_data_txt
    ADD CONSTRAINT uk_g_import_person_data_txt PRIMARY KEY (id_row, id_lang);
 
ALTER TABLE ONLY xm.g_import_person_data_txt
    ADD CONSTRAINT g_import_person_data_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.g_import_person_data_txt
    ADD CONSTRAINT g_import_person_data_txt_id_row_fkey FOREIGN KEY (id_row) REFERENCES xm.g_import_person_data(id_row) ON DELETE CASCADE;