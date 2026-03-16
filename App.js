import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createStackNavigator } from '@react-navigation/stack';
import { ThemeProvider } from './context/ThemeContext';
import LockScreen from './screens/LockScreen';
import HomeScreen from './screens/HomeScreen';
import WriteEntryScreen from './screens/WriteEntryScreen';
import EntryDetailScreen from './screens/EntryDetailScreen';
import CalendarScreen from './screens/CalendarScreen';

const Stack = createStackNavigator();

export default function App() {
  return (
    <ThemeProvider>
      <NavigationContainer>
        <Stack.Navigator initialRouteName="Lock">
          <Stack.Screen
            name="Lock"
            component={LockScreen}
            options={{ headerShown: false }}
          />
          <Stack.Screen
            name="Home"
            component={HomeScreen}
            options={{
              title: 'My Diary',
              headerRight: () => null, // Will be set in component
            }}
          />
          <Stack.Screen
            name="WriteEntry"
            component={WriteEntryScreen}
            options={{ title: 'New Entry' }}
          />
          <Stack.Screen
            name="EntryDetail"
            component={EntryDetailScreen}
            options={{ title: 'Entry' }}
          />
          <Stack.Screen
            name="Calendar"
            component={CalendarScreen}
            options={{ title: 'Calendar' }}
          />
        </Stack.Navigator>
      </NavigationContainer>
    </ThemeProvider>
  );
}
