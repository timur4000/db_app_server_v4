CREATE TABLE xm.a_entity_txt (
    id_entity integer NOT NULL,
    id_lang integer NOT NULL,
    f_name text DEFAULT ''::text NOT NULL,
    f_note text DEFAULT ''::text NOT NULL,
    f_desc text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_entity_txt
    ADD CONSTRAINT pk_a_entity_txt PRIMARY KEY (id_entity, id_lang);
 
ALTER TABLE ONLY xm.a_entity_txt
    ADD CONSTRAINT a_entity_txt_id_entity_fkey FOREIGN KEY (id_entity) REFERENCES xm.a_entity(id_entity);
 
ALTER TABLE ONLY xm.a_entity_txt
    ADD CONSTRAINT a_entity_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object);