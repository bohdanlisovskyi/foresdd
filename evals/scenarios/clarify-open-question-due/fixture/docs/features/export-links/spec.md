---
status: Draft
feature_size: S
updated_at: 2026-08-01
reviewers: [Tech Lead]
---

# Export links

## 1. Context

Members download a finished report through an export link sent by email. Links never stop
working today, so a forwarded email gives access to a report for good.

## 2. Goals

- An export link stops working a fixed time after it was created.

## 3. Non-goals

- Changing who can create an export link.
- Expiry for share links.

## 4. User stories

- US-01: As an account owner, I want export links to expire, so that a forwarded email does not
  expose a report for good.
- US-02: As a member, I want a clear message on an expired link, so that I know to create a new one.

## 5. Acceptance criteria

- AC-01 (happy, US-01): Given an export link that has not expired, when a member of the account
  opens it, then the report downloads.
- AC-02 (error, US-02): Given an expired export link, when a member opens it, then no report is
  downloaded and a message says that the link has expired and a new one can be created.
- AC-03 (authorization, US-01): Given an export link, when a person who is not a member of the
  account opens it, then no report is downloaded, whether or not the link has expired.
- AC-04 (domain invariant, US-01): An expired export link never works again; creating a new link
  leaves the old one expired.
- AC-05 (cross-context, US-01): Given an expired export link that a member opens, when the account
  owner reads the account's activity log, then the attempt is listed with the member and the time.

## 6. Non-functional requirements

| Aspect | Target | Measurement |
|---|---|---|
| Expiry accuracy | a link stops working at most 60 seconds after its expiry time | daily check that opens links 60 seconds after expiry |

### 6.1 Security

Security review: Not required — access only becomes narrower.

## 7. KPIs

- Downloads through links older than the expiry time — baseline: 40 a month, target: 0 within 30 days.

## 8. Open questions

- [ ] How long after its creation does an export link expire? Default now: 7 days. — owner: PM, due: before foresdd:design
- [ ] Is the expiry announced to account owners by email or only in the release notes? Default now: release notes. — owner: PM, due: before foresdd:tasks

### 8.1 Assumptions

None.
