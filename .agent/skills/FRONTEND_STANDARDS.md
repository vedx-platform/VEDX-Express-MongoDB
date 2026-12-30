# VEDX Frontend Standards

> **Version:** 1.0 · **Platform:** Flutter (Dart 3.11+) · **State:** GetX  
> **Architecture:** Feature-First Modular Clean Architecture  
> **Last Updated:** 2026-06-03

---

## Table of Contents

1. [Project Architecture](#1-project-architecture)
2. [Feature / Module Structure](#2-feature--module-structure)
3. [Folder Structure Conventions](#3-folder-structure-conventions)
4. [Naming Conventions](#4-naming-conventions)
5. [Widget Organization Standards](#5-widget-organization-standards)
6. [Page / Screen Standards](#6-page--screen-standards)
7. [State Management Standards](#7-state-management-standards)
8. [Repository & Service Patterns](#8-repository--service-patterns)
9. [API Integration Standards](#9-api-integration-standards)
10. [DTO / Model Conventions](#10-dto--model-conventions)
11. [Routing & Navigation Standards](#11-routing--navigation-standards)
12. [Design System Standards](#12-design-system-standards)
13. [Theme & Color Usage Rules](#13-theme--color-usage-rules)
14. [Form & Validation Standards](#14-form--validation-standards)
15. [Error Handling Standards](#15-error-handling-standards)
16. [Loading & Empty State Standards](#16-loading--empty-state-standards)
17. [File Naming Conventions](#17-file-naming-conventions)
18. [Dependency Management Rules](#18-dependency-management-rules)
19. [Testing Standards](#19-testing-standards)
20. [Performance Guidelines](#20-performance-guidelines)
21. [Security Guidelines](#21-security-guidelines)
22. [Code Review Checklist](#22-code-review-checklist)
23. [Refactoring Guidelines](#23-refactoring-guidelines)
24. [Rules for Future Development](#24-rules-for-future-development)

---

## 1. Project Architecture

### 1.1 Architectural Principles

VEDX follows **Feature-First Modular Clean Architecture** built upon:

| Principle | Application |
|-----------|------------|
| **Clean Architecture** | Data → Domain → Presentation layer separation within every feature |
| **SOLID** | Single responsibility per class; interfaces for repositories; DI via GetX Bindings |
| **DRY** | Generic base pages (`GenericListPage`, `GenericFormPage`), reusable design system components |
| **KISS** | Flat file structures within features; no unnecessary abstraction layers |
| **Feature-First** | Each feature is self-contained with its own data/presentation layers |

### 1.2 Layer Architecture

```
┌──────────────────────────────────────────────────────┐
│                    Presentation Layer                  │
│  Pages ← Controllers ← Bindings                       │
│  (Widgets, UI Logic, Reactive State)                   │
├──────────────────────────────────────────────────────┤
│                      Data Layer                        │
│  Repositories → ApiClient → API Endpoints              │
│  Models (fromJson/toJson)                              │
├──────────────────────────────────────────────────────┤
│                      Core Layer                        │
│  API Client, Storage, Utils, Form System, Pagination   │
│  Permissions, Socket, Services, Constants/Enums        │
├──────────────────────────────────────────────────────┤
│                    App Layer                            │
│  Design System, Routing, App Configuration             │
└──────────────────────────────────────────────────────┘
```

### 1.3 Dependency Flow

```
app/ ← core/ ← modules/
  ↑       ↑       ↑
  │       │       └── Feature modules depend on core and app
  │       └────────── Core depends on app (design system components)
  └────────────────── App is the root configuration layer
```

**Rules:**
- `core/` MAY import from `app/design_system/` for UI components (e.g., SnackBar).
- `modules/` MUST import from `core/` and `app/` only.
- `modules/` MUST NOT import directly from other modules (cross-module communication goes through core services or navigation).
- `app/` MUST NOT import from `modules/` except in route registration files (`app_pages.dart`).

### 1.4 Module Hierarchy

VEDX mirrors the backend's DDD modular monolith. Frontend modules are organized into three tiers:

```
modules/
  common/       ← Cross-cutting pages (home, dashboard, downloads, explore, chat)
  global/       ← Platform-wide features (identity, social, gamification, monetization, fintech, career)
  organization/ ← Org-scoped features (access, academic, ops, assessment, attendance, ...)
```

---

## 2. Feature / Module Structure

### 2.1 Standard Feature Layout

Every feature MUST follow this structure:

```
feature_name/
  data/
    models/          ← Plain Dart data classes with fromJson/toJson
    repositories/    ← Data access (API calls, local storage)
    enums/           ← Feature-specific enums (if any)
  presentation/
    <sub_feature>/
      <name>_binding.dart     ← GetX dependency injection
      <name>_controller.dart  ← Business logic & reactive state
      <name>_page.dart        ← Widget tree (the screen)
      widgets/                ← Feature-specific sub-widgets (optional)
  <feature>_pages.dart        ← Route registration for this feature
```

### 2.2 Module Tiers

| Tier | Scope | Example |
|------|-------|---------|
| **Common** | Shared UI available to all users regardless of org | `home/`, `dashboard/`, `chat/`, `downloads/` |
| **Global** | Platform-wide services (identity, social) | `identity/auth/`, `identity/user/`, `social/chat/` |
| **Organization** | Scoped to a specific org/campus | `access/membership/`, `academic/subject/`, `finance/fee-collection/` |

### 2.3 Feature Independence

- Each feature MUST be independently removable without breaking sibling features.
- Features MUST NOT reach into other features' `data/` layer.
- Cross-feature data sharing MUST go through shared core services, models, or navigation parameters.

---

## 3. Folder Structure Conventions

### 3.1 Root `lib/` Structure

```
lib/
  main.dart                 ← App entry point (bootstrap, DI, runApp)
  app/
    app.dart                ← Root widget (GetMaterialApp)
    design_system/          ← Complete design system
      assets/               ← Asset path constants (fonts, icons, images, lottie)
      components/           ← Atomic UI components (AppButton, AppCard, etc.)
      core/
        animations/         ← Animation constants, curves, presets
        responsive/         ← Breakpoints, adaptive layout, device utils
        themes/             ← Theme controller, storage, theme data builders
        tokens/             ← Color, spacing, typography, radius, shadow tokens
      utilities/
        extensions/         ← Dart extensions (context, widget, color, string, date)
        helpers/            ← Layout, text, asset helper functions
      design_system.dart    ← Barrel export file
    routes/
      app_routes.dart       ← Route path definitions (CrudRoutes base class)
      app_pages.dart        ← GetPage registrations (binds routes → pages → bindings)
  core/
    api/
      api_client.dart       ← Singleton Dio wrapper
      api_response_model.dart ← Unified API response envelope
      api_endpoints/        ← Endpoint path constants (hierarchical module structure)
      interceptors/         ← Auth, cache interceptors
    constants/
      app_config.dart       ← App-wide configuration constants
      colors/               ← Legacy/additional color constants
      enums/                ← ALL global enums (82+ files, one per domain concept)
    files/
      download_service.dart ← File download manager
      file_repository.dart  ← File upload/download API calls
      enums/                ← File-specific enums (category, mime type)
      models/               ← File models (FileModel, EditableFile)
      utils/                ← File utility helpers
    form/
      form.dart             ← Barrel export
      form_fields_config.dart ← FormFieldConfig hierarchy (text, selection, date, etc.)
      form_section.dart     ← FormSection model for multi-step forms
    localization/
      vedx_translations.dart ← GetX translation registry
      en_us.dart            ← English translations
      hi_in.dart            ← Hindi translations
    models/                 ← Shared core models (currently empty — module-specific)
    pagination/
      paginated_response.dart   ← Generic paginated response model
      pagination_controller.dart ← Reusable cursor-based pagination controller
      query_params.dart         ← Query parameter builder
    permission/
      permission_controller.dart ← Reactive permission state (GetxController)
      permission_enum.dart       ← Bitmask permission enum (all permissions)
      permission_middleware.dart  ← Route-level permission guard
      permission_scope.dart      ← Permission scope definitions
    services/
      network_service.dart       ← Connectivity monitoring
      notification_service.dart  ← FCM + local notification setup
    socket/
      socket_service.dart        ← Socket.IO singleton (connect/disconnect/reconnect)
    storage/
      auth_storage.dart          ← Session-centric multi-account auth persistence
      cache_storage.dart         ← HTTP response cache (Hive)
      hive_encryption.dart       ← Hive encryption key management
      hive_service.dart          ← Hive box initialization (critical + non-critical)
      settings_storage.dart      ← User preferences persistence
    utils/
      date_utils.dart            ← Date formatting/parsing helpers
      enum_utils.dart            ← Enum conversion utilities
      file_utils.dart            ← File size formatting, mime detection
      helpers.dart               ← General utility functions
      json_utils.dart            ← Type-safe JSON extraction (getString, getInt, etc.)
      logger.dart                ← Structured logger (MyLogger)
      url_launcher_utils.dart    ← URL, phone, email launching
      validators.dart            ← Form validation functions
    widgets/                     ← Reusable page-level widgets
      app_state.dart             ← Empty/error/loading/permission-denied states
      generic_form_page.dart     ← Universal form engine (single/multi-step)
      generic_list_page.dart     ← Universal paginated list page
      (+ 13 more shared widgets)
  modules/
    common/                      ← Cross-cutting features
    global/                      ← Platform-wide features
    organization/                ← Org-scoped features
  debug/                         ← Debug/development screens (navigation, pop-up examples)
```

### 3.2 Folder Naming Rules

| Category | Convention | Examples |
|----------|-----------|---------|
| Module folders | `snake_case` (singular) | `academic_unit/`, `fee_collection/` |
| Sub-feature folders within modules | `snake_case` | `login/`, `forgot_password/`, `user_details/` |
| Layer folders | `snake_case` (singular/plural as per type) | `data/`, `presentation/`, `models/`, `repositories/`, `enums/`, `widgets/` |
| Design system folders | `snake_case` | `components/`, `core/`, `tokens/`, `utilities/` |
| Hyphenated folders (legacy) | Allowed for backend-mirrored module names | `late-exit/`, `fee-category/`, `media-library/` |

> **Note:** Some existing modules use kebab-case for folder names (e.g., `late-exit/`, `fee-category/`). The standard going forward is `snake_case`, but hyphenated names are tolerated when they mirror the backend API module names exactly.

---

## 4. Naming Conventions

### 4.1 File Names

| Type | Convention | Pattern | Example |
|------|-----------|---------|---------|
| Page | `snake_case` | `<feature>_page.dart` | `login_page.dart` |
| Controller | `snake_case` | `<feature>_controller.dart` | `login_controller.dart` |
| Binding | `snake_case` | `<feature>_binding.dart` | `login_binding.dart` |
| Repository | `snake_case` | `<domain>_repository.dart` | `auth_repository.dart` |
| Model | `snake_case` | `<entity>_<variant>_model.dart` | `user_full_model.dart`, `user_mini_model.dart` |
| Enum | `snake_case` | `<concept>_enum.dart` | `account_status_enum.dart` |
| Widget | `snake_case` | Descriptive name | `banner_card.dart`, `search_field.dart` |
| Service | `snake_case` | `<domain>_service.dart` | `network_service.dart` |
| Utility | `snake_case` | `<domain>_utils.dart` | `json_utils.dart`, `date_utils.dart` |
| Extension | `snake_case` | `<target>_extensions.dart` | `context_extensions.dart` |
| Token | `snake_case` | `<type>_tokens.dart` | `color_tokens.dart`, `spacing_tokens.dart` |
| Mapper | `snake_case` | `<entity>_form_mapper.dart` | `user_form_mapper.dart` |
| Pages registry | `snake_case` | `<domain>_pages.dart` | `auth_pages.dart`, `user_pages.dart` |

### 4.2 Class Names

| Type | Convention | Example |
|------|-----------|---------|
| Page widget | `PascalCase` + `Page` suffix | `LoginPage`, `UserDetailsPage` |
| Controller | `PascalCase` + `Controller` suffix | `LoginController`, `DashboardController` |
| Binding | `PascalCase` + `Binding` suffix | `LoginBinding`, `DashboardBinding` |
| Repository | `PascalCase` + `Repository` suffix | `AuthRepository`, `UserRepository` |
| Model | `PascalCase` + `Model` suffix | `UserFullModel`, `SessionModel` |
| Service | `PascalCase` + `Service` suffix | `SocketService`, `NotificationService` |
| Enum | `PascalCase` | `AccountStatus`, `VedxModule` |
| Design component | `App` prefix + `PascalCase` | `AppButton`, `AppTextField`, `AppCard` |
| Design token | `App` prefix + `PascalCase` | `AppColors`, `AppSpacing`, `AppTypography` |
| Extension | `PascalCase` + `Extension` suffix | `ContextExtension`, `WidgetExtension` |
| Route class | `PascalCase` + `Routes` suffix | `AuthRoutes`, `CommonRoutes` |
| Pages registry | `PascalCase` + `Pages` suffix | `AuthPages`, `UserPages` |

### 4.3 Variable & Method Names

| Type | Convention | Example |
|------|-----------|---------|
| Variables | `camelCase` | `isLoading`, `phoneNumber`, `activeSession` |
| Private variables | `_camelCase` | `_socket`, `_cursor`, `_initialized` |
| Reactive variables (GetX) | `camelCase` + `.obs` | `isLoading.obs`, `items.obs` |
| Constants | `camelCase` or `UPPER_SNAKE` for truly global | `baseUrl`, `_accountsKey = 'ACCOUNTS_MAP'` |
| Boolean variables | `is/has/should/can` prefix | `isLoggedIn`, `hasMore`, `canEdit` |
| Callbacks | `on` prefix | `onSubmit`, `onChanged`, `onFieldChanged` |
| Async methods | Descriptive verb | `fetchMe()`, `loadInitial()`, `verifyOtp()` |
| Private methods | `_camelCase` | `_parseResponse()`, `_forceLogout()` |
| Enum values | `camelCase` | `AccountStatus.active`, `LoginStep.phone` |
| Enum `value` field | `UPPER_SNAKE` string matching backend | `value: "ACTIVE"`, `value: "SUSPENDED"` |

### 4.4 Import Conventions

- **ALWAYS** use absolute imports: `package:vedx_frontend/...`
- **NEVER** use relative imports (`../`, `./`) except within the same feature folder.
- Relative imports are ONLY tolerated for sibling files within the same feature directory.
- Group imports: Dart SDK → Flutter → Packages → App/Core → Feature-local

---

## 5. Widget Organization Standards

### 5.1 Widget Size Limits

- **Page widgets**: Maximum 300 lines. If exceeded, extract sections into `widgets/` subfolder.
- **Individual widgets**: Maximum 150 lines.
- **Build methods**: Maximum 80 lines. Extract `_build*` methods for sections.

### 5.2 Widget Hierarchy

```
Pages (screens)
  └── Section builders (_buildHeader, _buildContent, _buildFooter)
       └── Feature-specific widgets (widgets/ subfolder)
            └── Design system components (AppButton, AppCard, AppTextField, etc.)
                 └── Core Flutter widgets (Container, Column, etc.)
```

### 5.3 Widget Rules

1. **`const` constructors**: Use `const` wherever possible for immutable widgets.
2. **Stateless first**: Prefer `StatelessWidget`. Only use `StatefulWidget` for local animation/scroll state.
3. **`AppScaffold`**: Always use `AppScaffold` instead of raw `Scaffold`.
4. **No inline styles**: Never use raw `Color(0xFF...)`, `TextStyle(fontSize: 14)`, etc. Always use design tokens.
5. **Composition over inheritance**: Build widgets by composing design system components, not extending them.
6. **Keys**: Use `ValueKey` for lists and dynamically-rebuilt widgets.

### 5.4 Widget Extraction Rules

Extract a widget when:
- The same layout pattern appears in 2+ places.
- A section of a page exceeds 100 lines.
- The widget has its own interaction logic (tap handlers, animations).

**Placement:**
- Feature-specific: `modules/<module>/presentation/<feature>/widgets/`
- Cross-feature reusable: `core/widgets/`
- Design system level: `app/design_system/components/`

---

## 6. Page / Screen Standards

### 6.1 Page Structure Template

Every page MUST follow this structure:

```dart
class FeatureNamePage extends StatelessWidget {
  const FeatureNamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FeatureNameController>();

    return AppScaffold(
      appBar: AppAppBar(title: 'Page Title'),
      body: Obx(() => _buildContent(context, controller)),
    );
  }
}
```

### 6.2 Generic Page Reuse (CRITICAL)

Before building any custom page, **ALWAYS** check if these generic templates apply:

| Template | Use Case | Location |
|----------|----------|----------|
| `GenericListPage<T>` | Any paginated list with search, sorting, filters | `core/widgets/generic_list_page.dart` |
| `GenericFormPage` | Any create/edit form (single or multi-step) | `core/widgets/generic_form_page.dart` |

### 6.3 Page Categories

| Category | Pattern | Example |
|----------|---------|---------|
| **List page** | `GenericListPage<T>` | User management, membership list |
| **Form page** | `GenericFormPage` with `FormFieldConfig` | Registration, campus edit |
| **Detail page** | Custom scaffold with info sections | User details, organization details |
| **Dashboard** | Custom layout with charts/cards | Admin dashboard |
| **Auth page** | Step-based flow with controller state machine | Login, registration |

---

## 7. State Management Standards

### 7.1 GetX as Single State Solution

VEDX uses **GetX** exclusively for:
- Reactive state management (`Rx` variables + `Obx`)
- Dependency injection (`Get.put`, `Get.lazyPut`, `Get.find`)
- Routing (`Get.toNamed`, `Get.offAllNamed`, `Get.back`)
- Snackbar/Dialog display (`AppSnackBar.showError`)
- Internationalization (`'key'.tr`)

### 7.2 Controller Rules

```dart
class FeatureController extends GetxController {
  // 1. Dependencies (injected via constructor)
  final FeatureRepository _repository;
  FeatureController(this._repository);

  // 2. Reactive State
  final RxBool isLoading = false.obs;
  final RxList<ItemModel> items = <ItemModel>[].obs;

  // 3. Non-reactive state (TextEditingControllers, etc.)
  final nameController = TextEditingController();

  // 4. Lifecycle
  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }

  // 5. Public methods (called by UI)
  Future<void> submitForm() async { ... }

  // 6. Private methods (internal logic)
  Future<void> _loadData() async { ... }
}
```

### 7.3 Binding Rules

```dart
class FeatureBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Register repositories first
    Get.lazyPut<FeatureRepository>(() => FeatureRepository());

    // 2. Then controllers (inject repositories)
    Get.lazyPut<FeatureController>(
      () => FeatureController(Get.find<FeatureRepository>()),
    );
  }
}
```

### 7.4 State Management Prohibitions

- **NEVER** use `Get.put()` inside `build()` methods.
- **NEVER** use `setState()` for business state. Reserve `StatefulWidget` only for local UI state (scroll, animation).
- **NEVER** create a controller without a corresponding binding.
- **NEVER** put business logic directly in pages/widgets.
- **NEVER** use `GetBuilder` — prefer `Obx()` for reactive updates.

### 7.5 Reactive Variable Patterns

| Pattern | Use Case |
|---------|----------|
| `final count = 0.obs` | Simple value tracking |
| `final items = <Model>[].obs` | List state |
| `final filters = <String, dynamic>{}.obs` | Map state (pagination filters) |
| `final step = LoginStep.phone.obs` | Enum-based state machine |
| `Obx(() => ...)` | Reactive widget binding |
| `ever(variable, callback)` | React to every change |

---

## 8. Repository & Service Patterns

### 8.1 Repository Pattern

Repositories are the **SOLE** data access layer. They:
- Call `ApiClient` for network requests
- Transform `ApiResponse` into typed models
- Handle persistence side effects (e.g., `AuthStorage` writes after login)

```dart
class FeatureRepository {
  final ApiClient _api = ApiClient.instance;

  Future<FeatureModel?> getById(String id) async {
    final response = await _api.get(FeatureEndpoints.getById(id));
    if (response.success && response.data != null) {
      return FeatureModel.fromJson(response.data);
    }
    return null;
  }

  Future<PaginatedResponse<FeatureModel>> list({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _api.get(
      FeatureEndpoints.list,
      queryParameters: queryParameters,
    );
    if (!response.success || response.data == null) {
      throw Exception(response.message);
    }
    return PaginatedResponse.fromApi(response.data, FeatureModel.fromJson);
  }

  Future<ApiResponse> create(Map<String, dynamic> data) async {
    return _api.post(FeatureEndpoints.create, data: data);
  }

  Future<ApiResponse> update(String id, Map<String, dynamic> data) async {
    return _api.patch(FeatureEndpoints.updateById(id), data: data);
  }

  Future<ApiResponse> delete(String id) async {
    return _api.delete(FeatureEndpoints.deleteById(id));
  }
}
```

### 8.2 Service Pattern

Services are **singletons** for system-level concerns:
- `SocketService` — WebSocket management
- `NotificationService` — Push notification setup
- `DownloadService` — File download management
- `NetworkService` — Connectivity monitoring
- `HiveService` — Local storage initialization

**Services vs Repositories:**
| Aspect | Repository | Service |
|--------|-----------|---------|
| Scope | Feature-specific data access | System-wide infrastructure |
| Lifecycle | Per-feature (via Binding) | App-level singleton |
| Pattern | Instance via `Get.lazyPut` | Static methods or `instance` singleton |
| Data flow | API ↔ Models | System resources (storage, network, etc.) |

---

## 9. API Integration Standards

### 9.1 API Client

All HTTP requests go through `ApiClient.instance` (singleton Dio wrapper):

```dart
final response = await ApiClient.instance.get('/path');
final response = await ApiClient.instance.post('/path', data: payload);
final response = await ApiClient.instance.patch('/path', data: payload);
final response = await ApiClient.instance.delete('/path');
```

### 9.2 API Response Envelope

All API responses follow the backend standard envelope:

```dart
class ApiResponse {
  final bool success;
  final String message;
  final int statusCode;
  final dynamic data;
}
```

### 9.3 Endpoint Organization

Endpoints are organized in a hierarchical class structure mirroring the backend modules:

```dart
ApiEndpoints().global.identity.auth.root     // → /api/global/identity/auth
ApiEndpoints().organization.academic.subject.root // → /api/organization/academic/subjects
```

**Feature-specific endpoint files** (e.g., `auth_endpoints.dart`, `user_endpoints.dart`) provide static path strings for granular routes.

### 9.4 Interceptor Chain

```
Request: Cache → Auth → Logger
Response: Logger → Auth → Cache
```

- **CacheInterceptor**: ETag-based HTTP caching with Hive storage.
- **AuthInterceptor**: Attaches Bearer token, session ID, device headers. Handles 401 force logout.
- **PrettyDioLogger**: Debug-only request/response logging.

### 9.5 Error Handling in API

- `ApiClient` handles all HTTP errors and shows `AppSnackBar` for user-facing messages.
- Controllers should use `try-catch` primarily for UI state management (stopping loaders).
- Repositories return `null` or throw for data access failures.

---

## 10. DTO / Model Conventions

### 10.1 Model Tiers

| Tier | Suffix | Purpose | Fields |
|------|--------|---------|--------|
| **Mini** | `_mini_model.dart` | Dropdowns, references, chips | `id`, `name`, 1-2 key fields |
| **List** | `_list_model.dart` | List/table row display | Summary fields for card rendering |
| **Public** | `_public_model.dart` | Public-facing profile | Non-sensitive user-facing fields |
| **Full** | `_full_model.dart` | Detail views, edit forms | All fields including nested objects |

### 10.2 Model Structure

```dart
class FeatureFullModel {
  final String id;
  final String name;
  // ... all fields with appropriate types

  const FeatureFullModel({
    required this.id,
    required this.name,
  });

  factory FeatureFullModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return FeatureFullModel(
      id: JsonUtils.getString(map, 'id') ?? '',
      name: JsonUtils.getString(map, 'name') ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };
}
```

### 10.3 Model Rules

1. **Immutable**: All fields MUST be `final`.
2. **`const` constructors**: Every model MUST have a `const` constructor.
3. **`JsonUtils`**: Always use `JsonUtils.getString()`, `JsonUtils.getInt()`, etc. for null-safe parsing.
4. **Nullable fields**: Use `?` for optional API fields. Never default to empty strings for genuinely nullable data.
5. **Enum mapping**: Use `EnumType.fromValue(JsonUtils.getString(map, 'field'))` for enum fields.
6. **Nested models**: Parse nested objects conditionally: `map['nested'] != null ? NestedModel.fromJson(map['nested']) : null`.
7. **No business logic**: Models are pure data containers. No methods beyond `fromJson`, `toJson`, `copyWith`.

### 10.4 Form Mappers

For complex forms, create a dedicated `<entity>_form_mapper.dart` that:
- Defines `FormFieldConfig` lists for the form engine
- Provides `FormSection` groupings for multi-step forms
- Maps form values to API-compatible payloads

---

## 11. Routing & Navigation Standards

### 11.1 Route Definition

All routes are defined in `app_routes.dart` using the `CrudRoutes` base class:

```dart
class FeatureRoutes extends CrudRoutes {
  @override
  String get root => '/features';
  // Inherits: list, add, editPattern, detailsPattern, edit(id), details(id)
}
```

### 11.2 Route Registration

Routes are registered in feature-level `*_pages.dart` files and aggregated in `app_pages.dart`:

```dart
class FeaturePages {
  FeaturePages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.feature.list,
      page: () => const FeatureListPage(),
      binding: FeatureListBinding(),
    ),
  ];
}
```

### 11.3 Navigation Rules

| Action | Method |
|--------|--------|
| Push | `Get.toNamed(AppRoutes.feature.details(id))` |
| Replace | `Get.offNamed(AppRoutes.feature.list)` |
| Clear stack | `Get.offAllNamed(AppRoutes.auth.login)` |
| Go back | `Get.back()` or `Get.back(result: true)` |
| Navigate with page widget | `Get.to(() => VerifyOtpPage(...))` — only for transient pages |

### 11.4 Route Parameter Access

```dart
final id = Get.parameters['id'] ?? '';
```

---

## 12. Design System Standards

### 12.1 Design System Architecture

```
design_system/
  core/
    tokens/       ← Primitive values (colors, spacing, typography, radius, shadows)
    themes/       ← Theme composition (ThemeData builders, ThemeController)
    responsive/   ← Breakpoints, adaptive layout
    animations/   ← Animation constants, curves, presets, shimmer
  components/     ← Atomic UI components (20+ components)
  utilities/
    extensions/   ← Dart extensions
    helpers/      ← Utility functions
  assets/         ← Asset path constants
  design_system.dart ← Barrel export
```

### 12.2 Component Naming

All design system components use the `App` prefix:
`AppButton`, `AppTextField`, `AppCard`, `AppChip`, `AppAvatar`, `AppDropdown`, `AppDatePicker`, `AppTimePicker`, `AppToggle`, `AppCheckbox`, `AppAlert`, `AppSnackBar`, `AppScaffold`, `AppAppBar`, `AppText`, `AppFilePicker`, `AppPopUp`, `AppProgressBar`, `AppCircularProgress`

### 12.3 Usage Rules

1. **NEVER** use raw Flutter widgets when an `App*` component exists.
2. **ALWAYS** import design tokens via `design_system.dart` barrel file.
3. **NEVER** create one-off styled widgets — extend the design system instead.

---

## 13. Theme & Color Usage Rules

### 13.1 Color Token Usage

```dart
// ✅ CORRECT
AppColors.primary(context)
AppColors.surface(context)
AppColors.onPrimary(context)
AppColors.error(context)
AppColors.success(context)
AppColors.textSecondary(context)

// ❌ INCORRECT
Colors.blue
Color(0xFF1A73E8)
Theme.of(context).colorScheme.primary  // Use AppColors wrapper instead
```

### 13.2 Spacing Token Usage

```dart
// ✅ CORRECT
AppSpacing.xs   // Extra small
AppSpacing.sm   // Small
AppSpacing.md   // Medium
AppSpacing.lg   // Large
AppSpacing.xl   // Extra large

// ❌ INCORRECT
EdgeInsets.all(16)
SizedBox(height: 8)
```

### 13.3 Typography Token Usage

```dart
// ✅ CORRECT
AppText.body("Hello")
AppText.title("Section Title")
AppText.headlineSmall("Page Title", color: AppColors.onPrimary(context))
AppText.caption("Small text")
AppTextStyles.subtitle(context)

// ❌ INCORRECT
Text("Hello", style: TextStyle(fontSize: 14))
```

### 13.4 Radius & Shadow Tokens

```dart
AppRadius.sm    // Small radius
AppRadius.md    // Medium radius
AppRadius.lg    // Large radius

AppShadows.sm   // Small shadow
AppShadows.md   // Medium shadow
```

### 13.5 Theme System

- VEDX uses a `ThemeController` (GetxController) for reactive theme switching.
- Themes are composed from tokens, supporting light/dark modes.
- Theme preferences are persisted via `ThemeStorage` (Hive).
- The `ThemeController.instance` singleton manages the current theme state.

---

## 14. Form & Validation Standards

### 14.1 Form Engine

VEDX uses a **declarative form engine** (`GenericFormPage`) driven by `FormFieldConfig` objects:

```dart
GenericFormPage(
  title: 'Create Feature',
  sections: [
    FormSection(title: 'Basic Info', fields: [
      AppTextFieldConfig(name: 'name', label: 'Name', isRequired: true),
      AppSelectionFieldConfig<Category>(
        name: 'category', label: 'Category',
        labelBuilder: (c) => c.label,
        items: Category.values,
      ),
    ]),
    FormSection(title: 'Details', fields: [
      AppDateFieldConfig(name: 'startDate', label: 'Start Date', ...),
      AppFilePickerFieldConfig(name: 'document', label: 'Document', ...),
    ]),
  ],
  initialValues: existingData?.toJson(),
  onSubmit: (values) => repository.create(values),
);
```

### 14.2 Available Form Field Types

| Type | Config Class | Renders |
|------|-------------|---------|
| Text input | `AppTextFieldConfig` | `AppTextField` |
| Selection/Dropdown | `AppSelectionFieldConfig<T>` | `AppDropdown` |
| Date picker | `AppDateFieldConfig` | `AppDatePicker` |
| Time picker | `AppTimeFieldConfig` | `AppTimePicker` |
| File picker | `AppFilePickerFieldConfig` | `AppFilePicker` |
| Toggle/Switch | `AppSwitchFieldConfig` | `AppToggle` |
| Section header | `AppSectionHeaderConfig` | `AppText.title` |
| Custom | `AppCustomFieldConfig` | Builder function |

### 14.3 Validation Rules

- Use `isRequired: true` on `FormFieldConfig` for mandatory fields.
- Use the `validator` callback for custom validation logic.
- Validators return `null` for valid, or an error message `String` for invalid.
- Form validation is section-aware for multi-step forms.
- Change detection is automatic — `GenericFormPage` compares current vs initial values.

---

## 15. Error Handling Standards

### 15.1 Layer-specific Error Handling

| Layer | Responsibility |
|-------|---------------|
| **ApiClient** | Parses HTTP errors, shows `AppSnackBar`, returns `ApiResponse.error(...)` |
| **Repository** | Returns `null` for not-found, throws `Exception` for unrecoverable errors |
| **Controller** | `try-catch` around repository calls; manages loading state in `finally` |
| **AuthInterceptor** | Handles 401 (force logout), 403 (pass through), 404 on active user (force logout) |

### 15.2 Controller Error Pattern

```dart
Future<void> loadData() async {
  try {
    isLoading.value = true;
    final response = await _repository.fetchData();
    if (!response.success) {
      AppSnackBar.showError(response.message);
      return;
    }
    // process success
  } catch (e) {
    AppSnackBar.showError(e.toString());
  } finally {
    isLoading.value = false;
  }
}
```

### 15.3 Error Display

- **SnackBars**: For transient errors (validation, network). Use `AppSnackBar.showError()`.
- **Full-page states**: For fatal errors (no data, permission denied). Use `AppStateWidget`.
- **Inline errors**: For field-level validation. Handled by form engine.

---

## 16. Loading & Empty State Standards

### 16.1 State Widget

Use `AppStateWidget` for standardized empty/error/permission states:

```dart
AppStateWidget(
  type: AppStateType.empty,      // or .error, .noPermission
  title: "No data found",
  subtitle: "Try adjusting filters",
  action: AppButton(onPressed: retry, label: "Retry"),
)
```

### 16.2 Loading Patterns

| Pattern | Use Case | Implementation |
|---------|----------|---------------|
| **Shimmer** | Initial list loading | `AppShimmerCard(quantity: 10)` |
| **Inline spinner** | Button/action loading | `Obx(() => isLoading ? Spinner : AppButton)` |
| **Full-screen overlay** | Form submission | `AppFullScreenLoading.show()` / `.hide()` |
| **Skeleton** | Card/tile placeholder | Skeletonizer package |
| **Pull-to-refresh** | List refresh | `RefreshIndicator` wrapping list |

### 16.3 State Priority (GenericListPage)

1. Initial loading → Shimmer
2. Error with empty list → Error state with retry
3. Empty (no loading, no items) → Empty state with refresh
4. Data → List items
5. Loading more → Bottom shimmer

---

## 17. File Naming Conventions

See [Section 4.1 — File Names](#41-file-names) for the complete reference table.

**Additional rules:**
- One class per file (except small helper classes tightly coupled to the main class).
- File name MUST match the primary class name in `snake_case`.
- Barrel exports (e.g., `design_system.dart`, `form.dart`) aggregate module exports.
- No `index.dart` files — use named barrel exports.

---

## 18. Dependency Management Rules

### 18.1 Dependency Categories

| Category | Examples | Rules |
|----------|---------|-------|
| **State Management** | `get` | Single source of truth. No mixing with Provider/Bloc |
| **Networking** | `dio`, `pretty_dio_logger` | All HTTP through `ApiClient` |
| **Storage** | `hive`, `hive_flutter`, `shared_preferences`, `flutter_secure_storage` | Hive for structured data, secure storage for sensitive keys |
| **UI/UX** | `google_fonts`, `flutter_svg`, `shimmer`, `lottie` | Use via design system, not directly |
| **Utilities** | `intl`, `uuid`, `logger` | Wrap in core utility classes |

### 18.2 Rules

1. **No ad-hoc packages**: Discuss before adding any new dependency.
2. **Version pinning**: Use caret syntax `^x.y.z` for all dependencies.
3. **Evaluate before adding**: Check package maintenance, popularity, and size.
4. **Wrap third-party**: Always wrap third-party packages behind an abstraction layer (e.g., `ApiClient` wraps Dio, `MyLogger` wraps `logger`).

---

## 19. Testing Standards

### 19.1 Testing Strategy

| Test Type | Scope | Tools | Target Coverage |
|-----------|-------|-------|-----------------|
| **Unit Tests** | Models, Utils, Repositories | `flutter_test`, `mocktail` | 80%+ |
| **Widget Tests** | Design system components, feature widgets | `flutter_test` | 60%+ |
| **Integration Tests** | Critical user flows (login, registration) | `flutter_test`, `integration_test` | Key flows |

### 19.2 Test File Placement

```
test/
  core/
    api/
      api_client_test.dart
    utils/
      json_utils_test.dart
  modules/
    global/
      identity/
        auth/
          data/
            auth_repository_test.dart
          presentation/
            login/
              login_controller_test.dart
```

### 19.3 Test Rules

1. Mirror the `lib/` directory structure in `test/`.
2. Every model MUST have `fromJson` round-trip tests.
3. Every repository MUST have mocked API response tests.
4. Every controller MUST have state transition tests.
5. Use `mocktail` for mocking dependencies.

---

## 20. Performance Guidelines

### 20.1 Widget Performance

- Use `const` constructors everywhere possible.
- Use `Obx` for fine-grained reactive rebuilds (not wrapping entire pages).
- Implement pagination with `PaginationController` — never load all data.
- Set `cacheExtent` on scroll views for smoother scrolling.
- Use `TweenAnimationBuilder` for list item entrance animations.

### 20.2 Startup Performance

The `main()` function follows a strict startup sequence:
1. **Critical-path** (blocking): Environment + Hive critical boxes (parallelized via `Future.wait`).
2. **Sync injections**: ApiClient, ThemeController.
3. **Session check**: Validate session before UI mount.
4. **UI mount**: `runApp()` — Time to First Frame (TTFF).
5. **Post-frame deferral**: Notifications, non-critical storage, socket connection.

### 20.3 Data Performance

- Use cursor-based pagination (never offset-based).
- Implement ETag HTTP caching via `CacheInterceptor`.
- Debounce search/filter changes (800ms default in `PaginationController`).
- Cancel stale requests using request IDs.

### 20.4 Image Performance

- Use `CachedNetworkImage` for all network images.
- Use `AppAvatar` component for user avatars (handles fallbacks).
- Compress images before upload via file processing utilities.

---

## 21. Security Guidelines

### 21.1 Authentication

- JWT tokens stored in Hive (encrypted box via `HiveEncryption`).
- Session management supports multi-account with independent sessions.
- Force logout on 401 (non-public routes) via `AuthInterceptor`.
- Device ID + Device Name sent on login/membership-switch for audit trail.

### 21.2 Authorization

- Bitmask-based permission system (`PermissionController`).
- Real-time permission updates via WebSocket (`auth:permissions:update`).
- Permission middleware for route-level guards.
- UI-level permission checks for conditional rendering.

### 21.3 Data Security

- `flutter_secure_storage` for encryption keys.
- Hive encryption for sensitive local data.
- No sensitive data in logs (debug-only logger).
- Environment variables via `.env` (never committed).

### 21.4 Network Security

- HTTPS enforced via backend.
- Public routes explicitly whitelisted in `AuthInterceptor`.
- Rate limiting handled server-side; client retries with exponential backoff.
- No raw `Dio` calls — everything goes through `ApiClient`.

---

## 22. Code Review Checklist

### Pre-Review (Self-Check)

- [ ] No raw colors, font sizes, or spacing values — all use design tokens.
- [ ] All imports are absolute (`package:vedx_frontend/...`).
- [ ] Controller has corresponding Binding.
- [ ] New page registered in `*_pages.dart` and `app_pages.dart`.
- [ ] New route added to `app_routes.dart`.
- [ ] Models use `JsonUtils` for all JSON parsing.
- [ ] Repository is the only class calling `ApiClient`.
- [ ] No business logic in page widgets.
- [ ] `const` constructors used wherever possible.
- [ ] No `print()` statements — use `MyLogger`.
- [ ] Loading, error, and empty states handled.
- [ ] `onClose()` disposes all controllers and streams.

### Review Criteria

- [ ] Follows the standard feature structure (data/presentation layers).
- [ ] No cross-module internal imports.
- [ ] Generic pages (`GenericListPage`, `GenericFormPage`) used where applicable.
- [ ] Design system components used instead of raw Flutter widgets.
- [ ] Permission checks applied for gated features.
- [ ] Error messages are user-friendly (not raw exception text).
- [ ] No hardcoded strings — use localization keys.

---

## 23. Refactoring Guidelines

### 23.1 When to Refactor

- Widget exceeds 300 lines → Extract sub-widgets.
- Same code pattern appears 3+ times → Extract to shared utility/widget.
- Controller mixes multiple concerns → Split into sub-controllers.
- Model parsing has inconsistencies → Standardize to `JsonUtils`.
- Direct `ApiClient` calls outside repository → Move to repository.

### 23.2 Refactoring Safety Rules

1. **Never refactor and add features simultaneously**.
2. **Test before and after** refactoring to verify behavior preservation.
3. **Refactor incrementally** — one module/feature at a time.
4. **Preserve public APIs** — change internal implementation, not external interfaces.
5. **Update imports** — use IDE refactoring tools to update all references.

### 23.3 Migration Priority

1. **High Priority**: Security issues, crash-causing bugs, broken patterns.
2. **Medium Priority**: Code duplication, naming inconsistencies, missing patterns.
3. **Low Priority**: Style improvements, minor optimizations, comment additions.

---

## 24. Rules for Future Development

### 24.1 Adding a New Feature Module

1. Create folder structure: `modules/<tier>/<domain>/<feature>/data/` + `presentation/`.
2. Create models in `data/models/`.
3. Create repository in `data/repositories/`.
4. Create endpoint paths in `core/api/api_endpoints/` (or use existing module endpoint).
5. Create controller, binding, page in `presentation/<sub_feature>/`.
6. Create `<feature>_pages.dart` for route registration.
7. Register routes in `app_pages.dart`.
8. Add route paths to `app_routes.dart`.

### 24.2 Adding a New Design System Component

1. Create component in `app/design_system/components/`.
2. Use `App` prefix for the class name.
3. Accept all customization via constructor parameters.
4. Use design tokens internally — never hardcode values.
5. Export via `design_system.dart` barrel file.
6. Document usage with dartdoc comments.

### 24.3 Adding a New Enum

1. Create file in `core/constants/enums/<concept>_enum.dart`.
2. Include `value` field matching the backend string.
3. Include `label` field for display text.
4. Include `color` and `icon` fields if used in UI.
5. Implement `static fromValue(String? v)` factory.

### 24.4 Technology Decisions

- **State Management**: GetX only. No mixing with Provider, Bloc, Riverpod.
- **HTTP Client**: Dio via ApiClient. No `http` package, no raw Dio.
- **Local Storage**: Hive for structured data, SharedPreferences for simple flags, FlutterSecureStorage for encryption keys.
- **Routing**: GetX named routing. No Navigator 2.0, no GoRouter.
- **Design System**: Internal design system only. No Material You overrides, no third-party UI kits.

---

*This document is the single source of truth for all frontend development standards on VEDX. Any deviation requires explicit approval and documentation.*
