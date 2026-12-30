# VEDX Identity — OTP & Challenge Token Module (`otp`)

> **Source Module:** [`vedx-backend/src/modules/core/identity/otp/`](file:///d:/Projects/VEDX/vedx-backend/src/modules/core/identity/otp/) (compiled to `vedx-backend/dist/modules/core/identity/otp/`)
> **Mount Prefix:** `/api/otp` (via [src/modules/index.ts](file:///d:/Projects/VEDX/vedx-backend/src/modules/index.ts))
> **Database Schema:** [`vedx-backend/src/db/schema/otp.schema.ts`](file:///d:/Projects/VEDX/vedx-backend/src/db/schema/otp.schema.ts)

---

## 1. Overview & Security Architecture

The **OTP (`otp`)** module provides phone-based One-Time Password generation, resend throttling, verification, PostgreSQL audit logging, and short-lived **single-use Challenge Token** issuance for high-risk identity flows.

Instead of trusting client-supplied phone numbers or flags on downstream endpoints (registration, login, password reset, email/phone/Aadhaar changes), `/api/otp/verify` issues a cryptographically random `challengeToken`. Downstream services (`AuthService`, `UserService`) then inspect or atomically consume that `challengeToken` to recover the server-verified `phone` and `purpose`.

### Core Security Guarantees
- **Hashed Secret Storage:** Neither raw 6-digit OTP codes nor raw `challengeToken` values are persisted in plaintext in Redis or PostgreSQL; both are stored as **SHA-256** hex digests (`otpHash`, `tokenHash`).
- **Purpose Isolation:** Redis OTP and cooldown keys are scoped by `${purpose}:${phone}`. An OTP requested for `LOGIN` cannot verify a `REGISTER` or `FORGOT_PASSWORD` flow.
- **Brute-Force Protection (Dual Layer):**
  1. **Per-OTP Attempt Cap:** Maximum `3` failed verification attempts (`MAX_VERIFICATION_ATTEMPTS = 3`); reaching `3` immediately invalidates the OTP key in Redis.
  2. **Endpoint Rate Limiter:** `otpVerificationLimiter` enforces `10` requests per `15 minutes` per user/IP via Redis (skipped when `NODE_ENV=development`).
- **Resend Cooldown:** `60` seconds (`RESEND_COOLDOWN_SECONDS = 60`) between OTP dispatches for the same `(purpose, phone)` pair.
- **Single-Use Challenge Token:** `256`-bit random hex string (`crypto.randomBytes(32).toString('hex')`), valid for `15 minutes` (`900s`), deleted atomically upon consumption (`verifyAndConsumeChallengeToken`).

---

## 2. Module File Structure

```text
vedx-backend/src/modules/core/identity/otp/
├── index.ts            # Barrel exports
├── otp.constants.ts    # TTLs, cooldown, attempt limits, cache namespaces
├── otp.enums.ts        # OtpPurpose & OtpStatus enums
├── otp.types.ts        # Drizzle row types, OtpState, ChallengeTokenPayload, CanResendCheck
├── otp.schema.ts       # Zod body schemas (sendOtpSchema, verifyOtpSchema, resendOtpSchema)
├── otp.dto.ts          # Request/Response DTO interfaces
├── otp.mapper.ts       # OtpMapper (toOtpActionResponseDto, toVerifyOtpResponseDto)
├── otp.cache.ts        # Redis OTP, cooldown & challenge-token operations via CacheService
├── otp.repository.ts   # Drizzle queries on otp_logs table
├── otp.service.ts      # Core OTP lifecycle, SMS stub & challenge token verification
├── otp.controller.ts   # Express handlers (sendOTP, resendOTP, verifyOTP)
└── otp.routes.ts       # Router (/send, /resend, /verify) with rate limiter & Zod validation
```

---

## 3. Constants, Configuration & Enums

### 3.1 `OTP_CONSTANTS` (`otp.constants.ts`)

| Constant | Value | Description |
| :--- | :--- | :--- |
| `CACHE_NAMESPACE` | `'otp'` | Redis namespace for active OTP state (`vedx:otp:{purpose}:{phone}`) |
| `COOLDOWN_CACHE_NAMESPACE` | `'otp_cooldown'` | Redis namespace for resend cooldown (`vedx:otp_cooldown:{purpose}:{phone}`) |
| `CHALLENGE_CACHE_NAMESPACE` | `'otp_challenge'` | Redis namespace for challenge tokens (`vedx:otp_challenge:{tokenHash}`) |
| `DEFAULT_TTL_SECONDS` | `300` (5 min) | OTP expiration window |
| `RESEND_COOLDOWN_SECONDS` | `60` (1 min) | Minimum wait between OTP sends for same `(purpose, phone)` |
| `MAX_VERIFICATION_ATTEMPTS` | `3` | Maximum wrong attempts before OTP is deleted |
| `OTP_LENGTH` | `6` | 6-digit numeric OTP (`100000`–`999998` via `crypto.randomInt(100000, 999999)`) |
| `CHALLENGE_TOKEN_TTL_SECONDS` | `900` (15 min) | Lifetime of issued `challengeToken` |

> **Non-Production Override:** When `config.nodeEnv !== 'production'` and `config.testOtp` is configured, `OtpService.generateOtpCode()` returns `config.testOtp` instead of a random 6-digit code.

### 3.2 `OtpPurpose` (`otp.enums.ts`)

| Enum Value | Intended Flow |
| :--- | :--- |
| `REGISTER` | New user registration phone verification |
| `LOGIN` | Passwordless/account-discovery login verification |
| `FORGOT_PASSWORD` | Unauthenticated password reset verification |
| `CHANGE_PHONE` | Updating authenticated user's phone number (OTP sent to `newPhone`) |
| `CHANGE_EMAIL` | Updating authenticated user's email (OTP sent to current `user.phone`) |
| `CHANGE_AADHAAR` | Updating authenticated user's Aadhaar (OTP sent to current `user.phone`) |
| `CONTACT_VERIFICATION` | General contact verification purpose |

### 3.3 `OtpStatus` (`otp.enums.ts`)

`PENDING` · `VERIFIED` · `EXPIRED` · `FAILED` · `CONSUMED`

---

## 4. Data & Cache Architecture

### 4.1 PostgreSQL Audit Table: `otp_logs` ([otp.schema.ts](file:///d:/Projects/VEDX/vedx-backend/src/db/schema/otp.schema.ts))

| Column | Type | Constraints / Default | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `uuid` | PK, `defaultRandom()` | Log record identifier |
| `phone` | `varchar(20)` | `NOT NULL` | 10-digit Indian mobile number |
| `purpose` | `otp_purpose` (pgEnum) | `NOT NULL` | Matches `OtpPurpose` |
| `status` | `otp_status` (pgEnum) | `NOT NULL`, default `'PENDING'` | Updated to `'VERIFIED'` on success |
| `attempts` | `smallint` | `NOT NULL`, default `0`, `>= 0` | Updated on successful verify (`state.attempts + 1`) |
| `ip_address` | `varchar(45)` | Nullable | Schema field for client IP |
| `user_agent` | `text` | Nullable | Schema field for User-Agent |
| `verified_at` | `timestamptz` | Nullable | Timestamp when OTP succeeded |
| `expires_at` | `timestamptz` | `NOT NULL` | `now + 300s` |
| `created_at` | `timestamptz` | `NOT NULL`, `defaultNow()` | Dispatch timestamp |

**Index:** `idx_otp_logs_phone_purpose_created` on `(phone, purpose, created_at)`.

### 4.2 Redis Key Layout (`otp.cache.ts` + `CacheService` prefix `vedx`)

| Key Pattern | Value (JSON / String) | TTL | Written / Updated / Deleted |
| :--- | :--- | :--- | :--- |
| `vedx:otp:{purpose}:{phone}` | `{ phone, purpose, otpHash, attempts, createdAt, expiresAt }` | `300s` (preserved via `ttl()` on failed attempt increment) | Set on `sendOTP`, updated on bad attempt, deleted on verify or 3rd failure |
| `vedx:otp_cooldown:{purpose}:{phone}` | `'1'` | `60s` | Set atomically in Redis pipeline alongside `vedx:otp:*` |
| `vedx:otp_challenge:{sha256(challengeToken)}` | `{ phone, purpose, issuedAt, expiresAt }` | `900s` | Set on `verifyOTP`, read by `peekChallengeToken`, deleted by `verifyAndConsumeChallengeToken` |

---

## 5. REST API Reference (`/api/otp`)

All routes under `/api/otp` are **public (unauthenticated)** and pass through:
1. `otpVerificationLimiter` (`10` req / `15 min` in non-development environments)
2. `validateBody(...)` (Zod validation; returns `400` on invalid input)
3. `OtpController` (`asyncHandlerUtil` -> `successResponse`)

### Standard Response Envelopes

**Success (`response.util.ts`):**
```json
{
  "success": true,
  "message": "<string>",
  "data": { ... },
  "statusCode": 200
}
```

**Error (`error.middleware.ts`):**
```json
{
  "success": false,
  "message": "<string>",
  "code": 400,
  "requestId": "<string>"
}
```

### Shared Validation Rules (`otp.schema.ts`)
- `phone`: Must match `/^[6-9]\d{9}$/` (`"Phone number must be a valid 10-digit Indian number"`).
- `purpose`: Must be one of `OtpPurpose` (`REGISTER`, `LOGIN`, `FORGOT_PASSWORD`, `CHANGE_PHONE`, `CHANGE_EMAIL`, `CHANGE_AADHAAR`, `CONTACT_VERIFICATION`).
- `otp`: Must match `/^\d{6}$/` (`"OTP must be a 6-digit number"`).

---

### 5.1 `POST /api/otp/send`

Generates a new 6-digit OTP (or `config.testOtp` outside production), caches the SHA-256 hash + 60s cooldown in Redis, inserts a `PENDING` audit row in `otp_logs`, and triggers SMS dispatch.

**Request Body:**
```json
{
  "phone": "9876543210",
  "purpose": "REGISTER"
}
```

**Success Response (`200 OK`):**
```json
{
  "success": true,
  "message": "OTP sent successfully",
  "data": {
    "message": "OTP sent successfully",
    "phone": "9876543210",
    "purpose": "REGISTER",
    "resendDurationSeconds": 60,
    "retryAfter": null,
    "expiresInSeconds": 300,
    "timestamp": "2026-12-15T15:09:48.000Z"
  },
  "statusCode": 200
}
```

**Error Responses:**
| HTTP Status | Condition | Example `message` |
| :--- | :--- | :--- |
| `400 Bad Request` | Invalid `phone` or `purpose` (Zod) | `"Phone number must be a valid 10-digit Indian number"` |
| `429 Too Many Requests` | Active 60s cooldown for `(purpose, phone)` | `"Please wait 42 seconds before requesting a new OTP"` |
| `429 Too Many Requests` | `otpVerificationLimiter` exceeded | Standard `express-rate-limit` message |

---

### 5.2 `POST /api/otp/resend`

Re-issues an OTP **only if** a pending OTP state already exists in Redis for `(purpose, phone)` and the 60-second cooldown has elapsed. Internally delegates to `OtpService.sendOTP({ phone, purpose })`.

**Request Body:**
```json
{
  "phone": "9876543210",
  "purpose": "REGISTER"
}
```

**Success Response (`200 OK`):**
```json
{
  "success": true,
  "message": "OTP resent successfully",
  "data": {
    "message": "OTP sent successfully",
    "phone": "9876543210",
    "purpose": "REGISTER",
    "resendDurationSeconds": 60,
    "retryAfter": null,
    "expiresInSeconds": 300,
    "timestamp": "2026-12-15T15:11:00.000Z"
  },
  "statusCode": 200
}
```

**Error Responses:**
| HTTP Status | Condition | Example `message` |
| :--- | :--- | :--- |
| `400 Bad Request` | No active/pending OTP state in Redis (expired or never sent) | `"No pending OTP request found. Please initiate a new OTP request."` |
| `400 Bad Request` | Invalid `phone` or `purpose` (Zod) | `"Invalid OTP purpose"` |
| `429 Too Many Requests` | Cooldown still active or rate limiter exceeded | `"Please wait <N> seconds before requesting a new OTP"` |

---

### 5.3 `POST /api/otp/verify`

Verifies the 6-digit OTP against the SHA-256 hash stored in Redis. On success, deletes the OTP state from Redis, marks the latest matching `otp_logs` row as `VERIFIED`, and issues a 15-minute single-use `challengeToken`.

**Request Body:**
```json
{
  "phone": "9876543210",
  "purpose": "REGISTER",
  "otp": "123456"
}
```

**Success Response (`200 OK`):**
```json
{
  "success": true,
  "message": "OTP verified successfully",
  "data": {
    "verified": true,
    "phone": "9876543210",
    "purpose": "REGISTER",
    "challengeToken": "a3f9c2...64-hex-chars...",
    "timestamp": "2026-12-15T15:10:12.000Z"
  },
  "statusCode": 200
}
```

**Error Responses:**
| HTTP Status | Condition | Example `message` |
| :--- | :--- | :--- |
| `400 Bad Request` | OTP not found / TTL expired in Redis | `"OTP expired or invalid. Please request a new OTP."` |
| `400 Bad Request` | Incorrect OTP with attempts remaining (`1` or `2` left) | `"Invalid OTP. You have 2 attempt(s) remaining."` |
| `429 Too Many Requests` | `3rd` failed attempt (deletes Redis OTP state) or already `>= 3` | `"Invalid OTP. Maximum attempts exceeded."` / `"Maximum OTP verification attempts exceeded. Please request a new OTP."` |

---

## 6. Internal Service API (`OtpService`)

Exported via `vedx-backend/src/modules/core/identity/otp/index.ts` for other backend modules:

| Method | Signature | Behavior |
| :--- | :--- | :--- |
| `canResend` | `(phone: string, purpose: string) => Promise<CanResendCheck>` | Returns `{ canResend, retryAfter }` from Redis cooldown TTL |
| `sendOTP` | `(input: SendOtpRequestDto) => Promise<OtpActionResponseDto>` | Enforces cooldown, stores hashed OTP + cooldown in Redis, logs to `otp_logs`, calls `sendSms` |
| `resendOTP` | `(input: ResendOtpRequestDto) => Promise<OtpActionResponseDto>` | Requires existing Redis OTP state, then calls `sendOTP` |
| `verifyOTP` | `(input: VerifyOtpRequestDto) => Promise<VerifyOtpResponseDto>` | Enforces attempt limit, verifies SHA-256 hash, updates `otp_logs`, mints `challengeToken` |
| `peekChallengeToken` | `(challengeToken: string, purpose?: string) => Promise<ChallengeTokenPayload>` | Validates token hash & `purpose` **without consuming** it (`401` on invalid/expired/mismatch) |
| `verifyAndConsumeChallengeToken` | `(challengeToken: string, phone?: string, purpose?: string) => Promise<ChallengeTokenPayload>` | Calls `peekChallengeToken`, optionally asserts `payload.phone === phone`, then **atomically deletes** token from Redis |

---

## 7. End-to-End Lifecycle & Downstream Consumers

### 7.1 OTP + Challenge Token Flow

```mermaid
sequenceDiagram
    autonumber
    actor Client as Client (Flutter / API)
    participant OTP as /api/otp (OtpController/Service)
    participant Redis as Redis (OtpCache)
    participant DB as PostgreSQL (otp_logs)
    participant Target as Downstream API (/api/auth/* or /api/users/*)

    Client->>OTP: POST /api/otp/send { phone, purpose }
    OTP->>Redis: Check vedx:otp_cooldown:{purpose}:{phone}
    alt Cooldown active
        OTP-->>Client: 429 Too Many Requests ("Please wait N seconds...")
    else Allowed
        OTP->>Redis: Pipeline SET vedx:otp:{purpose}:{phone} (300s) + cooldown (60s)
        OTP->>DB: INSERT otp_logs (status=PENDING)
        OTP->>OTP: sendSms(phone, otpCode, purpose)
        OTP-->>Client: 200 OK { resendDurationSeconds: 60, expiresInSeconds: 300 }
    end

    Client->>OTP: POST /api/otp/verify { phone, purpose, otp }
    OTP->>Redis: GET vedx:otp:{purpose}:{phone}
    alt Hash mismatch
        OTP->>Redis: Increment attempts (delete key if attempts >= 3)
        OTP-->>Client: 400 Bad Request / 429 Too Many Requests
    else Hash matches
        OTP->>Redis: DEL vedx:otp:{purpose}:{phone}
        OTP->>DB: UPDATE otp_logs SET status=VERIFIED, verifiedAt=now, attempts=N
        OTP->>Redis: SET vedx:otp_challenge:{sha256(token)} (900s)
        OTP-->>Client: 200 OK { verified: true, challengeToken }
    end

    Client->>Target: Submit action with { challengeToken, ... }
    Target->>OTP: peekChallengeToken() or verifyAndConsumeChallengeToken()
    OTP->>Redis: GET (and DEL on consume) vedx:otp_challenge:{tokenHash}
    OTP-->>Target: { phone, purpose, issuedAt, expiresAt }
    Target-->>Client: Action completed
```

### 7.2 Downstream Consumer Matrix

| `OtpPurpose` | Downstream Consumer Endpoint | Service Method & Token Handling | Frontend Integration |
| :--- | :--- | :--- | :--- |
| `REGISTER` | `POST /api/auth/register/complete` | `AuthService.completeRegistration` -> `verifyAndConsumeChallengeToken(token, undefined, REGISTER)` (derives verified phone from token) | `RegisterController` -> `AuthRepository.completeRegistration` |
| `LOGIN` | 1. `POST /api/auth/login/accounts`<br/>2. `POST /api/auth/login/password` | 1. `AuthService.getLoginAccounts` -> `peekChallengeToken(token, LOGIN)` (non-consuming account lookup)<br/>2. `AuthService.loginWithPassword` -> optional `verifyAndConsumeChallengeToken(token, user.phone, LOGIN)` | `LoginController` -> `AuthRepository` |
| `FORGOT_PASSWORD` | `POST /api/auth/password/reset` | `AuthService.resetPassword` -> `verifyAndConsumeChallengeToken(token, undefined, FORGOT_PASSWORD)` (also revokes all user sessions) | `ForgotPasswordController` -> `AuthRepository.resetPassword` |
| `CHANGE_EMAIL` | `POST /api/users/:id/email/change` | `UserService.changeEmail` -> `verifyAndConsumeChallengeToken(token, user.phone, CHANGE_EMAIL)` (requires auth) | `SettingsController` -> `UserRepository.changeEmail` |
| `CHANGE_PHONE` | `POST /api/users/:id/phone/change` | `UserService.changePhone` -> `verifyAndConsumeChallengeToken(token, newPhone, CHANGE_PHONE)` (requires auth; note: verifies **newPhone**) | `SettingsController` -> `UserRepository.changePhone` |
| `CHANGE_AADHAAR` | `POST /api/users/:id/aadhaar/change` | `UserService.changeAadhaar` -> `verifyAndConsumeChallengeToken(token, user.phone, CHANGE_AADHAAR)` (requires auth) | `SettingsController` -> `UserRepository.changeAadhaar` |
| `CONTACT_VERIFICATION` | — | Available in `OtpPurpose` enum; no dedicated downstream consumer wired yet | `OtpPurpose.contactVerification` fallback in Flutter |

---

## 8. Implementation Notes & Current Gaps

1. **SMS Gateway Stub:** `OtpService.sendSms()` currently logs the OTP via Pino (`logger.info`) with a `// Provider SMS integration point` comment; no external SMS provider SDK is wired yet.
2. **Audit Fields:** `otp_logs` defines `ipAddress` and `userAgent` columns, and `OtpStatus` defines `EXPIRED`, `FAILED`, and `CONSUMED`, though `OtpService` currently logs `phone`, `purpose`, `status: PENDING`, `attempts`, and `expiresAt` on send and updates `status: VERIFIED` on verify.
3. **Resend State Requirement:** `POST /api/otp/resend` checks `OtpCache.get(phone, purpose)` first—if the 5-minute OTP key already expired or was deleted after 3 failed attempts, clients must call `POST /api/otp/send` instead.
4. **Frontend Public Route Exclusion:** In `vedx_frontend/lib/core/api/interceptors/auth_interceptor.dart`, `ApiEndpoints.otp.{send, verify, resend}` are configured in the auth-exempt list so unauthenticated flows (`REGISTER`, `LOGIN`, `FORGOT_PASSWORD`) do not trigger token-refresh loops.
