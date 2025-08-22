### Estrutura dos Arquivos

```
ecommerce-database/
├── 1. schema_ecommerce.sql      # 🗄️ Estrutura completa do banco
├── 2. queries_complexas.sql     # 🔍 Consultas e análises avançadas
├── README.md                    # 📚 Esta documentação
└── docs/                        # 📁 Documentos extras (opcional)
    ├── modelo_eer.png
    └── dicionario_dados.md
```

## 🚀 Como Executar o Projeto

### Pré-requisitos
- ✅ MySQL 8.0 ou superior
- ✅ Privilégios para criar database
- ✅ Cliente MySQL (Workbench, CLI, phpMyAdmin, etc.)

### 📋 Passo a Passo Completo

#### **Opção 1: Execução via MySQL CLI** (Recomendado)
```bash
# 1. Baixar os arquivos do projeto
git clone https://github.com/efrainqueiroz/ecommerce-database.git
cd ecommerce-database

# 2. Executar o schema (estrutura + dados)
mysql -u root -p < schema_ecommerce.sql

# 3. Executar as queries complexas
mysql -u root -p ecommerce < queries_complexas.sql
```

#### **Opção 2: Execução via MySQL Workbench**
1. **Abrir MySQL Workbench**
2. **Conectar ao servidor MySQL**
3. **Executar o Schema:**
   - File → Open SQL Script
   - Selecionar `schema_ecommerce.sql`
   - Clicar no ⚡ (Execute)
4. **Executar as Queries:**
   - File → Open SQL Script  
   - Selecionar `queries_complexas.sql`
   - Executar seção por seção ou tudo de uma vez

#### **Opção 3: Execução via phpMyAdmin**
1. **Acessar phpMyAdmin**
2. **Criar o banco:** `CREATE DATABASE ecommerce;`
3. **Importar Schema:**
   - Selecionar database `ecommerce`
   - Aba "Importar"
   - Escolher `schema_ecommerce.sql`
4. **Executar Queries:**
   - Aba "SQL"
   - Copiar e colar conteúdo de `queries_complexas.sql`

### ⚡ Comandos Rápidos de Verificação

Após executar o schema, verificar se tudo foi criado corretamente:

```sql
-- Verificar banco criado
SHOW DATABASES LIKE 'ecommerce';

-- Usar o banco
USE ecommerce;

-- Verificar tabelas criadas
SHOW TABLES;

-- Contar registros nas principais tabelas
SELECT 'Clientes' as tabela, COUNT(*) as total FROM cliente
UNION ALL
SELECT 'Produtos', COUNT(*) FROM produto  
UNION ALL
SELECT 'Pedidos', COUNT(*) FROM pedido
UNION ALL
SELECT 'Fornecedores', COUNT(*) FROM fornecedor;
```

### 🎯 Principais Consultas para Testar

Após a instalação, execute estas queries para validar:

```sql
-- 1. Verificar clientes PF/PJ
SELECT 
    primeiroNome,
    CASE WHEN cpf IS NOT NULL THEN 'PF' ELSE 'PJ' END as tipo,
    COALESCE(cpf, cnpj) as documento
FROM cliente;

-- 2. Ver pedidos com valores totais
SELECT 
    p.idPedido,
    c.primeiroNome,
    SUM(pr.valor * pp.produtoQuantidade) + p.frete as valorTotal
FROM pedido p
JOIN cliente c ON p.idCliente = c.idCliente  
JOIN produtoPedido pp ON p.idPedido = pp.idPedido
JOIN produto pr ON pp.idProduto = pr.idProduto
GROUP BY p.idPedido, c.primeiroNome, p.frete;

-- 3. Verificar vendedor que é fornecedor
SELECT 
    v.razaoSocial as vendedor,
    f.razaoSocial as fornecedor,
    v.cnpj
FROM vendedor v
JOIN fornecedor f ON v.cnpj = f.cnpj;
```# 🛒 Projeto Lógico de Banco de Dados - E-commerce

## 📋 Descrição do Projeto

