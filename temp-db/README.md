# Temporary Live Score Sync Setup (Team Testing)

1. Create a Firebase project and enable **Realtime Database** in test mode (with an expiration timestamp in `database.rules.json`).
2. Copy the Realtime Database base URL (e.g. `https://<project>-default-rtdb.firebaseio.com`).
3. In **Smart Picklers** (`Admin` -> **Setup** -> **Temporary Live Score Sync**), paste the URL, set a **Room Code** (e.g. `smartpicklers-test`), switch **Mode** to **Live Sync**, and tap **↑ Push**.
4. Teammates using the same URL and **Room Code** tap **↓ Pull** to view live scores.
5. Before Play Store / App Store submission, replace temporary rules with authenticated backend access.
