# VEDX — File & Storage System Architecture

> **Scope:** Complete end-to-end architecture of the VEDX File & Storage subsystem across `vedx-backend` (Node.js/TypeScript/Drizzle/BullMQ/S3) and `vedx_frontend` (Flutter/GetX/Dio/Hive).
> **Covers:** Database schema, S3-compatible multi-provider storage, `FILE_PURPOSE_POLICIES`, quota accounting, upload (single, multipart, bulk), download (presigned, public CDN, resumable range streaming), file updates/replacement & linking, sharing, deletion, and automated background workers.

---

## 1. Architectural Overview & Core Principles

VEDX implements a **direct-to-object-storage, policy-driven, quota-enforced file management architecture**. Binary payloads never pass through the Express API server during upload or download; instead, the backend acts as the **control plane** (policy enforcement, ownership resolution, quota reservation/commit, metadata indexing, signed URL minting, and async post-processing), while S3-compatible object storage acts as the **data plane**.

### Key Design Principles

1. **Direct Client ↔ Object Storage Data Plane:** Clients upload and download binaries directly against S3-compatible storage (Cloudflare R2, AWS S3, or GCP Cloud Storage via S3 interoperability) using short-lived presigned URLs.
2. **Backend-Derived Ownership (Zero Trust):** Clients never supply `ownerScope` or `ownerId`. Ownership (`USER` or `ORGANIZATION`) is derived strictly on the backend from `FILE_PURPOSE_POLICIES[purpose]` and the authenticated `AuthContext`.
3. **Immutable Storage Keys:** Objects are stored under server-generated immutable keys:
   `uploads/{ownerScope}/{ownerId}/{uuid}-{sanitizedOriginalName}`.
   Files are **never overwritten in place**; updating a file means uploading a new file, updating the entity reference or `file_links`, and letting explicit deletion or the 24-hour unlinked-draft reaper clean up the old object.
4. **Two-Phase Atomic Quota Accounting:** Storage bytes are atomically reserved (`reserved_bytes`) at upload initiation and committed (`used_bytes`) upon finalization, with automatic rollback on abort, validation failure, or session expiry.
5. **Defense-in-Depth Security:**
   - Pre-upload validation on extension, size, and declared MIME type.
   - Post-upload `HeadObject` verification of actual object bytes in S3.
   - Async BullMQ magic-byte header sniffing (`sniffExtensionFromBuffer`) to catch spoofed extensions/MIME types.
   - Sharp pixel-flood protection (`limitInputPixels: 40_000_000`) and SVG XXE/XSS sanitization (`sanitizeSvgContent`).

### High-Level Component Topology

```mermaid
flowchart TB
    subgraph Client["vedx_frontend (Flutter)"]
        UI["AppFilePicker / UserDetailsController / DownloadsPage"]
        US["UploadService (Concurrency=2, Single & 10MB Multipart)"]
        DS["DownloadService (Resumable .part + Range 206 + Hive)"]
        Repo["FileApiRepository (via ApiClient + AuthInterceptor)"]
        Transfer["StorageTransferService (_directDio, no Auth/Cache)"]
    end

    subgraph API["vedx-backend Control Plane (Express 5)"]
        Routes["file.routes.ts (RateLimit -> Auth -> RBAC -> Zod)"]
        Ctrl["FileController"]
        Svc["FileUploadService / FileAccessService / FileService / FileLinkService / FileShareService / FileQuotaService"]
        Policy["file.policy.ts (FILE_PURPOSE_POLICIES)"]
        Cache["FileCache (Redis namespace 'file', TTL 3600s)"]
    end

    subgraph Workers["BullMQ Async & Cron Workers (Redis)"]
        ProcW["file-processor.worker.ts (Concurrency=10: Magic Bytes, Sharp WebP, SVG Sanitize)"]
        DelW["file-delete.worker.ts (Concurrency=5: S3 DeleteObject)"]
        CronW["cron.worker.ts -> runFileCleanupJob() (Hourly 0 * * * *)"]
    end

    subgraph Data["Persistence & Object Storage"]
        PG[(PostgreSQL: 6 file_* tables)]
        S3[(S3 / R2 / GCP Bucket)]
    end

    UI --> US
    UI --> DS
    US --> Repo
    US --> Transfer
    DS --> Repo
    DS --> Transfer

    Repo -- "REST /api/files/*" --> Routes
    Routes --> Ctrl --> Svc
    Svc --> Policy
    Svc <--> Cache
    Svc <--> PG
    Svc -- "Enqueue jobs" --> Workers
    Svc -- "Presign / Head / Multipart" --> S3

    Transfer -- "Presigned PUT / GET (Binary Stream)" --> S3
    ProcW <--> PG
    ProcW <--> S3
    ProcW --> Cache
    DelW --> S3
    CronW <--> PG
    CronW --> S3
    CronW -- "Enqueue file-delete" --> DelW
```

---

## 2. Database Schema & Lifecycle State Machines