Este projeto implementa um modelo lógico completo de banco de dados para um sistema de e-commerce, desenvolvido como parte do desafio de projeto do bootcamp. O sistema contempla todas as funcionalidades essenciais de uma plataforma de comércio eletrônico, incluindo gestão de clientes, produtos, pedidos, pagamentos e entregas.

## 🎯 Objetivos Alcançados

✅ **Modelagem Lógica Completa**: Implementação do modelo EER (Enhanced Entity-Relationship) em estrutura relacional  
✅ **Refinamentos Implementados**:
- Cliente PJ e PF com constraint de exclusividade
- Múltiplas formas de pagamento por cliente  
- Sistema de entrega com status e código de rastreio  
✅ **Queries SQL Complexas**: Demonstração de todos os conceitos solicitados  
✅ **Dados de Teste**: Persistência de dados para validação das funcionalidades  

## 🏗️ Arquitetura do Banco de Dados

### Entidades Principais

| Tabela | Descrição | Características |
|--------|-----------|----------------|
| `cliente` | Cadastro de clientes PF/PJ | Constraint de exclusividade CPF/CNPJ |
| `produto` | Catálogo de produtos | Categorização e avaliações |
| `pedido` | Pedidos realizados | Status e rastreamento |
| `fornecedor` | Fornecedores dos produtos | Gestão da cadeia de suprimentos |
| `vendedor` | Vendedores third-party | Marketplace multi-vendor |
| `estoque` | Controle de estoque | Localização e quantidades |

### Entidades de Relacionamento

| Tabela | Relacionamento | Funcionalidade |
|--------|---------------|---------------|
| `formaPagamento` | Cliente → Pagamento | Múltiplas formas por cliente |
| `pagamento` | Pedido → Forma Pagamento | Processamento de pagamentos |
| `entrega` | Pedido → Entrega | Rastreamento e status |
| `produtoPedido` | Produto ↔ Pedido | Itens do pedido |
| `produtoFornecedor` | Produto ↔ Fornecedor | Cadeia de suprimentos |
| `produtoVendedor` | Produto ↔ Vendedor | Marketplace |
| `produtoEstoque` | Produto ↔ Estoque | Localização física |

## 🔧 Principais Características Técnicas

### Constraints Implementadas

```sql
-- Cliente deve ser PJ OU PF, nunca ambos
CONSTRAINT chk_cliente_pj_pf CHECK (
    (cpf IS NOT NULL AND cnpj IS NULL) OR 
    (cpf IS NULL AND cnpj IS NOT NULL)
)

-- Valores monetários sempre positivos
CONSTRAINT chk_valor_produto CHECK (valor > 0)

-- Avaliações entre 0 e 5
CONSTRAINT chk_avaliacao CHECK (avaliacao >= 0 AND avaliacao <= 5)
```

### Índices para Performance

```sql
CREATE INDEX idx_cliente_cpf ON cliente(cpf);
CREATE INDEX idx_pedido_data ON pedido(dataPedido);
CREATE INDEX idx_produto_categoria ON produto(categoria);
```

### Views Estratégicas

```sql
-- View para pedidos com informações completas
CREATE VIEW vw_pedidos_completos AS...

-- View para controle de estoque
CREATE VIEW vw_produtos_estoque AS...
```

## 📊 Funcionalidades das Queries

### 1. Recuperações Simples (SELECT)
- Listagem de clientes por tipo (PF/PJ)
- Produtos por categoria ordenados por valor
- Consultas básicas com ordenação

### 2. Filtros Avançados (WHERE)
- Clientes Pessoa Física vs Pessoa Jurídica
- Produtos por faixa de preço e categoria
- Pedidos por status e período

### 3. Atributos Derivados
- **Cálculo de Idade**: Idade atual dos clientes PF
- **Valor Total do Pedido**: Produtos + frete
- **Categorização por Valor**: Alto/Médio/Baixo valor
- **Margem de Desconto**: Diferentes percentuais por faixa de preço

### 4. Ordenações (ORDER BY)
- Múltiplos critérios de ordenação
- Ordenação por campos calculados
- Ordenação hierárquica

### 5. Agrupamentos com Filtros (HAVING)
- Clientes com múltiplos pedidos
- Fornecedores com mais de um produto
- Categorias com valor médio elevado

