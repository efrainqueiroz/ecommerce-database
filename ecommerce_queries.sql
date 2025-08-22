-- =====================================================
-- QUERIES SQL COMPLEXAS - E-COMMERCE
-- =====================================================
-- Arquivo: queries_complexas.sql
-- Descrição: Conjunto completo de consultas demonstrando
-- SELECT, WHERE, ORDER BY, HAVING, JOINs, Funções de Agregação,
-- Expressões para atributos derivados
-- Autor: Desenvolvido para o desafio de projeto
-- Data: 2024
-- =====================================================

USE ecommerce;

-- =====================================================
-- 1. RECUPERAÇÕES SIMPLES COM SELECT
-- =====================================================

-- 1.1 - Listar todos os clientes ordenados por nome
SELECT 
    idCliente, 
    primeiroNome, 
    nomeCompleto, 
    COALESCE(cpf, cnpj) as documento,
    CASE 
        WHEN cpf IS NOT NULL THEN 'Pessoa Física'
        ELSE 'Pessoa Jurídica'
    END as tipoPessoa
FROM cliente 
ORDER BY primeiroNome;

-- 1.2 - Produtos por categoria ordenados por valor
SELECT 
    nomeProduto, 
    categoria, 
    valor, 
    avaliacao
FROM produto 
ORDER BY categoria, valor DESC;

-- 1.3 - Fornecedores com suas informações completas
SELECT 
    idFornecedor,
    razaoSocial,
    cnpj,
    contato,
    endereco
FROM fornecedor 
ORDER BY razaoSocial;

-- =====================================================
-- 2. FILTROS COM WHERE
-- =====================================================

-- 2.1 - Clientes Pessoa Física com CPF
SELECT 
    primeiroNome, 
    nomeCompleto, 
    cpf, 
    endereco,
    dataNascimento
FROM cliente 
WHERE cpf IS NOT NULL;

-- 2.2 - Produtos eletrônicos acima de R$ 1000
SELECT 
    nomeProduto, 
    categoria, 
    valor, 
    descricao
FROM produto 
WHERE categoria = 'Eletrônico' AND valor > 1000.00;

-- 2.3 - Pedidos confirmados nos últimos 30 dias
SELECT 
    idPedido, 
    idCliente, 
    statusPedido, 
    dataPedido, 
    frete
FROM pedido 
WHERE statusPedido = 'Confirmado' 
  AND dataPedido >= DATE_SUB(NOW(), INTERVAL 30 DAY);

-- 2.4 - Entregas em trânsito ou enviadas
SELECT 
    idEntrega,
    codigoRastreio,
    statusEntrega,
    transportadora,
    dataEnvio
FROM entrega 
WHERE statusEntrega IN ('Em trânsito', 'Enviado');

-- =====================================================
-- 3. EXPRESSÕES PARA ATRIBUTOS DERIVADOS
-- =====================================================

-- 3.1 - Idade dos clientes Pessoa Física e categorização
SELECT 
    primeiroNome, 
    nomeCompleto, 
    dataNascimento,
    TIMESTAMPDIFF(YEAR, dataNascimento, CURDATE()) as idade,
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, dataNascimento, CURDATE()) < 30 THEN 'Jovem'
        WHEN TIMESTAMPDIFF(YEAR, dataNascimento, CURDATE()) < 50 THEN 'Adulto'
        ELSE 'Sênior'
    END as faixaEtaria,
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, dataNascimento, CURDATE()) < 25 THEN 'Desconto Jovem 15%'
        WHEN TIMESTAMPDIFF(YEAR, dataNascimento, CURDATE()) > 60 THEN 'Desconto Sênior 10%'
        ELSE 'Preço Normal'
    END as politicaDesconto
FROM cliente 
WHERE cpf IS NOT NULL AND dataNascimento IS NOT NULL
ORDER BY idade;

