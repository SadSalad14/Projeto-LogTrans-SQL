drop database if exists LogTrans;
create database LogTrans;
use LogTrans;

-- tabelas pai
create table locadora (
id_locadora int auto_increment not null primary key,
cnpj char(14) unique not null,
nome varchar(25) not null);

create table cliente (
id_cliente int auto_increment not null primary key,
cnpj char(14) unique not null);

create table fornecedor (
id_fornecedor int auto_increment not null primary key,
nome varchar(25) not null,
cnpj char(14) unique, -- sem not null para a manutenção ser possível por QUALQUER mecânico
tp_servico varchar(55),
telefone char(12) not null);

create table supervisor (
id_supervisor int auto_increment not null primary key,
nome varchar(50) not null,
cpf char(11) unique not null);

create table motorista (
id_motorista int auto_increment not null primary key,
nome varchar(50) not null,
cpf char(11) unique not null,
tp_cnh char(3) not null, -- podendo chegar até a "AE" (moto e veículos articulados, o máximo da cnh brasileira)
validade_cnh date not null, -- not null para a empresa ter uma melhor visão da capacidade dos motoristas
status_ enum('AT', 'NT')); -- ex: motorista x está "AT" (ativo), "NT" (não ativo)
-- fim das tabelas pai

-- tabelas filhas
create table veiculo_locacao (
id_veiculo int auto_increment not null,
placa varchar(7) not null,
status_ char(2) not null, -- ex: veículo operacional "OP" ou não operacional "NP"
fk_locacao int null,
valor int not null,
dat_fim date not null,
primary key (id_veiculo),
foreign key (fk_locacao) references locadora(id_locadora));

create table escala (
id_escala int auto_increment not null primary key,
turno char (10),
fk_supervisor int,
foreign key(fk_supervisor) references supervisor(id_supervisor));

create table cronograma (
dat_saida_agendada date not null primary key,
fk_motorista int,
foreign key (fk_motorista) references motorista(id_motorista));
-- fim

-- tabelas sub-dependentes
create table controle_validade (
id_controle int auto_increment not null primary key,
tipo enum('inspecao', 'treinamento') not null, -- corrigido: era 'teinamento'
data_realizacao date not null,
data_validade date not null,
fk_veiculo int,
fk_motorista int,
foreign key (fk_veiculo) references veiculo_locacao(id_veiculo),
foreign key (fk_motorista) references motorista(id_motorista));

create table viagem (
id_viagem int auto_increment not null primary key,
dat_inicio date not null,
dat_final date not null,
km_inicial int,
km_final int,
fk_veiculo int,
fk_motorista int,
fk_cronograma date,
foreign key (fk_veiculo) references veiculo_locacao(id_veiculo),
foreign key (fk_motorista) references motorista(id_motorista),
foreign key (fk_cronograma) references cronograma(dat_saida_agendada));

create table manutencao (
id_manutencao int auto_increment not null primary key,
tipo enum('preventiva', 'não planejada'),
custo decimal(19,3),
dat_inicio date not null,
dat_fim date not null,
fk_veiculo int,
fk_fornecedor int,
foreign key (fk_veiculo) references veiculo_locacao(id_veiculo),
foreign key (fk_fornecedor) references fornecedor(id_fornecedor));

create table abastecimento (
id_abastecimento int auto_increment not null primary key,
qtd_litros decimal(4,2) not null,
valor decimal(5,2) not null,
tp_combustível enum('diesel', 'gasolina', 'etanol', 'álcool') not null,
data_ date not null,
fk_viagem int,
foreign key (fk_viagem) references viagem(id_viagem));

create table telemetria (
id_telemetria int auto_increment not null primary key,
tp_evento enum('acidente', 'falha mecânica', 'furto'),
data_ date not null,
consumo_l decimal(4,2),
fk_viagem int,
foreign key (fk_viagem) references viagem(id_viagem));

create table custo_viagem (
id_custo int auto_increment not null primary key,
tipo enum('hospedagem', 'multa', 'pedagio'),
valor decimal(5,2),
data_ date not null,
fk_viagem int,
foreign key (fk_viagem) references viagem(id_viagem));