### 6. Junções Complexas (JOINs)
- **INNER JOIN**: Relacionamentos obrigatórios
- **LEFT JOIN**: Informações opcionais
- **UNION**: Combinação de consultas
- Junções entre 4+ tabelas simultâneas

## 🔍 Principais Consultas Implementadas

### Perguntas de Negócio Respondidas

1. **"Quantos pedidos foram feitos por cada cliente?"**
   - Análise completa por tipo de pessoa (PF/PJ)
   - Histórico temporal (primeiro e último pedido)
   - Valor total em fretes

2. **"Algum vendedor também é fornecedor?"**
   - Identificação por CNPJ
   - Análise estatística completa
   - Percentual de sobreposição

3. **"Relação de produtos, fornecedores e estoques"**
   - Visão integrada da cadeia de suprimentos
   - Status de estoque em tempo real
   - Localização física dos produtos

4. **"Relação de nomes dos fornecedores e nomes dos produtos"**
   - Mapeamento completo produto-fornecedor
   - Quantidades fornecidas
   - Organização por categoria

### Análises Avançadas

- **Dashboard Executivo**: KPIs de vendas dos últimos 30 dias
- **Top 5 Clientes**: Ranking por valor gasto
- **Produtos Mais Vendidos**: Análise de performance
- **Análise de Pagamentos**: Formas de pagamento e taxas de aprovação
- **Performance de Entrega**: Análise por transportadora

## 📈 Métricas e KPIs Disponíveis

| Categoria | Métricas Disponíveis |
|-----------|---------------------|
| **Vendas** | Faturamento, Ticket Médio, Pedidos por Período |
| **Clientes** | Segmentação PF/PJ, Frequência de Compra, LTV |
| **Produtos** | Giro de Estoque, Produtos Mais Vendidos, Margem |
| **Logística** | Taxa de Entrega, Tempo Médio, Performance por Transportadora |
| **Financeiro** | Formas de Pagamento, Taxa de Aprovação, Volume |

## 🚀 Como Executar

### Pré-requisitos
- MySQL 8.0 ou superior
- Privilégios para criar database

### Passos para Instalação

1. **Clone o repositório**
```bash
git clone https://github.com/seu-usuario/ecommerce-database.git
cd ecommerce-database
```

2. **Execute o script de criação**
```bash
mysql -u seu_usuario -p < schema_ecommerce.sql
```

3. **Execute as queries de teste**
```bash
mysql -u seu_usuario -p ecommerce < queries_complexas.sql
```

### Estrutura dos Arquivos

```
├── schema_ecommerce.sql      # Script completo do schema + dados
├── queries_complexas.sql     # Todas as consultas implementadas
├── README.md                 # Esta documentação
└── docs/
    ├── modelo_eer.png        # Diagrama conceitual
    └── dicionario_dados.md   # Dicionário de dados
```

## 🎲 Dados de Teste

O sistema inclui dados realistas para teste:
- **5 Clientes** (3 PF + 2 PJ)
- **6 Produtos** (diversas categorias)
- **6 Fornecedores** (cadeia completa)
- **4 Vendedores** (incluindo um que é também fornecedor)
- **5 Pedidos** (diferentes status)
- **Múltiplas formas de pagamento** por cliente
- **Sistema de entrega** com códigos de rastreio

## 🔄 Evoluções Futuras

- [ ] Implementar triggers para auditoria
- [ ] Sistema de cupons e promoções
- [ ] Avaliações e comentários de produtos
- [ ] Sistema de recomendações
- [ ] API REST para integração
- [ ] Dashboard BI com visualizações

## 👥 Contribuindo

Este projeto foi desenvolvido como parte do bootcamp, mas contribuições são bem-vindas:

1. Fork o projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## ✨ Autor

**Seu Nome**
- LinkedIn: (https://linkedin.com/in/efrain-queiroz)
- GitHub: (https://github.com/efrainqueiroz)

---

### 🏆 Desafio Concluído com Sucesso!

Este projeto demonstra a aplicação prática de:
- Modelagem lógica de banco de dados
- Implementação de constraints e relacionamentos
- Queries SQL avançadas
- Análise de dados para tomada de decisão
- Documentação técnica completa
