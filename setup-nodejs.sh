#!/bin/bash

echo "🚀 Criando projeto Node.js simples para testar SignalR..."
echo ""

# Verificar se Node.js está instalado
if ! command -v node &> /dev/null; then
    echo "❌ Node.js não encontrado. Instale primeiro: https://nodejs.org/"
    exit 1
fi

echo "✅ Node.js encontrado: $(node --version)"
echo "✅ npm encontrado: $(npm --version)"
echo ""

# Nome do projeto
PROJECT_NAME="signalr-nodejs-tester"

# Remover projeto existente se houver
if [ -d "$PROJECT_NAME" ]; then
    echo "🗑️  Removendo projeto existente..."
    rm -rf "$PROJECT_NAME"
fi

echo "📁 Criando estrutura do projeto..."
mkdir "$PROJECT_NAME"
cd "$PROJECT_NAME"

# Inicializar projeto
echo "📦 Inicializando projeto npm..."
npm init -y > /dev/null

echo "📦 Instalando dependências..."
npm install express > /dev/null

if [ $? -ne 0 ]; then
    echo "❌ Erro ao instalar dependências"
    exit 1
fi

# Criar estrutura de pastas
mkdir public

echo "📝 Criando servidor Express..."

# Criar servidor
cat > server.js << 'EOF'
const express = require('express')
const path = require('path')

const app = express()
const PORT = 3001

console.log('🚀 Iniciando servidor SignalR Tester...')

// Servir arquivos estáticos
app.use(express.static('public'))

// Rota principal
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'))
})

// Rota de health check
app.get('/health', (req, res) => {
  res.json({ 
    status: 'ok', 
    message: 'SignalR Tester rodando!',
    timestamp: new Date().toISOString()
  })
})

app.listen(PORT, () => {
  console.log('')
  console.log('✅ Servidor rodando com sucesso!')
  console.log(`🌐 Acesse: http://localhost:${PORT}`)
  console.log(`🔧 Health: http://localhost:${PORT}/health`)
  console.log('')
  console.log('💡 Certifique-se que sua API SignalR está rodando em http://localhost:5276')
  console.log('')
})

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('🔌 Desligando servidor...')
  process.exit(0)
})

process.on('SIGINT', () => {
  console.log('\n🔌 Desligando servidor...')
  process.exit(0)
})
EOF

echo "📝 Criando interface HTML..."

# Criar interface HTML
cat > public/index.html << 'EOF'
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
EOF

echo "📝 Criando JavaScript da aplicação..."

# Criar JavaScript
cat > public/app.js << 'EOF'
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
EOF

# Atualizar package.json
echo "📝 Configurando scripts npm..."
npm pkg set scripts.start="node server.js"
npm pkg set scripts.dev="node server.js"
npm pkg set description="Testador SignalR simples com Node.js e Express"
npm pkg set keywords='["signalr", "websocket", "test", "nodejs", "express"]'

echo ""
echo "✅ Projeto Node.js criado com sucesso!"
echo ""
echo "🚀 Para executar:"
echo "   cd $PROJECT_NAME"
echo "   npm start"
echo ""
echo "🌐 Depois abra: http://localhost:3001"
echo ""
echo "💡 Certifique-se que sua API SignalR está rodando em http://localhost:5276"
echo ""
