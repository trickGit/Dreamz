# Plano Técnico

## Plataforma e ferramentas planejadas

Aplicativo nativo para iOS, escrito em Swift e SwiftUI, com SwiftData para persistência local, Swift Charts para visualizações, SF Symbols para ícones e XCTest para testes. Arquitetura MVVM simplificada. O projeto deve permanecer leve e compatível com o alvo mínimo iOS 17 e o ambiente informado: macOS Ventura 13.7.8, Xcode 15.2, MacBook Pro Intel 2017 com 8 GB de RAM.

## Arquitetura

- **Views SwiftUI:** apresentação, navegação nativa e entrada de dados.
- **View models:** estado e coordenação da lógica de apresentação, sem abstrações genéricas prematuras.
- **Domínio:** tipos explícitos para atividades, modalidades, intensidade e datas.
- **Persistência:** acesso local via SwiftData encapsulado em componentes pequenos e testáveis.
- **Estatísticas:** agregações derivadas dos registros reais; nenhuma amostra fictícia apresentada como dado do usuário.

Esta arquitetura é uma direção planejada, ainda não implementada.

## Conceitos de dados planejados

Uma atividade deve distinguir força de cardio, ter identificador estável, data/hora, duração e intensidade, além de observações opcionais. Treinos de força admitem múltiplos grupos musculares; cardio registra modalidade e distância opcional. Modelos finais devem evitar campos obrigatórios irrelevantes e permitir edição e exclusão. Unidades e estratégia de migração devem ser definidas antes da implementação.

## Persistência e calendário

SwiftData armazenará os dados localmente na V1. Datas para agrupamento, semanas, meta e atividade dupla devem ser calculadas usando calendário e fuso local do dispositivo. A semana é de segunda a domingo. Dia duplo exige força e cardio na mesma data local e é apenas uma classificação. Não planejar backend, contas, autenticação ou sincronização na V1.

## Interface e design system

Usar componentes SwiftUI, padrões de navegação nativos, SF Symbols, tipografia e espaçamento consistentes, modo claro/escuro e animações sutis. A paleta inicial está em `DESIGN.md`; validar contraste e cores adaptáveis durante prototipagem.

## Testes

XCTest deve cobrir regras de calendário e meta semanal, classificação de atividade dupla, campos opcionais, registros retroativos, edição/exclusão, persistência e agregações estatísticas. Datas de teste devem controlar calendário e fuso para resultados determinísticos. Testar estados vazios e garantir que estatísticas usem registros reais.

## Estado atual e abertura no Xcode

O projeto Xcode inicial é apenas um ponto de entrada compilável, sem funcionalidades de produto. Abra `DUOPULSE.xcodeproj` no Xcode 15.2 e selecione o esquema `DUOPULSE`. A tela inicial informa que o desenvolvimento ainda não começou. Não há dependências externas nem configuração de backend.

## Restrições

Não adicionar dependências desnecessárias. Não implementar funcionalidades, backend ou integrações externas antes da fase correspondente e aprovação. Considerar memória e capacidade limitadas do computador de desenvolvimento.
