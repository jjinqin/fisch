//
//  FocusActivityIntents.swift
//  fisch
//
//  Created by Su-Yeon Lee on 7/8/26.
//
//  No longer used. The Live Activity's Pause/Stop buttons are now plain `Link`s (fisch://pause,
//  fisch://stop) inside fischwidgetLiveActivity.swift -- tapping them just opens the main app, and
//  RootView's .onOpenURL handles the actual pause/resume/stop from inside the running session.
//
//  This avoids the widget extension process needing to touch ManagedSettingsStore or reconcile session
//  state on its own, which was unreliable since Live Activities are mainly interacted with while the
//  app itself is backgrounded or suspended.
//
