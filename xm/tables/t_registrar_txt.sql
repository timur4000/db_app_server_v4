CREATE TABLE xm.t_registrar_txt (
    id_object integer NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.t_registrar_txt
    ADD CONSTRAINT pk_t_registrar_txt PRIMARY KEY (id_object, id_lang);
 
ALTER TABLE ONLY xm.t_registrar_txt
    ADD CONSTRAINT fk_registrar_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.t_registrar_txt
    ADD CONSTRAINT fk_registrar_txt_id_object_fkey FOREIGN KEY (id_object) REFERENCES xm.t_registrar(id_object) ON UPDATE CASCADE ON DELETE CASCADE;