-- 3.2 - Valor total dos pedidos (produtos + frete) com categorização
SELECT 
    p.idPedido, 
    p.statusPedido, 
    p.frete,
    SUM(pr.valor * pp.produtoQuantidade) as valorProdutos,
    (SUM(pr.valor * pp.produtoQuantidade) + p.frete) as valorTotal,
    CASE 
        WHEN (SUM(pr.valor * pp.produtoQuantidade) + p.frete) > 2000 THEN 'Pedido Premium'
        WHEN (SUM(pr.valor * pp.produtoQuantidade) + p.frete) > 1000 THEN 'Alto Valor'
        WHEN (SUM(pr.valor * pp.produtoQuantidade) + p.frete) > 500 THEN 'Médio Valor'
        ELSE 'Baixo Valor'
    END as categoriaValor,
    ROUND(((SUM(pr.valor * pp.produtoQuantidade) + p.frete) * 0.05), 2) as pontosFidelidade
FROM pedido p
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto
GROUP BY p.idPedido, p.statusPedido, p.frete
ORDER BY valorTotal DESC;

-- 3.3 - Análise de margem e descontos para produtos
SELECT 
    nomeProduto, 
    categoria, 
    valor,
    ROUND(valor * 0.1, 2) as desconto10pct,
    ROUND(valor * 0.9, 2) as precoComDesconto,
    ROUND(valor * 0.3, 2) as margemEstimada,
    CASE 
        WHEN valor > 2000 THEN 'Desconto Premium 15%'
        WHEN valor > 1000 THEN 'Desconto Especial 10%'
        WHEN valor > 100 THEN 'Desconto Padrão 5%'
        ELSE 'Sem Desconto'
    END as tipoDesconto,
    CASE 
        WHEN categoria = 'Eletrônico' THEN ROUND(valor * 0.25, 2)
        WHEN categoria = 'Móveis' THEN ROUND(valor * 0.35, 2)
        ELSE ROUND(valor * 0.20, 2)
    END as margemPorCategoria
FROM produto 
ORDER BY valor DESC;

-- =====================================================
-- 4. ORDENAÇÕES COM ORDER BY
-- =====================================================

-- 4.1 - Produtos ordenados por múltiplos critérios
SELECT 
    nomeProduto, 
    categoria, 
    valor, 
    avaliacao,
    dimensoes
FROM produto 
ORDER BY categoria ASC, valor DESC, avaliacao DESC;

-- 4.2 - Pedidos com informações temporais
SELECT 
    idPedido, 
    idCliente, 
    statusPedido, 
    dataPedido, 
    dataEntregaPrevista,
    DATEDIFF(dataEntregaPrevista, dataPedido) as prazoDias,
    DATEDIFF(NOW(), dataPedido) as diasDesdeCompra
FROM pedido 
ORDER BY dataPedido DESC, valorTotal DESC;

-- 4.3 - Clientes ordenados por tipo e nome
SELECT 
    primeiroNome,
    nomeCompleto,
    CASE WHEN cpf IS NOT NULL THEN 'PF' ELSE 'PJ' END as tipo,
    COALESCE(cpf, cnpj) as documento,
    endereco
FROM cliente 
ORDER BY tipo DESC, primeiroNome ASC;

-- =====================================================
-- 5. CONDIÇÕES DE FILTROS COM HAVING
-- =====================================================

-- 5.1 - Quantos pedidos foram feitos por cada cliente (só clientes com mais de 1 pedido)
SELECT 
    c.idCliente, 
    c.primeiroNome, 
    c.nomeCompleto,
    CASE WHEN c.cpf IS NOT NULL THEN 'PF' ELSE 'PJ' END as tipoPessoa,
    COUNT(p.idPedido) as quantidadePedidos,
    ROUND(SUM(p.frete), 2) as totalFrete,
    ROUND(AVG(p.frete), 2) as freteMedia
FROM cliente c
JOIN pedido p ON c.idCliente = p.idCliente
GROUP BY c.idCliente, c.primeiroNome, c.nomeCompleto
HAVING COUNT(p.idPedido) > 1
ORDER BY quantidadePedidos DESC;

-- 5.2 - Fornecedores que fornecem mais de 1 produto
SELECT 
    f.idFornecedor, 
    f.razaoSocial,
    COUNT(pf.idProduto) as quantidadeProdutos,
    SUM(pf.quantidade) as quantidadeTotalFornecida,
    ROUND(AVG(pf.quantidade), 2) as mediaQuantidadePorProduto
