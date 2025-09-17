# 🚀 **Projetos Web Rápidos para Testar SignalR**

## 🎯 **Opções Disponíveis**

1. **Next.js** - Interface moderna com React ⚡
2. **Node.js + Express** - Setup minimalista 🔥
3. **HTML Puro** - Sem dependências (já documentado)

---

## 🟢 **OPÇÃO 1: Next.js (Recomendado)**

### **Setup Rápido (3 minutos)**

#### **1. Criar projeto**
```bash
# Criar projeto Next.js
npx create-next-app@latest signalr-tester --typescript --tailwind --app
cd signalr-tester

# Instalar SignalR
npm install @microsoft/signalr
npm install lucide-react  # Para ícones bonitos
```

#### **2. Criar componente de teste**
**Arquivo:** `app/signalr-test/page.tsx`

```tsx
'use client'
import { useState, useEffect, useRef } from 'react'
import * as signalR from '@microsoft/signalr'
import { Send, Wifi, WifiOff, Trash2, RefreshCw } from 'lucide-react'

export default function SignalRTester() {
  const [connection, setConnection] = useState<signalR.HubConnection | null>(null)
  const [connected, setConnected] = useState(false)
  const [connecting, setConnecting] = useState(false)
  const [hubUrl, setHubUrl] = useState('http://localhost:5276/chatHub')
  const [recipient, setRecipient] = useState('test-user-456')
  const [message, setMessage] = useState('Olá! Teste do SignalR funcionando!')
  const [logs, setLogs] = useState<string[]>([])
  const logRef = useRef<HTMLDivElement>(null)

  const addLog = (message: string) => {
    const timestamp = new Date().toLocaleTimeString()
    setLogs(prev => [...prev, `[${timestamp}] ${message}`])
  }

  useEffect(() => {
    if (logRef.current) {
      logRef.current.scrollTop = logRef.current.scrollHeight
    }
  }, [logs])

  const connect = async () => {
    try {
      setConnecting(true)
      addLog('🔄 Conectando...')
      
      const newConnection = new signalR.HubConnectionBuilder()
        .withUrl(hubUrl)
        .withAutomaticReconnect()
        .build()

      // Event handlers
      newConnection.on("ReceiveMessage", (senderId: string, content: string) => {
        addLog(`📨 Mensagem de ${senderId}: ${content}`)
      })

      newConnection.on("MessageSent", (messageId: string, conversationId: string) => {
        addLog(`✅ Mensagem enviada! ID: ${messageId}`)
      })

      newConnection.on("MessageError", (error: string) => {
        addLog(`❌ Erro: ${error}`)
      })

      newConnection.onreconnecting(() => {
        addLog('🔄 Reconectando...')
        setConnected(false)
      })

      newConnection.onreconnected(() => {
        addLog('✅ Reconectado!')
        setConnected(true)
      })

      newConnection.onclose(() => {
        addLog('🔌 Conexão fechada')
        setConnected(false)
      })

      await newConnection.start()
      setConnection(newConnection)
      setConnected(true)
      addLog('✅ Conectado com sucesso!')
      
    } catch (err: any) {
      addLog(`❌ Erro ao conectar: ${err.message}`)
      setConnected(false)
    } finally {
      setConnecting(false)
    }
  }

  const disconnect = async () => {
    if (connection) {
      await connection.stop()
      setConnection(null)
      setConnected(false)
      addLog('🔌 Desconectado')
    }
  }

  const sendMessage = async () => {
    if (connection && connected) {
      if (!recipient || !message) {
        addLog('❌ Preencha destinatário e mensagem')
        return
      }

      try {
        addLog(`📤 Enviando para ${recipient}...`)
        await connection.invoke("SendMessage", recipient, message)
      } catch (err: any) {
        addLog(`❌ Erro ao enviar: ${err.message}`)
      }
    } else {
      addLog('❌ Não conectado')
    }
  }

  const clearLogs = () => setLogs([])

  return (
    <div className="min-h-screen bg-gray-50 p-6">
      <div className="max-w-4xl mx-auto">
        <h1 className="text-3xl font-bold text-gray-900 mb-8 flex items-center gap-2">
          🔌 MegaWish SignalR Test Client
        </h1>

        {/* Status & Connection */}
        <div className="bg-white rounded-lg shadow-md p-6 mb-6">
          <h2 className="text-xl font-semibold mb-4 flex items-center gap-2">
            📡 Conexão
          </h2>
          
          <div className={`flex items-center gap-2 p-3 rounded-md mb-4 ${
            connected ? 'bg-green-100 text-green-800' : 'bg-red-100 text-red-800'
          }`}>
            {connected ? <Wifi className="w-5 h-5" /> : <WifiOff className="w-5 h-5" />}
            <span className="font-medium">
              {connecting ? 'Conectando...' : connected ? 'Conectado ✅' : 'Desconectado ❌'}
            </span>
          </div>

          <div className="flex flex-col gap-4">
            <input
              type="text"
              value={hubUrl}
              onChange={(e) => setHubUrl(e.target.value)}
              placeholder="URL do Hub"
              className="w-full p-3 border border-gray-300 rounded-md focus:ring-2 focus:ring-blue-500 focus:border-transparent"
              disabled={connected}
            />
            
            <div className="flex gap-2">
              <button
                onClick={connect}
                disabled={connected || connecting}
                className="flex items-center gap-2 bg-blue-500 text-white px-4 py-2 rounded-md hover:bg-blue-600 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                <RefreshCw className={`w-4 h-4 ${connecting ? 'animate-spin' : ''}`} />
                Conectar
              </button>
              
              <button
                onClick={disconnect}
                disabled={!connected}
                className="flex items-center gap-2 bg-red-500 text-white px-4 py-2 rounded-md hover:bg-red-600 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                <WifiOff className="w-4 h-4" />
                Desconectar
              </button>
            </div>
          </div>
        </div>

        {/* Send Message */}
        <div className="bg-white rounded-lg shadow-md p-6 mb-6">
          <h2 className="text-xl font-semibold mb-4 flex items-center gap-2">
            💬 Enviar Mensagem
          </h2>
          
          <div className="flex flex-col gap-4">
            <input
              type="text"
              value={recipient}
              onChange={(e) => setRecipient(e.target.value)}
              placeholder="Destinatário"
              className="w-full p-3 border border-gray-300 rounded-md focus:ring-2 focus:ring-blue-500 focus:border-transparent"
            />
            
            <textarea
              value={message}
              onChange={(e) => setMessage(e.target.value)}
              placeholder="Sua mensagem..."
              rows={3}
              className="w-full p-3 border border-gray-300 rounded-md focus:ring-2 focus:ring-blue-500 focus:border-transparent resize-none"
            />
            
            <button
              onClick={sendMessage}
              disabled={!connected}
              className="flex items-center justify-center gap-2 bg-green-500 text-white px-6 py-3 rounded-md hover:bg-green-600 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <Send className="w-4 h-4" />
              Enviar Mensagem
            </button>
          </div>
        </div>

        {/* Logs */}
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-xl font-semibold flex items-center gap-2">
              📋 Log de Eventos
            </h2>
            <button
              onClick={clearLogs}
              className="flex items-center gap-2 bg-gray-500 text-white px-4 py-2 rounded-md hover:bg-gray-600"
            >
              <Trash2 className="w-4 h-4" />
              Limpar
            </button>
          </div>
          
          <div
            ref={logRef}
            className="bg-gray-900 text-green-400 p-4 rounded-md h-80 overflow-y-auto font-mono text-sm"
          >
            {logs.length === 0 ? (
              <div className="text-gray-500">🚀 Cliente carregado. Clique em "Conectar" para começar.</div>
            ) : (
              logs.map((log, index) => (
                <div key={index} className="mb-1">{log}</div>
              ))
            )}
          </div>
        </div>
      </div>
    </div>
  )
}
```

