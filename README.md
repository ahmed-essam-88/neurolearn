# NEUROLEARN

Adaptive learning app (Flutter, Android). Everything runs on the phone: no server, no paid service, no cloud AI.

## What works (v0.1)
| Area | Status |
|---|---|
| Splash, onboarding, Arabic/English (RTL), dark mode, larger text, high contrast | working |
| Profile (editable), student setup, subjects, goal | working, stored on device |
| Diagnostic test (optional) | working |
| Knowledge tracing (Bayesian, fixed default parameters) | working, unit tested |
| Adaptive difficulty, spaced repetition (SM-2), recommendations with reasons, learning path | working, unit tested |
| Lessons, flashcards, practice, timed tests, results with topic/difficulty analysis | working (15 topics, 90 hand-written questions, English questions) |
| Question generator (maths, answer re-checked by a second method) | working |
| Tutor | limited: rule-based, solves arithmetic and linear equations step by step, explains the built-in lessons. It is not a language model. |
| Teacher: classes, assigned topics, question bank, approve generated questions, class gaps | working on one device. Student results arrive by a copy-paste progress code. |
| Admin: topic on/off, content counts | device-only |
| Login / accounts / email verification | working in code, optional: Firebase Auth (email+password, verify email, reset password) via REST. Needs internet; not tested against a real device. Learning data never leaves the phone |

## Not built (needs paid or always-on hosting)
Central server, database, real multi-user sync, cross-school admin console, cloud LLM tutor, video lessons, curriculum import.

Roles are chosen on the device and are not a security boundary.

## Build
GitHub Actions runs analyze and tests on every push. The APK is built and released only when the workflow is started manually.
