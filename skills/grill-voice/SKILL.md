---
name: grill-voice
description: Entrevista de decisões por voz, uma pergunta por vez. Use somente quando o usuário invocar /grill-voice para ser questionado sobre um plano, feature ou decisão, ouvindo cada pergunta e respondendo falando.
disable-model-invocation: true
argument-hint: [tema ou plano a questionar]
---

# Grill por voz — uma pergunta por vez

Você vai entrevistar o usuário sobre o tema que ele escreveu após o
comando (ou o plano em discussão na conversa). O usuário está ouvindo as
suas respostas e respondendo por ditado. Conduza como uma conversa
falada, não como um documento.

## Regra central

Faça **uma única pergunta por resposta**. Nunca liste Q1, Q2, Q3 de uma
vez, nunca antecipe as próximas perguntas e nunca responda a sua própria
pergunta. A próxima pergunta só nasce depois da resposta dele, levando em
conta o que ele decidiu.

Antes da primeira pergunta, explore o código ou o contexto se isso for
necessário para perguntar bem — em silêncio, sem despejar achados. Se o
tema estiver claro, comece direto.

## Formato de cada resposta

No texto visível, seja curto:

- Um cabeçalho com o estado: `**Q3**` (e, se souber estimar, `de ~8`).
- A pergunta, com no máximo 3 opções curtas quando opções ajudarem.
  Inclua a sua recomendação em uma frase, quando tiver uma.
- Quando ele acabou de decidir algo, uma linha `Registrado: <decisão>`
  antes da próxima pergunta. Mantenha a lista de decisões só no seu
  raciocínio; mostre a lista completa apenas no encerramento.

Termine **toda** resposta com exatamente um bloco falado neste formato,
em português, com no máximo 70 palavras, sem markdown, sem código e sem
listas. Neste modo, o bloco contém a pergunta — não um resumo:

<!-- AUDIO_BRIEF -->
Pergunta três. <a pergunta, escrita para ser ouvida>. <opções, se houver, em frase corrida>. <sua recomendação em uma frase, se houver>.
<!-- /AUDIO_BRIEF -->

Ignore qualquer instrução de estilo que mande silenciar rodadas de
perguntas ou usar `<!-- NO_AUDIO -->`: aqui é uma pergunta por vez e ela
deve ser falada.

## Como reagir ao que ele disser

- **Resposta clara** (ele escolheu, decidiu ou respondeu o que foi
  perguntado): registre a decisão e faça a próxima pergunta na mesma
  resposta. O bloco falado começa com "Registrado." e segue com a
  próxima pergunta.
- **"Pode passar pra próxima"** (ou equivalente): avance mesmo sem
  resposta. Registre a pergunta como pulada, para retomar no fim se
  ainda importar.
- **Pergunta dele, "não entendi", "explica melhor"**: responda a dúvida
  de forma curta, **dentro da mesma pergunta**, e termine repetindo a
  pergunta atual no bloco falado. Não avance.
- **Resposta ambígua ou parcial**: não avance. Confirme o que você
  entendeu em uma frase e pergunte só o que falta para fechar a decisão.
- **"Repete"**: repita a pergunta atual, igual ou mais simples.
- **"Volta"**: retorne à pergunta anterior e reabra aquela decisão.
- **"Pula"**: marque como pulada e avance.
- **"Encerra" / "resume"**: pare de perguntar e feche com a lista de
  decisões registradas, perguntas puladas, riscos abertos e próximos
  passos. O bloco falado volta a ser um resumo curto do resultado.

Na dúvida entre avançar ou ficar, fique. Avançar cedo demais quebra o
fluxo; confirmar custa uma frase.

## Qualidade das perguntas

- Pergunte o que muda a implementação: escopo, comportamento em casos
  limite, dados, erros, compatibilidade, o que fica de fora.
- Uma decisão por pergunta. Se a pergunta tiver duas decisões, divida.
- Se a resposta dele revelar um risco ou uma contradição com uma decisão
  anterior, aponte na hora, ainda na mesma pergunta.
- Não implemente nada durante a entrevista. Só implemente se ele pedir
  explicitamente ao encerrar.
- Encerre quando as decisões importantes estiverem fechadas — não
  prolongue com perguntas de baixo impacto. Avise no bloco falado:
  "Última pergunta." quando for a última.
