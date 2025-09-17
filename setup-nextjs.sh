#!/bin/bash

echo "🚀 Criando projeto Next.js para testar SignalR..."
echo ""

# Verificar se Node.js está instalado
if ! command -v node &> /dev/null; then
    echo "❌ Node.js não encontrado. Instale primeiro: https://nodejs.org/"
    exit 1
fi

# Verificar se npx está disponível
if ! command -v npx &> /dev/null; then
    echo "❌ npx não encontrado. Atualize o Node.js para versão mais recente."
    exit 1
fi

echo "✅ Node.js encontrado: $(node --version)"
echo "✅ npm encontrado: $(npm --version)"
echo ""

# Nome do projeto
PROJECT_NAME="signalr-nextjs-tester"

# Remover projeto existente se houver
if [ -d "$PROJECT_NAME" ]; then
    echo "🗑️  Removendo projeto existente..."
    rm -rf "$PROJECT_NAME"
fi

echo "📦 Criando projeto Next.js..."
npx create-next-app@latest "$PROJECT_NAME" --typescript --tailwind --app --yes --no-git

if [ $? -ne 0 ]; then
    echo "❌ Erro ao criar projeto Next.js"
    exit 1
fi

cd "$PROJECT_NAME"

echo ""
echo "📦 Instalando dependências do SignalR..."
npm install @microsoft/signalr lucide-react

if [ $? -ne 0 ]; then
    echo "❌ Erro ao instalar dependências"
    exit 1
fi

echo ""
echo "📝 Criando componente SignalR Test..."

# Criar diretório
mkdir -p app/signalr-test

# Criar página de teste
cat > app/signalr-test/page.tsx << 'EOF'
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
EOF

# Atualizar página principal
cat > app/page.tsx << 'EOF'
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
EOF

echo "✅ Projeto criado com sucesso!"
echo ""
echo "🚀 Para executar:"
echo "   cd $PROJECT_NAME"
echo "   npm run dev"
echo ""
echo "🌐 Depois abra: http://localhost:3000/signalr-test"
echo ""
echo "💡 Certifique-se que sua API SignalR está rodando em http://localhost:5276"
echo ""
