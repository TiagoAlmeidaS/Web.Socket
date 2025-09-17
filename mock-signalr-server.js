const express = require('express')
const { createServer } = require('http')
const { Server } = require('socket.io')
const cors = require('cors')

const app = express()
const server = createServer(app)

// CORS para permitir conexões do Next.js
app.use(cors({
  origin: ["http://localhost:3000", "http://localhost:3001"],
  credentials: true
}))

// Middleware para JSON
app.use(express.json())

// Rota de health check
app.get('/health', (req, res) => {
  res.json({ 
    status: 'ok', 
    message: 'Mock SignalR Server rodando!',
    timestamp: new Date().toISOString()
  })
})

// Socket.IO para simular SignalR
const io = new Server(server, {
  cors: {
    origin: ["http://localhost:3000", "http://localhost:3001"],
    methods: ["GET", "POST"]
  },
  path: '/chatHub'
})

io.on('connection', (socket) => {
  console.log(`✅ Cliente conectado: ${socket.id}`)

  // Simular evento de conexão bem-sucedida
  socket.emit('Connected', { 
    connectionId: socket.id,
    message: 'Conectado ao mock server!'
  })

  // Simular recebimento de mensagem
  socket.on('SendMessage', (recipient, message) => {
    console.log(`📨 Mensagem de ${socket.id} para ${recipient}: ${message}`)
    
    // Simular confirmação de envio
    socket.emit('MessageSent', `msg-${Date.now()}`, `conv-${recipient}`)
    
    // Simular recebimento da mensagem (eco)
    setTimeout(() => {
      socket.emit('ReceiveMessage', `mock-${recipient}`, `Echo: ${message}`)
    }, 1000)
  })

  // Simular ping/pong
  socket.on('Ping', () => {
    console.log(`🏓 Ping de ${socket.id}`)
    socket.emit('Pong')
  })

  socket.on('disconnect', () => {
    console.log(`❌ Cliente desconectado: ${socket.id}`)
  })
})

const PORT = 5276

server.listen(PORT, () => {
  console.log(`🚀 Mock SignalR Server rodando em http://localhost:${PORT}`)
  console.log(`📡 Hub disponível em: http://localhost:${PORT}/chatHub`)
  console.log(`🔧 Health check: http://localhost:${PORT}/health`)
  console.log('')
  console.log('💡 Este é um servidor mock para testes. Substitua pela API real quando disponível.')
})