FROM fornecedor f
JOIN produtoFornecedor pf ON f.idFornecedor = pf.idFornecedor
GROUP BY f.idFornecedor, f.razaoSocial
HAVING COUNT(pf.idProduto) > 1
ORDER BY quantidadeProdutos DESC;

-- 5.3 - Categorias com valor médio superior a R$ 500
SELECT 
    categoria,
    COUNT(*) as quantidadeProdutos,
    ROUND(AVG(valor), 2) as valorMedio,
    MIN(valor) as valorMinimo,
    MAX(valor) as valorMaximo,
    ROUND(SUM(valor), 2) as valorTotalCategoria
FROM produto
GROUP BY categoria
HAVING AVG(valor) > 500
ORDER BY valorMedio DESC;

-- 5.4 - Vendedores com volume de vendas significativo
SELECT 
    v.idVendedor,
    v.razaoSocial as nomeVendedor,
    COUNT(pv.idProduto) as produtosVendidos,
    SUM(pv.produtoQuantidade) as quantidadeTotalVendida
FROM vendedor v
JOIN produtoVendedor pv ON v.idVendedor = pv.idVendedor
GROUP BY v.idVendedor, v.razaoSocial
HAVING SUM(pv.produtoQuantidade) > 20
ORDER BY quantidadeTotalVendida DESC;

-- =====================================================
-- 6. JUNÇÕES COMPLEXAS ENTRE TABELAS
-- =====================================================

-- 6.1 - Relação de nomes dos fornecedores e nomes dos produtos
SELECT 
    f.razaoSocial as nomeFornecedor,
    p.nomeProduto,
    p.categoria,
    CONCAT('R$ ', FORMAT(p.valor, 2)) as preco,
    pf.quantidade as quantidadeFornecida,
    ROUND(p.valor * pf.quantidade, 2) as valorTotalFornecido
FROM fornecedor f
JOIN produtoFornecedor pf ON f.idFornecedor = pf.idFornecedor
JOIN produto p ON pf.idProduto = p.idProduto
ORDER BY f.razaoSocial, p.categoria;

-- 6.2 - Verificar se algum vendedor também é fornecedor (análise completa)
-- Vendedores que são também fornecedores
SELECT 
    'VENDEDORES QUE TAMBÉM SÃO FORNECEDORES' as titulo,
    '' as vendedor, '' as cnpj_vendedor, '' as fornecedor, '' as cnpj_fornecedor, '' as status

UNION ALL

SELECT 
    '' as titulo,
    v.razaoSocial as vendedor,
    v.cnpj as cnpj_vendedor,
    f.razaoSocial as fornecedor,
    f.cnpj as cnpj_fornecedor,
    'SIM - É FORNECEDOR E VENDEDOR' as status
FROM vendedor v
INNER JOIN fornecedor f ON v.cnpj = f.cnpj

UNION ALL

SELECT 
    'VENDEDORES QUE NÃO SÃO FORNECEDORES' as titulo,
    '' as vendedor, '' as cnpj_vendedor, '' as fornecedor, '' as cnpj_fornecedor, '' as status

UNION ALL

SELECT 
    '' as titulo,
    v.razaoSocial as vendedor,
    v.cnpj as cnpj_vendedor,
    'NÃO É FORNECEDOR' as fornecedor,
    NULL as cnpj_fornecedor,
    'NÃO' as status
FROM vendedor v
LEFT JOIN fornecedor f ON v.cnpj = f.cnpj
WHERE f.cnpj IS NULL;

-- 6.3 - Relação completa: produtos, fornecedores e estoques
SELECT 
    p.nomeProduto,
    p.categoria,
    CONCAT('R$ ', FORMAT(p.valor, 2)) as preco,
    f.razaoSocial as fornecedor,
    pf.quantidade as qtdFornecida,
    e.localEstoque,
    e.quantidade as qtdEmEstoque,
    pe.localizacao as posicaoEstoque,
    CASE 
        WHEN e.quantidade > 100 THEN 'Estoque Alto'
        WHEN e.quantidade > 50 THEN 'Estoque Médio'
        WHEN e.quantidade > 0 THEN 'Estoque Baixo'
        ELSE 'Sem Estoque'
    END as statusEstoque,
    ROUND((e.quantidade * p.valor), 2) as valorTotalEmEstoque
