# 🚀 **Guia de Início Rápido - SignalR Testing**

## ⚡ **Setup Ultra-Rápido (1 comando)**

### **Opção 1: Next.js (Interface Moderna)**
```bash
./setup-nextjs.sh
cd signalr-nextjs-tester
npm run dev
# Abrir: http://localhost:3000/signalr-test
```

### **Opção 2: Node.js (Simples e Leve)**
```bash
./setup-nodejs.sh
cd signalr-nodejs-tester
npm start
# Abrir: http://localhost:3001
```

### **Opção 3: HTML Puro (Zero Setup)**
```bash
# Criar arquivo signalr-test.html com conteúdo da documentação
# Duplo clique para abrir no navegador
```

---

## ✅ **Checklist Pré-Teste**

- [ ] ✅ **API MegaWish rodando** (`http://localhost:5276/health`)
- [ ] ✅ **Docker Compose up** (PostgreSQL + Redis)
- [ ] ✅ **Projeto de teste criado** (uma das 3 opções)
- [ ] ✅ **Navegador aberto** na URL correta

---

## 🎯 **Teste Rápido (2 minutos)**

### **1. Conectar**
- ✅ Clicar "Conectar"
- ✅ Ver status "Conectado ✅"
- ✅ Verificar log de sucesso

### **2. Enviar Mensagem**
- ✅ Destinatário: `test-user-456`
- ✅ Mensagem: `Hello SignalR!`
- ✅ Clicar "Enviar"
- ✅ Ver confirmação no log

### **3. Teste Múltiplos Clientes**
- ✅ Abrir segunda aba/janela
- ✅ Conectar ambas
- ✅ Enviar de uma para outra
- ✅ Verificar recebimento

---

## 🚨 **Troubleshooting Rápido**

| Problema | Solução Rápida |
|----------|----------------|
| **Failed to negotiate** | Verificar se API está rodando |
| **401 Unauthorized** | Comentar `[Authorize]` temporariamente |
| **CORS Error** | Verificar configuração CORS na API |
| **Connection timeout** | Verificar firewall/proxy |

---

## 📞 **URLs de Teste**

- **API Health**: `http://localhost:5276/health`
- **SignalR Hub**: `http://localhost:5276/chatHub`
- **Next.js Test**: `http://localhost:3000/signalr-test`
- **Node.js Test**: `http://localhost:3001`

---

## 🎉 **Próximos Passos**

1. ✅ **Teste básico funcionando**
2. ✅ **Implementar autenticação JWT**
3. ✅ **Testar com dados reais**
4. ✅ **Integrar com frontend principal**
5. ✅ **Deploy e testes de produção**

**💡 Dica:** Use o projeto de teste como base para integração no seu frontend principal!
