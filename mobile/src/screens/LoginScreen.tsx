import React, {useState} from 'react';
import {SafeAreaView, StyleSheet, Text, View} from 'react-native';

import {apiError} from '../api/client';
import {useAuth} from '../auth/AuthContext';
import {Button, ErrorNote, Field} from '../components/ui';
import {colors, spacing} from '../theme';

export default function LoginScreen() {
  const {signIn} = useAuth();
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const onSubmit = async () => {
    setError('');
    setLoading(true);
    try {
      await signIn(username.trim(), password);
    } catch (e) {
      setError(apiError(e));
    } finally {
      setLoading(false);
    }
  };

  return (
    <SafeAreaView style={styles.screen}>
      <View style={styles.header}>
        <View style={styles.logo}>
          <Text style={styles.logoText}>★</Text>
        </View>
        <Text style={styles.title}>قاعة الصداقة</Text>
        <Text style={styles.subtitle}>لوحة تحكم الإدارة</Text>
      </View>

      <View style={styles.form}>
        <ErrorNote message={error} />
        <Field
          label="اسم المستخدم"
          value={username}
          onChangeText={setUsername}
          autoCapitalize="none"
          placeholder="admin"
        />
        <Field
          label="كلمة المرور"
          value={password}
          onChangeText={setPassword}
          secureTextEntry
          placeholder="••••••••"
        />
        <Button title="تسجيل الدخول" onPress={onSubmit} loading={loading} />
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1, backgroundColor: colors.bg, justifyContent: 'center'},
  header: {alignItems: 'center', marginBottom: spacing.xl},
  logo: {
    width: 64,
    height: 64,
    borderRadius: 32,
    backgroundColor: colors.brand,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: spacing.md,
  },
  logoText: {color: colors.white, fontSize: 28},
  title: {fontSize: 24, fontWeight: '800', color: colors.brandDark},
  subtitle: {color: colors.muted, marginTop: 2},
  form: {paddingHorizontal: spacing.xl},
});
