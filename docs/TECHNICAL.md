# Plano Técnico

## Plataforma e ferramentas

Aplicativo nativo para iOS, escrito em Swift e SwiftUI, com SwiftData para persistência local e XCTest para testes. Swift Charts e SF Symbols estão previstos para as telas planejadas de estatísticas e ícones. O projeto usa arquitetura MVVM simplificada, sem dependências externas, e permanece compatível com o alvo mínimo iOS 17 e o ambiente informado: macOS Ventura 13.7.8, Xcode 15.2, MacBook Pro Intel 2017 com 8 GB de RAM. A V1 é restrita a iPhone (`TARGETED_DEVICE_FAMILY = "1"`).

## Arquitetura

- **App:** `DUOPULSEApp` monta o `ModelContainer` local e `RootTabView` organiza as abas Início, Histórico, Estatísticas e Ajustes. Falhas ao abrir o armazenamento exibem uma tela de erro em vez de encerrar o app.
- **Views SwiftUI:** apresentação, navegação nativa e entrada de dados. As telas usam `@Query` e `@Environment(\.modelContext)` diretamente, sem view models ou abstrações genéricas prematuras.
- **Domínio:** `Domain/ActivityTypes.swift` define os tipos de atividade, modalidades, grupos musculares, intensidade e `ActivityDraft`, que valida os campos antes de persistir. `Domain/DateRules.swift` concentra regras puras de calendário e classificação de dia duplo. `Domain/ActivityHistory.swift` concentra filtro e agrupamento do histórico.
- **Persistência:** `Persistence/ActivityEntry.swift` define o modelo SwiftData e a aplicação de rascunhos; `Persistence/ModelContainerFactory.swift` cria containers local, em memória e com URL explícita; `Persistence/ActivityEntrySnapshot.swift` guarda uma cópia em valores usada pelo detalhe durante a exclusão.
- **Estatísticas:** planejadas para um incremento posterior, derivadas somente de registros reais; nenhuma amostra fictícia é apresentada como dado do usuário.

O primeiro incremento vertical está implementado: registro local de força e cardio, validação dos campos, histórico agrupado com filtros, detalhe, edição, exclusão confirmada e estados vazios. A tela inicial ainda é mínima, com ações rápidas para registrar atividades; progresso semanal, meta, distribuição e estatísticas permanecem planejados. As abas Estatísticas e Ajustes mostram um estado provisório honesto até os próximos incrementos.

## Modelo de dados e validação

`ActivityEntry` é um único modelo `@Model` com identificador estável (`UUID`), tipo, data/hora de realização, duração, intensidade, observações opcionais, grupos musculares, modalidade de cardio, distância opcional e datas de criação/atualização. Enums são persistidos como `rawValue` em campos internos (`kindRaw`, `intensityRaw`, `muscleGroupRaws`, `cardioTypeRaw`) e expostos por propriedades tipadas calculadas.

Regras de validação implementadas em `ActivityDraft`:

- Força exige pelo menos um grupo muscular; cardio exige modalidade.
- Duração deve ser maior que zero; datas futuras são bloqueadas e datas passadas são permitidas.
- Distância, quando informada, deve ser finita e maior ou igual a zero.
- Observações são normalizadas (espaços nas pontas removidos; texto vazio vira `nil`).
- Campos opcionais nunca bloqueiam o salvamento.

A edição na V1 mantém o tipo da atividade fixo no formulário. `ActivityEntry.apply` ainda limpa campos específicos do tipo anterior caso receba um rascunho de outro tipo, comportamento coberto por teste.

## Histórico, filtros e dia duplo

O histórico consulta todos os registros ordenados por data decrescente. `DateRules.buckets(for:filter:)` agrupa as atividades por dia local, ordena dias e itens do mais recente para o mais antigo e aplica o filtro Todas, Força ou Cardio.

O selo **Dia duplo** é calculado sobre todos os registros, antes do filtro, e anexado ao grupo do dia correspondente. Assim ele reflete o dia real e permanece visível sobre os filtros Força e Cardio. Dias duplos são apenas uma classificação: nenhuma atividade extra é criada.

Quando há registros no histórico mas o filtro selecionado não retorna resultados, o seletor de filtro continua visível e a lista mostra uma mensagem específica com ação para voltar a Todas. O estado vazio inicial, sem nenhum registro, oferece ações para registrar Força ou Cardio.

## Detalhe, edição e exclusão

O detalhe renderiza a partir de `ActivityEntrySnapshot`, uma cópia em valores. Ao confirmar a exclusão, a tela deixa de mostrar o conteúdo antes de chamar `modelContext.delete` e salvar, evitando que uma re-renderização acesse o modelo removido. Se o salvamento falhar, o contexto é revertido e um alerta é exibido. Após editar, o snapshot é atualizado ao fechar o formulário.

## Persistência e calendário

SwiftData armazena os dados localmente na V1, sem backend, contas, autenticação, sincronização, recursos sociais, IA ou integração com Apple Health. `DateRules` recebe `Calendar` e `TimeZone` injetáveis e força `firstWeekday = 2` (segunda-feira), garantindo semanas de segunda a domingo e agrupamentos por data local do dispositivo independentemente do locale.

Um dia duplo exige pelo menos um treino de força e uma atividade de cardio na mesma data local. O cálculo usa interseção dos dias locais de força e cardio.

## Interface e design system

Componentes SwiftUI, navegação nativa, SF Symbols, tipografia e espaçamento consistentes, com suporte a modo claro/escuro. A paleta inicial está em `DESIGN.md`; contraste e cores adaptáveis devem ser validados durante a evolução visual.

## Testes

Os testes XCTest ficam em `DUOPULSETests` e usam calendário e fuso explícitos para resultados determinísticos:

- `DateRulesTests`: semana segunda–domingo, fusos horários, dia duplo, títulos de data e bloqueio de datas futuras.
- `ActivityValidationTests`: campos obrigatórios, modalidades, grupos musculares, duração, distância e normalização de observações.
- `HistoryGroupingTests`: filtro por tipo, agrupamento e ordenação por dia local, selo de dia duplo preservado nos filtros Força e Cardio, filtro sem resultados e efeito do fuso horário.
- `ActivityPersistenceTests`: persistência local em memória, reabertura do armazenamento, edição, exclusão, snapshot após exclusão e limpeza de campos ao aplicar rascunho de outro tipo.

Testes de interface e validação manual em simulador podem ser limitados pelo ambiente de desenvolvimento; a lógica de domínio, o histórico e a persistência são cobertos por testes unitários.

## Estado atual e abertura no Xcode

Abra `DUOPULSE.xcodeproj` no Xcode 15.2, selecione o esquema `DUOPULSE` e um simulador iPhone com iOS 17. O projeto contém os alvos `DUOPULSE` e `DUOPULSETests`, com assinatura desabilitada para compilação local e sem dependências externas ou configuração de backend.

## Restrições

Não adicionar dependências desnecessárias. Não implementar funcionalidades, backend ou integrações externas antes da fase correspondente e aprovação. Considerar memória e capacidade limitadas do computador de desenvolvimento.
