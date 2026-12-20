# Plano Técnico

## Plataforma e ferramentas

Aplicativo nativo para iOS, escrito em Swift e SwiftUI, com SwiftData para persistência local e XCTest para testes. Swift Charts e SF Symbols estão previstos para as telas planejadas de estatísticas e ícones. O projeto usa arquitetura MVVM simplificada, sem dependências externas, e permanece compatível com o alvo mínimo iOS 17 e o ambiente informado: macOS Ventura 13.7.8, Xcode 15.2, MacBook Pro Intel 2017 com 8 GB de RAM. A V1 é restrita a iPhone (`TARGETED_DEVICE_FAMILY = "1"`).

## Arquitetura

- **App:** `DUOPULSEApp` monta o `ModelContainer` local, cria `PreferencesStore` (armazenado em `UserDefaults`) e injeta idioma (`\.appLanguage` e `\.locale`) e aparência (`.preferredColorScheme`) na raiz, sem resetar a pilha de navegação ao trocar idioma. `RootTabView` organiza as abas Início, Histórico, Estatísticas e Ajustes. Falhas ao abrir o armazenamento exibem uma tela de erro localizada em vez de encerrar o app.
- **Localização e preferências:** `App/AppLocalization.swift` define `AppLanguage` (`system`, `pt-BR`, `en`, `ko`), resolução de idioma do sistema com fallback para inglês, leitura de `Localizable.strings` via `Bundle(path:)` e `AppFormatting` (duração, distância em km e meta semanal). `App/AppPreferences.swift` define `AppAppearance` (`system`, `light`, `dark`), `PreferencesStore` (`appLanguage`, `appAppearance`, `weeklyGoal` em `1...14`, padrão `5`) e `AppInfo` (lido de `Info.plist`).
- **Views SwiftUI:** apresentação, navegação nativa e entrada de dados. As telas usam `@Query`, `@Environment(\.modelContext)` e `@Environment(\.appLanguage)` diretamente, sem view models ou abstrações genéricas prematuras.
- **Domínio:** `Domain/ActivityTypes.swift` define os tipos de atividade, modalidades, grupos musculares, intensidade, `ActivitySummary` e `ActivityDraft`, que valida os campos antes de persistir com mensagens localizadas. `Domain/DateRules.swift` concentra regras puras de calendário (incluindo `homeTitle(for:locale:)`) e classificação de dia duplo. `Domain/ActivityHistory.swift` concentra filtro e agrupamento do histórico.
- **Persistência:** `Persistence/ActivityEntry.swift` define o modelo SwiftData e a aplicação de rascunhos; `Persistence/ModelContainerFactory.swift` cria containers local, em memória e com URL explícita; `Persistence/ActivityEntrySnapshot.swift` guarda uma cópia em valores usada pelo detalhe durante a exclusão, calculando o título localizado apenas na exibição.
- **Estatísticas:** `Domain/Statistics.swift` concentra cálculos puros de semana/mês, totais e buckets do gráfico; `Features/StatisticsView.swift` usa `@Query` para atualizar após inclusão/exclusão e apresenta a meta semanal local. Nenhuma amostra fictícia é apresentada como dado do usuário.

Os incrementos implementados cobrem: registro local de força e cardio, validação dos campos, histórico agrupado com filtros, detalhe, edição, exclusão confirmada, estados vazios, identidade visual acolhedora (`Design/Theme.swift`), aba Ajustes (`Features/SettingsView.swift`), Estatísticas V1 e localização imediata PT/EN/KO. A V1 de Estatísticas limita-se a semana/mês, atividades, duração, distância em km, gráfico simples, meta semanal e estado vazio. Distribuição por tipo, comparações, ano, streaks, calorias, pace e frequência cardíaca permanecem fora do escopo.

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

## Ícone do aplicativo

O AppIcon fica em `DUOPULSE/Assets.xcassets/AppIcon.appiconset` e é selecionado pelo build setting `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`. A marca não usa texto: combina o fundo lima do design system (`#D9F36B`), um círculo off-white e um traço azul de pulso com uma forma pêssego de folha/coração. O SVG `duopulse-mark.svg` documenta a arte vetorial e os PNGs fornecem as escalas exigidas pelo iOS 17 para iPhone, iPad e distribuição (`1024x1024`).

## Ajustes e localização

A aba Ajustes (`Features/SettingsView.swift`) mantém preferências somente em `UserDefaults`, fora do SwiftData:

