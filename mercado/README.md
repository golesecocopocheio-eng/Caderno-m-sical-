# MERCADO CONNECT

Gestão de mercados e supermercados para Android. Projeto separado do Bar Connect: tem pasta,
workflow, nome de pacote (`br.com.mercadoconnect`) e chave de assinatura próprios.

- `app/` — o aplicativo (HTML, CSS e JavaScript, sem etapa de compilação)
  - `db.js` — banco local (IndexedDB) com migrações versionadas: versão nova só acrescenta passos
  - `nucleo.js` — regras: razão de movimentações, caixa, recebimento, perdas, inventário, relatórios
  - `ia.js` — contagem de prateleira por foto (Google Gemini, chave do mercado em Ajustes)
  - `telas.js` — interface
- `android-build/` — Capacitor; o APK é gerado pelo workflow `.github/workflows/mercado-apk.yml`

Princípios: estoque = soma das movimentações (nunca editado direto); toda operação tem autor,
aparelho e hora; IA sugere e o funcionário confirma; ajuste de estoque só com aprovação do gerente.
