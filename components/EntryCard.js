import React from 'react';
import { View, StyleSheet, TouchableOpacity } from 'react-native';
import { useTheme } from '../context/ThemeContext';
import ThemedText from './ThemedText';

const EntryCard = ({ title, date, preview, mood, onPress, onDelete }) => {
  const { theme } = useTheme();

  const getMoodEmoji = (moodKey) => {
    const moodMap = {
      great: '😊',
      good: '🙂',
      neutral: '😐',
      bad: '😞',
      terrible: '😢',
    };
    return moodMap[moodKey] || '😐';
  };

  const handleDelete = () => {
    if (onDelete) {
      onDelete();
    }
  };

  return (
    <TouchableOpacity
      style={[
        styles.card,
        {
          backgroundColor: theme.card,
          shadowColor: theme.isDark ? '#FFFFFF' : '#000',
          shadowOpacity: theme.isDark ? 0.1 : 0.1,
          elevation: theme.isDark ? 5 : 3,
        }
      ]}
      onPress={onPress}
    >
      <View style={styles.cardContent}>
        <View style={styles.header}>
          <ThemedText style={styles.title}>{title}</ThemedText>
          <ThemedText style={styles.mood}>{getMoodEmoji(mood)}</ThemedText>
        </View>
        <ThemedText style={styles.date}>{date}</ThemedText>
        <ThemedText style={styles.preview} numberOfLines={2}>
          {preview}
        </ThemedText>
      </View>
      {onDelete && (
        <TouchableOpacity style={styles.deleteButton} onPress={handleDelete}>
          <ThemedText style={styles.deleteIcon}>🗑️</ThemedText>
        </TouchableOpacity>
      )}
    </TouchableOpacity>
  );
};

const styles = StyleSheet.create({
  card: {
    borderRadius: 12,
    padding: 16,
    marginVertical: 8,
    marginHorizontal: 16,
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 2,
    },
    shadowOpacity: 0.1,
    shadowRadius: 4,
    elevation: 3,
    flexDirection: 'row',
    alignItems: 'center',
  },
  cardContent: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 4,
  },
  title: {
    fontSize: 18,
    fontWeight: 'bold',
    flex: 1,
  },
  mood: {
    fontSize: 20,
  },
  date: {
    fontSize: 14,
    opacity: 0.7,
    marginBottom: 8,
  },
  preview: {
    fontSize: 14,
    lineHeight: 20,
  },
  deleteButton: {
    padding: 8,
    marginLeft: 8,
  },
  deleteIcon: {
    fontSize: 20,
  },
});

export default EntryCard;