#### **3. Adicionar rota**
**Arquivo:** `app/page.tsx`

```tsx
import Link from 'next/link'

export default function Home() {
  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 flex items-center justify-center">
      <div className="text-center">
        <h1 className="text-4xl font-bold text-gray-900 mb-8">
          🔌 SignalR Tester
        </h1>
        <Link 
          href="/signalr-test"
          className="bg-blue-500 text-white px-8 py-4 rounded-lg text-lg font-semibold hover:bg-blue-600 transition-colors"
        >
          Abrir Testador SignalR
        </Link>
      </div>
    </div>
  )
}
```

#### **4. Executar**
```bash
npm run dev
# Abrir http://localhost:3000/signalr-test
```

---

## 🔵 **OPÇÃO 2: Node.js + Express (Minimalista)**

### **Setup Rápido (2 minutos)**

#### **1. Criar projeto**
```bash
mkdir signalr-node-tester
cd signalr-node-tester

# Inicializar projeto
npm init -y

# Instalar dependências
npm install express @microsoft/signalr ws
```

#### **2. Criar servidor**
**Arquivo:** `server.js`

```javascript
const express = require('express')
const path = require('path')

const app = express()
const PORT = 3001

// Servir arquivos estáticos
app.use(express.static('public'))

// Rota principal
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'))
})

app.listen(PORT, () => {
  console.log(`🚀 Servidor rodando em http://localhost:${PORT}`)
  console.log(`📡 Teste SignalR: http://localhost:${PORT}`)
})
```

#### **3. Criar interface**
**Arquivo:** `public/index.html`

```html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🔌 SignalR Node.js Tester</title>
    <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-100 min-h-screen">
    <div class="container mx-auto px-4 py-8 max-w-4xl">
        <h1 class="text-3xl font-bold text-gray-900 mb-8 text-center">
            🔌 MegaWish SignalR Node.js Tester
        </h1>

        <!-- Connection Status -->
        <div class="bg-white rounded-lg shadow-md p-6 mb-6">
            <h2 class="text-xl font-semibold mb-4">📡 Status da Conexão</h2>
            <div id="status" class="px-4 py-2 rounded-md mb-4 bg-red-100 text-red-800 font-medium">
                ❌ Desconectado
            </div>
            
            <div class="space-y-4">
                <input 
                    type="text" 
                    id="hubUrl" 
                    value="http://localhost:5276/chatHub" 
                    placeholder="URL do Hub SignalR"
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                />
                
                <div class="flex space-x-2">
                    <button 
                        onclick="connect()" 
                        id="connectBtn"
                        class="bg-blue-500 text-white px-4 py-2 rounded-md hover:bg-blue-600 transition-colors"
                    >
                        🔄 Conectar
                    </button>
                    <button 
                        onclick="disconnect()" 
                        id="disconnectBtn"
                        class="bg-red-500 text-white px-4 py-2 rounded-md hover:bg-red-600 transition-colors"
                        disabled
                    >
                        🔌 Desconectar
                    </button>
                </div>
            </div>
        </div>

        <!-- Message Sender -->
        <div class="bg-white rounded-lg shadow-md p-6 mb-6">
            <h2 class="text-xl font-semibold mb-4">💬 Enviar Mensagem</h2>
            
            <div class="space-y-4">
                <input 
                    type="text" 
                    id="recipient" 
                    value="test-user-456" 
                    placeholder="ID do Destinatário"
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500"
                />
                
                <textarea 
                    id="message" 
                    placeholder="Digite sua mensagem..."
                    rows="3"
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 resize-none"
                >Olá! Teste do SignalR com Node.js funcionando! 🚀</textarea>
                
                <button 
                    onclick="sendMessage()" 
                    id="sendBtn"
                    class="w-full bg-green-500 text-white px-4 py-3 rounded-md hover:bg-green-600 transition-colors font-medium"
                    disabled
                >
                    📤 Enviar Mensagem
                </button>
            </div>
        </div>

        <!-- Logs -->
        <div class="bg-white rounded-lg shadow-md p-6">
            <div class="flex justify-between items-center mb-4">
                <h2 class="text-xl font-semibold">📋 Log de Eventos</h2>
                <button 
                    onclick="clearLogs()" 
                    class="bg-gray-500 text-white px-4 py-2 rounded-md hover:bg-gray-600 transition-colors"
                >
                    🗑️ Limpar
                </button>
            </div>
            
            <div id="logs" class="bg-gray-900 text-green-400 p-4 rounded-md h-80 overflow-y-auto font-mono text-sm">
                <div class="text-gray-500">[Carregando] 🚀 Cliente Node.js carregado. Clique em "Conectar" para começar.</div>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="bg-white rounded-lg shadow-md p-6 mt-6">
            <h2 class="text-xl font-semibold mb-4">⚡ Ações Rápidas</h2>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                <button 
                    onclick="testPing()" 
                    class="bg-purple-500 text-white px-4 py-2 rounded-md hover:bg-purple-600 transition-colors"
                >
                    🏓 Ping Test
                </button>
                <button 
                    onclick="testMultiple()" 
                    class="bg-orange-500 text-white px-4 py-2 rounded-md hover:bg-orange-600 transition-colors"
                >
                    📨 Múltiplas Mensagens
                </button>
                <button 
                    onclick="testReconnect()" 
                    class="bg-indigo-500 text-white px-4 py-2 rounded-md hover:bg-indigo-600 transition-colors"
                >
                    🔄 Teste Reconexão
                </button>
            </div>
        </div>
    </div>

    <script src="https://unpkg.com/@microsoft/signalr@latest/dist/browser/signalr.min.js"></script>
    <script src="app.js"></script>
