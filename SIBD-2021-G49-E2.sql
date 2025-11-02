--SIBD 2ANO 1ºSemestre Etapa 2 Grupo 49 
--Miguel Carvalho, nº 54399 TP12
--Bruno Cotrim, nº 54406 TP15
--Raul Matzinger, nº 55424 TP15
--Joao Ferraz, nº 49420 TP13
------------------------------------------------------------------------------------------------------------

ALTER SESSION SET nls_date_format = 'DD.MM.YYYY HH24.MI.SS';

-------------------------
DROP TABLE internado_com_sintoma;
DROP TABLE internado_desde;
DROP TABLE teste;
DROP TABLE utente;
DROP TABLE medico;
DROP TABLE contacto;
DROP TABLE pessoa;
DROP TABLE hospital;
DROP TABLE laboratorio;
DROP TABLE instituicao_saude;
DROP TABLE local;
DROP TABLE sintoma;
DROP TABLE data;

------------------------------------------------------------------------------------------------------------

CREATE TABLE local (
latitude        NUMBER(7, 5),
longitude       NUMBER(8, 5),
localidade      VARCHAR2(40),
rua             VARCHAR2(40),
nporta          NUMBER(3),
codigo_postal   NUMBER(7),
--
CONSTRAINT pk_local PRIMARY KEY ( latitude, longitude ),
--
CONSTRAINT ck_latitude_longitude CHECK ( ( latitude BETWEEN -90 AND 90) AND (longitude BETWEEN -180 AND 180) ),
--
CONSTRAINT ck_nporta CHECK ( nporta > 0 ),
--
CONSTRAINT ck_codigopostal CHECK ( codigo_postal BETWEEN 1000000 AND 9999999 )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE data (
data_hora DATE,
--
CONSTRAINT pk_data PRIMARY KEY ( data_hora )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE pessoa (
nif                  NUMBER(9),
nome                 VARCHAR2(50) CONSTRAINT nn_pessoa_nome NOT NULL,
sexo                 VARCHAR2(50) CONSTRAINT nn_pessoa_sexo NOT NULL,
data_nascimento      DATE 	  CONSTRAINT nn_pessoa_datanasc NOT NULL,
telemovel            NUMBER(9) 	  CONSTRAINT nn_pessoa_telemovel NOT NULL,--porque pessoas podem partilhar o mesmo numero de telemovel como por exemplo uma crianca/idoso poder usar o numero de familiares
correio_eletronico   VARCHAR2(50) CONSTRAINT nn_pessoa_correio_eletronico NOT NULL,
--
CONSTRAINT pk_pessoa PRIMARY KEY ( nif ),
--
CONSTRAINT ck_pessoa_sexo CHECK ( sexo = 'Feminino' OR sexo = 'Masculino' OR sexo = 'Indefinido' ),
--
CONSTRAINT ck_data_nascimento CHECK ( data_nascimento > TO_DATE('01.01.1900', 'DD.MM.YYYY') ),
--
CONSTRAINT ck_pessoa_telemovel CHECK ( telemovel BETWEEN 100000000 AND 999999999 )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE contacto (
pessoa1,
pessoa2,
data,
local_latitude,
local_longitude,
--
CONSTRAINT pk_contact PRIMARY KEY ( pessoa1,pessoa2,data,local_latitude,local_longitude ),
--
CONSTRAINT fk_contacto_pessoa1 FOREIGN KEY ( pessoa1 ) REFERENCES pessoa ( nif ),
--
CONSTRAINT fk_contacto_pessoa2 FOREIGN KEY ( pessoa2 ) REFERENCES pessoa ( nif ),
--
CONSTRAINT fk_contacto_local FOREIGN KEY ( local_latitude,local_longitude ) REFERENCES local ( latitude,longitude ),
--
CONSTRAINT fk_contacto_data FOREIGN KEY ( data ) REFERENCES data ( data_hora ),
--
CONSTRAINT ck_contacto_noselfcontact CHECK ( pessoa1 <> pessoa2 ) -- RIA 1
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE medico (
nif,
cedula_profissional NUMBER(10) CONSTRAINT uk_nn_cedula UNIQUE NOT NULL, -- RIA12
--
CONSTRAINT pk_medico PRIMARY KEY ( nif ),
--
CONSTRAINT fk_medico_nif FOREIGN KEY ( nif ) REFERENCES pessoa ( nif ) ON DELETE CASCADE,
--
CONSTRAINT ck_medico_cedulapos CHECK ( cedula_profissional > 0 )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE utente (
nif,
numero_sns NUMBER(10) CONSTRAINT uk_nn_utente_numero_sns UNIQUE NOT NULL, --RIA13
--
CONSTRAINT pk_utente PRIMARY KEY ( nif ),
--
CONSTRAINT fk_utente_nif FOREIGN KEY ( nif ) REFERENCES pessoa ( nif ) ON DELETE CASCADE,
--
CONSTRAINT ck_utente_sns CHECK ( numero_sns > 0 )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE instituicao_saude (
nome       VARCHAR2(50),
telefone   NUMBER(9) CONSTRAINT uk_nn_instituicao_telefone UNIQUE NOT NULL, --RIA11 
--
CONSTRAINT pk_instituicao_nome PRIMARY KEY ( nome ),
--
CONSTRAINT ck_instituicao_telemovel CHECK ( telefone BETWEEN 100000000 AND 999999999 )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE hospital (
nome,
n_camas NUMBER(10) CONSTRAINT nn_hospital_camas NOT NULL,
--
CONSTRAINT pk_hospital PRIMARY KEY ( nome ),
--
CONSTRAINT fk_hospital_nome FOREIGN KEY ( nome ) REFERENCES instituicao_saude ( nome ) ON DELETE CASCADE,
--
CONSTRAINT ck_hospital_n_camas CHECK ( n_camas >= 0 )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE laboratorio (
nome,
licenca_funcionamento NUMBER(10) CONSTRAINT uk_nn_laboratorio_licenca UNIQUE NOT NULL,--RIA14
--
CONSTRAINT pk_laboratorio PRIMARY KEY ( nome ),
--
CONSTRAINT fk_laboratorio_nome FOREIGN KEY ( nome ) REFERENCES instituicao_saude ( nome ) ON DELETE CASCADE,
--
CONSTRAINT ck_laboratorio_licencapos CHECK ( licenca_funcionamento > 0 )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE teste (
nome_instituicao,
n_processo     NUMBER(10) CONSTRAINT nn_teste_n_processo NOT NULL,
data           DATE CONSTRAINT nn_teste_data NOT NULL,
tipo_amostra   VARCHAR2(15) CONSTRAINT nn_teste_tipo_amostra NOT NULL,
utente CONSTRAINT nn_teste_utente NOT NULL,
medico,
resultado      VARCHAR2(15),
--
CONSTRAINT pk_teste PRIMARY KEY ( nome_instituicao,n_processo ),
--
CONSTRAINT fk_teste_nome_instituicao FOREIGN KEY ( nome_instituicao ) REFERENCES instituicao_saude ( nome ) ON DELETE CASCADE,
--
CONSTRAINT ck_teste_n_processo CHECK ( n_processo >= 1 ),
--
CONSTRAINT fk_teste_utente FOREIGN KEY ( utente ) REFERENCES pessoa ( nif ),
--
CONSTRAINT fk_teste_medico FOREIGN KEY ( medico ) REFERENCES pessoa ( nif ),
--
CONSTRAINT ck_teste_noselftest CHECK ( medico <> utente ) -- RIA15
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE sintoma (
nome VARCHAR2(20),
--
CONSTRAINT pk_sintoma PRIMARY KEY ( nome )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE internado_desde (
data,
hospital,
utente,
gravidade_clinica   VARCHAR2(20) CONSTRAINT nn_internado_gravidade NOT NULL,
data_fim            DATE,
sintoma CONSTRAINT nn_internado_sintoma NOT NULL,--Forma de garantir a existencia de 1 sintoma obrigatoriamente com a materia dada e na tabela sintoma com internado guardase todos os outros sintomas associados aos internamentos 
--
CONSTRAINT pk_internado_desde PRIMARY KEY ( hospital,data,utente ),
--
CONSTRAINT fk_internado_desde_data FOREIGN KEY ( data ) REFERENCES data ( data_hora ),
--
CONSTRAINT fk_internado_desde_hospital FOREIGN KEY ( hospital ) REFERENCES hospital ( nome ),
--
CONSTRAINT fk_internado_desde_utente FOREIGN KEY ( utente ) REFERENCES utente ( nif ),
--
CONSTRAINT fk_internado_desde_sintoma FOREIGN KEY ( sintoma ) REFERENCES sintoma ( nome )
);

------------------------------------------------------------------------------------------------------------

CREATE TABLE internado_com_sintoma (
data,
hospital,
utente,
sintoma,
--
CONSTRAINT pk_internado_com_sintoma PRIMARY KEY ( data,hospital,utente,sintoma ),
--
CONSTRAINT fk_com_internamento FOREIGN KEY ( data,hospital,utente ) REFERENCES internado_desde ( data,hospital,utente ),
--
CONSTRAINT fk_com_sintoma FOREIGN KEY ( sintoma ) REFERENCES sintoma ( nome )
);

------------------------------------------------------------------------------------------------------------
-- RIA's não garantidas:
--2. O médico responsável por um teste ao coronavírus tem de trabalhar na instituição de saúde onde foi realizado o teste;
--3. A data de fim de uma quarentena tem de ser posterior à data de início;
--4. A data de fim de um internamento tem de ser posterior à data de início;
--5. A data de início de uma quarentena tem de ser posterior à data de nascimento da pessoa;
--6. A data de início de um internamento tem de ser posterior à data de nascimento do utente;
--7. A data da colheita de um teste tem de ser posterior à data de nascimento do utente;
--8. Num dado momento, o número de utentes internados num hospital tem de ser inferior ou
--igual ao número de camas desse hospital;
--9. Médico OVERLAPS Utente;
--10. Hospital AND Laboratório COVER Instituição de Saúde;
--16. Um teste só pode ter resultado depois de atribuído o médico responsável.

------------------------------------------------------------------------------------------------------------

INSERT INTO local (latitude,longitude,localidade,rua,nporta,codigo_postal)
    VALUES (38.757681,-9.158331,'CAMPO GRANDE','FCUL',6,1749016);
    
INSERT INTO local (latitude,longitude,localidade,rua,nporta,codigo_postal)
    VALUES (38.123875,-9.543654,'CAMPO PEQUENO','Avenida Republica',3,1000082);    
    
INSERT INTO data (data_hora) 
    VALUES ( '06.11.2020 14.30.22' );
    
INSERT INTO data (data_hora) 
    VALUES ( '06.11.2020 14.30.21' );
    
INSERT INTO data (data_hora) 
    VALUES ( '06.11.2020' );
    
INSERT INTO pessoa (nif,nome,sexo,data_nascimento,telemovel,correio_eletronico) 
    VALUES (100000000,'Bruno Cotrim','Masculino','20.09.2001',927144959,'bruno.cotrim1@gmail.com');
    
INSERT INTO pessoa (nif,nome,sexo,data_nascimento,telemovel,correio_eletronico) 
    VALUES (100000001,'Miguel Carvalho','Masculino','14.09.2001',969297151,'miguel.faisca.carvalho@gmail.com');
    
INSERT INTO pessoa (nif,nome,sexo,data_nascimento,telemovel,correio_eletronico) 
    VALUES (100000002,'Raul Matzinger','Masculino','12.05.1998',912425324,'raul.matzinger@gmail.com');

INSERT INTO pessoa (nif,nome,sexo,data_nascimento,telemovel,correio_eletronico) 
    VALUES (100000003,'Joao Ferraz','Masculino','18.07.1998',960343843,'joao.ferraz@gmail.com');
    
INSERT INTO contacto (pessoa1,pessoa2,data,local_latitude,local_longitude) 
    VALUES (100000000,100000001,'06.11.2020 14.30.22',38.757681,-9.158331);
    
INSERT INTO contacto (pessoa1,pessoa2,data,local_latitude,local_longitude) 
    VALUES (100000002,100000003,'06.11.2020 14.30.22',38.757681,-9.158331);
    
INSERT INTO medico (nif,cedula_profissional) 
    VALUES (100000000,123456788);

INSERT INTO medico (nif,cedula_profissional) 
    VALUES (100000001,123456789);

INSERT INTO utente (nif,numero_sns) 
    VALUES (100000002,987654321);

INSERT INTO utente (nif,numero_sns) 
    VALUES (100000003,987654322);

INSERT INTO instituicao_saude (nome,telefone) 
    VALUES ('CUF',210025200);

INSERT INTO instituicao_saude (nome,telefone) 
    VALUES ('Hospital Santa Maria',217805000);

INSERT INTO instituicao_saude (nome,telefone) 
    VALUES ('Hospital Sao Jose',218841000);

INSERT INTO instituicao_saude (nome,telefone) 
    VALUES ('Joaquim Chaves Saude',213520806);

INSERT INTO hospital (nome,n_camas) 
    VALUES ('Hospital Santa Maria',2000);

INSERT INTO hospital (nome,n_camas) 
    VALUES ('Hospital Sao Jose',2000);

INSERT INTO laboratorio (nome,licenca_funcionamento) 
    VALUES ('CUF',123456789);

INSERT INTO laboratorio (nome,licenca_funcionamento) 
    VALUES ('Joaquim Chaves Saude',123456788);

INSERT INTO teste (nome_instituicao,n_processo,data,utente,medico,tipo_amostra)
    VALUES ('CUF',1,'6.11.2020',100000000,100000001,'NARIZ');

INSERT INTO teste (nome_instituicao,n_processo,data,utente,medico,tipo_amostra)
    VALUES ('Joaquim Chaves Saude',1,'6.11.2020',100000003,100000001,'NARIZ');

INSERT INTO teste (nome_instituicao,n_processo,data,utente,medico,tipo_amostra)
    VALUES ('Hospital Sao Jose',2,'6.11.2020',100000003,100000001,'NARIZ');

INSERT INTO teste (nome_instituicao,n_processo,data,utente,medico,tipo_amostra)
    VALUES ('Hospital Santa Maria',3,'6.11.2020',100000003,100000001,'NARIZ');

INSERT INTO sintoma (nome)
    VALUES ('Febre');

INSERT INTO sintoma (nome)
    VALUES ('Tosse');

INSERT INTO internado_desde (data,hospital,utente,gravidade_clinica,sintoma,data_fim)
    VALUES ('6.11.2020','Hospital Sao Jose',100000003,'Muito grave','Febre','6.11.2020');

INSERT INTO internado_desde (data,hospital,utente,gravidade_clinica,sintoma,data_fim)
    VALUES ('6.11.2020','Hospital Sao Jose',100000002,'Muito grave','Tosse','6.11.2020');

INSERT INTO internado_desde (data,hospital,utente,gravidade_clinica,sintoma)
    VALUES ('6.11.2020','Hospital Santa Maria',100000002,'Muito grave','Febre');

INSERT INTO internado_desde (data,hospital,utente,gravidade_clinica,sintoma)
    VALUES ('6.11.2020','Hospital Santa Maria',100000003,'Muito grave','Tosse');

INSERT INTO internado_com_sintoma (data,hospital,utente,sintoma)
    VALUES ('6.11.2020','Hospital Sao Jose',100000003,'Febre');

INSERT INTO internado_com_sintoma (data,hospital,utente,sintoma)
    VALUES ('6.11.2020','Hospital Sao Jose',100000002,'Tosse');

INSERT INTO internado_com_sintoma (data,hospital,utente,sintoma)
    VALUES ('6.11.2020','Hospital Santa Maria',100000002,'Febre');

INSERT INTO internado_com_sintoma (data,hospital,utente,sintoma)
    VALUES ('6.11.2020','Hospital Santa Maria',100000003,'Tosse');

SELECT  *  
FROM data;

SELECT  *  
FROM local;

SELECT  *  
FROM pessoa;

SELECT  * 
FROM contacto;

SELECT  *
FROM medico;

SELECT  * 
FROM utente;

SELECT  *
FROM instituicao_saude;

SELECT  * 
FROM hospital;

SELECT  * 
FROM laboratorio;

SELECT  * 
FROM teste;

SELECT  * 
FROM sintoma;

SELECT  * 
FROM internado_desde;

SELECT  * 
FROM internado_com_sintoma;

    