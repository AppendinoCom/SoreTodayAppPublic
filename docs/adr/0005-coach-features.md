# 0005 – Coach mode, day notes, overview of clients

Builds on [ADR 0001](0001-coaching-links.md). Its point 7 holds for everything here: no health data.

1. **Coach mode is a setting** (`coaching.coachMode`). It is on when the setting says so or there is an active client.
   Off, it hides the coach's screens; the client's side is always there.
2. **A day note is a synced row of the client**, written and deleted only by the coach (`403 coach_only`). The client
   may only mark it read. A new text makes it unread again. Notes are not in a backup file.
3. **The overview is one call**, `GET /v1/coach/overview`: for each client the last workout, done and planned this
   week, records, the program and whether it ends soon, and a feed of 14 days. Days and weeks follow the client's
   calendar.
4. **A client's page** has a summary and a calendar of at most 62 days. The plan is changed in *Manage client*.
5. **Private notes of the coach** (`app.coach_client_notes`) are readable by the API's role only, which checks the
   relationship each time. The client never sees them.
6. **A run through the API:** `/v1/program-runs`. At most one is active. A start in the future waits.
7. **One plan for more clients:** `POST /v1/coach/assign` copies it into each account. Given again, it replaces the
   copy.
8. **In the client's app:** who the coach is, the note of the day, ending the coaching, opening an invite link.
9. **Notices to a coach** (a finished workout, a missed session) are made when the coach reads them, not when the
   client writes, so sync has no side effects and needs no queue.
10. **MCP** has tools for all of it.
11. **The coach's side in the app is online only.** Data of clients is not stored in the coach's phone; without a
    connection it shows what it loaded last and offers no changes.
12. **A client's program is edited as the coach's own copy and given again.** The editors of the app work on the
    local database, not on somebody else's account.
