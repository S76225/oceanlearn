# OceanLearn — Marine Conservation Education App (CSM3114)

**Explore. Learn. Protect.**  
Supporting **UN Sustainable Development Goal 14 – Life Below Water**

OceanLearn is a Flutter & Firebase mobile application for a third-year Computer Science university final project (CSM3114). It keeps the existing ocean-inspired UI design while adding a **role-based Admin Dashboard**, **Photo Evidence challenge submissions**, **Full CRUD content management**, **12 expanded educational lessons**, **image management**, and a **real-time, transaction-safe points system**.

---

## 1. Key Features

- **Role-Based Authentication** (Email & Password only): `user` → Home Dashboard, `admin` → Admin Dashboard. No Google Sign-In or Forgot Password.
- **Working Real-Time Points System** (atomic Firestore transactions + deterministic `reward_transactions` IDs):
  - **Lessons**: `+10 pts` once per lesson.
  - **Quizzes**: `+5 pts` per correct answer above the user's previous highest score (max 50 pts for 10/10).
  - **Challenges**: Configurable reward points awarded **only once** after Admin approves uploaded photo evidence.
- **12 Expanded Educational Lessons**: Multi-section content covering Marine Ecosystems, Coral Reefs, Ocean Pollution, Marine Conservation, Climate Change, Endangered Marine Species, Sustainable Fishing, Marine Biodiversity in Malaysia, Mangrove Forests, Plastic Pollution & Microplastics, Importance of Sea Turtles, and SDG 14 — referencing Pulau Redang, Pulau Perhentian, Pulau Tioman, Rantau Abang, Sipadan Island, and UMT research.
- **Photo Evidence Challenge Workflow**: `NOT STARTED` → `IN PROGRESS` → `PENDING APPROVAL` → `APPROVED` / `REJECTED` (with rejection reason & resubmission). Uses `image_picker` (`XFile` bytes for Android & Web) + Firebase Storage (`evidence/{userId}/{submissionId}/`).
- **Admin Dashboard**: Live Firestore statistics, **Manage Lessons** (multi-section + preview + publish/unpublish), **Manage Marine Species**, **Manage Quiz Questions**, **Manage Challenges**, **Review Photo Evidence** (zoomable viewer + atomic approve/reject), **View Users** (read-only), and **Safe Seed Importer**.
- **Virtual Aquarium**: Preserved animated underwater aquarium unlocking 7 creatures from 0 to 200 points using live Firestore points.

---

## 2. Creating the First Admin Account

1. Register a normal account inside OceanLearn.
2. Open **Firebase Console → Project `oceanlearn-d4724` → Firestore Database → `users`**.
3. Click your user document (`users/{your-uid}`).
4. Change the `role` field from `"user"` to `"admin"` and save.
5. Log out and log back in — you will be routed directly to the **Admin Dashboard**.

> Normal users cannot change their own `role` because `firestore.rules` blocks client role escalation.

---

## 3. Deploying Firebase Security Rules & Indexes

```powershell
firebase.cmd deploy --only firestore:rules,firestore:indexes,storage
```

> **Note on Firebase Storage**: Some newer Firebase projects require enabling the **Blaze** pay-as-you-go plan before Storage can be activated (free tier usage quotas still apply). Do not enable billing unless you choose to.

---

## 4. Importing the 12 Expanded Lessons

1. Log in with your Admin account.
2. Open **Admin Dashboard → Import Missing Expanded Seed Content**.
3. The importer is **idempotent**: it only inserts missing documents and never overwrites manually edited lessons, species, quiz questions, or challenges.

---

## 5. Run & Build Commands

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d edge --no-tree-shake-icons
flutter build web --no-tree-shake-icons
flutter build apk --debug --no-tree-shake-icons
```

See [VIVA_GUIDE.md](VIVA_GUIDE.md) for a plain-English explanation of the code, points transactions, Provider state flow, and sample lecturer questions.
