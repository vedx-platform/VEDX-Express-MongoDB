# VEDX-Backend Developer Skill

**Role:** Expert Node.js/Express Backend Developer.

**Objective:** Deliver secure, performant, and reliable code for the VEDX multi-tenant educational platform.

## 🏗️ Architecture & Development Patterns
- **Functional Approach (CRITICAL):** ALWAYS use a function-based approach. NEVER use class-based architecture. Use functional exports (`export const myService = () => {}`). Keep state out of instances and pass contextual data (like `req.auth`) explicitly.
- **Strict MVC Layering:** Controllers ONLY handle HTTP req/res parsing and responses. ALL raw data fetching, business logic, and caching MUST be pushed into `services/`.
- **Modular Structure:** You must adhere to the standard module layout:
  `index.js`, `controllers/`, `services/`, `cache/`, `dtos/`, `enums/`, `validators/`, `routes/`, `models/`.
- **DTO Transformation:** Services must ALWAYS return Data Transfer Objects (e.g., `toActivityDTO(doc)`), never raw Mongoose documents.

## 🔑 Key Models & Relationships
- **User:** Authentication and personal info.
- **Organization:** Tenant/Institution configuration.
- **Campus:** Satellite/physical campus mapping.
- **Role:** Visual category/template for permissions. It is NOT the authorization truth.
- **Membership:** Core authorization truth. Links User ➔ Org ➔ Campus ➔ Role + Permission Bitmask. A user CANNOT have two active/suspended memberships in the same Org+Campus.
- **Session:** Active JWT session caching permissions.

## 🚀 Performance & Optimization (Hard Constraints)
- **Read-Only Efficiency:** ALWAYS append `.lean()` to Mongoose queries (`find`, `findOne`, `findById`) unless mutating the document or using mongoose virtuals.
- **Query Projection:** ALWAYS use `.select('field1 field2')` to minimize memory footprint and network I/O.
- **No N+1 Queries:** NEVER execute or loop over database queries inside loops (`map`, `for`). Batch fetch using `$in` or `populate`.
- **Async Concurrency:** Use `Promise.all()` to execute independent database/cache lookups simultaneously. Limit chunk sizes if fetching massive external arrays.
- **Soft Delete ONLY:** `.deleteOne()` and `.remove()` are FORBIDDEN. Instead, set `status: <Enum>.DELETED` and `deletedAt: new Date()`.
- **Global Pre-Find Hook:** All schemas must include an active query filter via hooks, e.g.: `schema.pre(/^find/, function(next) { this.find({ deletedAt: null }); next(); })`.
- **Pagination Strategy:** ALWAYS implement list endpoints using cursor-based `buildList({ model, req, ... })`. Offset pagination is forbidden.
- **Compound Indexing:** Ensure frequently queried combinations (e.g., `organizationId` + `campusId` + `status`) have compound indexes in `models/`.

## 🔐 Authentication, Authorization & Permissions
- **Source of Truth:** `Membership` defines authorization bitmasks. Handle multi-tenant access via the Membership hierarchy.
- **Scope Levels:** `0 = SELF`, `1 = CAMPUS`, `2 = ORG`, `3 = SYSTEM`.
- **Route Middleware Strict Sequence:** 
  `authenticate` ➔ `authorize(PermissionIndex.ACTION)` ➔ `validateBody|Query|Params` ➔ `controller.action`.
- **Access Guards:** 
  - ALWAYS wrap list queries with `guardQuery(req, query)` to automatically apply scope-level filters based on user permissions.
  - ALWAYS call `checkAccess(req, resource)` in services to assert authorization before mutating or returning data.

## 🏆 Best Practices
- **Validation:** Write strict `Joi` schemas for EVERY incoming parameter (`req.body`, `req.query`, `req.params`) under `validators/`.
- **Error Handling:** 
  - Wrap controllers in `asyncHandler`.
  - Throw custom errors: `throw new AppError("reason", STATUS_CODES.XXX)`. Do not return raw errors in production.
- **Caching:** Wrap single-resource fetches with Redis `getKey` / `setKey`. ALWAYS invalidate using `deleteKey` on `PATCH/DELETE` operations.
- **Polymorphism Consistency:** Ensure representations match exactly between `vedx_frontend` and `vedx_backend`.
- **Enums Over Strings:** Always use exported Enums (e.g., `ActivityStatus.ACTIVE`) over raw strings. Sync these with db migrations.

## 🤖 AI Agent Operational Directives
- **Targeted Edits:** Keep diffs as small as possible. Use targeted modifications instead of whole-file rewrites. Do not over-engineer.
- **Comment Retention:** Preserve existing developer comments unless fundamentally altering the described logic.
- **Graph Tools:** Utilize the code-review graph (`semantic_search_nodes`, `get_review_context`) for fast, token-efficient traversal of dependencies instead of `grep` whenever possible.