create table carga (
id_carga int auto_increment not null primary key,
tipo enum('bens', 'equipamentos', 'material'),
peso_kg int,
volume_l int,
fk_viagem int,
fk_cliente int,
foreign key (fk_viagem) references viagem(id_viagem),
foreign key (fk_cliente) references cliente(id_cliente));

create table peca (
id_peca int auto_increment not null primary key,
descricao varchar(100),
fk_manutencao int,
foreign key (fk_manutencao) references manutencao(id_manutencao));

create table supervisiona (
fk_supervisor int,
fk_manutencao int,
foreign key (fk_supervisor) references supervisor(id_supervisor),
foreign key (fk_manutencao) references manutencao(id_manutencao));

-- dados para demonstração
-- locadoras
insert into locadora (cnpj, nome) values
('12345678000190', 'Locadora Norte'),
('98765432000110', 'Frotamax Ltda');

-- clientes
insert into cliente (cnpj) values
('11111111000101'),
('22222222000102'),
('33333333000103');

-- fornecedores (para consulta 5: sla por fornecedor)
insert into fornecedor (nome, cnpj, tp_servico, telefone) values
('Mecânica Central', '44444444000104', 'manutenção geral',    '081999990001'),
('Auto Peças Silva', '55555555000105', 'troca de peças',      '081999990002'),
('Borracharia Rex',  '66666666000106', 'pneus e suspensão',   '081999990003');

-- supervisores
insert into supervisor (nome, cpf) values
('Carlos Menezes',  '10010010001'),
('Fernanda Rocha',  '20020020002');

-- motoristas (para consulta 3: eco-driving)
insert into motorista (nome, cpf, tp_cnh, validade_cnh, status_) values
('João Alves',      '30030030003', 'C',  '2026-08-15', 'AT'),
('Paulo Souza',     '40040040004', 'CE', '2025-06-10', 'AT'), -- cnh vencendo em breve (consulta 4)
('Maria Lemos',     '50050050005', 'C',  '2027-01-20', 'AT'),
('Ricardo Farias',  '60060060006', 'CE', '2026-12-05', 'AT'),
('Andréia Costa',   '70070070007', 'C',  '2025-05-30', 'AT'); -- cnh vencida (consulta 4)

-- veículos (mistura de próprios e locados)
insert into veiculo_locacao (placa, status_, fk_locacao, valor, dat_fim) values
('ABC1D23', 'OP', 1,    3500, '2026-12-31'), -- locado: locadora norte
('DEF2E34', 'OP', 1,    4000, '2026-10-15'), -- locado: locadora norte
('GHI3F45', 'OP', 2,    2800, '2026-09-01'), -- locado: frotamax
('JKL4G56', 'OP', null, 0,    '2099-12-31'), -- próprio (sem locadora)
('MNO5H67', 'NP', null, 0,    '2099-12-31'); -- próprio, em manutenção

-- escalas
insert into escala (turno, fk_supervisor) values
('manhã',  1),
('tarde',  2),
('noturno',1);

-- cronogramas
insert into cronograma (dat_saida_agendada, fk_motorista) values
('2025-06-01', 1),
('2025-07-10', 2),
('2025-08-05', 3),
('2025-09-12', 4),
('2025-10-20', 5),
('2025-11-03', 1),
('2025-12-15', 2),
('2026-01-08', 3),
('2026-02-14', 4),
('2026-03-22', 5),
('2026-04-10', 1),
('2026-05-01', 2);

-- controle de validade (para consulta 4: conformidade)
-- inspeções de veículos
insert into controle_validade (tipo, data_realizacao, data_validade, fk_veiculo, fk_motorista) values
('inspecao', '2025-05-01', '2026-05-01', 1, null), -- vencida ontem
('inspecao', '2025-06-01', '2026-06-01', 2, null), -- vence em ~20 dias
('inspecao', '2025-04-01', '2026-04-01', 3, null), -- vencida há um mês
('inspecao', '2025-08-01', '2026-08-01', 4, null), -- ok
-- treinamentos de motoristas
('treinamento', '2025-04-10', '2026-04-10', null, 1), -- vencido
('treinamento', '2025-05-20', '2026-05-20', null, 2), -- vence em ~9 dias
('treinamento', '2025-09-01', '2026-09-01', null, 3), -- ok
('treinamento', '2025-07-15', '2026-07-15', null, 4); -- ok

