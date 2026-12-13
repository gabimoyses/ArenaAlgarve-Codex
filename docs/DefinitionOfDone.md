# Critérios de conclusão (DoD)

> **Status: aprovado por você em 2026-12-13; aguardando inclusão no repositório do projeto.**
> Rascunho inicial: 2026-12-12. Atualizado: 2026-12-13.

## 0. Regras

- Cada item é verificado por um comando ou teste automatizado. Código de saída `0` significa que passou.
- Um incremento só está concluído quando todos os critérios gerais aplicáveis abaixo e todos os critérios de aceite da `docs/Incrementslist.md` forem aprovados.
- Estes comandos consideram a direção técnica aprovada em `docs/ProductBacklog.md`. Eles deverão ser configurados no repositório quando ele for criado.

## 1. Critérios gerais (para todos os incrementos)

| Código | Critério | Comando de verificação |
| --- | --- | --- |
| D1 | As dependências do sistema são instaladas com sucesso usando o arquivo de versões travadas do projeto. | `npm ci` |
| D2 | A suíte automatizada de testes do sistema passa. | `npm test` |
| D3 | As verificações de qualidade e padronização do código passam. | `npm run lint` |
| D4 | A compilação da versão de produção termina com sucesso. | `npm run build` |
| D5 | Os testes do banco de dados passam, incluindo as regras de acesso aos dados de cada arena e a integridade das reservas. Inicie os serviços locais do Supabase antes do teste. | `supabase start` e, em seguida, `supabase test db` |

## 2. Ainda não definidos

As verificações específicas de operação, disponibilidade e desempenho do sistema estão **[a confirmar]**. Só devem ser incluídas quando houver um comando ou teste automatizado que possa verificá-las.