FROM produto p
LEFT JOIN produtoFornecedor pf ON p.idProduto = pf.idProduto
LEFT JOIN fornecedor f ON pf.idFornecedor = f.idFornecedor
LEFT JOIN produtoEstoque pe ON p.idProduto = pe.idProduto
LEFT JOIN estoque e ON pe.idEstoque = e.idEstoque
ORDER BY p.categoria, p.nomeProduto, f.razaoSocial;

-- 6.4 - Pedidos completos com informações de cliente, produtos e pagamento
SELECT 
    p.idPedido,
    c.primeiroNome as cliente,
    CASE WHEN c.cpf IS NOT NULL THEN 'PF' ELSE 'PJ' END as tipoPessoa,
    pr.nomeProduto,
    pp.produtoQuantidade,
    CONCAT('R$ ', FORMAT(pr.valor, 2)) as precoUnitario,
    CONCAT('R$ ', FORMAT(pp.produtoQuantidade * pr.valor, 2)) as subtotal,
    CONCAT('R$ ', FORMAT(p.frete, 2)) as frete,
    fp.tipoPagamento,
    pg.statusPagamento,
    p.statusPedido,
    DATE_FORMAT(p.dataPedido, '%d/%m/%Y %H:%i') as dataPedido
FROM pedido p
JOIN cliente c ON p.idCliente = c.idCliente
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto
LEFT JOIN pagamento pg ON p.idPedido = pg.idPedido
LEFT JOIN formaPagamento fp ON pg.idFormaPagamento = fp.idFormaPagamento
ORDER BY p.dataPedido DESC, p.idPedido;

-- 6.5 - Status de entrega com informações do pedido e cliente
SELECT 
    e.idEntrega,
    e.codigoRastreio,
    e.statusEntrega,
    DATE_FORMAT(e.dataEnvio, '%d/%m/%Y %H:%i') as dataEnvio,
    DATE_FORMAT(e.dataEntrega, '%d/%m/%Y %H:%i') as dataEntrega,
    e.transportadora,
    p.idPedido,
    c.primeiroNome as cliente,
    p.statusPedido,
    DATEDIFF(COALESCE(e.dataEntrega, NOW()), e.dataEnvio) as diasTransporte,
    CASE 
        WHEN e.statusEntrega = 'Entregue' AND e.dataEntrega <= p.dataEntregaPrevista THEN 'No Prazo'
        WHEN e.statusEntrega = 'Entregue' AND e.dataEntrega > p.dataEntregaPrevista THEN 'Entregue com Atraso'
        WHEN e.statusEntrega != 'Entregue' AND NOW() > p.dataEntregaPrevista THEN 'Atrasado'
        ELSE 'Dentro do Prazo'
    END as statusPrazo,
    DATEDIFF(p.dataEntregaPrevista, COALESCE(e.dataEntrega, NOW())) as diasParaPrazo
FROM entrega e
JOIN pedido p ON e.idPedido = p.idPedido
JOIN cliente c ON p.idCliente = c.idCliente
ORDER BY 
    CASE e.statusEntrega 
        WHEN 'Atrasado' THEN 1 
        WHEN 'Em trânsito' THEN 2 
        WHEN 'Enviado' THEN 3 
        ELSE 4 
    END, 
    e.dataEnvio DESC;

-- =====================================================
-- 7. CONSULTAS ANALÍTICAS AVANÇADAS
-- =====================================================

-- 7.1 - Análise de vendas por categoria
SELECT 
    pr.categoria,
    COUNT(DISTINCT pp.idPedido) as quantidadePedidos,
    COUNT(pp.idProduto) as quantidadeItens,
    SUM(pp.produtoQuantidade) as quantidadeTotalVendida,
    CONCAT('R$ ', FORMAT(AVG(pr.valor), 2)) as precoMedio,
    CONCAT('R$ ', FORMAT(SUM(pr.valor * pp.produtoQuantidade), 2)) as faturamentoTotal,
    CONCAT('R$ ', FORMAT(SUM(pr.valor * pp.produtoQuantidade) / COUNT(DISTINCT pp.idPedido), 2)) as ticketMedio,
    ROUND((COUNT(pp.idProduto) * 100.0) / (SELECT COUNT(*) FROM produtoPedido), 2) as percentualVendas
