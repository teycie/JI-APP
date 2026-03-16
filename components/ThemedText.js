import React from 'react';
import { Text, StyleSheet } from 'react-native';
import { useTheme } from '../context/ThemeContext';

const ThemedText = ({ style, ...props }) => {
  const { theme } = useTheme();

  return (
    <Text
      style={[styles.text, { color: theme.text }, style]}
      {...props}
    />
  );
};

const styles = StyleSheet.create({
  text: {
    fontSize: 16,
  },
});

export default ThemedText;