-- viagens (últimos 12 meses — para consultas 1, 2 e 3)
insert into viagem (dat_inicio, dat_final, km_inicial, km_final, fk_veiculo, fk_motorista, fk_cronograma) values
('2025-06-01', '2025-06-03', 10000, 10850, 1, 1, '2025-06-01'),
('2025-07-10', '2025-07-12', 10850, 11600, 2, 2, '2025-07-10'),
('2025-08-05', '2025-08-07', 20000, 20900, 3, 3, '2025-08-05'),
('2025-09-12', '2025-09-14', 11600, 12500, 2, 4, '2025-09-12'),
('2025-10-20', '2025-10-22', 12500, 13400, 2, 5, '2025-10-20'),
('2025-11-03', '2025-11-05', 13400, 14250, 1, 1, '2025-11-03'),
('2025-12-15', '2025-12-17', 20900, 21700, 3, 2, '2025-12-15'),
('2026-01-08', '2026-01-10', 14250, 15100, 1, 3, '2026-01-08'),
('2026-02-14', '2026-02-16', 21700, 22600, 3, 4, '2026-02-14'),
('2026-03-22', '2026-03-24', 15100, 15980, 1, 5, '2026-03-22'),
('2026-04-10', '2026-04-12', 22600, 23500, 3, 1, '2026-04-10'),
('2026-05-01', '2026-05-03', 15980, 16800, 1, 2, '2026-05-01');

-- abastecimentos (para consultas 1 e 3: custo/km e eco-driving)
insert into abastecimento (qtd_litros, valor, tp_combustível, data_, fk_viagem) values
(80.00, 560.00, 'diesel', '2025-06-01', 1),
(75.00, 525.00, 'diesel', '2025-07-10', 2),
(90.00, 630.00, 'diesel', '2025-08-05', 3),
(85.00, 595.00, 'diesel', '2025-09-12', 4),
(78.00, 546.00, 'diesel', '2025-10-20', 5),
(82.00, 574.00, 'diesel', '2025-11-03', 6),
(88.00, 616.00, 'diesel', '2025-12-15', 7),
(79.00, 553.00, 'diesel', '2026-01-08', 8),
(92.00, 644.00, 'diesel', '2026-02-14', 9),
(81.00, 567.00, 'diesel', '2026-03-22', 10),
(87.00, 609.00, 'diesel', '2026-04-10', 11),
(83.00, 581.00, 'diesel', '2026-05-01', 12);

-- telemetria (para consulta 3: eco-driving — eventos associados a motoristas fora do padrão)
insert into telemetria (tp_evento, data_, consumo_l, fk_viagem) values
('falha mecânica', '2025-07-11', 12.50, 2),
('acidente',       '2025-10-21', 15.00, 5),
('falha mecânica', '2026-02-15', 14.20, 9);

-- custos por viagem (para consulta 1: decomposição custo/km)
insert into custo_viagem (tipo, valor, data_, fk_viagem) values
('pedagio', 45.00, '2025-06-01', 1),
('pedagio', 45.00, '2025-07-10', 2),
('multa',  180.00, '2025-10-20', 5), -- multa associada ao acidente de telemetria
('pedagio', 45.00, '2025-11-03', 6),
('pedagio', 60.00, '2025-12-15', 7),
('pedagio', 45.00, '2026-01-08', 8),
('pedagio', 60.00, '2026-02-14', 9),
('multa',  250.00, '2026-02-14', 9),
('pedagio', 45.00, '2026-03-22', 10),
('pedagio', 60.00, '2026-04-10', 11),
('pedagio', 45.00, '2026-05-01', 12);

-- cargas (para consulta 3: eco-driving ajustado por carga)
insert into carga (tipo, peso_kg, volume_l, fk_viagem, fk_cliente) values
('bens',        8500,  12000, 1,  1),
('equipamentos',6200,   8000, 2,  2),
('material',   12000,  15000, 3,  3),
('bens',        7800,  11000, 4,  1),
('equipamentos',9500,  13000, 5,  2),
('bens',        8200,  11500, 6,  3),
('material',   11500,  14500, 7,  1),
('bens',        8000,  11200, 8,  2),
('material',   12500,  15500, 9,  3),
('equipamentos',7200,   9500, 10, 1),
('material',   11000,  14000, 11, 2),
('bens',        8800,  12200, 12, 3);

