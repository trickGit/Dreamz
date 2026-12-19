# Registro de Decisões de Arquitetura

Para novas decisões, registrar contexto, decisão, consequências e estado. Marcar propostas como **Proposta** até aprovação.

## ADR-001 — Aplicativo nativo com SwiftUI
- **Estado:** Aceita como direção planejada.
- **Contexto:** O produto busca uma experiência iOS premium e nativa.
- **Decisão:** Usar Swift e SwiftUI, com alvo mínimo iOS 17.
- **Consequências:** Compatibilidade deve ser validada com Xcode 15.2 e o ambiente de desenvolvimento informado.

## ADR-002 — Persistência local na V1
- **Estado:** Aceita.
- **Contexto:** A primeira versão deve ser simples e centrada no uso pessoal.
- **Decisão:** Planejar SwiftData local-first.
- **Consequências:** Backend, contas, autenticação e sincronização em nuvem ficam fora da V1 e exigem aprovação explícita para inclusão.

## ADR-003 — MVVM simplificado
- **Estado:** Aceita como direção planejada.
- **Contexto:** Manter código compreensível e testável sem arquitetura excessiva.
- **Decisão:** Separar apresentação, coordenação de estado e domínio com componentes pequenos.
- **Consequências:** Criar abstrações somente quando resolverem uma necessidade concreta.

## ADR-004 — Calendário semanal e atividade dupla
- **Estado:** Aceita como regra de produto.
- **Contexto:** Progresso e estatísticas precisam de interpretação consistente.
- **Decisão:** Semana de segunda a domingo; meta conta atividades. Dia duplo requer força e cardio na mesma data local e é classificação, não atividade adicional.
- **Consequências:** Usar calendário/fuso local do dispositivo e testar limites de data e semana.

## ADR-005 — Escopo local e sem integrações na V1
- **Estado:** Aceita.
- **Contexto:** Preservar simplicidade, privacidade e viabilidade do projeto.
- **Decisão:** V1 sem backend, contas, autenticação, sincronização, recursos sociais, IA ou Apple Health.
- **Consequências:** Qualquer inclusão precisa de aprovação explícita.