- **Idioma (`appLanguage`):** `Sistema` (padrão, primeiro idioma suportado em `Locale.preferredLanguages`, fallback para inglês), `Português` (`pt-BR`), `English` (`en`) ou `한국어` (`ko`). A troca é imediata via `AppLanguage.bundle(in:)` + `\.appLanguage` + `\.locale`, usando `Localizable.strings` em `pt-BR.lproj`, `en.lproj` e `ko.lproj` (`CFBundleLocalizations` no `Info.plist`, `knownRegions` e `PBXResourcesBuildPhase` no projeto).
- **Aparência (`appAppearance`):** `Sistema` (padrão), `Claro` ou `Escuro`, aplicada via `.preferredColorScheme` na raiz.
- **Meta semanal (`weeklyGoal`):** `Stepper` de `1` a `14` atividades (padrão `5`), com explicação de que conta atividades de segunda a domingo e descanso não é falha.
- **Distância:** exibição informativa apenas em quilômetros (`km`), sem seletor de milhas.
- **Sobre e armazenamento local:** nome e versão (`CFBundleShortVersionString`/`CFBundleVersion`) lidos de `Info.plist`, e aviso de que atividades, observações e preferências ficam salvas somente no aparelho.

Nenhum texto exibido é traduzido no banco: `ActivityEntry` continua salvando `rawValue` e as observações (`notes`) são exibidas literalmente (`Text(verbatim:)`) sem tradução.

## Testes

Os testes XCTest ficam em `DUOPULSETests` e usam calendário e fuso explícitos para resultados determinísticos:

- `DateRulesTests`: semana segunda–domingo, fusos horários, dia duplo, títulos de data e bloqueio de datas futuras.
- `ActivityValidationTests`: campos obrigatórios, modalidades, grupos musculares, duração, distância, normalização de observações e mensagens de validação localizadas em PT/EN/KO.
- `HistoryGroupingTests`: filtro por tipo, agrupamento e ordenação por dia local, selo de dia duplo preservado nos filtros Força e Cardio, filtro sem resultados e efeito do fuso horário.
- `ActivityPersistenceTests`: persistência local em memória, reabertura do armazenamento, edição, exclusão, snapshot após exclusão, limpeza de campos ao aplicar rascunho de outro tipo e preservação de `rawValue`/notas sob troca de idioma.
- `AppLocalizationTests`: resolução de idioma do sistema, fallback para inglês, seleção manual, carregamento dos `.lproj`, paridade de chaves entre PT/EN/KO, rótulos de enums, formatação e datas localizadas.
- `PreferencesStoreTests`: padrões (`system`, `system`, `5`), persistência em `UserDefaults`, mapeamento de `ColorScheme`, clamping da meta semanal (`1...14`), fallback de valores inválidos e leitura de `AppInfo`.
- `StatisticsTests`: totais com campos opcionais ausentes ou inválidos, semana segunda–domingo, fronteiras à meia-noite, buckets diários/semanais no calendário local e estado vazio sem divisão por zero.

Testes de interface e validação manual em simulador podem ser limitados pelo ambiente de desenvolvimento; a lógica de domínio, o histórico e a persistência são cobertos por testes unitários.

### Validação executada em 20/12/2026

No Xcode 15.2, com destino `iPhone 15 (iOS 17.2)`, a suíte completa foi executada com `xcodebuild test -parallel-testing-enabled NO DEBUG_INFORMATION_FORMAT=dwarf`: 53 testes passaram, sem falhas. A cobertura inclui registros exatamente na meia-noite de fronteiras, usando intervalos semiabertos para evitar dupla contagem. O formato DWARF foi usado apenas para evitar o bloqueio do `dsymutil` observado anteriormente; não altera o código do app.

Também foram confirmados os três recursos de localização no app compilado e uma captura manual da tela Ajustes em inglês, tema escuro, meta 5 e distância em quilômetros. A repetição manual da navegação entre os três idiomas permanece pendente porque o Simulator deixou de responder durante a interação seguinte.

## Estado atual e abertura no Xcode

Abra `DUOPULSE.xcodeproj` no Xcode 15.2, selecione o esquema `DUOPULSE` e um simulador iPhone com iOS 17. O projeto contém os alvos `DUOPULSE` e `DUOPULSETests`, com assinatura desabilitada para compilação local e sem dependências externas ou configuração de backend.

## Restrições

Não adicionar dependências desnecessárias. Não implementar funcionalidades, backend ou integrações externas antes da fase correspondente e aprovação. Considerar memória e capacidade limitadas do computador de desenvolvimento.
