import React from 'react';
import { TouchableOpacity, StyleSheet } from 'react-native';
import { useTheme } from '../context/ThemeContext';
import ThemedText from './ThemedText';

const ThemeToggle = ({ style }) => {
  const { theme, toggleTheme } = useTheme();

  return (
    <TouchableOpacity
      style={[styles.button, style]}
      onPress={toggleTheme}
    >
      <ThemedText style={styles.icon}>
        {theme.isDark ? '☀️' : '🌙'}
      </ThemedText>
    </TouchableOpacity>
  );
};

const styles = StyleSheet.create({
  button: {
    padding: 10,
  },
  icon: {
    fontSize: 24,
  },
});

export default ThemeToggle;