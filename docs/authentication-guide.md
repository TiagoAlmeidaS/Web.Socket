# Guia de Autenticação - MegaWish SignalR

Este documento explica como o sistema de autenticação foi implementado no projeto MegaWish SignalR.

## Visão Geral

O sistema de autenticação foi implementado para:
- Fazer login na API de autenticação do MegaWish
- Armazenar e gerenciar tokens JWT
- Integrar a autenticação com o SignalR
- Fornecer logs detalhados das requisições

## Estrutura do Sistema

### 1. AuthService (`app/services/authService.ts`)

Serviço singleton que gerencia:
- Estado de autenticação
- Armazenamento persistente no localStorage
- Requisições de login
- Validação de tokens
- Headers de autenticação

**Funcionalidades principais:**
- `login(credentials)`: Faz login na API
- `logout()`: Remove dados de autenticação
- `getToken()`: Retorna o token atual
- `isTokenValid()`: Verifica se o token é válido
- `getAuthHeaders()`: Retorna headers para requisições autenticadas

### 2. Hook useAuth (`app/hooks/useAuth.ts`)

Hook React que:
- Conecta componentes ao estado de autenticação
- Fornece funções de login/logout
- Gerencia estado de loading
- Atualiza automaticamente quando o estado muda

### 3. Componentes

#### LoginForm (`app/components/LoginForm.tsx`)
- Formulário de login com validação
- Campos: email, senha, código (opcional)
- Feedback visual de loading e erros
- Logs detalhados no console

#### UserInfo (`app/components/UserInfo.tsx`)
- Exibe informações do usuário logado
- Mostra status do token (válido/expirado)
- Data de expiração do token
- Preview do token JWT
- Botão de logout

## Integração com SignalR

O token JWT é automaticamente incluído nas conexões SignalR:

```typescript
const newConnection = new signalR.HubConnectionBuilder()
  .withUrl(hubUrl, {
    accessTokenFactory: () => token || '',
    headers: authHeaders
  })
  .withAutomaticReconnect()
  .build()
```

## Logs e Debugging

O sistema inclui logs detalhados para facilitar o debugging:

### Logs de Login
- Início do processo de login
- Resposta da API (status, headers)
- Dados do usuário retornados
- Erros de autenticação

### Logs de SignalR
- Status da conexão
- Uso do token de autenticação
- Eventos de reconexão
- Mensagens enviadas/recebidas

## Como Usar

1. **Acesse a aplicação**: Navegue para `/signalr-test`
2. **Faça login**: Use as credenciais fornecidas
3. **Conecte ao SignalR**: O token será automaticamente incluído
4. **Envie mensagens**: Use a interface para testar a comunicação

## Credenciais de Teste

```json
{
  "email": "tigore21htl@gmail.com",
  "password": "123123",
  "code": ""
}
```

## API de Autenticação

**Endpoint:** `https://auth.qas.tastechdeveloper.shop/api/Auth/Login`

**Método:** POST

**Headers:**
```
Content-Type: application/json
```

**Body:**
```json
{
  "key": "email@exemplo.com",
  "password": "senha",
  "code": ""
}
```

**Resposta de Sucesso:**
```json
{
  "data": {
    "name": "Nome do Usuário",
    "email": "email@exemplo.com",
    "token": "eyJhbGciOiJSUzI1NiIs...",
    "refreshToken": "eyJhbGciOiJIUzUxMiIs...",
    "tokenExpiration": 1200,
    "id": "uuid-do-usuario"
  },
  "errors": [],
  "warnings": [],
  "hasError": false,
  "hasWarning": false
}
```

## Segurança

- Tokens são armazenados no localStorage
- Validação automática de expiração
- Headers de autenticação incluídos automaticamente
- Logout remove todos os dados sensíveis

## Troubleshooting

### Problemas Comuns

1. **Token expirado**: Faça logout e login novamente
2. **Erro de conexão**: Verifique se a URL do hub está correta
3. **Falha na autenticação**: Verifique as credenciais e conectividade

### Logs Úteis

- Abra o DevTools (F12)
- Vá para a aba Console
- Procure por logs com emojis (🔐, 📡, ✅, ❌)

## Próximos Passos

- Implementar refresh automático de tokens
- Adicionar validação de formulário mais robusta
- Implementar tratamento de erros mais específico
- Adicionar testes unitários
