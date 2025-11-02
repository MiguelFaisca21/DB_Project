--SIBD 2020/2021 
--Etapa 3 Grupo 49
--Trabalho realizado por: 
--Bruno Cotrim, nº 54406 TP15
--Miguel Carvalho, nº 54399 TP12
--Raul Matzinger, nº 55424 TP15
--Joao Ferraz, nº 49420 TP13
--------------------------------------------------------
--  DDL for Package SNS
--------------------------------------------------------

CREATE OR REPLACE PACKAGE SNS IS
  
    FUNCTION regista_utente(
        nome_in IN utente.nome%TYPE, 
        sexo_in IN utente.sexo%TYPE,
        nascimento_in IN utente.nascimento%TYPE, 
        localidade_in IN utente.localidade%TYPE)
        RETURN NUMBER;

    PROCEDURE regista_hospital (
        nome_in     IN hospital.nome%TYPE,
        localidade_in       IN hospital.localidade%TYPE,
        camas_in IN hospital.camas%TYPE);

     PROCEDURE inicia_internamento(
        utente_in IN internamento.utente%TYPE, 
        hospital_in IN internamento.hospital%TYPE, 
        sintomas_in IN com.sintoma%TYPE);

    PROCEDURE termina_internamento(
        utente_in IN internamento.utente%TYPE, 
        hospital_in IN internamento.hospital%TYPE);

      PROCEDURE remove_internamentos(    
        utente_in IN internamento.utente%TYPE,
        hospital_in IN internamento.hospital%TYPE);

     PROCEDURE  remove_hospital(nome_in IN hospital.nome%TYPE);

     PROCEDURE remove_utente(numero_in utente.numero%TYPE);

    FUNCTION lista_internamentos(
        utente_in IN internamento.utente%TYPE, 
        sintoma_in IN com.sintoma%TYPE)
    RETURN SYS_REFCURSOR;
    
END SNS;
/
