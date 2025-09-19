'use client'

import { useState, useEffect } from 'react';
import AuthService, { AuthState, LoginRequest } from '../services/authService';

export function useAuth() {
  const [authState, setAuthState] = useState<AuthState>(() => 
    AuthService.getInstance().getAuthState()
  );
  const [isLoading, setIsLoading] = useState(false);

  useEffect(() => {
    const unsubscribe = AuthService.getInstance().subscribe(setAuthState);
    return unsubscribe;
  }, []);

  const login = async (credentials: LoginRequest) => {
    setIsLoading(true);
    try {
      const response = await AuthService.getInstance().login(credentials);
      return response;
    } finally {
      setIsLoading(false);
    }
  };

  const logout = () => {
    AuthService.getInstance().logout();
  };

  return {
    ...authState,
    isLoading,
    login,
    logout,
    isTokenValid: AuthService.getInstance().isTokenValid(),
    getAuthHeaders: () => AuthService.getInstance().getAuthHeaders()
  };
}
