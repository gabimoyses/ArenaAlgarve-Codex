# Lista de funcionalidades do produto (PB)

> **Status: aprovada por você em 2026-12-13; aguardando inclusão no repositório do projeto.** Os itens marcados como **[a confirmar]** continuam sem decisão.
> Rascunho inicial: 2026-12-12. Atualizado: 2026-12-13.

## 0. Objetivo e termos

Criar um sistema de gestão de quadras de areia acessado pela internet e oferecido como serviço (SaaS), começando por arenas independentes.

- **Arena independente:** estabelecimento administrado por uma empresa, com 1 a 3 quadras de areia. Esse é o perfil inicial de cliente escolhido por você.
- **Responsável pela arena:** pessoa que cuida da operação diária. **[a confirmar: funções e permissões de cada pessoa]**
- **Reserva:** agendamento de uma quadra com horário de início e fim definidos. A equipe da arena escolhe a duração livremente. Nome e telefone do cliente são obrigatórios. O sistema bloqueia reservas que se sobreponham na mesma quadra. **[a confirmar: regras de pagamento e cancelamento]**
- **Reservas fora do horário regular:** durante a configuração, cada arena escolhe explicitamente se aceita reservas fora dos horários semanais regulares.

## 1. Funcionalidades desejadas

| Código | Funcionalidade | Por que é importante | Prioridade | Situação |
| --- | --- | --- | --- | --- |
| PB-01 | Exibir a agenda semanal por quadra e permitir que a equipe crie, edite e cancele reservas de qualquer duração. Registrar nome e telefone do cliente e bloquear sobreposições na mesma quadra. No início, a equipe gerencia as reservas; a reserva direta pelo cliente será avaliada depois. | Reduzir conflitos de horário e facilitar a operação da arena. | Alta | Aprovada |
| PB-02 | Permitir o cadastro das quadras e a configuração dos horários semanais regulares. Cada arena decide se também aceita reservas fora desses horários. **[a confirmar: exceções para feriados ou manutenção]** | Permitir que cada arena configure sua agenda de acordo com a própria operação. | Alta | Aprovada |
| PB-03 | Permitir que a equipe configure os preços. **[a confirmar: regras e momento de implementação]** | Manter os valores cobrados de acordo com as regras da arena. | Média | Aprovada; detalhes a definir |
| PB-04 | Avaliar a reserva direta pelo cliente depois que a agenda principal da equipe estiver funcionando. | Permitir que o cliente reserve sem depender da equipe para cada agendamento. | Média | Aprovada para avaliação após o INC-01 |
| PB-05 | Permitir que o responsável crie uma conta e cadastre sua própria arena, sem depender de um administrador para criar o cadastro. | Permitir que uma arena comece a usar o sistema por conta própria. | Alta | Aprovada |

## 2. Fora do escopo inicial

Ainda não foram aprovadas exclusões para o produto inteiro. A gestão de várias unidades, torneios, pagamentos pela internet e mensagens para clientes continuam **[a confirmar]**; não são funcionalidades comprometidas para a primeira versão.

## 3. Direção técnica aprovada

Você aprovou esta direção em 2026-12-13:

- **Next.js com TypeScript** para o sistema web.
- **Supabase** para o banco de dados PostgreSQL e o controle de acesso de usuários. Regras no banco devem garantir que cada arena só consulte e altere os próprios dados.
- **Vercel** para hospedar o sistema web.
- O PostgreSQL e o sistema devem bloquear reservas sobrepostas na mesma quadra, inclusive se duas tentativas ocorrerem ao mesmo tempo.

Essa aprovação define a direção técnica do plano. Nenhuma conta foi criada, nenhum serviço pago foi contratado e nenhuma publicação foi feita.
