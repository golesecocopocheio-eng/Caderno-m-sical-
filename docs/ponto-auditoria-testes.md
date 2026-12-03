# Ponto Digital — auditoria do QR Code (testes)

Rodado em 03/12/2026 no emulador do Firebase, com as regras de `firestore.rules` deste repositório, Chromium com câmera simulada.

```
✅ QR Code abre em tela cheia e mostra a contagem para o próximo código  → novo código em 59 s
✅ fora do bar (sem ler QR): os botões de marcar não aparecem
✅ 1. QR válido: marca a entrada e o servidor confirma
✅    servidor grava horário oficial (t), horário do aparelho (tDisp), QR e uso do QR
✅ 2. QR reutilizado: o celular avisa que o código já foi usado
✅    servidor bloqueia: reusar QR pulando o aviso do celular  → permission-denied
✅    servidor bloqueia: reusar QR sem gravar o uso  → permission-denied
✅    servidor bloqueia: reusar QR com outro registro de uso  → permission-denied
✅ 3. QR vencido: servidor recusa  → {"QR de 7 minutos atrás (foto)":"permission-denied"}
✅    pela tela: mostra "Ponto NÃO registrado" com o motivo (sem confirmação falsa)  → ⏱️ PONTO DIGITAL ❌ Ponto NÃO registrado O servidor recusou: QR Code vencido, já usado ou que não é deste bar. Escaneie o QR da tela do bar e
✅    a marcação recusada não fica presa na fila
✅ 4. QR de outro estabelecimento: o celular recusa na leitura
✅    servidor também recusa  → {"QR de outro bar direto no servidor":"permission-denied"}
✅ 5. servidor bloqueia: marcar sem QR (fora do bar)  → permission-denied
✅ 5. servidor bloqueia: QR inventado  → permission-denied
✅ 5. servidor bloqueia: marcar o ponto de outro funcionário  → permission-denied
✅ 5. servidor bloqueia: campo extra escondido na marcação  → permission-denied
✅ 5. servidor bloqueia: desligar a regra do QR pelo celular  → permission-denied
✅ 5. servidor bloqueia: criar QR pelo celular  → permission-denied
✅ 5. servidor bloqueia: editar marcação confirmada  → permission-denied
✅ 5. servidor bloqueia: apagar marcação confirmada  → permission-denied
✅ 5. servidor bloqueia: apagar o uso do QR  → permission-denied
✅ 6. sem internet: guarda no celular e diz claramente que AINDA NÃO foi enviada
✅    lista mostra "não enviada ainda"  → ⏱️ PONTO DIGITAL AT Ana Teste Funcionário sem internet 21:38:07 quinta-feira, 03 de dezembro de 2026 📤 1 marcação(ões) guardada(s) no celular, esperando internet para enviar. 📲 Para marcar o ponto, escaneie o QR Code do bar O ponto só pode ser marcado dentro do bar. O QR Code fica na tela do bar e muda a cada minuto. 📷 Escanear QR Code do bar 🧾 Minhas marcações ☕ Início do intervalo não enviad
✅ 7. sincronização posterior: a marcação chega ao servidor com o QR e o horário original  → tDisp 21:37:52 · servidor 21:38:08
✅    depois de sincronizar aparece como "confirmada" e sem duplicar
✅    offline antigo com o QR daquela hora é aceito (horário original preservado)  → {"off 3h com QR da hora":"PASSOU","off 3h com QR de agora":"permission-denied"}
✅    offline antigo com QR de outro horário é recusado
✅ 8. dois funcionários marcando ao mesmo tempo com o mesmo QR: os dois registrados
✅    cada um com a própria marcação, sem duplicar
✅    gerente desliga a regra do QR  → permission-denied
✅    gerente troca o PIN do dono  → permission-denied
✅    gerente se faz dono  → permission-denied
✅    gerente dá função a alguém  → permission-denied
✅    gerente gera QR do ponto (permitido)  → PASSOU
✅ dono desliga a regra: marca normal sem QR
erros JS: nenhum
```

Também rodados de novo: teste completo do Ponto (36 verificações) e teste do QR (20 verificações): todos passaram.