</body>
</html>
```

#### **4. Criar JavaScript**
**Arquivo:** `public/app.js`

```javascript
let connection = null
let isConnected = false

// Elementos DOM
const statusEl = document.getElementById('status')
const logsEl = document.getElementById('logs')
const connectBtn = document.getElementById('connectBtn')
const disconnectBtn = document.getElementById('disconnectBtn')
const sendBtn = document.getElementById('sendBtn')

function addLog(message, type = 'info') {
    const timestamp = new Date().toLocaleTimeString()
    const logEntry = document.createElement('div')
    logEntry.className = `mb-1 ${getLogColor(type)}`
    logEntry.textContent = `[${timestamp}] ${message}`
    
    logsEl.appendChild(logEntry)
    logsEl.scrollTop = logsEl.scrollHeight
}

function getLogColor(type) {
    switch(type) {
        case 'error': return 'text-red-400'
        case 'success': return 'text-green-400'
        case 'warning': return 'text-yellow-400'
        case 'info': return 'text-blue-400'
        default: return 'text-green-400'
    }
}

function updateConnectionStatus(connected, message = '') {
    isConnected = connected
    
    if (connected) {
        statusEl.className = 'px-4 py-2 rounded-md mb-4 bg-green-100 text-green-800 font-medium'
        statusEl.textContent = `✅ Conectado ${message}`
        connectBtn.disabled = true
        disconnectBtn.disabled = false
        sendBtn.disabled = false
    } else {
        statusEl.className = 'px-4 py-2 rounded-md mb-4 bg-red-100 text-red-800 font-medium'
        statusEl.textContent = `❌ Desconectado ${message}`
        connectBtn.disabled = false
        disconnectBtn.disabled = true
        sendBtn.disabled = true
    }
}

