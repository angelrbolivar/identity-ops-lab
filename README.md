# Identity operations lab (Microsoft Entra ID)

I built and ran a Microsoft Entra ID tenant for Norte Club, a fictional gym company. It covers the daily work of an identity team: sign-in policy, helpdesk access, onboarding, team moves and offboarding. Each change has a ticket with screenshots.

**This is a lab.** I don't administer Entra at work. It was built in August and September 2026 on an Entra ID P2 trial.

**How I used AI.** I built and configured this Entra tenant myself, using Grok as a study guide for the steps. I also made the export scripts with Grok's help. I managed the test accounts and their MFA. Claude helped edit the documentation and rewrote the offboarding script.

## Start here

| What it shows | Evidence |
|---|---|
| The helpdesk gets admin rights only when needed: request, approval, one-hour limit | [NC-006](evidence/tickets/NC-006-pim-group-helpdesk.md) |
| MFA enforced on a real sign-in, checked in the sign-in log | [NC-001](evidence/tickets/NC-001-live-signin-user-standard.md) |
| A user's MFA reset by an admin whose rights were temporary | [NC-015](evidence/tickets/NC-015-mfa-wipe-via-pim.md) |

## What I built

**Sign-in policy.** Six Conditional Access policies: MFA for everyone, extra MFA cover for admins, legacy sign-ins blocked, and three that respond to risky sign-ins or users. One unused emergency account is excluded, so a bad policy can't lock everyone out. [Details](02-conditional-access.md)

**Admin access.** The helpdesk account has no permanent admin role. It requests membership of a privileged group through Privileged Identity Management (PIM), an admin approves it, and it expires after an hour. [Why I chose this](DECISIONS.md)

**User lifecycle.** Onboarding with a one-time pass, a move between teams, offboarding, and a guest with no access by default.

**App and access governance.** An app only one team can open, user consent turned off, an access package and an access review.

**Scripts.** [PowerShell and Microsoft Graph](scripts/graph/) exports of users, groups, roles, policies and PIM. [Invoke-Leaver.ps1](scripts/graph/Invoke-Leaver.ps1) disables a user, revokes sessions, removes groups and checks the result.

## All tickets

| Area | Tickets |
|---|---|
| Sign-in and MFA | [001 Live sign-in](evidence/tickets/NC-001-live-signin-user-standard.md) · [002 Password reset](evidence/tickets/NC-002-sspr-group.md) · [003 MFA reset](evidence/tickets/NC-003-mfa-wipe-user-standard.md) · [007 Risk policies](evidence/tickets/NC-007-risk-policies.md) |
| Admin access | [005 PIM role](evidence/tickets/NC-005-pim-auth-admin-eligible.md) · [006 PIM for the helpdesk](evidence/tickets/NC-006-pim-group-helpdesk.md) · [015 MFA reset with temporary rights](evidence/tickets/NC-015-mfa-wipe-via-pim.md) |
| User lifecycle | [004 Onboarding](evidence/tickets/NC-004-tap-joiner-sofia.md) · [011 New users](evidence/tickets/NC-011-directory-fill.md) · [013 Team move](evidence/tickets/NC-013-mover-diego.md) · [012 Offboarding](evidence/tickets/NC-012-leaver-marco.md) · [014 Guest](evidence/tickets/NC-014-guest-vendor.md) |
| Apps and governance | [008 App access](evidence/tickets/NC-008-app-consent-lock.md) · [009 Access package](evidence/tickets/NC-009-access-package-ops.md) · [010 Access review](evidence/tickets/NC-010-review-finance.md) |

## Limits

- The risk policies were tested with Microsoft's What If tool. No risky sign-in occurred in the tenant.
- The access package was never requested, and the access review had no users in scope when I captured it.
- The offboarding ticket was done in the portal. The script has been revised since, and there is no recorded run of the new version yet.
- Not covered: Intune, on-premises Active Directory, Okta.
- IP addresses, locations and personal email addresses are removed from the evidence.

## About me

Angel Rodriguez Bolivar, Barranquilla, Colombia. I work in Tier 1 IT support. Before that I spent 2 years 9 months at Remitly (via Sutherland) doing KYC and identity verification, including 1 year 10 months in fraud operations. CompTIA Security+. English C2, native Spanish.

[LinkedIn](https://linkedin.com/in/angel-rodriguez-bolivar-3a6166361) · [Security portfolio](https://github.com/angelrbolivar/angelrbolivar-soc-portfolio)
