-- FinQuest: instalação da estrutura em MySQL 8.0.46.
-- Origem: exportação real do Workbench, Dump Structure Only.
-- Somente estrutura: não inclui contas, hashes, metas, economias ou missões.
-- Execute apenas em uma instalação nova, sem tabelas existentes.
-- Não é uma migração: tabelas existentes provocarão erro e não serão apagadas.
-- O dump original foi preservado; use este arquivo para a instalação.

CREATE DATABASE IF NOT EXISTS `finquest_BD`
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE `finquest_BD`;

SET NAMES utf8mb4;

-- Tabelas independentes primeiro; dependências são criadas depois.
CREATE TABLE `usuarios` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `hash_senha` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nome_completo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `criado_em` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `atualizado_em` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unico_usuarios_email` (`email`),
  KEY `indice_usuarios_nome_completo` (`nome_completo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `missoes` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `codigo_missao` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `titulo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `descricao` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ordem_exibicao` int NOT NULL DEFAULT '0',
  `pontos_recompensa` int NOT NULL DEFAULT '0',
  `criado_em` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unico_missoes_codigo_missao` (`codigo_missao`),
  KEY `indice_missoes_ordem_exibicao` (`ordem_exibicao`),
  CONSTRAINT `verificacao_missoes_ordem_exibicao` CHECK ((`ordem_exibicao` >= 0)),
  CONSTRAINT `verificacao_missoes_pontos_recompensa` CHECK ((`pontos_recompensa` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `metas_financeiras` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `usuario_id` bigint NOT NULL,
  `titulo` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `categoria` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `valor_meta` decimal(12,2) NOT NULL,
  `prazo_meses` int DEFAULT NULL,
  `criado_em` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `atualizado_em` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unico_metas_financeiras_usuario_titulo` (`usuario_id`,`titulo`),
  KEY `indice_metas_financeiras_usuario_id` (`usuario_id`),
  KEY `indice_metas_financeiras_categoria` (`categoria`),
  CONSTRAINT `relacao_metas_financeiras_usuarios` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `verificacao_metas_financeiras_prazo_meses` CHECK (((`prazo_meses` is null) or (`prazo_meses` > 0))),
  CONSTRAINT `verificacao_metas_financeiras_valor_meta` CHECK ((`valor_meta` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `movimentacoes_poupanca` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `meta_financeira_id` bigint NOT NULL,
  `valor` decimal(12,2) NOT NULL,
  `criado_em` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `indice_movimentacoes_poupanca_meta_financeira_id` (`meta_financeira_id`),
  KEY `indice_movimentacoes_poupanca_criado_em` (`criado_em`),
  CONSTRAINT `relacao_movimentacoes_poupanca_metas_financeiras` FOREIGN KEY (`meta_financeira_id`) REFERENCES `metas_financeiras` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `verificacao_movimentacoes_poupanca_valor` CHECK ((`valor` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `progresso_missoes_usuarios` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `usuario_id` bigint NOT NULL,
  `missao_id` bigint NOT NULL,
  `concluido_em` timestamp NULL DEFAULT NULL,
  `pontos_obtidos` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unico_progresso_missoes_usuarios_usuario_missao` (`usuario_id`,`missao_id`),
  KEY `indice_progresso_missoes_usuarios_usuario_id` (`usuario_id`),
  KEY `indice_progresso_missoes_usuarios_missao_id` (`missao_id`),
  KEY `indice_progresso_missoes_usuarios_concluido_em` (`concluido_em`),
  CONSTRAINT `relacao_progresso_missoes_usuarios_missoes` FOREIGN KEY (`missao_id`) REFERENCES `missoes` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `relacao_progresso_missoes_usuarios_usuarios` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `verificacao_progresso_missoes_usuarios_pontos_obtidos` CHECK ((`pontos_obtidos` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
