import React from 'react';
import {StyleSheet, Text, View} from 'react-native';

import {useAuth} from '../auth/AuthContext';
import {Button, Card} from '../components/ui';
import {colors, spacing} from '../theme';

export default function SettingsScreen() {
  const {user, signOut} = useAuth();

  return (
    <View style={styles.screen}>
      <Card>
        <Text style={styles.label}>المستخدم</Text>
        <Text style={styles.value}>{user?.full_name}</Text>
        <Text style={styles.username}>@{user?.username}</Text>
      </Card>

      <Button title="تسجيل الخروج" variant="danger" onPress={signOut} />
    </View>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1, backgroundColor: colors.bg, padding: spacing.md},
  label: {color: colors.muted, fontWeight: '600'},
  value: {fontSize: 18, fontWeight: '700', color: colors.text, marginTop: 4},
  username: {color: colors.muted, marginTop: 2},
});
