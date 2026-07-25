import AsyncStorage from '@react-native-async-storage/async-storage';
import React, {createContext, useContext, useEffect, useState} from 'react';

import {fetchMe, login as apiLogin} from '../api/auth';
import {setAuthToken} from '../api/client';
import {User} from '../types';

const TOKEN_KEY = 'auth_token';

type AuthState = {
  user: User | null;
  booting: boolean; // true while we check for a saved token at startup
  signIn: (username: string, password: string) => Promise<void>;
  signOut: () => Promise<void>;
};

const AuthContext = createContext<AuthState | undefined>(undefined);

export function useAuth(): AuthState {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used inside <AuthProvider>');
  }
  return ctx;
}

export function AuthProvider({children}: {children: React.ReactNode}) {
  const [user, setUser] = useState<User | null>(null);
  const [booting, setBooting] = useState(true);

  // On startup, reuse a saved token if it's still valid.
  useEffect(() => {
    (async () => {
      const token = await AsyncStorage.getItem(TOKEN_KEY);
      if (token) {
        setAuthToken(token);
        try {
          setUser(await fetchMe());
        } catch {
          await AsyncStorage.removeItem(TOKEN_KEY);
          setAuthToken(null);
        }
      }
      setBooting(false);
    })();
  }, []);

  const signIn = async (username: string, password: string) => {
    const {token, user: loggedIn} = await apiLogin(username, password);
    await AsyncStorage.setItem(TOKEN_KEY, token);
    setAuthToken(token);
    setUser(loggedIn);
  };

  const signOut = async () => {
    await AsyncStorage.removeItem(TOKEN_KEY);
    setAuthToken(null);
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{user, booting, signIn, signOut}}>
      {children}
    </AuthContext.Provider>
  );
}