-- manutenções (para consultas 2 e 5: falha crônica e sla por fornecedor)
insert into manutencao (tipo, custo, dat_inicio, dat_fim, fk_veiculo, fk_fornecedor) values
-- veículo 2: 3x a mesma peça em 90 dias (consulta 2 — falha crônica)
('não planejada', 1200.000, '2026-02-01', '2026-02-03', 2, 1),
('não planejada',  950.000, '2026-03-10', '2026-03-11', 2, 1),
('não planejada', 1100.000, '2026-04-20', '2026-04-22', 2, 1),
-- manutenções variadas para sla (consulta 5)
('preventiva',     800.000, '2025-08-10', '2025-08-11', 1, 2),
('não planejada', 2300.000, '2025-10-05', '2025-10-08', 3, 3),
-- retrabalho: mesma peça no veículo 3 em menos de 30 dias (consulta 5)
('não planejada', 1500.000, '2026-01-05', '2026-01-06', 3, 2),
('não planejada', 1480.000, '2026-01-28', '2026-01-29', 3, 2),
-- manutenção do veículo 5 (parado — consulta 2)
('não planejada', 3200.000, '2026-04-01', '2026-05-10', 5, 1);

-- peças (para consulta 2: mesmo componente recorrente | consulta 5: retrabalho)
insert into peca (descricao, fk_manutencao) values
('filtro de óleo',      1), -- veículo 2 — ocorrência 1
('filtro de óleo',      2), -- veículo 2 — ocorrência 2
('filtro de óleo',      3), -- veículo 2 — ocorrência 3 (falha crônica confirmada)
('pastilha de freio',   4),
('correia dentada',     5),
('bomba d água',        6), -- veículo 3 — ocorrência 1
('bomba d água',        7), -- veículo 3 — retrabalho em 23 dias (consulta 5)
('motor de arranque',   8);

-- supervisiona
insert into supervisiona (fk_supervisor, fk_manutencao) values
(1, 1),(1, 2),(1, 3),
(2, 4),(2, 5),(2, 6),(2, 7),
(1, 8);

-- consultas (apenas as 5 pedidas no documento .pdf do projeto)
-- 1. Custo por km por veículo (últimos 12 meses)
--    Ranking dos 10 piores veículos
SELECT 
    v.fk_veiculo,
    SUM(a.valor) / SUM(v.km_final - v.km_inicial) AS custo_combustivel_km,
    SUM(m.custo) / SUM(v.km_final - v.km_inicial) AS custo_manutencao_km,
    SUM(cv.valor) / SUM(v.km_final - v.km_inicial) AS custo_multa_pedagio_km,
    (SUM(a.valor) + SUM(m.custo) + SUM(cv.valor)) / SUM(v.km_final - v.km_inicial) AS custo_total_km
FROM viagem v
LEFT JOIN abastecimento a ON a.fk_viagem = v.id_viagem
LEFT JOIN manutencao m ON m.fk_veiculo = v.fk_veiculo
LEFT JOIN custo_viagem cv ON cv.fk_viagem = v.id_viagem
WHERE v.dat_inicio >= '2025-06-01'
GROUP BY v.fk_veiculo
ORDER BY custo_total_km DESC
LIMIT 10;

-- 2. Falha crônica: veículos com 3+ manutenções do mesmo componente em 90 dias
SELECT 
    m.fk_veiculo,
    p.descricao AS componente,
    COUNT(*) AS qtd_manutencoes,
    SUM(m.custo) AS custo_total,
    DATEDIFF(MAX(m.dat_fim), MIN(m.dat_inicio)) AS dias_entre_primeira_ultima
FROM manutencao m
JOIN peca p ON p.fk_manutencao = m.id_manutencao
WHERE m.tipo = 'não planejada'
GROUP BY m.fk_veiculo, p.descricao
HAVING COUNT(*) >= 3
   AND DATEDIFF(MAX(m.dat_inicio), MIN(m.dat_inicio)) <= 90
ORDER BY qtd_manutencoes DESC;

