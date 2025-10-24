-- Tabelas principais solicitadas
CREATE TABLE IF NOT EXISTS usuarios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  data_criacao DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS produtos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  preco DECIMAL(10,2) NOT NULL,
  estoque INT NOT NULL,
  categoria VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS pedidos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  produto VARCHAR(100) NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  data_pedido DATETIME NOT NULL,
  CONSTRAINT fk_pedidos_usuarios
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- Tabelas adicionais (15) com relacionamentos

-- 1) Telefones do usuário (1:N)
CREATE TABLE IF NOT EXISTS telefones (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  numero VARCHAR(20) NOT NULL,
  tipo VARCHAR(20) NULL, -- ex: mobile, fixo, comercial
  CONSTRAINT uq_telefones_usuario_numero UNIQUE (usuario_id, numero),
  CONSTRAINT fk_telefones_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- 2) Endereços do usuário (1:N)
CREATE TABLE IF NOT EXISTS enderecos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  rua VARCHAR(120) NOT NULL,
  numero VARCHAR(20) NOT NULL,
  complemento VARCHAR(100) NULL,
  bairro VARCHAR(80) NULL,
  cidade VARCHAR(80) NOT NULL,
  estado VARCHAR(2) NOT NULL,
  cep VARCHAR(20) NOT NULL,
  pais VARCHAR(50) NOT NULL,
  tipo VARCHAR(20) NULL, -- ex: residencial, comercial
  CONSTRAINT fk_enderecos_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- 3) Perfis de acesso
CREATE TABLE IF NOT EXISTS perfis (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(50) NOT NULL UNIQUE
);

-- 4) Associação de usuários a perfis (N:N)
CREATE TABLE IF NOT EXISTS usuarios_perfis (
  usuario_id INT NOT NULL,
  perfil_id INT NOT NULL,
  PRIMARY KEY (usuario_id, perfil_id),
  CONSTRAINT fk_usuarios_perfis_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_usuarios_perfis_perfil
    FOREIGN KEY (perfil_id) REFERENCES perfis(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- 5) Carrinho (1:1 ou 1:N com usuário)
CREATE TABLE IF NOT EXISTS carrinhos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_carrinhos_usuario UNIQUE (usuario_id),
  CONSTRAINT fk_carrinhos_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- 6) Itens do carrinho (1:N com carrinho / N:1 com produto)
CREATE TABLE IF NOT EXISTS carrinho_itens (
  id INT AUTO_INCREMENT PRIMARY KEY,
  carrinho_id INT NOT NULL,
  produto_id INT NOT NULL,
  quantidade INT NOT NULL,
  preco_unitario DECIMAL(10,2) NOT NULL,
  CONSTRAINT ck_carrinho_itens_qtd CHECK (quantidade > 0),
  CONSTRAINT fk_carrinho_itens_carrinho
    FOREIGN KEY (carrinho_id) REFERENCES carrinhos(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_carrinho_itens_produto
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT uq_carrinho_item UNIQUE (carrinho_id, produto_id)
);

-- 7) Cupons de desconto
CREATE TABLE IF NOT EXISTS cupons (
  id INT AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(40) NOT NULL UNIQUE,
  desconto_percentual DECIMAL(5,2) NULL,
  desconto_valor DECIMAL(10,2) NULL,
  validade_inicio DATETIME NULL,
  validade_fim DATETIME NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE
);

-- 8) Associação de cupons a pedidos (N:N)
CREATE TABLE IF NOT EXISTS pedidos_cupons (
  pedido_id INT NOT NULL,
  cupom_id INT NOT NULL,
  PRIMARY KEY (pedido_id, cupom_id),
  CONSTRAINT fk_pedidos_cupons_pedido
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_pedidos_cupons_cupom
    FOREIGN KEY (cupom_id) REFERENCES cupons(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- 9) Pagamentos de pedidos (1:N)
CREATE TABLE IF NOT EXISTS pagamentos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  metodo VARCHAR(30) NOT NULL, -- ex: cartao, pix, boleto
  valor DECIMAL(10,2) NOT NULL,
  status VARCHAR(30) NOT NULL, -- ex: aprovado, pendente, falhado
  data_pagamento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pagamentos_pedido
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- 10) Envios/entregas (1:1 ou 1:N com pedido)
CREATE TABLE IF NOT EXISTS envios (
  id INT AUTO_INCREMENT PRIMARY KEY,
  pedido_id INT NOT NULL,
  endereco_id INT NULL,
  transportadora VARCHAR(60) NULL,
  codigo_rastreio VARCHAR(60) NULL,
  status VARCHAR(30) NOT NULL, -- ex: preparado, enviado, entregue
  data_envio DATETIME NULL,
  data_entrega DATETIME NULL,
  CONSTRAINT fk_envios_pedido
    FOREIGN KEY (pedido_id) REFERENCES pedidos(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_envios_endereco
    FOREIGN KEY (endereco_id) REFERENCES enderecos(id)
    ON DELETE SET NULL ON UPDATE CASCADE
);

-- 11) Avaliações de produtos (N:N com payload)
CREATE TABLE IF NOT EXISTS avaliacoes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  produto_id INT NOT NULL,
  nota TINYINT NOT NULL,
  comentario TEXT NULL,
  data_avaliacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_avaliacoes_nota CHECK (nota BETWEEN 1 AND 5),
  CONSTRAINT fk_avaliacoes_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_avaliacoes_produto
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT uq_avaliacao_por_usuario UNIQUE (usuario_id, produto_id)
);

-- 12) Favoritos (lista de desejos) - composição PK
CREATE TABLE IF NOT EXISTS favoritos (
  usuario_id INT NOT NULL,
  produto_id INT NOT NULL,
  data_adicao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (usuario_id, produto_id),
  CONSTRAINT fk_favoritos_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_favoritos_produto
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- 13) Movimentações de estoque
CREATE TABLE IF NOT EXISTS estoque_movimentos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  produto_id INT NOT NULL,
  tipo VARCHAR(20) NOT NULL, -- ex: ENTRADA, SAIDA
  quantidade INT NOT NULL,
  motivo VARCHAR(100) NULL,
  data_movimento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_estoque_qtd CHECK (quantidade > 0),
  CONSTRAINT fk_estoque_produto
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
    ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 14) Logs de acesso do usuário
CREATE TABLE IF NOT EXISTS logs_acesso (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NULL,
  ip VARCHAR(45) NOT NULL,
  user_agent VARCHAR(255) NULL,
  data_acesso DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_logs_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE SET NULL ON UPDATE CASCADE
);

-- 15) Notificações do usuário
CREATE TABLE IF NOT EXISTS notificacoes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT NOT NULL,
  tipo VARCHAR(50) NOT NULL,
  mensagem TEXT NOT NULL,
  lida BOOLEAN NOT NULL DEFAULT FALSE,
  data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notificacoes_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON DELETE CASCADE ON UPDATE CASCADE
);
