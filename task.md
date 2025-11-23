# Flutter API Task Board

## Core API Client
- [x] HTTP client with token persistence (`lib/core/api/inspeksi_timah_api.dart`)
- [x] Model coverage for Users, Areas, Assignments, Reports, Reviews, Action Tasks/Updates
- [x] Auth session handling & persistent token storage

## Auth Flows
- [x] Login wired to `POST /auth/login`
- [x] Token refresh + logout hooks exposed via API service
- [x] Password recovery helper methods (forgot & reset)

## Inspector Experience
- [x] Home dashboard loads real assignments from `/inspector-assignments`
- [x] Report history fetches `/inspection-reports` with server-side filtering
- [ ] Report submission UI (photo upload + attachments)
- [ ] Assignment detail & acknowledgement actions

## Supervisor & Action Team
- [ ] Supervisor review listing + CRUD integration
- [ ] Action task board consuming `/action-tasks`
- [ ] Task updates (progress + attachment upload) from mobile UI

## Shared Resources
- [x] Users CRUD endpoints exposed for admin flows
- [x] Areas CRUD endpoints exposed for admin flows
- [ ] Dedicated UI to manage users/areas from mobile

> Tick the UI items once the respective screens consume the new repositories/services.