-- 3. Eco-driving: consumo por motorista (litros/km)
--    Listar os 3 piores motoristas (maior consumo)
SELECT 
    mo.id_motorista,
    mo.nome,
    SUM(a.qtd_litros) / SUM(v.km_final - v.km_inicial) AS consumo_litros_por_km,
    COUNT(DISTINCT v.id_viagem) AS total_viagens,
    AVG(c.peso_kg) AS carga_media_kg
FROM motorista mo
JOIN viagem v ON v.fk_motorista = mo.id_motorista
JOIN abastecimento a ON a.fk_viagem = v.id_viagem
LEFT JOIN carga c ON c.fk_viagem = v.id_viagem
WHERE mo.status_ = 'AT'
GROUP BY mo.id_motorista, mo.nome
ORDER BY consumo_litros_por_km DESC
LIMIT 3;


-- 4. Conformidade: documentos vencidos ou próximos do vencimento (30 dias)
-- Motoristas com CNH vencida ou próxima
SELECT 
    'MOTORISTA' AS tipo,
    m.nome,
    'CNH' AS documento,
    m.validade_cnh AS data_validade,
    DATEDIFF(m.validade_cnh, CURDATE()) AS dias_restantes,
    CASE 
        WHEN DATEDIFF(m.validade_cnh, CURDATE()) < 0 THEN 'VENCIDO'
        ELSE 'VENCE EM 30 DIAS'
    END AS situacao
FROM motorista m
WHERE DATEDIFF(m.validade_cnh, CURDATE()) <= 30

UNION ALL

-- Veículos com inspeção vencida ou próxima
SELECT 
    'VEÍCULO' AS tipo,
    vl.placa,
    cv.tipo AS documento,
    cv.data_validade,
    DATEDIFF(cv.data_validade, CURDATE()) AS dias_restantes,
    CASE 
        WHEN DATEDIFF(cv.data_validade, CURDATE()) < 0 THEN 'VENCIDO'
        ELSE 'VENCE EM 30 DIAS'
    END AS situacao
FROM controle_validade cv
JOIN veiculo_locacao vl ON vl.id_veiculo = cv.fk_veiculo
WHERE cv.tipo = 'inspecao'
  AND DATEDIFF(cv.data_validade, CURDATE()) <= 30

UNION ALL

-- Motoristas com treinamento vencido ou próximo
SELECT 
    'MOTORISTA' AS tipo,
    m.nome,
    cv.tipo AS documento,
    cv.data_validade,
    DATEDIFF(cv.data_validade, CURDATE()) AS dias_restantes,
    CASE 
        WHEN DATEDIFF(cv.data_validade, CURDATE()) < 0 THEN 'VENCIDO'
        ELSE 'VENCE EM 30 DIAS'
    END AS situacao
FROM controle_validade cv
JOIN motorista m ON m.id_motorista = cv.fk_motorista
WHERE cv.tipo = 'treinamento'
  AND DATEDIFF(cv.data_validade, CURDATE()) <= 30

ORDER BY dias_restantes;

-- 5. SLA de manutenção por fornecedor, tempo médio, custo médio e taxa de retrabalho
SELECT 
    f.nome AS fornecedor,
    COUNT(m.id_manutencao) AS total_os,
    AVG(DATEDIFF(m.dat_fim, m.dat_inicio)) AS tempo_medio_dias,
    AVG(m.custo) AS custo_medio,
    -- Taxa de retrabalho: manutenções do mesmo veículo com mesmo componente em até 30 dias
    (
        SELECT COUNT(DISTINCT m2.id_manutencao)
        FROM manutencao m2
        JOIN peca p2 ON p2.fk_manutencao = m2.id_manutencao
        WHERE m2.fk_fornecedor = m.fk_fornecedor
          AND EXISTS (
              SELECT 1 FROM manutencao m3
              JOIN peca p3 ON p3.fk_manutencao = m3.id_manutencao
              WHERE m3.fk_veiculo = m2.fk_veiculo
                AND m3.id_manutencao < m2.id_manutencao
                AND p3.descricao = p2.descricao
                AND DATEDIFF(m2.dat_inicio, m3.dat_inicio) <= 30
          )
    ) / COUNT(m.id_manutencao) * 100 AS taxa_retrabalho_percentual
FROM fornecedor f
JOIN manutencao m ON m.fk_fornecedor = f.id_fornecedor
GROUP BY f.id_fornecedor, f.nome
ORDER BY taxa_retrabalho_percentual DESC;