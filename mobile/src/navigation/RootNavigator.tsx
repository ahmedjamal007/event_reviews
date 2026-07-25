import {createBottomTabNavigator} from '@react-navigation/bottom-tabs';
import {createNativeStackNavigator} from '@react-navigation/native-stack';
import React from 'react';
import {Text} from 'react-native';

import {useAuth} from '../auth/AuthContext';
import {colors} from '../theme';
import {Loading} from '../components/ui';
import DashboardScreen from '../screens/DashboardScreen';
import EventFormScreen from '../screens/EventFormScreen';
import EventsListScreen from '../screens/EventsListScreen';
import LoginScreen from '../screens/LoginScreen';
import SettingsScreen from '../screens/SettingsScreen';
import TicketsScreen from '../screens/TicketsScreen';
import {EventsStackParamList} from './types';

const Tab = createBottomTabNavigator();
const EventsStack = createNativeStackNavigator<EventsStackParamList>();

const headerStyle = {
  headerStyle: {backgroundColor: colors.brand},
  headerTintColor: colors.white,
  headerTitleStyle: {fontWeight: '700' as const},
};

function EventsNavigator() {
  return (
    <EventsStack.Navigator screenOptions={headerStyle}>
      <EventsStack.Screen
        name="EventsList"
        component={EventsListScreen}
        options={{title: 'الفعاليات'}}
      />
      <EventsStack.Screen
        name="EventForm"
        component={EventFormScreen}
        options={{title: 'فعالية'}}
      />
      <EventsStack.Screen
        name="Tickets"
        component={TicketsScreen}
        options={{title: 'التذاكر'}}
      />
    </EventsStack.Navigator>
  );
}

function tabIcon(label: string) {
  return ({color}: {color: string}) => (
    <Text style={{color, fontSize: 18}}>{label}</Text>
  );
}

function MainTabs() {
  return (
    <Tab.Navigator
      screenOptions={{
        ...headerStyle,
        tabBarActiveTintColor: colors.brand,
      }}>
      <Tab.Screen
        name="Dashboard"
        component={DashboardScreen}
        options={{title: 'الرئيسية', tabBarLabel: 'الرئيسية', tabBarIcon: tabIcon('▦')}}
      />
      <Tab.Screen
        name="Events"
        component={EventsNavigator}
        options={{
          headerShown: false,
          tabBarLabel: 'الفعاليات',
          tabBarIcon: tabIcon('★'),
        }}
      />
      <Tab.Screen
        name="Settings"
        component={SettingsScreen}
        options={{title: 'الإعدادات', tabBarLabel: 'الإعدادات', tabBarIcon: tabIcon('⚙')}}
      />
    </Tab.Navigator>
  );
}

export default function RootNavigator() {
  const {user, booting} = useAuth();

  if (booting) {
    return <Loading />;
  }
  return user ? <MainTabs /> : <LoginScreen />;
}
