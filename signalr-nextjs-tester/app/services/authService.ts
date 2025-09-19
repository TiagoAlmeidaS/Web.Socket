export interface LoginRequest {
  key: string;
  password: string;
  code: string;
}

export interface LoginResponse {
  data: {
    name: string | null;
    email: string;
    token: string;
    refreshToken: string;
    tokenExpiration: number;
    id: string;
  };
  errors: any[];
  warnings: any[];
  hasError: boolean;
  hasWarning: boolean;
}

export interface AuthState {
  isAuthenticated: boolean;
  token: string | null;
  refreshToken: string | null;
  user: {
    id: string;
    email: string;
    name: string | null;
  } | null;
  tokenExpiration: number | null;
}

class AuthService {
  private static instance: AuthService;
  private authState: AuthState = {
    isAuthenticated: false,
    token: null,
    refreshToken: null,
    user: null,
    tokenExpiration: null
  };

  private listeners: ((state: AuthState) => void)[] = [];

  private constructor() {
    this.loadFromStorage();
  }

  static getInstance(): AuthService {
    if (!AuthService.instance) {
      AuthService.instance = new AuthService();
    }
    return AuthService.instance;
  }

  private loadFromStorage() {
    if (typeof window !== 'undefined') {
      const stored = localStorage.getItem('authState');
      if (stored) {
        try {
          this.authState = JSON.parse(stored);
          this.notifyListeners();
        } catch (error) {
          console.error('Erro ao carregar estado de autenticação:', error);
        }
      }
    }
  }

  private saveToStorage() {
    if (typeof window !== 'undefined') {
      localStorage.setItem('authState', JSON.stringify(this.authState));
    }
  }

  private notifyListeners() {
    this.listeners.forEach(listener => listener(this.authState));
  }

  subscribe(listener: (state: AuthState) => void) {
    this.listeners.push(listener);
    return () => {
      this.listeners = this.listeners.filter(l => l !== listener);
    };
  }

  getAuthState(): AuthState {
    return { ...this.authState };
  }

  async login(credentials: LoginRequest): Promise<LoginResponse> {
    try {
      console.log('🔐 Iniciando processo de login...', { email: credentials.key });
      
      const response = await fetch('https://auth.qas.tastechdeveloper.shop/api/Auth/Login', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(credentials)
      });

      console.log('📡 Resposta da API recebida:', {
        status: response.status,
        statusText: response.statusText,
        headers: Object.fromEntries(response.headers.entries())
      });

      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }

      const data: LoginResponse = await response.json();
      
      console.log('✅ Login realizado com sucesso:', {
        hasError: data.hasError,
        hasWarning: data.hasWarning,
        userEmail: data.data?.email,
        tokenLength: data.data?.token?.length,
        tokenExpiration: data.data?.tokenExpiration
      });

      if (data.hasError) {
        throw new Error(data.errors?.join(', ') || 'Erro desconhecido no login');
      }

      // Atualizar estado
      this.authState = {
        isAuthenticated: true,
        token: data.data.token,
        refreshToken: data.data.refreshToken,
        user: {
          id: data.data.id,
          email: data.data.email,
          name: data.data.name
        },
        tokenExpiration: data.data.tokenExpiration
      };

      this.saveToStorage();
      this.notifyListeners();

      return data;
    } catch (error) {
      console.error('❌ Erro no login:', error);
      throw error;
    }
  }

  logout() {
    console.log('🚪 Fazendo logout...');
    this.authState = {
      isAuthenticated: false,
      token: null,
      refreshToken: null,
      user: null,
      tokenExpiration: null
    };
    
    this.saveToStorage();
    this.notifyListeners();
  }

  getToken(): string | null {
    return this.authState.token;
  }

  isTokenValid(): boolean {
    if (!this.authState.token || !this.authState.tokenExpiration) {
      return false;
    }

    const now = Math.floor(Date.now() / 1000);
    return this.authState.tokenExpiration > now;
  }

  getAuthHeaders(): Record<string, string> {
    const token = this.getToken();
    if (!token) {
      return {};
    }

    return {
      'Authorization': `Bearer ${token}`
    };
  }
}

export default AuthService;
