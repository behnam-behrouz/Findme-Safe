# FindMe Safe — technical architecture

## Product boundary
A QR code is a pointer to a minimal public help page. It is not a GPS tracker. A scan can notify the registered caregiver; the scanner's location can only be requested after a clear, separate action and browser permission.

## MVP user journeys
1. Caregiver signs in and creates a profile.
2. Backend generates a cryptographically random token; only a hash is stored.
3. QR encodes `https://<domain>/p/<token>`.
4. Finder opens the public page without an account or app installation.
5. Finder sees only approved fields: display name, help message, optional caregiver contact, emergency guidance.
6. Finder may optionally share the device location. Declining must not block the contact workflow.
7. Backend records a minimal scan event and sends caregiver notification, subject to rate limits and notification preferences.

## Suggested repository structure for production
```
findme-safe/
  apps/
    web/
      app/
        (auth)/login/
        dashboard/
        profiles/new/
        profiles/[id]/
        p/[token]/
        api/public-profile/[token]/
        api/scans/
      components/
      i18n/
      lib/
  packages/
    shared/
  supabase/
    migrations/
    functions/
  docs/
    privacy-impact-assessment.md
    threat-model.md
```

## Data model
- person_profiles: owner, random public token hash, display name, preferred language, approved help message, optional caregiver phone, status.
- scan_events: profile, timestamp, consent flag, optional coordinates only if separately consented.
- notification_preferences: channel, verified destination, enabled/disabled, quiet-hours policy.
- notification_outbox: queued delivery status, retry count, provider reference.

## Security requirements before launch
- Store token hashes, not raw tokens; use high-entropy random tokens.
- Resolve public tokens server-side; never expose database rows or Supabase service role key.
- Public endpoint returns a strict allow-list and only active profiles.
- Rate-limit token lookups and scan notifications; protect against notification flooding.
- Verify caregiver phone/email before enabling alerts.
- Separate scanner location consent from profile registration consent.
- Explain who receives location, what precision is collected, purpose, and retention.
- Avoid storing scanner IP addresses and precise coordinates unless a documented necessity exists.
- Encrypt transport; restrict admin access; maintain backups and incident process.
- Provide profile disable/delete/export and correction workflows.
- Conduct GDPR/legal review, including whether a DPIA is required, before pilot with real people.
- Ensure consent/representation is legally valid for the specific person and situation; do not assume a family member can automatically consent for every adult.
- Define safeguarding and abuse-response procedures. QR is not a substitute for emergency services.

## Notification behavior
A scan alert should contain only the minimum: profile label, timestamp, and a link to the authenticated dashboard. Do not send sensitive medical details by SMS/email. Location should be sent only if the finder actively shares it and the app explains the recipient and purpose.

## Non-goals for MVP
- No continuous tracking.
- No automatic location from QR scan.
- No diagnosis display.
- No promise of guaranteed rescue or emergency response.
- No public searchable directory of registered people.