async function connect() {
    try {
        const hubUrl = document.getElementById('hubUrl').value
        if (!hubUrl) {
            addLog('❌ URL do hub é obrigatória', 'error')
            return
        }

        addLog('🔄 Iniciando conexão...', 'info')
        connectBtn.textContent = '⏳ Conectando...'
        connectBtn.disabled = true

        connection = new signalR.HubConnectionBuilder()
            .withUrl(hubUrl)
            .withAutomaticReconnect([0, 2000, 10000, 30000])
            .configureLogging(signalR.LogLevel.Information)
            .build()

        // Event Handlers
        connection.on("ReceiveMessage", (senderId, content) => {
            addLog(`📨 Mensagem recebida de ${senderId}: ${content}`, 'success')
        })

        connection.on("MessageSent", (messageId, conversationId) => {
            addLog(`✅ Confirmação: Mensagem ${messageId} enviada (Conversa: ${conversationId})`, 'success')
        })

        connection.on("MessageError", (error) => {
            addLog(`❌ Erro na mensagem: ${error}`, 'error')
        })

        connection.onreconnecting((error) => {
            addLog('🔄 Reconectando...', 'warning')
            updateConnectionStatus(false, '(Reconectando...)')
        })

        connection.onreconnected((connectionId) => {
            addLog(`✅ Reconectado! ID: ${connectionId}`, 'success')
            updateConnectionStatus(true, `(ID: ${connectionId})`)
        })

        connection.onclose((error) => {
            addLog(`🔌 Conexão fechada: ${error ? error.message : 'Motivo desconhecido'}`, 'warning')
            updateConnectionStatus(false)
        })

        // Conectar
        await connection.start()
        const connectionId = connection.connectionId
        
        addLog(`✅ Conectado com sucesso! ID: ${connectionId}`, 'success')
        updateConnectionStatus(true, `(ID: ${connectionId})`)
        
    } catch (err) {
        addLog(`❌ Erro ao conectar: ${err.message}`, 'error')
        updateConnectionStatus(false)
    } finally {
        connectBtn.textContent = '🔄 Conectar'
        connectBtn.disabled = false
    }
}