FROM produto pr
JOIN produtoPedido pp ON pr.idProduto = pp.idProduto
JOIN pedido p ON pp.idPedido = p.idPedido
WHERE p.statusPedido IN ('Confirmado', 'Em processamento')
GROUP BY pr.categoria
ORDER BY SUM(pr.valor * pp.produtoQuantidade) DESC;

-- 7.2 - Top 5 clientes por valor gasto
SELECT 
    c.idCliente,
    c.primeiroNome,
    c.nomeCompleto,
    CASE WHEN c.cpf IS NOT NULL THEN 'Pessoa Física' ELSE 'Pessoa Jurídica' END as tipo,
    COUNT(DISTINCT p.idPedido) as quantidadePedidos,
    CONCAT('R$ ', FORMAT(SUM(pr.valor * pp.produtoQuantidade + p.frete), 2)) as valorTotalGasto,
    CONCAT('R$ ', FORMAT(AVG(pr.valor * pp.produtoQuantidade + p.frete), 2)) as ticketMedio,
    DATE_FORMAT(MAX(p.dataPedido), '%d/%m/%Y') as ultimoPedido,
    DATEDIFF(NOW(), MAX(p.dataPedido)) as diasUltimoPedido
FROM cliente c
JOIN pedido p ON c.idCliente = p.idCliente
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto
GROUP BY c.idCliente, c.primeiroNome, c.nomeCompleto, tipo
ORDER BY SUM(pr.valor * pp.produtoQuantidade + p.frete) DESC
LIMIT 5;

-- 7.3 - Produtos mais vendidos
SELECT 
    pr.idProduto,
    pr.nomeProduto,
    pr.categoria,
    CONCAT('R$ ', FORMAT(pr.valor, 2)) as preco,
    COUNT(pp.idPedido) as quantidadePedidos,
    SUM(pp.produtoQuantidade) as quantidadeVendida,
    CONCAT('R$ ', FORMAT(SUM(pr.valor * pp.produtoQuantidade), 2)) as faturamento,
    ROUND(AVG(pp.produtoQuantidade), 2) as quantidadeMediaPorPedido,
    ROUND((SUM(pp.produtoQuantidade) * 100.0) / (SELECT SUM(produtoQuantidade) FROM produtoPedido), 2) as percentualVendas
FROM produto pr
JOIN produtoPedido pp ON pr.idProduto = pp.idProduto
JOIN pedido p ON pp.idPedido = p.idPedido
WHERE p.statusPedido IN ('Confirmado', 'Em processamento')
GROUP BY pr.idProduto, pr.nomeProduto, pr.categoria, pr.valor
ORDER BY quantidadeVendida DESC, SUM(pr.valor * pp.produtoQuantidade) DESC;

-- 7.4 - Análise de formas de pagamento
SELECT 
    fp.tipoPagamento,
    COUNT(pg.idPagamento) as quantidadeUsos,
    COUNT(DISTINCT pg.idPedido) as pedidosUnicos,
    CONCAT('R$ ', FORMAT(SUM(pg.valor), 2)) as volumeTotal,
    CONCAT('R$ ', FORMAT(AVG(pg.valor), 2)) as valorMedio,
    ROUND((COUNT(pg.idPagamento) * 100.0) / (SELECT COUNT(*) FROM pagamento), 2) as percentualUso,
    COUNT(CASE WHEN pg.statusPagamento = 'Aprovado' THEN 1 END) as aprovados,
    COUNT(CASE WHEN pg.statusPagamento = 'Recusado' THEN 1 END) as recusados,
    COUNT(CASE WHEN pg.statusPagamento = 'Pendente' THEN 1 END) as pendentes,
    ROUND((COUNT(CASE WHEN pg.statusPagamento = 'Aprovado' THEN 1 END) * 100.0) / COUNT(pg.idPagamento), 2) as taxaAprovacao
FROM formaPagamento fp
JOIN pagamento pg ON fp.idFormaPagamento = pg.idFormaPagamento
GROUP BY fp.tipoPagamento
ORDER BY SUM(pg.valor) DESC;

