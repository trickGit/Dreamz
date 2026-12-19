# Diretrizes de Design — DUOPULSE

## Intenção

Criar um diário pessoal de movimento: acolhedor, gentil e expressivo, com a clareza e a velocidade de uso de um app nativo. O visual deve fugir do painel esportivo agressivo. Decoração nunca pode competir com o registro ou a leitura dos dados.

## Personalidade

- Amigável, otimista e sem julgamento.
- Celebra consistência e pequenas conquistas, sem competição ou pressão.
- Descanso é parte normal da rotina. Metas não atingidas não são apresentadas como falha.

## Linguagem visual

- Cartões e controles com cantos arredondados e espaçamento confortável.
- Formas orgânicas e pequenos detalhes ilustrados usados com moderação.
- Tipografia clara, hierarquia simples e tamanhos legíveis.
- Componentes SwiftUI e padrões de navegação nativos.
- SF Symbols consistentes; evitar misturar estilos de ícones.

## Paleta inicial

| Token | Cor inicial | Aplicação |
|---|---|---|
| Fundo escuro | `#111318` | Base do tema escuro |
| Superfície escura | `#22252D` | Cartões e áreas agrupadas |
| Destaque principal | `#D9F36B` | Ações principais e progresso |
| Lavanda suave | `#C9B8F5` | Acentos secundários e detalhes acolhedores |
| Pêssego suave | `#FFBEA8` | Pequenos destaques e marcos |
| Azul suave | `#8ECDF2` | Cardio e dados complementares |
| Texto | Branco, carvão e cinzas | Hierarquia adaptada ao tema |

Mapeamento semântico: usar lavanda como acento de força, azul suave para cardio e pêssego para o selo de dia duplo e pequenos marcos. O destaque principal verde-limão fica reservado à ação ou progresso principal. Em botões e superfícies pastéis, usar texto carvão; não colocar texto branco sobre pastéis claros. No tema claro, criar variantes mais escuras para ícones e texto e fundos suaves para cartões. Validar contraste antes de fechar os tokens.

As cores são sementes para prototipagem, não uma paleta final. Definir equivalentes semânticos nos modos claro e escuro e verificar contraste antes de fechar os tokens. Não usar cor como único meio de comunicar tipo ou estado.

## Aplicação por tela

### Início

O progresso semanal deve parecer um convite, não uma cobrança: cartão de progresso arredondado, marcos sutis e mensagens positivas. Mostrar descanso com linguagem neutra. Ações rápidas para força e cardio devem ser fáceis de localizar e visualmente distintas.

### Registro

Formulários enxutos, com seletores visuais para modalidade, intensidade e grupos musculares. Deixar claro quais campos são opcionais. Priorizar toque confortável e salvamento direto, sem animação que atrase a tarefa.

### Histórico

Apresentar sessões como entradas de diário, agrupadas por data local. Diferenciar força e cardio com acentos suaves, além de rótulos e símbolos. O selo de atividade dupla é discreto, positivo e representa uma classificação do dia.

### Estatísticas

Gráficos Swift Charts simples, com poucos acentos e rótulos claros. Usar apenas dados reais. Evitar rankings, linguagem de pressão ou visualizações que façam do descanso uma falha.

### Ajustes e estados vazios

Manter controles familiares do iOS. Estados vazios devem ser amigáveis e sugerir um próximo passo sem urgência ou julgamento.

## Movimento e acessibilidade

- Animações pequenas e funcionais; respeitar a preferência de reduzir movimento.
- Contraste adequado, suporte a Dynamic Type e VoiceOver, alvos de toque confortáveis.
- Não codificar significado apenas por cor; combinar cor com texto, forma ou símbolo.
- Validar os modos Sistema, Claro e Escuro em todas as telas.

## Critérios de consistência

1. O registro deve continuar rápido e claro.
2. O tom nunca culpa por descanso ou metas não atingidas.
3. A aparência é acolhedora sem parecer infantil ou excessivamente decorada.
4. Componentes, cantos, espaçamento, tipografia e cores seguem tokens compartilhados.
5. O visual permanece legível e acessível nos dois temas.
