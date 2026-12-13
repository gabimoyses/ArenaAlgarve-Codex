# Lista de incrementos

> **Status: aprovada por você em 2026-12-13; aguardando inclusão no repositório do projeto.** Os itens marcados como **[a confirmar]** continuam sem decisão.
> Rascunho inicial: 2026-12-12. Atualizado: 2026-12-13.

## 0. Como usar esta lista

- Um **incremento** é uma parte do sistema desenvolvida em um ciclo de trabalho.
- Cada incremento será feito em uma sessão de desenvolvimento, em uma ramificação do código, e enviado em uma única proposta de alteração no repositório (PR).
- A sessão de desenvolvimento segue o escopo aprovado e não altera este arquivo nem os outros documentos de regras.
- Os critérios de aceite precisam ser comandos ou testes automatizados com resultado claro. Os comandos abaixo são propostas e deverão ser configurados quando o repositório for criado.
- Se o aceite do mesmo incremento falhar duas vezes seguidas, pare e informe o bloqueio para que você decida como seguir.

## 1. Visão geral

| Código | Nome | Funcionalidades relacionadas | Situação |
| --- | --- | --- | --- |
| INC-01 | Cadastro da arena, configuração, agenda e reservas | PB-01, PB-02, PB-05 | Aprovado; os comandos serão configurados no novo repositório |
| INC-02 | Reserva direta pelo cliente | PB-04 | Rascunho futuro; detalhar depois do INC-01 |

## 2. INC-01 — Cadastro da arena, configuração, agenda e reservas

### Escopo

**Inclui:** permitir que o responsável crie uma conta e cadastre uma arena independente com 1 a 3 quadras; configure as quadras e os horários semanais regulares; escolha se a arena aceita reservas fora desses horários; visualize a agenda semanal por quadra; e crie, edite e cancele reservas. Cada reserva pode ter a duração escolhida pela equipe e exige nome e telefone do cliente. A equipe da arena gerencia as reservas; a reserva direta pelo cliente será avaliada depois. O sistema bloqueia uma nova reserva que se sobreponha a outra na mesma quadra.

**Não inclui neste incremento:** reserva direta pelo cliente, pagamentos pela internet ou gestão de várias unidades. Exceções para feriados ou manutenção e regras automáticas de cancelamento ainda não foram definidas.

### Critérios de aceite

| Código | Critério | Comando de verificação |
| --- | --- | --- |
| A1 | O responsável consegue criar uma conta e cadastrar uma arena independente. | `npm test` |
| A2 | Durante a configuração da arena, a equipe precisa escolher se aceita reservas fora dos horários semanais regulares. | `npm test` |
| A3 | A equipe consegue criar e editar uma reserva com horário de início e fim escolhidos livremente, nome e telefone do cliente. | `npm test` |
| A4 | Se a arena não aceitar reservas fora do horário regular, o sistema bloqueia esses agendamentos. Se aceitar, permite a reserva quando não houver conflito com outro agendamento. | `supabase test db` |
| A5 | O sistema bloqueia a criação ou edição de uma reserva que se sobreponha a outra reserva na mesma quadra. | `supabase test db` |
| A6 | A equipe consegue cancelar uma reserva e liberar aquele horário. | `supabase test db` |
| A7 | A agenda semanal mostra as reservas separadas por quadra. | `npm test` |

### Critérios gerais que não se aplicam

- Nenhuma exceção foi proposta. Os critérios D1 a D5 se aplicam, a menos que você aprove uma exceção para este incremento.
