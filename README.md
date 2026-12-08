# FindMe Safe — MVP starter

## What's included
- `prototype/index.html`: multilingual browser-only demo (German, English, Persian, Ukrainian, Russian)
- `supabase/schema.sql`: initial PostgreSQL schema and RLS starting point
- `docs/architecture.md`: implementation and safety plan

## Run the demo
1. Unzip the folder.
2. Open `prototype/index.html` in a modern browser.
3. Create a test profile. The QR library is loaded from a CDN, so internet access is required.
4. Use **Preview help page** to see the public-facing view.
5. The notification button is a simulation only. Geolocation permission is requested only after the visitor taps the consent button.

For a real QR scan from another phone, deploy the prototype to an HTTPS website first. The QR encodes the deployed page URL. Browser geolocation normally requires HTTPS or localhost.

## Demo limitations — read carefully
- Data is stored in this browser's localStorage only. It is not a secure production database.
- No real SMS, email, push notification, or server-side scan logging is implemented.
- A profile created in one browser/device is not available on another.
- Do not enter real names, phone numbers, diagnoses, addresses, or other personal data.
- The prototype is not a medical device, emergency service, or replacement for calling 112/police.

## Production direction
Use Next.js + TypeScript for the web application and Supabase (PostgreSQL + Auth) hosted in an appropriately selected EU region. Add server-side token resolution, strict public-field allow-list, notification queue, abuse controls, audit/retention policy, and a GDPR review before real-user testing.
