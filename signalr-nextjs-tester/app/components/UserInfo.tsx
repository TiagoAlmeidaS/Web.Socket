'use client'

import { useAuth } from '../hooks/useAuth';
import { User, LogOut, Shield, Clock } from 'lucide-react';

export default function UserInfo() {
  const { user, token, tokenExpiration, logout, isTokenValid } = useAuth();

  if (!user) {
    return null;
  }

  const formatTokenExpiration = () => {
    if (!tokenExpiration) return 'N/A';
    const expirationDate = new Date(tokenExpiration * 1000);
    return expirationDate.toLocaleString('pt-BR');
  };

  const getTokenStatus = () => {
    if (!token) return { status: 'Sem token', color: 'text-red-600' };
    if (isTokenValid) return { status: 'Válido', color: 'text-green-600' };
    return { status: 'Expirado', color: 'text-red-600' };
  };

  const tokenStatus = getTokenStatus();

  return (
    <div className="bg-white rounded-lg shadow-md p-6 mb-6">
      <h2 className="text-xl font-semibold mb-4 flex items-center gap-2">
        <User className="w-5 h-5" />
        👤 Informações do Usuário
      </h2>
      
      <div className="space-y-3">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 bg-blue-100 rounded-full flex items-center justify-center">
            <User className="w-5 h-5 text-blue-600" />
          </div>
          <div>
            <p className="font-medium text-gray-900">
              {user.name || 'Nome não informado'}
            </p>
            <p className="text-sm text-gray-600">{user.email}</p>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4 pt-4 border-t">
          <div className="flex items-center gap-2">
            <Shield className="w-4 h-4 text-gray-500" />
            <span className="text-sm text-gray-600">Status do Token:</span>
            <span className={`text-sm font-medium ${tokenStatus.color}`}>
              {tokenStatus.status}
            </span>
          </div>

          <div className="flex items-center gap-2">
            <Clock className="w-4 h-4 text-gray-500" />
            <span className="text-sm text-gray-600">Expira em:</span>
            <span className="text-sm font-medium text-gray-900">
              {formatTokenExpiration()}
            </span>
          </div>
        </div>

        {token && (
          <div className="pt-4 border-t">
            <p className="text-sm text-gray-600 mb-2">Token JWT:</p>
            <div className="bg-gray-100 p-3 rounded-md">
              <code className="text-xs text-gray-800 break-all">
                {token.substring(0, 50)}...
              </code>
            </div>
          </div>
        )}

        <button
          onClick={logout}
          className="w-full flex items-center justify-center gap-2 bg-red-500 text-white px-4 py-2 rounded-md hover:bg-red-600 mt-4"
        >
          <LogOut className="w-4 h-4" />
          Logout
        </button>
      </div>
    </div>
  );
}
