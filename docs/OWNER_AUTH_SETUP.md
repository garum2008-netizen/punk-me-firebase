# Owner auth setup (Firebase project `punk-me-40605`)

Non-destructive checks for Google Sign-In on `halloween.punk.contractbot.dk` and owner (`admin: true`) custom claims. **Do not change live Database Rules from this doc alone**, and never commit service account keys.

## 1. Firebase Console — Auth domain & Google provider

1. Open [Firebase Console](https://console.firebase.google.com/) → project **punk-me-40605** → **Build** → **Authentication**.
2. **Settings** → **Authorized domains**  
   - Confirm **`halloween.punk.contractbot.dk`** is listed (along with `localhost` for local dev).  
   - If missing: **Add domain** → `halloween.punk.contractbot.dk` → Save.
3. **Sign-in method** tab  
   - **Google** must be **Enabled**.  
   - Support email can be the project contact; no need to change OAuth client IDs for this check.

**Symptom:** `auth/unauthorized-domain` in the browser → domain not in step 2.

## 2. Owner custom claim `admin: true` (Admin SDK)

`isOwner` in the game is **`token.claims.admin === true` only** (see `js/game.js`). Email matches on the client are **not** used.

### Verify claim (read-only)

On a machine with [Firebase Admin SDK](https://firebase.google.com/docs/admin/setup) credentials for `punk-me-40605` (never commit the JSON key):

```bash
node --input-type=module -e "
import admin from 'firebase-admin';
admin.initializeApp({ projectId: 'punk-me-40605' });
const uid = process.argv[1];
const u = await admin.auth().getUser(uid);
console.log('customClaims', u.customClaims);
"
# Pass the owner's Firebase Auth UID as the only CLI argument after the script.
```

Expect: `{ admin: true }` for full owner perks in-game.

### Set claim (one-time / when promoting owner)

```bash
node --input-type=module -e "
import admin from 'firebase-admin';
admin.initializeApp({ projectId: 'punk-me-40605' });
const uid = process.argv[1];
await admin.auth().setCustomUserClaims(uid, { admin: true });
console.log('admin claim set for', uid);
"
```

After setting claims, the player must refresh the ID token. The web client calls `getIdTokenResult(true)` after Google sign-in so **logout/login is not required** for a new claim to apply.

### Find UID

Firebase Console → **Authentication** → **Users** → select the Google account (e.g. `garum2008@gmail.com`) → copy **User UID**.

## Local smoke

```bash
npm start
# http://127.0.0.1:3456/?solo=1#account — Google popup (domain localhost is pre-authorized)
node scripts/test-auth-messages.mjs
```