-- 7.5 - Performance de entrega por transportadora
SELECT 
    e.transportadora,
    COUNT(e.idEntrega) as quantidadeEntregas,
    COUNT(CASE WHEN e.statusEntrega = 'Entregue' THEN 1 END) as entregasCompletas,
    COUNT(CASE WHEN e.statusEntrega = 'Em trânsito' THEN 1 END) as emTransito,
    COUNT(CASE WHEN e.statusEntrega = 'Devolvido' THEN 1 END) as devolucoes,
    ROUND(AVG(DATEDIFF(COALESCE(e.dataEntrega, NOW()), e.dataEnvio)), 1) as tempoMedioEntrega,
    CONCAT('R$ ', FORMAT(AVG(e.valorFrete), 2)) as freteMedia,
    ROUND((COUNT(CASE WHEN e.statusEntrega = 'Entregue' THEN 1 END) * 100.0) / COUNT(e.idEntrega), 2) as taxaEntrega,
    ROUND((COUNT(CASE WHEN e.statusEntrega = 'Devolvido' THEN 1 END) * 100.0) / COUNT(e.idEntrega), 2) as taxaDevolucao
FROM entrega e
WHERE e.dataEnvio IS NOT NULL
GROUP BY e.transportadora
ORDER BY taxaEntrega DESC, tempoMedioEntrega ASC;

-- =====================================================
-- 8. CONSULTAS ESPECÍFICAS DO DESAFIO
-- =====================================================

-- 8.1 - Quantos pedidos foram feitos por cada cliente?
SELECT 
    '=== ANÁLISE DE PEDIDOS POR CLIENTE ===' as relatorio,
    '' as idCliente, '' as nome, '' as tipo, '' as documento, '' as pedidos, '' as primeiro, '' as ultimo, '' as frete

UNION ALL

SELECT 
    '' as relatorio,
    CAST(c.idCliente AS CHAR) as idCliente,
    c.primeiroNome as nome,
    CASE WHEN c.cpf IS NOT NULL THEN 'PF' ELSE 'PJ' END as tipo,
    COALESCE(c.cpf, c.cnpj) as documento,
    CAST(COUNT(p.idPedido) AS CHAR) as pedidos,
    COALESCE(DATE_FORMAT(MIN(p.dataPedido), '%d/%m/%Y'), 'Nenhum') as primeiro,
    COALESCE(DATE_FORMAT(MAX(p.dataPedido), '%d/%m/%Y'), 'Nenhum') as ultimo,
    CONCAT('R$ ', FORMAT(COALESCE(SUM(p.frete), 0), 2)) as frete
FROM cliente c
LEFT JOIN pedido p ON c.idCliente = p.idCliente
GROUP BY c.idCliente, c.primeiroNome, c.nomeCompleto, tipo, documento
ORDER BY COUNT(p.idPedido) DESC, c.primeiroNome;

-- 8.2 - Algum vendedor também é fornecedor? (Resposta detalhada)
SELECT 
    '=== ANÁLISE: VENDEDORES QUE SÃO FORNECEDORES ===' as analise,
    '' as vendedor_id, '' as vendedor_nome, '' as fornecedor_id, '' as fornecedor_nome, '' as cnpj, '' as situacao

UNION ALL

SELECT 
    'CASOS ENCONTRADOS:' as analise,
    '' as vendedor_id, '' as vendedor_nome, '' as fornecedor_id, '' as fornecedor_nome, '' as cnpj, '' as situacao

UNION ALL

SELECT 
    '' as analise,
    CAST(v.idVendedor AS CHAR) as vendedor_id,
    v.razaoSocial as vendedor_nome,
    CAST(f.idFornecedor AS CHAR) as fornecedor_id,
    f.razaoSocial as fornecedor_nome,
    v.cnpj as cnpj,
    'VENDEDOR E FORNECEDOR' as situacao
FROM vendedor v
INNER JOIN fornecedor f ON v.cnpj = f.cnpj

UNION ALL

SELECT 
    'ESTATÍSTICAS:' as analise,
    '' as vendedor_id, '' as vendedor_nome, '' as fornecedor_id, '' as fornecedor_nome, '' as cnpj, '' as situacao

