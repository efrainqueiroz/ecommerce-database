-- =====================================================
-- PROJETO LÓGICO DE BANCO DE DADOS - E-COMMERCE
-- =====================================================
-- Arquivo: schema_ecommerce.sql
-- Descrição: Criação completa da estrutura do banco de dados
-- Autor: Desenvolvido para o desafio de projeto
-- Data: 2024
-- =====================================================

-- Criar banco de dados
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- =====================================================
-- TABELAS PRINCIPAIS
-- =====================================================

-- Tabela de Clientes (com distinção PJ/PF)
CREATE TABLE cliente (
    idCliente INT AUTO_INCREMENT PRIMARY KEY,
    primeiroNome VARCHAR(45) NOT NULL,
    nomeCompleto VARCHAR(90),
    cpf CHAR(11),
    cnpj CHAR(14),
    endereco VARCHAR(255),
    dataNascimento DATE,
    CONSTRAINT unique_cpf_cliente UNIQUE (cpf),
    CONSTRAINT unique_cnpj_cliente UNIQUE (cnpj),
    CONSTRAINT chk_cliente_pj_pf CHECK (
        (cpf IS NOT NULL AND cnpj IS NULL) OR 
        (cpf IS NULL AND cnpj IS NOT NULL)
    )
);

-- Tabela de Produtos
CREATE TABLE produto (
    idProduto INT AUTO_INCREMENT PRIMARY KEY,
    nomeProduto VARCHAR(255) NOT NULL,
    categoria ENUM('Eletrônico', 'Vestimenta', 'Brinquedos', 'Alimentos', 'Móveis') NOT NULL,
    descricao TEXT,
    valor DECIMAL(10,2) NOT NULL,
    dimensoes VARCHAR(45),
    avaliacao DECIMAL(3,2) DEFAULT 0,
    CONSTRAINT chk_valor_produto CHECK (valor > 0),
    CONSTRAINT chk_avaliacao CHECK (avaliacao >= 0 AND avaliacao <= 5)
);

-- Tabela de Fornecedores
CREATE TABLE fornecedor (
    idFornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razaoSocial VARCHAR(255) NOT NULL,
    cnpj CHAR(14) NOT NULL,
    contato VARCHAR(45),
    endereco VARCHAR(255),
    CONSTRAINT unique_cnpj_fornecedor UNIQUE (cnpj)
);

-- Tabela de Vendedores (Third Party Seller)
CREATE TABLE vendedor (
    idVendedor INT AUTO_INCREMENT PRIMARY KEY,
    razaoSocial VARCHAR(255) NOT NULL,
    nomeFantasia VARCHAR(255),
    cnpj CHAR(14),
    cpf CHAR(11),
    endereco VARCHAR(255),
    contato VARCHAR(45),
    CONSTRAINT unique_cnpj_vendedor UNIQUE (cnpj),
    CONSTRAINT unique_cpf_vendedor UNIQUE (cpf),
    CONSTRAINT chk_vendedor_doc CHECK (
        (cpf IS NOT NULL AND cnpj IS NULL) OR 
        (cpf IS NULL AND cnpj IS NOT NULL)
    )
);

