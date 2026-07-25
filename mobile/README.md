# قاعة الصداقة — Admin Mobile App (React Native)

The staff dashboard for the Friendship Hall review system. It talks to the
Django REST API in `../` (login, dashboard summary, events CRUD, tickets CRUD,
halls).

Built with **bare React Native CLI** + TypeScript. Libraries kept minimal:
React Navigation, TanStack Query (data + the 15s dashboard refresh), Axios, and
AsyncStorage (token). Styling is plain `StyleSheet` with a shared theme.

---

## What's here

This folder contains the **JavaScript/TypeScript app** — all the screens and
logic. Bare React Native also needs generated `android/` and `ios/` native
folders, which the RN CLI creates (they can't be written by hand). One-time
setup below wires those in.

```
mobile/
├── App.tsx                # providers + navigation
├── index.js               # entry point (forces RTL)
├── package.json           # dependencies
├── src/
│   ├── config.ts          # API base URL (change this for your device!)
│   ├── types.ts           # TypeScript types mirroring the API
│   ├── theme.ts           # colours / spacing
│   ├── api/               # client + login/events/tickets/dashboard calls
│   ├── auth/              # AuthContext (token in AsyncStorage)
│   ├── navigation/        # tabs + events stack
│   ├── components/        # ui.tsx (Button/Field/Card) + widgets.tsx
│   └── screens/           # Login, Dashboard, EventsList, EventForm, Tickets, Settings
```

---

## First-time setup

You need Node 18+ and a working React Native environment
(https://reactnative.dev/docs/environment-setup — the "React Native CLI"
tab, not Expo).

**1. Native folders + dependencies are already set up.** The `android/` and
`ios/` folders are generated and `node_modules/` is installed. You only need the
**Android build environment** (Android Studio + SDK + JDK + an emulator/device).
Follow the React Native **CLI** guide, Android target:
https://reactnative.dev/docs/set-up-your-environment

If you clone this repo fresh later, just run `npm install` here once.

**3. Point the app at your server.** Edit `src/config.ts`:

- Android emulator → `http://10.0.2.2:8000/api` (already the default on Android)
- iOS simulator → `http://localhost:8000/api`
- A real phone → `http://<your-PC-LAN-IP>:8000/api` (e.g. `http://192.168.1.20:8000/api`)

Add that host to `DJANGO_ALLOWED_HOSTS` on the server, and run Django with
`python manage.py runserver 0.0.0.0:8000` so the phone can reach it.

---

## Run it

```bash
# start the Metro bundler
npm start

# in another terminal
npm run android      # or: npm run ios
```

Log in with the demo admin created by the backend's `seed_demo`:
**admin / admin12345**.

Type-check the code any time with:

```bash
npm run tsc
```

---

## Screens

| Tab / screen | What it does | API |
|---|---|---|
| **Login** | username + password → token (staff only) | `POST /api/login/` |
| **Dashboard** | totals, average rating, response/recommend rate, star chart, per-event list; refreshes every 15s | `GET /api/dashboard/summary/` |
| **Events** | list events; create/edit (hall picker with capacities); delete | `GET/POST/PATCH/DELETE /api/events/`, `GET /api/halls/` |
| **Tickets** | per-event ticket list; add one; generate a range (capacity-aware) | `GET/POST /api/tickets/`, `POST /api/tickets/bulk/` |
| **Settings** | current user + logout | `GET /api/me/` |

Capacity errors and other server messages (in Arabic) are shown to the user as-is.

---

## Notes / next steps

- **Date picker:** the event form uses a plain `YYYY-MM-DD` text field to avoid a
  native dependency. Swap in `@react-native-community/datetimepicker` for a real
  picker when you want.
- **Pagination:** the events/tickets lists load everything at once (fine for a
  prototype). For very large ticket lists, add DRF pagination + infinite scroll.
- **Secure token:** AsyncStorage is fine for a prototype; use
  `react-native-keychain` for encrypted token storage in production.
