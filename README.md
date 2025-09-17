# 🔌 Web.Socket - SignalR Testing Tools

Este repositório contém ferramentas e documentação para testar e desenvolver com SignalR de forma rápida e eficiente.

## 📁 Estrutura do Projeto

```
Web.Socket/
├── docs/                           # Documentação completa
│   ├── quick-web-projects-signalr.md
│   └── quick-start-guide.md
├── signalr-nextjs-tester/          # Testador Next.js (Recomendado)
├── setup-nextjs.sh                 # Script de setup automático Next.js
├── setup-nodejs.sh                 # Script de setup automático Node.js
├── mock-signalr-server.js          # Servidor mock para testes
└── README.md
```

## 🚀 Início Rápido

### Opção 1: Next.js (Interface Moderna)
```bash
./setup-nextjs.sh
cd signalr-nextjs-tester
npm run dev
# Abrir: http://localhost:3000/signalr-test
```

### Opção 2: Node.js (Simples e Leve)
```bash
./setup-nodejs.sh
cd signalr-nodejs-tester
npm start
# Abrir: http://localhost:3001
```

### Opção 3: HTML Puro (Zero Setup)
Veja a documentação em `docs/quick-web-projects-signalr.md`

## 🎯 Funcionalidades

- ✅ **Interface moderna** com Tailwind CSS
- ✅ **Conexão em tempo real** com SignalR
- ✅ **Logs coloridos** e organizados
- ✅ **Envio de mensagens** com confirmação
- ✅ **Reconexão automática**
- ✅ **Status visual** da conexão
- ✅ **Teste de múltiplos clientes**
- ✅ **Ping/latência**
- ✅ **Tratamento de erros**

## 🧪 Cenários de Teste

1. **Conexão básica** - Verificar handshake SignalR
2. **Envio de mensagens** - Testar comunicação bidirecional
3. **Múltiplos clientes** - Simular usuários simultâneos
4. **Reconexão automática** - Testar robustez da conexão
5. **Stress test** - Múltiplas mensagens rapidamente

## 📚 Documentação

- **[Guia Completo](docs/quick-web-projects-signalr.md)** - Todas as opções detalhadas
- **[Início Rápido](docs/quick-start-guide.md)** - Setup em 2 minutos

## 🔧 Troubleshooting

| Problema | Solução |
|----------|---------|
| **Failed to negotiate** | Verificar se API está rodando |
| **401 Unauthorized** | Comentar `[Authorize]` temporariamente |
| **CORS Error** | Verificar configuração CORS na API |
| **Connection timeout** | Verificar firewall/proxy |

## 🌐 URLs de Teste

- **API Health**: `http://localhost:5276/health`
- **SignalR Hub**: `http://localhost:5276/chatHub`
- **Next.js Test**: `http://localhost:3000/signalr-test`
- **Node.js Test**: `http://localhost:3001`

## 🎉 Próximos Passos

1. ✅ **Teste básico funcionando**
2. ✅ **Implementar autenticação JWT**
3. ✅ **Testar com dados reais**
4. ✅ **Integrar com frontend principal**
5. ✅ **Deploy e testes de produção**

## 📝 Licença

Este projeto é parte do ecossistema MegaWish e está sob a mesma licença.

---

**💡 Dica:** Use este repositório como base para testes rápidos de SignalR em qualquer projeto!
