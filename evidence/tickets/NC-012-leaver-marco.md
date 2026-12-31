# NC-012 leaver.marco

Date: 31 Aug 2026
Requester: HR offboard for Marco Diaz
Requested action: disable account, revoke sessions, remove group access
Verification: I control leaver.marco@destinofinalrusheroutlook.onmicrosoft.com in this tenant

## Before

- Display name: Marco Diaz
- UPN: leaver.marco@destinofinalrusheroutlook.onmicrosoft.com
- Account enabled: Yes
- Group memberships: GRP-Ops
- Sign-ins: none. Account never used.

![Before](../screenshots/70-leaver-before.png)

![Groups before](../screenshots/70b-leaver-groups-before.png)

## After

- Account status: Disabled
- Sessions revoked
- Groups: none. GRP-Ops removed
- Account not deleted

![Disabled](../screenshots/71-leaver-disabled.png)

![Revoke sessions](../screenshots/72-leaver-sessions-revoked.png)

![Groups after](../screenshots/73-leaver-groups-empty.png)

## Rollback

Properties → Account enabled = Yes. Add him back to GRP-Ops. He signs in again to get a new session.

Blades: Users > Marco Diaz > Properties, Groups. Revoke sessions.

helpdesk.t1 did not perform this. No standing role on T1.