All file metadata lives in PostgreSQL via Drizzle ORM in [file.schema.ts](file:///d:/Projects/VEDX/vedx-backend/src/db/schema/file.schema.ts).

### 2.1 Entity-Relationship Diagram

```mermaid
erDiagram
    files ||--o{ file_assets : "has physical variants"
    files ||--o{ file_links : "attached to domain resources"
    files ||--o{ file_shares : "shared with named users"
    files ||--o{ file_upload_sessions : "tracked by upload session"

    files {
        uuid id PK
        varchar original_name
        varchar purpose "FilePurpose enum"
        varchar owner_scope "USER | ORGANIZATION"
        uuid owner_user_id FK "exclusive with org_id"
        uuid owner_organization_id FK "exclusive with user_id"
        uuid created_by FK
        varchar status "PENDING_UPLOAD | PROCESSING | READY | FAILED | PENDING_DELETION | DELETED"
        varchar visibility "PUBLIC | PRIVATE | RESTRICTED"
        varchar extension
        varchar mime_type
        bigint total_accounted_size_bytes
        varchar checksum_sha256
        timestamp expires_at "retention deadline"
        jsonb metadata
        timestamp deleted_at
        uuid deleted_by FK
    }

    file_assets {
        uuid id PK
        uuid file_id FK
        varchar asset_type "ORIGINAL | THUMBNAIL | VARIANT"
        varchar variant_name "original | thumb_150 | thumb_300 | thumb_800 | banner_1200"
        varchar storage_key UK
        varchar bucket
        varchar provider "R2 | S3 | GCP"
        varchar mime_type
        bigint size_bytes
        varchar checksum_sha256
        int width
        int height
        varchar status
    }

    file_upload_sessions {
        uuid id PK
        uuid file_id FK
        varchar upload_type "SINGLE | MULTIPART"
        varchar s3_upload_id
        varchar storage_key
        bigint reserved_bytes
        varchar owner_scope
        uuid owner_user_id FK
        uuid owner_organization_id FK
        varchar status "ACTIVE | FINALIZING | COMPLETED | EXPIRED | ABORTED"
        timestamp expires_at "created + 15 min"
        timestamp completed_at
        uuid created_by FK
    }

    file_storage_quotas {
        uuid id PK
        varchar owner_scope "USER | ORGANIZATION"
        uuid owner_id "unique with owner_scope"
        bigint max_bytes "default 5GB User / 50GB Org"
        bigint reserved_bytes
        bigint used_bytes
    }

    file_links {
        uuid id PK
        uuid file_id FK
        varchar resource_type
        uuid resource_id
        varchar purpose "default ATTACHMENT"
        int sort_order
        uuid created_by FK
    }

    file_shares {
        uuid id PK
        uuid file_id FK
        uuid shared_by_user_id FK
        uuid shared_with_user_id FK "!= shared_by_user_id"
        varchar permission_level "VIEW | DOWNLOAD"
        timestamp expires_at
        timestamp revoked_at
    }
```

### 2.2 Schema Constraints & Indexes
- **Owner Scope Exclusivity (`chk_file_owner_scope_exclusivity`):** Ensures `USER` files only set `owner_user_id` and `ORGANIZATION` files only set `owner_organization_id`.
- **Non-Negative Quotas (`chk_quotas_non_negative`):** Guarantees `reserved_bytes >= 0` and `used_bytes >= 0`.
- **Unique Variant Per File (`idx_file_assets_file_variant`):** Enforces `(file_id, variant_name)` uniqueness.
- **Unique Resource Link (`idx_file_links_unique_assoc`):** Prevents duplicate `(file_id, resource_type, resource_id, purpose)` rows.
- **No Self-Share (`chk_file_shares_no_self_share`) & Active Share Uniqueness (`idx_file_shares_unique_active`):** Prevents sharing with oneself and duplicate active shares per `(file_id, shared_with_user_id)` where `revoked_at IS NULL`.

### 2.3 File & Upload Session Lifecycle States

```mermaid
stateDiagram-v2
    [*] --> PENDING_UPLOAD : initiateUpload() (Quota Reserved, Session ACTIVE)
    PENDING_UPLOAD --> PROCESSING : finalizeUpload() (S3 HeadObject OK, Quota Committed)
    PENDING_UPLOAD --> FAILED : Size == 0 / > maxSizeBytes / Quota Commit Failed
    PENDING_UPLOAD --> HardDeleted : abortSession() or Hourly Expired Session Reaper

    PROCESSING --> READY : file-processor Worker (Magic Bytes OK, Variants Built)
    PROCESSING --> FAILED : Magic-Byte Spoof Detected or Worker Error

    READY --> PENDING_DELETION : DELETE /files/:id, Unlinked Draft Reaper (>24h), or Retention Reaper
    PENDING_DELETION --> S3Deleted : file-delete BullMQ Worker removes all asset keys
```

---

## 3. Storage Infrastructure & Multi-Provider Layer

Located in [vedx-backend/src/infrastructure/storage/](file:///d:/Projects/VEDX/vedx-backend/src/infrastructure/storage/) and initialized eagerly at server startup by [storage.bootstrap.ts](file:///d:/Projects/VEDX/vedx-backend/src/bootstrap/storage.bootstrap.ts).

### Layering
1. **`storage-provider.factory.ts`:** Reads `config.storageProvider` (`r2`, `s3`, `gcp`) and caches a singleton `IStorageAdapter` (`S3CompatibleAdapter`).
2. **`s3-compatible.adapter.ts`:** Wraps `@aws-sdk/client-s3` and `@aws-sdk/s3-request-presigner`:
   - **GCP:** Sets `endpoint = 'https://storage.googleapis.com'`, `forcePathStyle = true`, `region = 'auto'`.
   - **Cloudflare R2:** Sets `region = 'auto'`, `forcePathStyle = false`.
   - **AWS S3:** Uses configured `storageRegion` (default `'us-east-1'`) and `storageForcePathStyle`.
   - **Public URL Resolution (`getPublicUrl`):**
     1. If `config.storagePublicUrl` is set (CDN/custom domain), returns `{storagePublicUrl}/{bucket}/{key}` (with optional `?w=&h=&fit=` params).
     2. Otherwise falls back by provider: R2 generates a presigned GET URL; GCP uses `{endpoint}/{bucket}/{key}`; AWS S3 uses `https://{bucket}.s3.{region}.amazonaws.com/{key}`.
3. **`storage.operations.ts` & `storage.service.ts`:** Injects `config.storageBucket` and `config.storageSignedUrlExpirySeconds`, wraps operations in structured error logging, and enforces **protected prefix safety**:
   - `STORAGE_PROTECTED_PREFIXES.SYSTEM_SEED` (`'system/seed/'`): `deleteFile(key)` skips physical S3 deletion for seeded assets while returning `true`.
4. **Health Check:** [storage.indicator.ts](file:///d:/Projects/VEDX/vedx-backend/src/shared/health/indicators/storage.indicator.ts) verifies storage provider readiness on `/health/ready`.

---

## 4. File Policy Engine, Limits & Security

### 4.1 `FILE_PURPOSE_POLICIES` Matrix

Every upload requires a `purpose` from `FilePurpose`. Policies are defined on the backend in [file.policy.ts](file:///d:/Projects/VEDX/vedx-backend/src/modules/core/platform/file/file.policy.ts) and mirrored on the frontend for pre-pick UX validation in [file_purpose_config.dart](file:///d:/Projects/VEDX/vedx_frontend/lib/core/files/domain/policies/file_purpose_config.dart).

| `FilePurpose` | Owner Scope | Required Permission | Max Size | Visibility | Allowed Extensions | Sharp Variants (WebP) | Retention |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `USER_AVATAR` | `USER` | `USER_UPDATE` | 2 MB | `PUBLIC` | `jpg, jpeg, png, webp` | `thumb_150` (cover), `thumb_300` (cover) | Permanent |
| `USER_DOCUMENT` | `USER` | `USER_UPDATE` | 25 MB | `PRIVATE` | `pdf, jpg, jpeg, png, doc, docx` | None | Permanent |
| `ORGANIZATION_LOGO` | `ORGANIZATION` | `ORGANIZATION_UPDATE` | 5 MB | `PUBLIC` | `jpg, jpeg, png, webp, svg` | `thumb_150` (inside), `thumb_300` (inside) | Permanent |
| `ORGANIZATION_COVER` | `ORGANIZATION` | `ORGANIZATION_UPDATE` | 10 MB | `PUBLIC` | `jpg, jpeg, png, webp` | `banner_1200` (1200x400 cover) | Permanent |
| `CAMPUS_LOGO` | `ORGANIZATION` | `CAMPUS_UPDATE` | 5 MB | `PUBLIC` | `jpg, jpeg, png, webp, svg` | `thumb_150` (inside), `thumb_300` (inside) | Permanent |
| `CAMPUS_COVER` | `ORGANIZATION` | `CAMPUS_UPDATE` | 10 MB | `PUBLIC` | `jpg, jpeg, png, webp` | `banner_1200` (1200x400 cover) | Permanent |
| `ACADEMIC_LECTURE_MEDIA` | `ORGANIZATION` | `ACADEMIC_PERIOD_UPDATE` | 500 MB | `RESTRICTED` | `mp4, mov, webm, pdf` | None | Permanent |
| `ACADEMIC_STUDY_MATERIAL` | `ORGANIZATION` | `ACADEMIC_PERIOD_UPDATE` | 100 MB | `RESTRICTED` | `pdf, doc, docx, ppt, pptx, xls, xlsx, txt` | None | Permanent |
| `ACADEMIC_ASSIGNMENT_BRIEF` | `ORGANIZATION` | `ACADEMIC_PERIOD_UPDATE` | 50 MB | `RESTRICTED` | `pdf, doc, docx, jpg, jpeg, png, webp, zip` | `thumb_300` (inside) | 3 years (auto-delete) |
| `COMMUNICATION_ANNOUNCEMENT` | `ORGANIZATION` | `ORGANIZATION_UPDATE` | 25 MB | `RESTRICTED` | `pdf, doc, docx, jpg, jpeg, png, webp` | `thumb_300` (inside) | 1 year (auto-delete) |
| `COMMERCE_PRODUCT_IMAGE` | `ORGANIZATION` | `ORGANIZATION_UPDATE` | 5 MB | `PUBLIC` | `jpg, jpeg, png, webp` | `thumb_300` (inside), `thumb_800` (inside) | Permanent |
| `TEMP_IMPORT_EXPORT` | `USER` | `FILE_CREATE` | 50 MB | `PRIVATE` | `xls, xlsx, txt` | None | 7 days (auto-delete) |
| `GENERAL_ATTACHMENT` | `USER` | `FILE_CREATE` | 20 MB *(FE: 25 MB)* | `PRIVATE` | `pdf, doc, docx, jpg, jpeg, png, webp, zip` | None | 1 year (auto-delete) |

> **Implementation Note:** Backend `file.policy.ts` enforces `20 MB` for `GENERAL_ATTACHMENT`, whereas frontend `file_purpose_config.dart` currently lists `25 MB`. Backend policy is authoritative at both initiation and finalization. Also note that `fileUploadLimiter` / `initiateUpload` checks `Permission.FILE_CREATE` at the route level, while `policy.requiredPermission` records the domain permission associated with the purpose.

### 4.2 Abuse Limits, Rate Limiters & RBAC Permissions

- **Abuse Caps (`FILE_ABUSE_LIMITS` in `file.constants.ts`):**
  - `MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER`: `5`
  - `MAX_SHARE_RECIPIENTS_PER_REQUEST`: `20`
  - `MAX_ACTIVE_SHARES_PER_FILE`: `100`
  - `MAX_LINKS_PER_RESOURCE`: `30`
  - `MIN_FILE_SIZE_BYTES`: `1`
  - `SHARP_MAX_INPUT_PIXELS`: `40_000_000` (decompression-bomb guard)
  - `SHARP_WORKER_TIMEOUT_MS`: `30_000`
- **Redis Rate Limiters (`rate-limiter.middleware.ts`, bypassed when `NODE_ENV=development`):**
  - `fileUploadLimiter`: `30` requests per `15 min` (keyed by `user:{userId}:file-upload` or IP)
  - `fileDownloadLimiter`: `120` requests per `1 min` (keyed by `user:{userId}:file-download` or IP)
  - `fileShareLimiter`: `20` requests per `1 min` (keyed by `user:{userId}:file-share` or IP)
- **RBAC Permission Indices (`permission.constants.ts`):**
  `FILE_CREATE (44)`, `FILE_READ (45)`, `FILE_UPDATE (46)`, `FILE_DELETE (47)`, `FILE_SHARE (48)`, `FILE_LINK (49)`, `FILE_QUOTA_MANAGE (50)`.

---

## 5. End-to-End Operational Flows

### 5.1 Upload Flow (Single, Multipart & Bulk + Async Processing)

Uploads use a **3-phase synchronous handshake** followed by **Phase 4 asynchronous processing** in BullMQ. Any file `> 50 MB` automatically switches to `MULTIPART` (with `10 MB` chunks on the Flutter client).

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant FE as Flutter (UploadService + StorageTransferService)
    participant API as Backend (FileUploadService + QuotaService)
    participant DB as PostgreSQL
    participant S3 as Object Storage (S3/R2/GCP)
    participant Worker as BullMQ (file-processor.worker)
    participant Redis as Redis Cache

    User->>FE: Pick file(s) via AppFilePicker
    Note over FE: Queue max 2 concurrent uploads<br/>Client pre-check via FilePurposeConfig

    rect rgb(240, 248, 255)
        Note over FE,S3: Phase 1 — Initiate Session & Reserve Quota
        FE->>API: POST /api/files/upload-sessions (or /bulk, max 5)
        API->>API: validateUploadInput() + resolveFileOwnership()
        API->>DB: countActiveByUser() < 5 check
        API->>DB: Atomic reserveQuota(ownerScope, ownerId, sizeBytes)
        API->>DB: Insert files (PENDING_UPLOAD)
        alt sizeBytes <= 50 MB (SINGLE)
            API->>S3: getPresignedUploadUrl(key, mimeType)
            S3-->>API: Presigned PUT URL
        else sizeBytes > 50 MB (MULTIPART)
            API->>S3: CreateMultipartUpload(key, mimeType)
            S3-->>API: s3UploadId
        end
        API->>DB: Insert file_upload_sessions (ACTIVE, TTL 15m)
        API-->>FE: { sessionId, fileId, uploadType, uploadUrl, headers }
    end

    rect rgb(245, 255, 245)
        Note over FE,S3: Phase 2 — Direct Binary Transfer (_directDio)
        alt SINGLE
            FE->>S3: PUT uploadUrl (File stream, up to 3 retries w/ backoff)
            S3-->>FE: 200 OK
        else MULTIPART (10 MB chunks)
            loop partNumber = 1..totalParts
                FE->>API: POST /upload-sessions/:sessionId/parts/:partNumber
                API->>S3: getSignedUrl(UploadPartCommand)
                API-->>FE: { url, partNumber }
                FE->>S3: PUT partUrl (10 MB chunk)
                S3-->>FE: 200 OK + ETag header
            end
        end
    end

    rect rgb(255, 250, 240)
        Note over FE,Redis: Phase 3 — Finalize, Verify & Commit Quota
        FE->>API: POST /api/files/upload-sessions/:sessionId/complete { parts? }
        opt MULTIPART
            API->>S3: CompleteMultipartUpload(key, s3UploadId, sorted parts)
        end
        API->>S3: HeadObject(key) -> actualSize, contentType, etag
        API->>API: Enforce actualSize >= 1B and <= policy.maxSizeBytes
        API->>DB: Atomic commitReservation(reservedBytes -> usedBytes)
        API->>DB: Insert file_assets (ORIGINAL) & Session = COMPLETED
        API->>DB: Update files.status = PROCESSING, totalAccountedSizeBytes = actualSize
        API->>Worker: enqueueFileProcess({ fileId, storageKey, ... })
        API->>Redis: FileCache.invalidate(fileId)
        API-->>FE: { fileId, status: PROCESSING, totalAccountedSizeBytes }
    end

    rect rgb(248, 240, 255)
        Note over Worker,Redis: Phase 4 — Async Verification & Derivative Generation
        Worker->>S3: getObjectStream(key) (full if image, 4KB header if video/doc)
        Worker->>Worker: sniffExtensionFromBuffer(header)
        alt Spoofed / Disallowed Extension
            Worker->>DB: files.status = FAILED (EXTENSION_NOT_ALLOWED)
            Worker->>S3: deleteFile(key)
            Worker->>DB: releaseUsedBytes()
        else Valid File
            opt Raster Image & policy.processing.generateThumbnails
                Worker->>Worker: Sharp resize -> WebP variants (40MP pixel guard)
                Worker->>S3: uploadBuffer(variantKey, webpBuffer)
                Worker->>DB: Insert file_assets (THUMBNAIL) + addUsedBytes(derivatives)
            end
            opt SVG Image
                Worker->>Worker: sanitizeSvgContent() (strip XXE/scripts/on*)
                Worker->>S3: Re-upload sanitized SVG if modified
            end
            Worker->>DB: Update files.status = READY, final totalAccountedSizeBytes
        end
        Worker->>Redis: FileCache.invalidate(fileId)
    end
```

#### Upload Cancellation / Abort Flow
- If a user cancels an active upload (`UploadService.removeTask()`), or a transfer fails on the client:
  1. Flutter cancels the `CancelToken` and calls `POST /api/files/upload-sessions/:sessionId/abort`.
  2. `FileUploadService.abortSession()` verifies ownership, calls S3 `AbortMultipartUpload` (for `MULTIPART`) or `deleteFile` (for `SINGLE`), rolls back `reservedBytes` in `file_storage_quotas`, marks the session `ABORTED`, and hard-deletes the `PENDING_UPLOAD` `files` row.

---

### 5.2 Download, Preview & Public Asset Flow

#### A. Multi-Tier Access Authorization (`FileAccessService.canAccess`)
When accessing a file (`GET /:id`, `GET /:id/download`, `GET /:id/preview`):
1. **`PUBLIC` visibility:** Always allowed (even without auth on `/public/:id/:variant?`).
2. **Super Admin (`actor.isAdmin || actor.role === 'SUPER_ADMIN'`):** Always allowed.
3. **Owner Access:**
   - `USER` scope: `file.ownerUserId === actor.userId`.
   - `ORGANIZATION` scope: `file.ownerOrganizationId === actor.organizationId`.
4. **Named-User Share (`file_shares`):** Active (`revokedAt IS NULL`) and non-expired share for `actor.userId`. If `requiredMode === 'DOWNLOAD'`, a `'VIEW'`-only share is denied (`403 Forbidden`).
5. **Resource Link (`file_links`):** If the file is linked to a domain resource and `actor.organizationId === file.ownerOrganizationId`, active tenant members are granted access.

#### B. Private Download, Preview & Frontend Resumable Stream

```mermaid
sequenceDiagram
    autonumber
    participant UI as Flutter UI / DownloadsPage
    participant DS as DownloadService (Hive-backed)
    participant Repo as FileApiRepository
    participant API as FileAccessService
    participant Redis as Redis (FileCache)
    participant DB as PostgreSQL
    participant Transfer as StorageTransferService (_directDio)
    participant S3 as Object Storage

    UI->>DS: startDownload(fileId)
    DS->>Repo: getFileMetadata(fileId) -> GET /api/files/:id
    Repo-->>DS: FileModel (originalName, etc.)
    DS->>DS: Resolve savePath & save PENDING task to Hive (cacheBox)

    loop retryCount <= 3
        DS->>DS: Check {savePath}.part for existingLength bytes
        DS->>Repo: getDownloadUrl(fileId, variant='original') -> GET /api/files/:id/download
        Repo->>API: getDownloadUrl(fileId, 'original', actor)
        API->>Redis: FileCache.get(fileId) (fallback DB + cache set)
        API->>API: canAccess(file, actor, 'DOWNLOAD')
        API->>DB: findByFileAndVariant(fileId, variant) (fallback 'original')
        API->>S3: getPresignedDownloadUrl(key, expiry, Content-Disposition: attachment)
        API-->>Repo: { url, expiresInSeconds: 300, variant }
        Repo-->>DS: signedUrl

        DS->>Transfer: downloadFileStream(signedUrl, '{savePath}.part', existingLength)
        Transfer->>S3: GET signedUrl (Header: Range: bytes={existingLength}- if > 0)
        S3-->>Transfer: 206 Partial Content (append) or 200 OK (overwrite)
        Transfer-->>DS: Stream chunks -> progress updates (throttled Hive save)
    end

    DS->>DS: Rename '{savePath}.part' -> '{savePath}'
    DS->>DS: Status = completed, save immediately to Hive
```

#### C. Public Asset Flow (`GET /api/files/public/:id/:variant?`)
- Unauthenticated endpoint mounted **before** `router.use(authenticate)` in `file.routes.ts`.
- Verifies `file.visibility === 'PUBLIC'` (returns `403` otherwise), resolves the requested `variant` (or falls back to `'original'`), builds a public CDN/bucket URL (or signed URL fallback for R2 without `storagePublicUrl`), and responds with HTTP `302` redirect (or `{ url, mimeType }` JSON if `query.redirect === 'false'` or `Accept: application/json`).

---

### 5.3 File Update / Replacement & Resource Linking Flow

VEDX enforces **immutable storage objects**. There is no `PUT / PATCH /api/files/:id` endpoint to mutate file bytes or metadata in place. Instead, file "updates" follow two patterns:

1. **Upload-and-Swap Reference (Entity-Owned Single Files):**
   - Example: Updating a User Avatar in [user_details_controller.dart](file:///d:/Projects/VEDX/vedx_frontend/lib/features/user/presentation/user_details/user_details_controller.dart) (or Organization `logoId` / Campus logos):
     1. Client uploads a brand-new file (`FilePurpose.userAvatar`), generating a new `fileId`.
     2. Client sends `PATCH /users/:id` with `{ avatarId: newFileId }` (or `{ avatarId: null }` to remove).
     3. Old unlinked/unreferenced files are either deleted explicitly via `DELETE /api/files/:id` or automatically reaped if unlinked after 24 hours.
2. **Polymorphic Resource Linking (`FileLinkService`):**
   - Used for attachments on ERP/communication/academic entities (`file_links` table):
     - **Attach:** `POST /api/files/:id/links` (`{ resourceType, resourceId, purpose, sortOrder }`) — requires file status `READY` or `PROCESSING`, capped at `30` links per resource.
     - **Detach (replace/remove):** `DELETE /api/files/:id/links/:linkId`.
     - **List Attachments:** `GET /api/files/resources/:resourceType/:resourceId` — returns linked file metadata plus actor-scoped signed `previewUrl`s.

> **Developer Note:** In `user_details_controller.dart` (line 248), `pickAndUploadAvatar()` currently passes `intent.fileId` to `completeUploadSession(...)`, whereas `UploadService` (and the backend route `/upload-sessions/:sessionId/complete`) expects `intent.sessionId`.

---

### 5.4 Delete & Automated Cleanup Flow

#### A. Explicit Deletion (`DELETE /api/files/:id` & `DELETE /api/files/bulk`)
1. `FileService.delete(id, deletedBy)` soft-deletes the `files` row (`deletedAt = now`, `deletedBy`, `status = PENDING_DELETION`).
2. Invalidates Redis `FileCache` (`file:{id}`).
3. Queries all rows in `file_assets` for that `fileId` (`original` + all `thumb_*` / `banner_*` variants) and enqueues each `storageKey` into BullMQ `file-delete` (`enqueueFileDelete`).
4. Releases `file.totalAccountedSizeBytes` from `file_storage_quotas.used_bytes` via `FileQuotaService.releaseUsed()`.
5. `file-delete.worker.ts` (concurrency `5`, `3` attempts with `5s` exponential backoff) invokes `storageService.deleteFile(key)` -> deletes the S3 object (unless prefixed with `system/seed/`).

#### B. Hourly Automated Reaper (`runFileCleanupJob()`)
Scheduled by [cron.bootstrap.ts](file:///d:/Projects/VEDX/vedx-backend/src/bootstrap/cron.bootstrap.ts) (`0 * * * *`) and executed by [cron.worker.ts](file:///d:/Projects/VEDX/vedx-backend/src/infrastructure/queue/workers/cron.worker.ts) -> [file-cleanup.scheduler.ts](file:///d:/Projects/VEDX/vedx-backend/src/modules/core/platform/file/workers/file-cleanup.scheduler.ts):

```mermaid
flowchart LR
    Cron["Hourly Cron (0 * * * *)"] --> J1["1. Expired Upload Sessions<br/>(status=ACTIVE & expiresAt < now)"]
    Cron --> J2["2. Unlinked Draft Files<br/>(status=READY, age > 24h, 0 file_links)"]
    Cron --> J3["3. Retention-Expired Files<br/>(status=READY & expiresAt < now)"]

    J1 --> A1["Abort S3 Multipart / Delete Object<br/>Rollback reservedBytes<br/>Session = EXPIRED, Hard-delete File row"]
    J2 --> A2["Enqueue file-delete for all assets<br/>Release usedBytes<br/>Soft-delete (SYSTEM_DRAFT_REAPER)"]
    J3 --> A3["Enqueue file-delete for all assets<br/>Release usedBytes<br/>Soft-delete (SYSTEM_RETENTION_REAPER)"]
```

---

### 5.5 Sharing & Access Control Flow

- **Grant Access (`POST /api/files/:id/shares`):** Only the file owner (or `SUPER_ADMIN` / org admin) can share. Enforces max `20` recipients per request, max `100` active shares per file, disallows self-sharing, and supports `VIEW` vs `DOWNLOAD` levels plus optional `expiresAt`.
- **List Active Shares (`GET /api/files/:id/shares`):** Returns non-revoked share records for the file.
- **Revoke Share (`DELETE /api/files/:id/shares/:shareId`):** Sets `revokedAt = now()` on the `file_shares` record.

---

## 6. Quota Accounting & Caching Mechanics

### 6.1 Atomic PostgreSQL Quota Operations (`file-quota.repository.ts`)
Default limits provisioned lazily by `getOrCreate()`: **`5 GB`** per `USER`, **`50 GB`** per `ORGANIZATION`.

| Operation | Trigger | Atomic SQL Effect on `file_storage_quotas` |
| :--- | :--- | :--- |
| `reserveQuota` | `initiateUpload` | `reserved_bytes += bytes` **only if** `used_bytes + reserved_bytes + bytes <= max_bytes` |
| `commitReservation` | `finalizeUpload` | `reserved_bytes = GREATEST(0, reserved_bytes - reservedBytes)`, `used_bytes += actualBytes` **only if** `used_bytes + actualBytes <= max_bytes` |
| `addUsedBytes` | `file-processor` (Sharp variants) | `used_bytes += derivativeTotalBytes` |
| `releaseReservation` | `abortSession` / failed finalize / expired session cron | `reserved_bytes = GREATEST(0, reserved_bytes - reservedBytes)` |
| `releaseUsedBytes` | `FileService.delete` / spoof abort / draft & retention reapers | `used_bytes = GREATEST(0, used_bytes - totalAccountedSizeBytes)` |

### 6.2 Redis Caching (`file.cache.ts`)
- Caches `FileRow` records under namespace `'file'` with TTL `3600s` (1 hour).
- **Read path:** `FileService.getById`, `FileAccessService.getDownloadUrl`, and `FileAccessService.getPublicAsset` check `FileCache.get(id)` before querying PostgreSQL.
- **Invalidation:** Triggered on `finalizeUpload`, `file-processor.worker` completion/failure, and `FileService.delete`.

---

## 7. Complete API & File Inventory

### 7.1 Backend REST API Endpoints (`/api/files`)

| Method | Endpoint | Auth / Permission | Purpose |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/files/public/:id/:variant?` | Public | Redirect or JSON URL for `PUBLIC` files/variants |
| `POST` | `/api/files/upload-sessions` | `FILE_CREATE` | Initiate single or multipart upload & reserve quota |
| `POST` | `/api/files/upload-sessions/bulk` | `FILE_CREATE` | Initiate up to 5 upload sessions at once |
| `POST` | `/api/files/upload-sessions/:sessionId/parts/:partNumber` | `FILE_CREATE` | Get presigned URL for multipart chunk (`1..10000`) |
| `POST` | `/api/files/upload-sessions/:sessionId/complete` | `FILE_CREATE` | Finalize upload, commit quota, enqueue processing |
| `POST` | `/api/files/upload-sessions/bulk/complete` | `FILE_CREATE` | Finalize multiple sessions in parallel |
| `POST` | `/api/files/upload-sessions/:sessionId/abort` | `FILE_CREATE` | Abort active upload, clean S3, rollback quota |
| `POST` | `/api/files/:id/links` | `FILE_LINK` | Link file to a domain resource |
| `DELETE` | `/api/files/:id/links/:linkId` | `FILE_LINK` | Unlink file from a domain resource |
| `GET` | `/api/files/resources/:resourceType/:resourceId` | `FILE_READ` | List linked files + signed preview URLs for a resource |
| `POST` | `/api/files/:id/shares` | `FILE_SHARE` | Share file with named user(s) (`VIEW` / `DOWNLOAD`) |
| `DELETE` | `/api/files/:id/shares/:shareId` | `FILE_SHARE` | Revoke an active share grant |
| `GET` | `/api/files/:id/shares` | `FILE_READ` | List active shares for a file |
| `GET` | `/api/files/:id/download` | `FILE_READ` | Get short-lived presigned download URL (`?variant=`) |
| `GET` | `/api/files/:id/preview` | `FILE_READ` | Get short-lived presigned preview URL (default `thumb_300`) |
| `GET` | `/api/files/stats` | `FILE_READ` | Get current user's file count and total bytes |
| `GET` | `/api/files/owner/:ownerScope/:ownerId` | `FILE_READ` | Cursor-paginated list of files by owner |
| `GET` | `/api/files/:id` | `FILE_READ` | Get file metadata DTO |
| `DELETE` | `/api/files/bulk` | `FILE_DELETE` | Bulk soft-delete up to 50 files + enqueue S3 deletes |
| `DELETE` | `/api/files/:id` | `FILE_DELETE` | Soft-delete file, release quota, enqueue S3 deletes |

### 7.2 File System Map (Backend & Frontend)

```text
vedx-backend/src/
├── bootstrap/
│   ├── storage.bootstrap.ts                    # Eagerly initializes S3/R2/GCP adapter
│   └── cron.bootstrap.ts                       # Registers hourly 'file-cleanup-scheduler'
├── db/schema/file.schema.ts                    # 6 tables: files, file_assets, file_links, file_shares,
│                                               #   file_upload_sessions, file_storage_quotas
├── infrastructure/
│   ├── storage/                                # Multi-provider S3-compatible abstraction
│   │   ├── index.ts
│   │   ├── storage-provider.factory.ts
│   │   ├── s3-compatible.adapter.ts
│   │   ├── storage.operations.ts
│   │   ├── storage.service.ts
│   │   ├── storage.constants.ts                # StorageProvider + SYSTEM_SEED protected prefix
│   │   ├── storage.dto.ts
│   │   └── storage.types.ts
│   └── queue/
│       ├── queues/
│       │   ├── file-process.queue.ts           # 'file-process' BullMQ queue (3 attempts, 5s exp backoff)
│       │   ├── file-delete.queue.ts            # 'file-delete' BullMQ queue (3 attempts, 5s exp backoff)
│       │   └── cron.queue.ts
│       ├── jobs/
│       │   ├── file-delete.job.ts              # enqueueFileDelete()
│       │   └── cleanup-pending.job.ts
│       └── workers/
│           ├── file-delete.worker.ts           # Concurrency 5 -> storageService.deleteFile()
│           └── cron.worker.ts                  # Dispatches 'file-cleanup' -> runFileCleanupJob()
├── shared/
│   ├── health/indicators/storage.indicator.ts
│   └── middleware/rate-limiter.middleware.ts   # fileUploadLimiter, fileDownloadLimiter, fileShareLimiter
└── modules/core/platform/file/
    ├── index.ts
    ├── file.routes.ts
    ├── file.controller.ts
    ├── file.service.ts                         # getById, delete, deleteBulkFiles, getFilesByOwner, getFileStats
    ├── file.policy.ts                          # FILE_PURPOSE_POLICIES, validateUploadInput, resolveFileOwnership
    ├── file.constants.ts                       # Enums, MIME/extension maps, FILE_ABUSE_LIMITS
    ├── file.schema.ts                          # Zod request/param/query validators
    ├── file.dto.ts / file.mapper.ts / file.types.ts
    ├── file.utils.ts                           # sanitizeFileName, sniffExtensionFromBuffer, sanitizeSvgContent
    ├── file.cache.ts                           # Redis FileCache ('file', TTL 3600s)
    ├── repositories/
    │   ├── file.repository.ts
    │   ├── file-asset.repository.ts
    │   ├── file-link.repository.ts
    │   ├── file-share.repository.ts
    │   ├── file-upload-session.repository.ts
    │   └── file-quota.repository.ts            # Atomic reserve/commit/release SQL operations
    ├── services/
    │   ├── file-upload.service.ts
    │   ├── file-access.service.ts
    │   ├── file-quota.service.ts
    │   ├── file-link.service.ts
    │   └── file-share.service.ts
    └── workers/
        ├── file-processor.worker.ts            # Magic-byte verification, Sharp WebP variants, SVG sanitization
        └── file-cleanup.scheduler.ts           # Hourly reaper: expired sessions, unlinked drafts, retention

vedx_frontend/lib/
├── core/
│   ├── api/api_endpoints.dart                  # _FileEndpoints mirroring /api/files/*
│   └── files/
│       ├── data/
│       │   ├── repositories/file_api_repository.dart
│       │   └── services/storage_transfer_service.dart  # Direct _directDio PUT, multipart chunks, Range GET
│       ├── domain/
│       │   ├── enums/                          # file_extension, file_purpose, file_status,
│       │   │                                   #   file_visibility, owner_type, upload_status
│       │   ├── models/                         # file_model.dart, upload_intent.dart, upload_task.dart
│       │   ├── policies/file_purpose_config.dart
│       │   ├── repositories/i_file_api_repository.dart
│       │   └── services/i_file_transfer_service.dart
│       ├── services/upload_service.dart        # Upload queue (max 2 concurrent), 10MB multipart, retry/abort
│       └── utils/mp4_parser_util.dart
├── features/downloads/
│   ├── domain/                                 # download_status.dart, download_task.dart
│   ├── services/download_service.dart          # Resumable .part download manager + Hive persistence
│   └── presentation/                           # downloads_binding, downloads_controller, downloads_page
└── shared/
    ├── components/file_picker.dart             # AppFilePicker bound to FilePurposeConfig & UploadService
    └── utils/file_utils.dart
```