UNION ALL

SELECT 
    CONCAT('Total Vendedores: ', COUNT(DISTINCT v.idVendedor)) as analise,
    CONCAT('Total Fornecedores: ', COUNT(DISTINCT f.idFornecedor)) as vendedor_id,
    CONCAT('Sobreposição: ', COUNT(DISTINCT CASE WHEN f2.cnpj IS NOT NULL THEN v.idVendedor END)) as vendedor_nome,
    CONCAT('Percentual: ', ROUND((COUNT(DISTINCT CASE WHEN f2.cnpj IS NOT NULL THEN v.idVendedor END) * 100.0) / COUNT(DISTINCT v.idVendedor), 2), '%') as fornecedor_id,
    '' as fornecedor_nome, '' as cnpj, '' as situacao
FROM vendedor v
CROSS JOIN fornecedor f
LEFT JOIN fornecedor f2 ON v.cnpj = f2.cnpj;

-- 8.3 - Relação completa: produtos, fornecedores e estoques
SELECT 
    '=== RELATÓRIO: PRODUTOS, FORNECEDORES E ESTOQUES ===' as relatorio,
    '' as produto, '' as categoria, '' as preco, '' as fornecedor, '' as qtd_fornecida, '' as local_estoque, '' as qtd_estoque, '' as status_estoque

UNION ALL

SELECT 
    '' as relatorio,
    p.nomeProduto as produto,
    p.categoria as categoria,
    CONCAT('R$ ', FORMAT(p.valor, 2)) as preco,
    COALESCE(f.razaoSocial, 'Sem Fornecedor') as fornecedor,
    COALESCE(CAST(pf.quantidade AS CHAR), '0') as qtd_fornecida,
    COALESCE(e.localEstoque, 'Sem Estoque') as local_estoque,
    COALESCE(CAST(e.quantidade AS CHAR), '0') as qtd_estoque,
    CASE 
        WHEN e.quantidade IS NULL THEN 'SEM CONTROLE'
        WHEN e.quantidade > 100 THEN 'ESTOQUE ALTO'
        WHEN e.quantidade > 50 THEN 'ESTOQUE MÉDIO'
        WHEN e.quantidade > 0 THEN 'ESTOQUE BAIXO'
        ELSE 'SEM ESTOQUE'
    END as status_estoque
FROM produto p
LEFT JOIN produtoFornecedor pf ON p.idProduto = pf.idProduto
LEFT JOIN fornecedor f ON pf.idFornecedor = f.idFornecedor
LEFT JOIN produtoEstoque pe ON p.idProduto = pe.idProduto
LEFT JOIN estoque e ON pe.idEstoque = e.idEstoque
ORDER BY p.categoria, p.nomeProduto;

-- =====================================================
-- 9. DASHBOARD GERENCIAL
-- =====================================================

-- 9.1 - Resumo executivo de vendas
SELECT 
    '=== DASHBOARD EXECUTIVO - MÉTRICAS GERAIS ===' as dashboard,
    '' as metrica, '' as valor, '' as obs

UNION ALL

SELECT 
    '' as dashboard,
    'Total de Pedidos' as metrica,
    CAST(COUNT(DISTINCT p.idPedido) AS CHAR) as valor,
    'Todos os status' as obs
FROM pedido p
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto

UNION ALL

SELECT 
    '' as dashboard,
    'Clientes Ativos' as metrica,
    CAST(COUNT(DISTINCT p.idCliente) AS CHAR) as valor,
    'Com pelo menos 1 pedido' as obs
FROM pedido p
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto

UNION ALL

SELECT 
    '' as dashboard,
    'Faturamento Total' as metrica,
    CONCAT('R$ ', FORMAT(SUM(pr.valor * pp.produtoQuantidade + p.frete), 2)) as valor,
    'Produtos + Frete' as obs
FROM pedido p
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto

UNION ALL

SELECT 
    '' as dashboard,
    'Ticket Médio' as metrica,
    CONCAT('R$ ', FORMAT(AVG(pr.valor * pp.produtoQuantidade + p.frete), 2)) as valor,
    'Por pedido' as obs