-- Tabela de Pedidos
CREATE TABLE pedido (
    idPedido INT AUTO_INCREMENT PRIMARY KEY,
    idCliente INT NOT NULL,
    statusPedido ENUM('Cancelado', 'Confirmado', 'Em processamento') DEFAULT 'Em processamento',
    descricaoPedido VARCHAR(255),
    frete DECIMAL(10,2) DEFAULT 10,
    dataPedido TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dataEntregaPrevista DATE,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (idCliente) REFERENCES cliente(idCliente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_frete CHECK (frete >= 0)
);

-- Tabela de Estoque
CREATE TABLE estoque (
    idEstoque INT AUTO_INCREMENT PRIMARY KEY,
    localEstoque VARCHAR(255) NOT NULL,
    quantidade INT NOT NULL DEFAULT 0,
    CONSTRAINT chk_quantidade_estoque CHECK (quantidade >= 0)
);

-- =====================================================
-- TABELAS DE RELACIONAMENTO E REFINAMENTOS
-- =====================================================

-- Relação Produto-Fornecedor
CREATE TABLE produtoFornecedor (
    idProduto INT,
    idFornecedor INT,
    quantidade INT NOT NULL,
    PRIMARY KEY (idProduto, idFornecedor),
    CONSTRAINT fk_produto_fornecedor_produto FOREIGN KEY (idProduto) REFERENCES produto(idProduto)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_produto_fornecedor_fornecedor FOREIGN KEY (idFornecedor) REFERENCES fornecedor(idFornecedor)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_quantidade_produto_fornecedor CHECK (quantidade > 0)
);

-- Relação Produto-Vendedor (Third Party Seller)
CREATE TABLE produtoVendedor (
    idProduto INT,
    idVendedor INT,
    produtoQuantidade INT DEFAULT 1,
    PRIMARY KEY (idProduto, idVendedor),
    CONSTRAINT fk_produto_vendedor_produto FOREIGN KEY (idProduto) REFERENCES produto(idProduto)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_produto_vendedor_vendedor FOREIGN KEY (idVendedor) REFERENCES vendedor(idVendedor)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_quantidade_produto_vendedor CHECK (produtoQuantidade > 0)
);

-- Relação Produto-Pedido
CREATE TABLE produtoPedido (
    idProduto INT,
    idPedido INT,
    produtoQuantidade INT DEFAULT 1,
    produtoStatus ENUM('Disponível', 'Sem estoque') DEFAULT 'Disponível',
    PRIMARY KEY (idProduto, idPedido),
    CONSTRAINT fk_produto_pedido_produto FOREIGN KEY (idProduto) REFERENCES produto(idProduto)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_produto_pedido_pedido FOREIGN KEY (idPedido) REFERENCES pedido(idPedido)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_quantidade_produto_pedido CHECK (produtoQuantidade > 0)
);

-- Relação Produto-Estoque
CREATE TABLE produtoEstoque (
    idProduto INT,
    idEstoque INT,
    localizacao VARCHAR(255),
    PRIMARY KEY (idProduto, idEstoque),
    CONSTRAINT fk_produto_estoque_produto FOREIGN KEY (idProduto) REFERENCES produto(idProduto)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_produto_estoque_estoque FOREIGN KEY (idEstoque) REFERENCES estoque(idEstoque)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Tabela de Formas de Pagamento (múltiplas por cliente)
CREATE TABLE formaPagamento (
    idFormaPagamento INT AUTO_INCREMENT PRIMARY KEY,
    idCliente INT NOT NULL,
    tipoPagamento ENUM('Cartão de Crédito', 'Cartão de Débito', 'PIX', 'Boleto', 'Dinheiro') NOT NULL,
    numeroCartao VARCHAR(20),
    nomeTitular VARCHAR(100),
    dataVencimento DATE,
    cvv VARCHAR(4),
    ativo BOOLEAN DEFAULT TRUE,
    dataCriacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_forma_pagamento_cliente FOREIGN KEY (idCliente) REFERENCES cliente(idCliente)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- Tabela de Pagamentos do Pedido
CREATE TABLE pagamento (
    idPagamento INT AUTO_INCREMENT PRIMARY KEY,
    idPedido INT NOT NULL,
    idFormaPagamento INT NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    statusPagamento ENUM('Pendente', 'Aprovado', 'Recusado', 'Cancelado') DEFAULT 'Pendente',
    dataPagamento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pagamento_pedido FOREIGN KEY (idPedido) REFERENCES pedido(idPedido)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_pagamento_forma FOREIGN KEY (idFormaPagamento) REFERENCES formaPagamento(idFormaPagamento)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_valor_pagamento CHECK (valor > 0)
);

-- Tabela de Entrega (com status e código de rastreio)
CREATE TABLE entrega (
    idEntrega INT AUTO_INCREMENT PRIMARY KEY,
    idPedido INT NOT NULL,
    statusEntrega ENUM('Preparando', 'Enviado', 'Em trânsito', 'Entregue', 'Devolvido') DEFAULT 'Preparando',
    codigoRastreio VARCHAR(50) NOT NULL,
    dataEnvio TIMESTAMP NULL,
    dataEntrega TIMESTAMP NULL,
    endereco VARCHAR(255) NOT NULL,
    transportadora VARCHAR(100),
    valorFrete DECIMAL(10,2),
    observacoes TEXT,
    CONSTRAINT fk_entrega_pedido FOREIGN KEY (idPedido) REFERENCES pedido(idPedido)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT unique_codigo_rastreio UNIQUE (codigoRastreio),
    CONSTRAINT chk_valor_frete CHECK (valorFrete >= 0)
);

-- =====================================================
-- INSERÇÃO DE DADOS PARA TESTE
-- =====================================================

-- Inserir Clientes (PF e PJ)
INSERT INTO cliente (primeiroNome, nomeCompleto, cpf, endereco, dataNascimento) VALUES 
('João', 'João Silva Santos', '12345678901', 'Rua das Flores, 123', '1985-05-15'),
('Maria', 'Maria Oliveira Costa', '98765432101', 'Av. Principal, 456', '1990-08-22'),
('Pedro', 'Pedro Souza Lima', '11122233344', 'Rua do Comércio, 789', '1988-12-10');

INSERT INTO cliente (primeiroNome, nomeCompleto, cnpj, endereco) VALUES 
('Empresa ABC', 'ABC Comércio e Serviços Ltda', '12345678000195', 'Av. Empresarial, 1000'),
('Tech Solutions', 'Tech Solutions Informática EIRELI', '98765432000123', 'Rua da Tecnologia, 500');

-- Inserir Produtos
INSERT INTO produto (nomeProduto, categoria, descricao, valor, dimensoes) VALUES 
('Smartphone Galaxy', 'Eletrônico', 'Smartphone Android com 128GB', 1299.99, '15x7x1 cm'),
('Notebook Dell', 'Eletrônico', 'Notebook Intel i5, 8GB RAM, 256GB SSD', 2899.99, '35x25x2 cm'),
('Camiseta Polo', 'Vestimenta', 'Camiseta polo masculina 100% algodão', 89.90, 'M'),
('Boneca Barbie', 'Brinquedos', 'Boneca Barbie Fashionista', 59.99, '30x15x8 cm'),
('Mesa de Jantar', 'Móveis', 'Mesa de jantar em madeira para 6 pessoas', 899.99, '160x90x75 cm'),
('Chocolate Premium', 'Alimentos', 'Chocolate belga 70% cacau', 25.90, '10x20x2 cm');

-- Inserir Fornecedores
INSERT INTO fornecedor (razaoSocial, cnpj, contato, endereco) VALUES 
('Samsung Electronics Brasil', '12345678000111', '11999887766', 'São Paulo, SP'),
('Dell Computadores do Brasil', '98765432000222', '11888776655', 'São Paulo, SP'),
('Confecções Lima Ltda', '11122233000333', '21777665544', 'Rio de Janeiro, RJ'),
('Brinquedos Estrela S/A', '22233344000444', '11666554433', 'São Paulo, SP'),
('Móveis Brasília Ltda', '33344455000555', '61555443322', 'Brasília, DF'),
('Chocolates Garoto S/A', '44455566000666', '27444332211', 'Vila Velha, ES');

-- Inserir Vendedores
INSERT INTO vendedor (razaoSocial, nomeFantasia, cnpj, contato) VALUES 
('Eletrônicos Silva Ltda', 'Silva Tech', '55566677000777', '11333221100'),
('Moda Fashion EIRELI', 'Fashion Store', '66677788000888', '21222110099'),
('João dos Brinquedos ME', 'Brinque Fácil', '77788899000999', '11111009988');

-- Verificar se algum vendedor também é fornecedor (usando mesmo CNPJ)
INSERT INTO vendedor (razaoSocial, nomeFantasia, cnpj, contato) VALUES 
('Brinquedos Estrela Vendas', 'Estrela Direct', '22233344000444', '11999887755');

-- Inserir Estoques
INSERT INTO estoque (localEstoque, quantidade) VALUES 
('Galpão SP - Setor A', 150),
('Galpão RJ - Setor B', 200),
('Galpão MG - Setor C', 100),
('Centro Distribuição Sul', 300);

-- Inserir Pedidos
INSERT INTO pedido (idCliente, statusPedido, descricaoPedido, frete, dataEntregaPrevista) VALUES 
(1, 'Confirmado', 'Pedido de smartphone e acessórios', 15.50, '2024-09-05'),
(2, 'Em processamento', 'Pedido de roupas', 12.00, '2024-09-03'),
(3, 'Confirmado', 'Pedido de móveis para casa', 50.00, '2024-09-10'),
(4, 'Em processamento', 'Pedido corporativo de notebooks', 0.00, '2024-09-07'),
(5, 'Confirmado', 'Pedido de chocolates e brinquedos', 8.90, '2024-09-04');

-- Relacionar Produtos com Fornecedores
INSERT INTO produtoFornecedor (idProduto, idFornecedor, quantidade) VALUES 
(1, 1, 50),  -- Smartphone Galaxy - Samsung
(2, 2, 30),  -- Notebook Dell - Dell
(3, 3, 100), -- Camiseta Polo - Confecções Lima
(4, 4, 75),  -- Boneca Barbie - Brinquedos Estrela
(5, 5, 20),  -- Mesa de Jantar - Móveis Brasília
(6, 6, 200); -- Chocolate Premium - Chocolates Garoto

-- Relacionar Produtos com Vendedores
INSERT INTO produtoVendedor (idProduto, idVendedor, produtoQuantidade) VALUES 
(1, 1, 25), -- Smartphone - Silva Tech
(2, 1, 15), -- Notebook - Silva Tech
(3, 2, 50), -- Camiseta - Fashion Store
(4, 3, 40), -- Boneca - Brinque Fácil
(4, 4, 35); -- Boneca - Estrela Direct (mesmo fornecedor como vendedor)

-- Relacionar Produtos com Pedidos
INSERT INTO produtoPedido (idProduto, idPedido, produtoQuantidade, produtoStatus) VALUES 
(1, 1, 1, 'Disponível'),    -- Smartphone no pedido 1
(3, 2, 2, 'Disponível'),    -- Camisetas no pedido 2
(5, 3, 1, 'Disponível'),    -- Mesa no pedido 3
(2, 4, 3, 'Disponível'),    -- Notebooks no pedido 4
(6, 5, 5, 'Disponível'),    -- Chocolates no pedido 5
(4, 5, 2, 'Disponível');    -- Bonecas no pedido 5

-- Relacionar Produtos com Estoques
INSERT INTO produtoEstoque (idProduto, idEstoque, localizacao) VALUES 
(1, 1, 'A1-001'), -- Smartphone
(2, 1, 'A2-001'), -- Notebook
(3, 2, 'B1-001'), -- Camiseta
(4, 3, 'C1-001'), -- Boneca
(5, 4, 'D1-001'), -- Mesa
(6, 2, 'B2-001'); -- Chocolate

-- Inserir Formas de Pagamento
INSERT INTO formaPagamento (idCliente, tipoPagamento, numeroCartao, nomeTitular, dataVencimento, cvv) VALUES 
(1, 'Cartão de Crédito', '1234567812345678', 'João Silva Santos', '2028-05-31', '123'),
(1, 'PIX', NULL, 'João Silva Santos', NULL, NULL),
(2, 'Cartão de Débito', '8765432187654321', 'Maria Oliveira Costa', '2027-12-31', '456'),
(3, 'Boleto', NULL, 'Pedro Souza Lima', NULL, NULL),
(4, 'Cartão de Crédito', '1111222233334444', 'ABC Comércio e Serviços Ltda', '2029-08-31', '789'),
(5, 'PIX', NULL, 'Tech Solutions Informática EIRELI', NULL, NULL);

-- Inserir Pagamentos
INSERT INTO pagamento (idPedido, idFormaPagamento, valor, statusPagamento) VALUES 
(1, 1, 1315.49, 'Aprovado'),  -- Pedido 1 - Cartão de Crédito
(2, 3, 191.80, 'Aprovado'),   -- Pedido 2 - Cartão de Débito  
(3, 4, 949.99, 'Pendente'),   -- Pedido 3 - Boleto
(4, 5, 8699.97, 'Aprovado'),  -- Pedido 4 - Cartão Corporativo
(5, 6, 258.40, 'Aprovado');   -- Pedido 5 - PIX

-- Inserir Entregas
INSERT INTO entrega (idPedido, statusEntrega, codigoRastreio, endereco, transportadora, valorFrete, dataEnvio, observacoes) VALUES 
(1, 'Enviado', 'BR123456789', 'Rua das Flores, 123', 'Correios', 15.50, '2024-08-25 10:30:00', 'Entrega expressa'),
(2, 'Em trânsito', 'BR987654321', 'Av. Principal, 456', 'Jadlog', 12.00, '2024-08-24 14:15:00', NULL),
(3, 'Preparando', 'BR555666777', 'Rua do Comércio, 789', 'Transportadora XYZ', 50.00, NULL, 'Produto grande - cuidado no manuseio'),
(4, 'Entregue', 'BR111222333', 'Av. Empresarial, 1000', 'DHL Express', 0.00, '2024-08-23 09:00:00', 'Entrega corporativa realizada'),
(5, 'Enviado', 'BR999888777', 'Rua da Tecnologia, 500', 'Correios', 8.90, '2024-08-26 16:45:00', NULL);

-- =====================================================
-- ÍNDICES PARA MELHOR PERFORMANCE
-- =====================================================

CREATE INDEX idx_cliente_cpf ON cliente(cpf);
CREATE INDEX idx_cliente_cnpj ON cliente(cnpj);
CREATE INDEX idx_pedido_cliente ON pedido(idCliente);
CREATE INDEX idx_pedido_data ON pedido(dataPedido);
CREATE INDEX idx_pagamento_status ON pagamento(statusPagamento);
CREATE INDEX idx_entrega_status ON entrega(statusEntrega);
CREATE INDEX idx_entrega_codigo ON entrega(codigoRastreio);
CREATE INDEX idx_produto_categoria ON produto(categoria);
CREATE INDEX idx_produto_valor ON produto(valor);

-- =====================================================
-- VIEWS ÚTEIS
-- =====================================================

-- View para pedidos completos com informações do cliente
CREATE VIEW vw_pedidos_completos AS
SELECT 
    p.idPedido,
    p.statusPedido,
    p.dataPedido,
    p.dataEntregaPrevista,
    p.frete,
    c.primeiroNome,
    c.nomeCompleto,
    CASE 
        WHEN c.cpf IS NOT NULL THEN 'Pessoa Física'
        ELSE 'Pessoa Jurídica'
    END AS tipoPessoa,
    COALESCE(c.cpf, c.cnpj) AS documento
FROM pedido p
JOIN cliente c ON p.idCliente = c.idCliente;

-- View para produtos em estoque
CREATE VIEW vw_produtos_estoque AS
SELECT 
    pr.idProduto,
    pr.nomeProduto,
    pr.categoria,
    pr.valor,
    e.localEstoque,
    e.quantidade,
    pe.localizacao
FROM produto pr
JOIN produtoEstoque pe ON pr.idProduto = pe.idProduto
JOIN estoque e ON pe.idEstoque = e.idEstoque;

-- =====================================================
-- COMANDOS ÚTEIS PARA VERIFICAÇÃO
-- =====================================================

-- Verificar estrutura criada
-- SHOW TABLES;
-- DESCRIBE cliente;
-- SELECT COUNT(*) as total_clientes FROM cliente;
-- SELECT COUNT(*) as total_produtos FROM produto;
-- SELECT COUNT(*) as total_pedidos FROM pedido;

COMMIT;