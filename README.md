# Arena Quadras

Aplicação para arenas independentes de quadras de areia. O primeiro incremento cobre cadastro da arena, configuração de quadras e preços, horários semanais, agenda e gerenciamento de reservas pela equipe.

## Tecnologias

- Next.js e TypeScript
- Supabase para autenticação e banco PostgreSQL
- Vercel como opção de hospedagem

## Preparar o ambiente local

1. Instale Node.js 22 ou superior e Docker Desktop.
2. Instale as dependências com `npm ci`.
3. Inicie os serviços locais do banco com `npx supabase start`.
4. Copie `.env.example` para `.env.local` e preencha a URL local e a chave `anon` exibidas pela CLI.
5. Aplique a migração e inicie o aplicativo com `npx supabase db reset` e `npm run dev`.
6. Abra `http://localhost:3000` para cadastrar uma conta e uma arena.

## Verificações

```text
npm test
npm run lint
npm run build
npx supabase test db
```

A suíte de banco usa pgTAP para verificar isolamento por arena, horário regular, conflitos de reserva e liberação do horário no cancelamento.

## Fluxo inicial

O responsável cria a conta, informa se a arena aceita reservas fora dos horários regulares e configura de uma a três quadras. Na configuração, a equipe define o preço por hora de cada quadra e os dias e horários de funcionamento. A agenda é semanal e permite criar, editar ou cancelar reservas; nome e telefone do cliente são obrigatórios.

Reservas feitas diretamente pelos clientes não fazem parte deste primeiro incremento.
