CREATE TABLE xm.a_dic_checksum (
    d_update timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    f_lang text NOT NULL,
    f_checksum text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY xm.a_dic_checksum
    ADD CONSTRAINT a_dic_checksum_pkey PRIMARY KEY (f_lang);
 
ALTER TABLE ONLY xm.a_dic_checksum
    ADD CONSTRAINT a_dic_checksum_f_lang_fkey FOREIGN KEY (f_lang) REFERENCES xm.a_lang(f_code) ON UPDATE CASCADE ON DELETE CASCADE;