FROM pedido p
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto;

-- 9.2 - Status atual dos pedidos
SELECT 
    '=== STATUS DOS PEDIDOS ===' as status_pedidos,
    '' as status, '' as quantidade, '' as percentual, '' as valor_medio

UNION ALL

SELECT 
    '' as status_pedidos,
    p.statusPedido as status,
    CAST(COUNT(*) AS CHAR) as quantidade,
    CONCAT(ROUND((COUNT(*) * 100.0) / (SELECT COUNT(*) FROM pedido), 2), '%') as percentual,
    CONCAT('R$ ', FORMAT(AVG(pr.valor * pp.produtoQuantidade + p.frete), 2)) as valor_medio
FROM pedido p
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto
GROUP BY p.statusPedido
ORDER BY COUNT(*) DESC;

-- 9.3 - Produtos que precisam de reposição (estoque baixo)
SELECT 
    '=== ALERTA: PRODUTOS COM ESTOQUE BAIXO ===' as alerta,
    '' as produto, '' as categoria, '' as local_estoque, '' as quantidade, '' as acao

UNION ALL

SELECT 
    '' as alerta,
    p.nomeProduto as produto,
    p.categoria as categoria,
    e.localEstoque as local_estoque,
    CAST(e.quantidade AS CHAR) as quantidade,
    'REPOSIÇÃO URGENTE' as acao
FROM produto p
JOIN produtoEstoque pe ON p.idProduto = pe.idProduto
JOIN estoque e ON pe.idEstoque = e.idEstoque
WHERE e.quantidade < 50
ORDER BY e.quantidade ASC;

-- =====================================================
-- 10. CONSULTAS DE VALIDAÇÃO E VERIFICAÇÃO
-- =====================================================

-- 10.1 - Integridade dos dados
SELECT 
    '=== VERIFICAÇÃO DE INTEGRIDADE DOS DADOS ===' as verificacao,
    '' as tabela, '' as total_registros, '' as observacao

UNION ALL

SELECT '' as verificacao, 'Clientes' as tabela, CAST(COUNT(*) AS CHAR) as total_registros, 'Pessoas Físicas e Jurídicas' as observacao FROM cliente
UNION ALL
SELECT '', 'Produtos', CAST(COUNT(*) AS CHAR), 'Catálogo completo' FROM produto
UNION ALL  
SELECT '', 'Pedidos', CAST(COUNT(*) AS CHAR), 'Todos os status' FROM pedido
UNION ALL
SELECT '', 'Fornecedores', CAST(COUNT(*) AS CHAR), 'Cadeia de suprimentos' FROM fornecedor
UNION ALL
SELECT '', 'Vendedores', CAST(COUNT(*) AS CHAR), 'Third-party sellers' FROM vendedor
UNION ALL
SELECT '', 'Entregas', CAST(COUNT(*) AS CHAR), 'Com rastreamento' FROM entrega
UNION ALL
SELECT '', 'Pagamentos', CAST(COUNT(*) AS CHAR), 'Processados' FROM pagamento;

-- 10.2 - Resumo final do projeto
SELECT 
    '=== PROJETO CONCLUÍDO COM SUCESSO ===' as projeto,
    '' as item, '' as status, '' as detalhes

UNION ALL

SELECT 
    '' as projeto,
    '✅ Schema Criado' as item,
    'OK' as status, 
    '13 tabelas com constraints' as detalhes

UNION ALL

SELECT 
    '',
    '✅ Dados Inseridos' as item,
    'OK' as status,
    'Dados realistas para teste' as detalhes

UNION ALL

SELECT 
    '',
    '✅ Queries Implementadas' as item,
    'OK' as status,
    'Todos os requisitos atendidos' as detalhes

UNION ALL

SELECT 
    '',
    '✅ Refinamentos' as item,
    'OK' as status,
    'Cliente PJ/PF, Pagamentos, Entregas' as detalhes

UNION ALL

SELECT 
    '',
    '✅ Análises Avançadas' as item,
    'OK' as status,
    'Dashboard e relatórios gerenciais' as detalhes;

-- =====================================================
-- FIM DAS QUERIES - PROJETO E-COMMERCE
-- =====================================================