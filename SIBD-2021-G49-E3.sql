--SIBD 2020/2021 
--Etapa 3 Grupo 49
--Trabalho realizado por: 
--Bruno Cotrim, nº 54406 TP15
--Miguel Carvalho, nº 54399 TP12
--Raul Matzinger, nº 55424 TP15
--Joao Ferraz, nº 49420 TP13
-------------------------------------------------------------------------------------------------------------
/*
1. Número, nome, e idade dos utentes com apelido Nunes, que estão atualmente internados
em hospitais de Lisboa com, pelo menos, o sintoma de tosse. O nome do hospital também
deve ser mostrado, bem como a data de início do internamento.
O resultado deve vir ordenado pelo nome do hospital de forma ascendente, 
idade do utente de forma descendente, e número de utente de forma ascendente.
*/

SELECT U.numero, U.nome, (TO_CHAR(SYSDATE, 'YYYY')-TO_CHAR(nascimento, 'YYYY')) AS idade, H.nome AS nome_hospital, I.desde 
FROM utente U, internamento I, hospital H, com C
WHERE (U.nome LIKE '%Nunes')
AND (H.localidade = 'Lisboa')
AND (U.numero = I.utente)
AND (H.nome = I.hospital)
AND (I.ate IS NULL)
AND (C.utente = I.utente)
AND (C.hospital = I.hospital)
AND (I.desde = C.desde)
AND (C.sintoma = 'Tosse')
ORDER BY nome_hospital ASC,idade DESC,U.numero ASC;

-------------------------------------------------------------------------------------------------------------
/*
2. Número e nome das utentes femininas que foram internadas entre zero e cinco vezes 
em hospitais da sua localidade, e que nunca foram internadas fora dessa localidade. 
O resultado deve vir ordenado de forma ascendente pelo nome e número de utente.
*/

SELECT U.numero AS numero, U.nome AS nome
FROM utente U, internamento I, hospital H
WHERE (U.sexo = 'F')
AND (U.localidade = H.localidade) --A localidade do utente U tem de ser igual a localidade do hospital H onde esta internado I 
AND (H.nome = I.hospital)
AND (I.utente = U.numero)
AND (U.numero NOT IN (SELECT U2.numero --Utente U nao pode estar na tabela dos utentes que ja foram internados fora da localidade a que pertencem 
                        FROM utente U2, internamento I2, hospital H2
                       WHERE (U2.numero = I2.utente)
                         AND (H2.nome = I2.hospital)
                         AND (H2.localidade <> U2.localidade)))
GROUP BY U.numero, U.nome
HAVING (COUNT (U.numero) <= 5) --O utente U tem de ocorrer 5 ou menos vezes na tabela de utentes femininas que foram internadas apenas em hospitais da sua localidade 
UNION --Union dos utentes que foram internados entre 1 a 5 vezes apenas em hospitais da sua localidade com os utentes que nunca foram internados 
SELECT U.numero AS numero,U.nome AS nome
FROM utente U
WHERE (U.sexo = 'F')
AND (U.numero NOT IN (SELECT utente --Vai buscar apenas utentes que nunca estiveram internados
                        FROM internamento))                           
ORDER BY nome ASC, numero ASC;

-------------------------------------------------------------------------------------------------------------
/*
3. Número e nome dos utentes (masculinos ou femininos) nascidos antes de 1950 e que,
desde 2000, estiveram internados em todos os hospitais do Porto com mais camas do que 
a média de camas dos hospitais do país. Assuma que há pelo menos um hospital nessas condições.
O resultado deve vir ordenado de forma ascendente pelo nome e número de utente.
*/

SELECT U.numero, U.nome
FROM utente U, internamento I, hospital H
WHERE (TO_CHAR(U.nascimento, 'YYYY') < 1950)
AND (I.utente = U.numero)
AND (I.hospital = H.nome)
AND (H.localidade = 'Porto')
AND (TO_CHAR(I.desde, 'YYYY') >= 2000)
AND (U.numero NOT IN (SELECT U2.numero
                        FROM utente U2, internamento I2, hospital H2
                       WHERE (U2.numero = I2.utente)
                         AND (H2.nome = I2.hospital)
                         AND (H2.localidade = 'Porto')
                         AND (TO_CHAR(I2.desde, 'YYYY') >= 2000)
                         AND (H2.camas <= (SELECT AVG(H3.camas)
                                             FROM hospital H3)))) 
GROUP BY U.numero, U.nome
HAVING (COUNT(DISTINCT I.hospital) = (SELECT COUNT(*) --Distinct devido a o utente pode ser internado mais que uma vez num hospital resultando em valores repetidos
                                        FROM hospital H4
                                       WHERE (H4.localidade = 'Porto')
                                         AND (H4.camas > (SELECT AVG(H3.camas)
                                                            FROM hospital H3))));


-------------------------------------------------------------------------------------------------------------
/*
4. Nome e número de camas do hospital com o maior número de internamentos em cada ano,
separadamente para utentes femininos e masculinos. No caso de haver mais do que um
hospital nessa condição num ano e para um sexo, devem ser mostrados todos esses hospitais. 
O número de internamentos também deve aparecer no resultado, o qual deve ser ordenado pelo ano de forma descendente, 
e pelo sexo do utente e nome do hospital de forma ascendente. 
Nota: para simplificar, no caso de internamentos que começam num ano e terminam noutro ano, considere apenas o ano menor.
*/

SELECT H.nome, H.camas, COUNT(H.nome) AS n_internamentos, U.sexo, TO_CHAR(I.desde, 'YYYY') AS ano
FROM hospital H, utente U, internamento I
WHERE (I.utente = U.numero)
AND (I.hospital = H.nome)
GROUP BY H.nome, H.camas, U.sexo, TO_CHAR(I.desde, 'YYYY')
HAVING (COUNT(H.nome) = (SELECT MAX(COUNT(H2.nome)) AS max_internamentos
                           FROM hospital H2, utente U2, internamento I2
                          WHERE (I2.utente = U2.numero)
                            AND (I2.hospital = H2.nome)
                            AND (U2.sexo = U.sexo)
                            AND (TO_CHAR(I.desde, 'YYYY') = TO_CHAR(I2.desde, 'YYYY'))
                       GROUP BY H2.nome, H2.camas, U2.sexo))
ORDER BY ano DESC, U.sexo ASC, H.nome ASC;

