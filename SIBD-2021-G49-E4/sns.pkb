--SIBD 2020/2021 
--Etapa 3 Grupo 49
--Trabalho realizado por: 
--Bruno Cotrim, nº 54406 TP15
--Miguel Carvalho, nº 54399 TP12
--Raul Matzinger, nº 55424 TP15
--Joao Ferraz, nº 49420 TP13
--------------------------------------------------------
--  DDL for Package Body SNS
--------------------------------------------------------

  CREATE OR REPLACE PACKAGE BODY SNS IS
    
    FUNCTION regista_utente(
        nome_in IN utente.nome%TYPE, 
        sexo_in IN utente.sexo%TYPE,
        nascimento_in IN utente.nascimento%TYPE, 
        localidade_in IN utente.localidade%TYPE)
        RETURN NUMBER 
    IS 
        numero_utente utente.numero%TYPE;
    BEGIN 
        numero_utente := SEQ_NUMERO_UTENTE.nextval;
        INSERT INTO utente(numero,nome,sexo,nascimento,localidade)
        VALUES (numero_utente,nome_in,sexo_in,nascimento_in,localidade_in);  
        RETURN numero_utente;   
    EXCEPTION
		WHEN DUP_VAL_ON_INDEX THEN
			RAISE_APPLICATION_ERROR (-20001, 'O numero de SNS dado ja existe');
    END regista_utente;

    PROCEDURE  regista_hospital (
        nome_in    IN hospital.nome%TYPE,
        localidade_in       IN hospital.localidade%TYPE,
        camas_in IN hospital.camas%TYPE)
    IS
        n_internamentos_atual NUMBER;
        n_camas_atual NUMBER;
    BEGIN
        SELECT COUNT (*) INTO n_internamentos_atual
        FROM internamento I,utente U
        WHERE (I.utente = U.numero)
        AND (I.hospital = nome_in)
        AND (I.ate IS NULL);

        SELECT H1.camas INTO n_camas_atual
        FROM hospital H1
        WHERE (H1.nome = nome_in);

        IF(camas_in>n_internamentos_atual)
        THEN
        UPDATE hospital
        SET hospital.localidade = localidade_in, hospital.camas = camas_in
        WHERE hospital.nome = nome_in;
        ELSE RAISE_APPLICATION_ERROR(-20000, 
                              'Novo numero de camas tem de ser superior aos internamentos atuais');
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN      
            INSERT INTO hospital
            VALUES(nome_in,localidade_in,camas_in);
    END regista_hospital;


     PROCEDURE inicia_internamento(
        utente_in IN internamento.utente%TYPE, 
        hospital_in IN internamento.hospital%TYPE, 
        sintomas_in IN com.sintoma%TYPE)
     IS
        sintomas_copy com.sintoma%TYPE := sintomas_in;
        data_internamento DATE := SYSDATE;
        n_int_atual NUMBER;
        n_camas_hospital NUMBER;
        sintoma_temp com.sintoma%TYPE;
        virgula_index NUMBER;
        possivel_internamento NUMBER;
     BEGIN
        SELECT COUNT(*) INTO n_int_atual
        FROM internamento I,utente U
        WHERE (I.hospital = hospital_in)
        AND (U.numero = I.utente)
        AND (I.ate IS NULL);
        
        SELECT camas INTO n_camas_hospital
        FROM hospital H
        WHERE(H.nome = hospital_in);
        
        SELECT COUNT(*) INTO possivel_internamento
        FROM internamento I,hospital H
        WHERE(I.utente = utente_in)
        AND (H.nome = I.hospital)
        AND (I.ate IS NULL);

        IF(possivel_internamento = 0) THEN
        IF( n_int_atual < n_camas_hospital) THEN 
        INSERT INTO internamento(utente,hospital,desde)
        VALUES (utente_in,hospital_in,data_internamento);
        WHILE LENGTH(sintomas_copy)>0  LOOP 
            virgula_index := INSTR(sintomas_copy, ',');
            IF(virgula_index = 0)
            THEN sintoma_temp:=sintomas_copy;
                sintomas_copy:='';
            ELSE  sintoma_temp:=SUBSTR(sintomas_copy,1,INSTR(sintomas_copy, ',') -1);  
            sintomas_copy := SUBSTR(sintomas_copy,virgula_index+1, LENGTH(sintomas_copy));
            END IF;
            INSERT INTO com(utente,hospital,desde,sintoma)
            VALUES(utente_in,hospital_in,data_internamento,sintoma_temp);
        END LOOP; 
        ELSE RAISE_APPLICATION_ERROR(-20002,'O numero de camas do hospital ja atingiu o seu limite maximo');
        END IF;
        ELSE RAISE_APPLICATION_ERROR(-20005, 'O utente ja se encontra internado num hospital');
        END IF;
          EXCEPTION WHEN NO_DATA_FOUND THEN	
					RAISE_APPLICATION_ERROR(-20009,'O hospital dado nao esta registado na base de dados');
                    WHEN OTHERS THEN 
                    IF(SQLERRM LIKE '%FK_INTERNAMENTO_UTENTE%') THEN 
                    RAISE_APPLICATION_ERROR(-20003, 'O utente dado nao esta registado na base de dados'); 
                    END IF;
                    IF(SQLERRM LIKE '%PK_COM%')THEN
                    RAISE_APPLICATION_ERROR(-20004, 'Lista de sintomas apresenta valores repetidos'); 
                    ELSE RAISE;
                    END IF;
     END inicia_internamento;

    PROCEDURE termina_internamento(
             utente_in IN internamento.utente%TYPE, 
             hospital_in IN internamento.hospital%TYPE)
    IS
        data_fim DATE := SYSDATE;
        inicio_int_atual internamento.desde%TYPE;
    BEGIN
        SELECT I.desde INTO inicio_int_atual
        FROM internamento I
        WHERE (I.utente = utente_in)
        AND(I.hospital = hospital_in)
        AND(I.ate IS NULL);
            
        UPDATE internamento
        SET internamento.ate = data_fim
        WHERE internamento.utente = utente_in
        AND (internamento.hospital = hospital_in);
        
    EXCEPTION WHEN NO_DATA_FOUND THEN	
					RAISE_APPLICATION_ERROR(-20006,'O utente nao se encontra internado no hospital dado ou o hospital nao existe');
                    WHEN TOO_MANY_ROWS THEN  
                    RAISE_APPLICATION_ERROR(-20007,'Foram introduzidos manualmente mais do que um internamento sem data de fim relativo a este utente.');
    END termina_internamento;



    PROCEDURE remove_internamentos(    
        utente_in IN internamento.utente%TYPE,
        hospital_in IN internamento.hospital%TYPE)
    IS 
    BEGIN 
        IF(utente_in IS NOT NULL AND hospital_in IS NOT NULL)--remover internamentos do utente no hospital e os seus sintomas
        THEN
            DELETE FROM com WHERE (com.utente = utente_in) AND (com.hospital = hospital_in);
            DELETE FROM internamento WHERE (internamento.utente = utente_in) AND (internamento.hospital = hospital_in);
        ELSIF(utente_in IS NULL AND hospital_in IS NOT NULL)--remover internamentos do hospital e sintomas relativos a internamentos do hospital 
        THEN
            DELETE FROM com WHERE(com.hospital = hospital_in);
            DELETE FROM internamento WHERE(internamento.hospital = hospital_in);
        ELSIF(utente_in IS NOT NULL AND hospital_in IS NULL)--remover todos internamentos do utente e os seus sintomas 
        THEN 
            DELETE FROM com WHERE(com.utente = utente_in);
            DELETE FROM internamento WHERE(internamento.utente = utente_in);
            ELSIF(utente_in IS  NULL AND hospital_in IS  NULL)--remover todos os internamentos e sintomas 
        THEN
            DELETE FROM com;
            DELETE FROM internamento;
        END IF;
     END remove_internamentos;

     PROCEDURE  remove_hospital(nome_in IN hospital.nome%TYPE)
     IS 
     BEGIN 
         IF(nome_in IS NULL)
        THEN RAISE_APPLICATION_ERROR(-20006, 'Deve ser dado o nome de um hospital como parametro'); 
         ELSE
            sns.remove_internamentos('',nome_in);
            DELETE FROM hospital WHERE (nome_in = hospital.nome);
        END IF;
        END remove_hospital;

      PROCEDURE remove_utente(numero_in utente.numero%TYPE)
      IS 
      BEGIN
        IF(numero_in IS NULL)
        THEN RAISE_APPLICATION_ERROR(-20007, 'Deve ser dado um numero de utente como parametro');
        ELSE
            sns.remove_internamentos(numero_in,'');
            DELETE FROM utente WHERE (utente.numero = numero_in);
           END IF;
      END remove_utente;


    FUNCTION lista_internamentos(
        utente_in IN internamento.utente%TYPE, 
        sintoma_in IN com.sintoma%TYPE)
        RETURN SYS_REFCURSOR
    IS
        c_int SYS_REFCURSOR;
    BEGIN 
        OPEN c_int FOR SELECT U.numero,U.nome,H.nome,H.localidade,I.desde,I.ate
                        FROM internamento I,utente U,hospital H
                        WHERE (I.utente = utente_in)
                        AND (U.numero = utente_in)
                        AND (I.hospital = H.nome)
                        AND (I.desde IN (SELECT C.desde
                                         FROM com C
                                         WHERE (C.utente = utente_in)
                                         AND (C.sintoma LIKE sintoma_in)));

        RETURN c_int;
    END lista_internamentos;

END SNS;

/
