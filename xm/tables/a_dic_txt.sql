CREATE TABLE xm.a_dic_txt (
    id_msg bigint NOT NULL,
    id_lang integer NOT NULL,
    f_msg text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_dic_txt
    ADD CONSTRAINT pk_a_dictionary_txt PRIMARY KEY (id_msg, id_lang);
 
ALTER TABLE ONLY xm.a_dic_txt
    ADD CONSTRAINT a_dic_txt_id_lang_fkey FOREIGN KEY (id_lang) REFERENCES xm.a_lang(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.a_dic_txt
    ADD CONSTRAINT a_dic_txt_id_msg_fkey FOREIGN KEY (id_msg) REFERENCES xm.a_dic(id_msg) ON UPDATE CASCADE ON DELETE CASCADE;