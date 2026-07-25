/**
 * Small shared UI building blocks so the screens stay short and consistent.
 */
import React from 'react';
import {
  ActivityIndicator,
  StyleSheet,
  Text,
  TextInput,
  TextInputProps,
  TouchableOpacity,
  View,
  ViewProps,
} from 'react-native';

import {colors, radius, spacing} from '../theme';

export function Card({style, ...props}: ViewProps) {
  return <View {...props} style={[styles.card, style]} />;
}

export function Button({
  title,
  onPress,
  loading,
  variant = 'primary',
}: {
  title: string;
  onPress: () => void;
  loading?: boolean;
  variant?: 'primary' | 'ghost' | 'danger';
}) {
  const bg =
    variant === 'primary'
      ? colors.brand
      : variant === 'danger'
      ? colors.danger
      : 'transparent';
  const fg = variant === 'ghost' ? colors.brand : colors.white;
  return (
    <TouchableOpacity
      onPress={onPress}
      disabled={loading}
      activeOpacity={0.8}
      style={[styles.button, {backgroundColor: bg, opacity: loading ? 0.6 : 1}]}>
      {loading ? (
        <ActivityIndicator color={fg} />
      ) : (
        <Text style={[styles.buttonText, {color: fg}]}>{title}</Text>
      )}
    </TouchableOpacity>
  );
}

export function Field({
  label,
  ...props
}: {label: string} & TextInputProps) {
  return (
    <View style={{marginBottom: spacing.md}}>
      <Text style={styles.label}>{label}</Text>
      <TextInput
        {...props}
        placeholderTextColor={colors.muted}
        style={styles.input}
      />
    </View>
  );
}

export function Loading() {
  return (
    <View style={styles.center}>
      <ActivityIndicator size="large" color={colors.brand} />
    </View>
  );
}

export function ErrorNote({message}: {message: string}) {
  if (!message) {
    return null;
  }
  return (
    <View style={styles.errorBox}>
      <Text style={styles.errorText}>{message}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: colors.card,
    borderRadius: radius.lg,
    padding: spacing.lg,
    marginBottom: spacing.md,
    shadowColor: '#000',
    shadowOpacity: 0.06,
    shadowRadius: 8,
    shadowOffset: {width: 0, height: 2},
    elevation: 2,
  },
  button: {
    borderRadius: radius.md,
    paddingVertical: 14,
    alignItems: 'center',
    justifyContent: 'center',
  },
  buttonText: {fontSize: 16, fontWeight: '700'},
  label: {marginBottom: spacing.xs, color: colors.muted, fontWeight: '600'},
  input: {
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: 12,
    fontSize: 16,
    color: colors.text,
    textAlign: 'right',
  },
  center: {flex: 1, alignItems: 'center', justifyContent: 'center'},
  errorBox: {
    backgroundColor: '#fef2f2',
    borderColor: '#fecaca',
    borderWidth: 1,
    borderRadius: radius.md,
    padding: spacing.md,
    marginBottom: spacing.md,
  },
  errorText: {color: colors.danger, textAlign: 'right'},
});
