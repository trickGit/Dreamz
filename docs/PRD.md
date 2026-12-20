# Requisitos do Produto — DUOPULSE

## Visão

O DUOPULSE é um aplicativo nativo de iOS para registrar e visualizar, de forma simples e unificada, treinos de força e atividades cardiovasculares. A ideia central é **“Your entire fitness routine, in one place.”** A tagline é **“Move. Track. Improve.”** O projeto também é uma oportunidade pessoal de desenvolver habilidades práticas em Swift e iOS.

## Público-alvo

Pessoas que praticam modalidades variadas e querem acompanhar a rotina sem depender de vários aplicativos complexos. A experiência inicial considera especialmente quem alterna musculação e cardio durante a semana.

## Escopo da V1 (planejado)

### Início
- Saudação e data atual.
- Progresso semanal e meta padrão de cinco atividades.
- Distribuição entre força e cardio.
- Última atividade registrada e atividades recentes.
- Ações rápidas para registrar força ou cardio.

### Registro de treino de força
- Grupos musculares com seleção múltipla: peito, costas, ombros, bíceps, tríceps, pernas, abdômen, corpo inteiro e outro.
- Duração, intensidade (leve, normal ou intensa), data/hora e observações opcionais.

### Registro de cardio
- Modalidades: corrida, caminhada, esteira, ciclismo, elíptico e outro.
- Tipo, duração, distância opcional, intensidade, data/hora e observações opcionais.

### Histórico
- Lista cronológica agrupada por data, filtros para força e cardio, detalhes, edição e exclusão de atividades, além de estados vazios amigáveis.

### Estatísticas
- Total de atividades; totais semanais e mensais; horas de treino; contagens de força e cardio; distância acumulada; dias de atividade dupla; gráficos de atividade semanal e distribuição.
- Exibir somente dados reais registrados, sem estatísticas fictícias.

### Ajustes
- Idioma da interface: português, inglês ou coreano. A escolha manual é salva localmente; antes da escolha, seguir o idioma do sistema quando suportado.
- Meta semanal (padrão: cinco atividades), distância em quilômetros, aparência (Sistema, Claro ou Escuro), informações e versão do aplicativo.

## Regras de negócio

1. A semana começa na segunda-feira e termina no domingo.
2. A meta semanal conta atividades registradas, não dias consecutivos.
3. Um dia de atividade dupla é uma data de calendário local com pelo menos um treino de força e uma sessão de cardio.
4. Dia de atividade dupla é uma classificação, não uma atividade adicional.
5. Dias de descanso são normais e nunca devem ser tratados como falha.
6. Campos opcionais nunca podem impedir o salvamento.
7. É permitido registrar atividades em datas anteriores.
8. Atividades podem ser editadas e excluídas.
9. Cálculos de datas respeitam o fuso horário local do dispositivo.

## Fora da V1

Backend, contas, autenticação, sincronização em nuvem, recursos sociais, inteligência artificial e integração com Apple Health não fazem parte da V1. Qualquer inclusão exige aprovação explícita.

## Princípios de experiência e qualidade

Simplicidade, consistência, experiência nativa premium, navegação compreensível, acessibilidade e privacidade local. Detalhes visuais estão em `DESIGN.md`; decisões técnicas em `TECHNICAL.md`.