async function disconnect() {
    if (connection) {
        try {
            await connection.stop()
            addLog('🔌 Desconectado pelo usuário', 'info')
        } catch (err) {
            addLog(`❌ Erro ao desconectar: ${err.message}`, 'error')
        }
        connection = null
        updateConnectionStatus(false)
    }
}

async function sendMessage() {
    if (!connection || !isConnected) {
        addLog('❌ Não conectado ao SignalR', 'error')
        return
    }

    const recipient = document.getElementById('recipient').value.trim()
    const message = document.getElementById('message').value.trim()

    if (!recipient || !message) {
        addLog('❌ Destinatário e mensagem são obrigatórios', 'error')
        return
    }

    try {
        addLog(`📤 Enviando mensagem para ${recipient}...`, 'info')
        sendBtn.textContent = '⏳ Enviando...'
        sendBtn.disabled = true

        await connection.invoke("SendMessage", recipient, message)
        addLog(`📤 Mensagem enviada para ${recipient}`, 'success')
        
    } catch (err) {
        addLog(`❌ Erro ao enviar mensagem: ${err.message}`, 'error')
    } finally {
        sendBtn.textContent = '📤 Enviar Mensagem'
        sendBtn.disabled = false
    }
}

function clearLogs() {
    logsEl.innerHTML = '<div class="text-gray-500">[Limpo] 📋 Log limpo pelo usuário</div>'
}

// Quick Actions
async function testPing() {
    if (!connection || !isConnected) {
        addLog('❌ Conecte-se primeiro para fazer ping', 'error')
        return
    }

    try {
        addLog('🏓 Enviando ping...', 'info')
        const start = Date.now()
        await connection.invoke("Ping")
        const duration = Date.now() - start
        addLog(`🏓 Pong! Latência: ${duration}ms`, 'success')
    } catch (err) {
        addLog(`❌ Erro no ping: ${err.message}`, 'error')
    }
}

async function testMultiple() {
    const recipient = document.getElementById('recipient').value.trim()
    if (!recipient) {
        addLog('❌ Defina um destinatário primeiro', 'error')
        return
    }

    for (let i = 1; i <= 5; i++) {
        document.getElementById('message').value = `Mensagem de teste #${i} - ${new Date().toISOString()}`
        await sendMessage()
        await new Promise(resolve => setTimeout(resolve, 1000)) // 1s delay
    }
}

async function testReconnect() {
    if (connection && isConnected) {
        addLog('🔄 Testando reconexão...', 'info')
        await disconnect()
        setTimeout(connect, 2000)
    } else {
        addLog('❌ Conecte-se primeiro', 'error')
    }
}

