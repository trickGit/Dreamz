# Tarefas de Desenvolvimento

## Concluído
- [x] Preparar a estrutura do repositório e instruções para agentes.
- [x] Documentar visão, público-alvo, funcionalidades planejadas da V1 e regras de negócio.
- [x] Registrar direção técnica, visual e roteiro do projeto.
- [x] Criar projeto Xcode iOS 17, modelo SwiftData `ActivityEntry` e target `DUOPULSETests`.
- [x] Registrar força com grupos musculares múltiplos, duração, intensidade, data/hora e notas opcionais.
- [x] Registrar cardio com modalidade, duração, distância opcional, intensidade, data/hora e notas opcionais.
- [x] Criar histórico cronológico agrupado por data, filtros, detalhes, edição, exclusão e selo de dia duplo.
- [x] Atualizar identidade visual acolhedora com tokens claro/escuro em `DUOPULSE/Design/Theme.swift`.
- [x] Criar e integrar o AppIcon do DUOPULSE, sem texto, com marca de pulso e folha/coração em paleta lima, azul, pêssego e off-white, incluindo escalas iPhone, iPad e marketing.
- [x] Criar aba Ajustes com idioma (PT/EN/KO + sistema), meta semanal (`1...14`, padrão `5`), distância informativa em `km`, aparência (`Sistema`/`Claro`/`Escuro`), Sobre/versão e aviso de armazenamento local.
- [x] Criar V1 enxuta de Estatísticas com seletor Semana/Mês, totais reais, gráfico por período, progresso da meta semanal, estado vazio e localização PT/EN/KO.

## Pendente

### Validação desta retomada (Xcode 15.2 / iPhone 15 iOS 17.2)
- [x] Executar `xcodebuild test` na suíte completa: 53 testes, 0 falhas.
- [x] Confirmar no app compilado os recursos `pt-BR.lproj`, `en.lproj` e `ko.lproj`.
- [x] Conferir visualmente Ajustes em inglês com tema escuro: idioma, aparência, meta padrão 5 (faixa 1–14) e distância somente em km.
- [ ] Repetir navegação manual de troca imediata PT/EN/KO e aparência no simulador após reinicialização estável; a captura de inglês/escuro foi feita, mas o Simulator ficou sem responder durante a navegação seguinte.

### 1. Repositório e documentação
- [ ] Revisar e aprovar decisões de produto ainda abertas.

### 2. Design visual e protótipos
- [ ] Validar variações claro/escuro, Dynamic Type e truncamento em PT/EN/KO nas telas novas e existentes.

### 3. Funcionalidades principais
- [ ] Evoluir Início com progresso semanal real (consumindo `weeklyGoal`), distribuição e atividades recentes.
- [ ] Evoluir Estatísticas além da V1 enxuta: dias duplos, distribuição por tipo e outras métricas somente após aprovação explícita.

### 4. Testes e refinamento
- [ ] Revalidar regras de semana segunda-domingo, meta por atividade, fuso local e classificação de dia duplo no Início e Estatísticas.
- [ ] Validar manualmente em simulador exclusão, edição, aparência e troca de idioma em PT/EN/KO.
- [ ] Refinar acessibilidade, estados vazios e desempenho.

### 5. Lançamento V1
- [ ] Aprovar checklist de lançamento e preparar distribuição.

## Fora da V1 sem aprovação explícita
Backend, contas, autenticação, sincronização em nuvem, recursos sociais, IA e Apple Health.
