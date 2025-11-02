--SIBD 2020/2021 
--Etapa 3 Grupo 49
--Trabalho realizado por: 
--Bruno Cotrim, nº 54406 TP15
--Miguel Carvalho, nº 54399 TP12
--Raul Matzinger, nº 55424 TP15
--Joao Ferraz, nº 49420 TP13
--------------------------------------------------------
-- Demonstration Script 
--------------------------------------------------------
ALTER SESSION SET NLS_DATE_FORMAT='DD.MM.YYYY';
SET SERVEROUTPUT ON;

DROP SEQUENCE seq_numero_utente;

CREATE SEQUENCE seq_numero_utente
INCREMENT BY 1 MAXVALUE 999999999 NOCYCLE;

DECLARE
nmrUtenteUm NUMBER;
nmrUtenteDois NUMBER;
nmrUtenteTres NUMBER;
nmrUtenteQuatro NUMBER;
c_com SYS_REFCURSOR;
unumero utente.numero%TYPE;
unome utente.nome%TYPE;
hnome   hospital.nome%TYPE;
hlocalidade hospital.localidade%TYPE;
idesde internamento.desde%TYPE;
iate internamento.ate%TYPE;
BEGIN
dbms_output.put_line('------------------------------------------------------------------------------------------------------------------------------------------------------------');
nmrUtenteUm:= sns.regista_utente('Paula Lisboa','F','20.05.1995','Porto');
dbms_output.put_line('Foi inserido o utente com o nome Paula Lisboa e numero ' ||nmrUtenteUm);
nmrUtenteDois:=sns.regista_utente('Paulo Lisboa','M','20.05.1980','Porto');
dbms_output.put_line('Foi inserido o utente com o nome Paulo Lisboa e numero ' ||nmrUtenteDois);
nmrUtenteTres:=sns.regista_utente('Mario Lopes','M','20.05.1980','Porto');
dbms_output.put_line('Foi inserido o utente com o nome Paulo Lisboa e numero ' ||nmrUtenteTres);
nmrUtenteQuatro:=sns.regista_utente('Maria Alberta','F','20.05.1980','Porto');
dbms_output.put_line('Foi inserido o utente com o nome Paulo Lisboa e numero ' ||nmrUtenteQuatro);
dbms_output.put_line('------------------------------------------------------------------------------------------------------------------------------------------------------------');
sns.regista_hospital('CUF','Lisboa',3);
dbms_output.put_line('Foi inserido o hospital CUF e tem 3 camas');
sns.regista_hospital('CUF','Parque das Nacoes',4);
dbms_output.put_line('Foi atualizado o numero de camas da CUF para 2 e o local para Parque das Nacoes');
sns.regista_hospital('Santa Maria','Campo Grande',3);
dbms_output.put_line('------------------------------------------------------------------------------------------------------------------------------------------------------------');
sns.inicia_internamento(1,'CUF','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 1 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
sns.inicia_internamento(2,'Santa Maria','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 2 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
sns.inicia_internamento(3,'CUF','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 3 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
sns.inicia_internamento(4,'Santa Maria','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 4 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('------------------------------------------------------------------------------------------------------------------------------------------------------------');
SLEEP(2000);
sns.termina_internamento(1,'CUF');
sns.remove_internamentos(1,'CUF');
dbms_output.put_line('Foram removidos os internamentos do utente 1 na CUF');
sns.remove_internamentos(2,'Santa Maria');
dbms_output.put_line('Foram removidos os internamentos do utente 2 em Santa Maria');
sns.remove_internamentos('','Santa Maria');
dbms_output.put_line('Foram removidos os internamentos de todos os utentes de Santa Maria');
sns.remove_internamentos(3,'');
dbms_output.put_line('Foram removidos os internamentos do utente 3 em todos os hospitais');
sns.inicia_internamento(4,'Santa Maria','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 4 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
sns.remove_internamentos('','');
dbms_output.put_line('Remove todos os internamentos');
dbms_output.put_line('------------------------------------------------------------------------------------------------------------------------------------------------------------');
sns.inicia_internamento(1,'CUF','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 1 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
sns.inicia_internamento(2,'Santa Maria','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 2 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
SLEEP(2000);
sns.termina_internamento(2,'Santa Maria');
sns.inicia_internamento(2,'CUF','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 2 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
sns.inicia_internamento(4,'Santa Maria','Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('Foi iniciado um internamento para o utente 4 com os sintomas- Febre,Tosse seca,Conjuntivite,Cansaco');
dbms_output.put_line('------------------------------------------------------------------------------------------------------------------------------------------------------------');
dbms_output.put_line('Lista de internamentos do utente 2 com Febre');
c_com := sns.lista_internamentos(2,'Febre');

LOOP
    FETCH
        c_com
    INTO
        unumero,
        unome,
        hnome,
        hlocalidade,
        idesde,
        iate;
    EXIT
    WHEN c_com%notfound;
    dbms_output.put_line(unumero || ' - ' || unome || ' - ' ||    hnome || ' ' || hlocalidade || ' - ' ||    idesde  || ' - ' ||  iate);
END LOOP;
-- close the cursor
CLOSE c_com;

END;
/

SELECT * FROM utente;
SELECT * FROM hospital;
SELECT * FROM internamento;
SELECT * FROM com;

BEGIN
sns.remove_hospital('CUF');
sns.remove_hospital('Santa Maria');
sns.remove_utente(1);
sns.remove_utente(2);
sns.remove_utente(3);
sns.remove_utente(4);
dbms_output.put_line('Informacao restante das tabelas foi removido');
END;
/

COMMIT;