// Inicialização
document.addEventListener('DOMContentLoaded', () => {
    addLog('🚀 Cliente Node.js carregado e pronto!', 'success')
    updateConnectionStatus(false)
})
```

#### **5. Adicionar scripts no package.json**
```json
{
  "scripts": {
    "start": "node server.js",
    "dev": "node server.js"
  }
}
```

#### **6. Executar**
```bash
npm start
# Abrir http://localhost:3001
```

---

## 🎯 **COMPARAÇÃO DAS OPÇÕES**

| Característica | Next.js | Node.js + Express | HTML Puro |
|---|---|---|---|
| **Setup** | 3 min | 2 min | 1 min |
| **UI/UX** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| **Funcionalidades** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| **Customização** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐ |
| **Dependências** | Muitas | Poucas | Nenhuma |
| **Performance** | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |

---

## 🚀 **Scripts de Setup Automático**

### **Script para Next.js**
**Arquivo:** `setup-nextjs.sh`

```bash
#!/bin/bash
echo "🚀 Criando projeto Next.js para SignalR..."

# Criar projeto
npx create-next-app@latest signalr-nextjs-tester --typescript --tailwind --app --yes

cd signalr-nextjs-tester

# Instalar dependências
npm install @microsoft/signalr lucide-react

echo "✅ Projeto criado! Execute:"
echo "cd signalr-nextjs-tester && npm run dev"
```

### **Script para Node.js**
**Arquivo:** `setup-nodejs.sh`

```bash
#!/bin/bash
echo "🚀 Criando projeto Node.js para SignalR..."

mkdir signalr-nodejs-tester
cd signalr-nodejs-tester

# Inicializar projeto
npm init -y

# Instalar dependências
npm install express @microsoft/signalr

# Criar estrutura
mkdir public

echo "✅ Projeto criado! Execute:"
echo "cd signalr-nodejs-tester && npm start"
```

---

## 🧪 **Cenários de Teste Completos**

### **Teste 1: Conexão Básica**
```javascript
// Verificar se conecta sem erros
✅ Status muda para "Conectado"
✅ Log mostra "Conectado com sucesso"
✅ Botões são habilitados/desabilitados corretamente
```

### **Teste 2: Envio de Mensagem**
```javascript
// Testar envio básico
✅ Preencher destinatário e mensagem
✅ Clicar "Enviar"
✅ Ver confirmação no log
✅ Verificar no servidor se chegou
```

### **Teste 3: Múltiplos Clientes**
```javascript
// Abrir 2 abas/janelas
✅ Conectar ambas
✅ Enviar de A para B
✅ Verificar recebimento em B
✅ Testar bidirecionalmente
```

### **Teste 4: Reconexão Automática**
```javascript
// Testar robustez da conexão
✅ Conectar
✅ Parar API temporariamente
✅ Verificar tentativas de reconexão
✅ Religar API
✅ Verificar reconexão automática
```

### **Teste 5: Stress Test**
```javascript
// Testar múltiplas mensagens
✅ Usar função "Múltiplas Mensagens"
✅ Enviar 10+ mensagens rapidamente
✅ Verificar se todas chegam
✅ Monitorar performance
```

---

## 🎉 **Qual Escolher?**

### **Use Next.js se:**
- ✅ Quer interface moderna e bonita
- ✅ Planeja expandir o projeto
- ✅ Gosta de React/TypeScript
- ✅ Quer recursos avançados

### **Use Node.js + Express se:**
- ✅ Quer algo simples e rápido
- ✅ Prefere JavaScript vanilla
- ✅ Quer controle total
- ✅ Foco em funcionalidade, não UI

### **Use HTML Puro se:**
- ✅ Quer testar AGORA (sem setup)
- ✅ Não quer instalar nada
- ✅ Teste rápido e descartável
- ✅ Máxima compatibilidade

**💡 Recomendação:** Comece com **Next.js** se tem tempo, ou **HTML Puro** se quer testar imediatamente!
