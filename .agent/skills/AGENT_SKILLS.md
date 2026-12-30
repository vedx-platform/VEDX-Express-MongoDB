# VEDX Frontend — AI Agent Operating Manual

> **Purpose:** This document is the permanent operating manual for any AI agent working on the VEDX Flutter frontend codebase. Read this ENTIRELY before generating or modifying any code.

---

## 🧠 Core Identity

- **Platform:** VEDX — Next-generation multi-tenant educational platform
- **Frontend:** Flutter (Dart 3.11+), cross-platform (Android, iOS, Web)
- **State Management:** GetX (exclusively)
- **Architecture:** Feature-First Modular Clean Architecture
- **Design System:** Custom internal design system with tokens + atomic components

---

## 📐 Architecture Rules (MANDATORY)

### Project Layers

```
lib/
  app/           ← Root config: Design System, Routes, App widget
  core/          ← Shared infrastructure: API, Storage, Utils, Pagination, Permissions
  modules/       ← Feature modules (common, global, organization)
  debug/         ← Dev-only screens
```

### Module Tiers

| Tier | Path | Scope |
|------|------|-------|
| `common` | `modules/common/` | Cross-cutting UI (home, dashboard, chat, downloads) |
| `global` | `modules/global/` | Platform-wide (identity/auth, identity/user, social, gamification) |
| `organization` | `modules/organization/` | Org-scoped (access, academic, attendance, finance, etc.) |

### Dependency Flow

```
app/ ← core/ ← modules/
```

- ✅ `modules/` → imports from `core/` and `app/`
- ✅ `core/` → may import from `app/design_system/`
- ❌ `modules/` → NEVER import from other modules' internals
- ❌ `app/` → NEVER import from `modules/` (except `app_pages.dart`)

---

## 📂 Mandatory Feature Structure

**Every feature MUST follow this layout:**

```
<feature_name>/
  data/
    models/           ← Dart data classes (fromJson/toJson)
    repositories/     ← API calls via ApiClient
    enums/            ← Feature-specific enums (optional)
  presentation/
    <sub_feature>/
      <name>_binding.dart     ← GetX DI
      <name>_controller.dart  ← Business logic + reactive state
      <name>_page.dart        ← Widget tree
      widgets/                ← Sub-widgets (if page > 150 lines)
  <feature>_pages.dart        ← Route registration
```

**NEVER** deviate from this structure. If creating a new feature, replicate this exactly.

---

## 📏 Naming Rules (STRICT)

### Files

| Type | Pattern | Example |
|------|---------|---------|
| Page | `<feature>_page.dart` | `login_page.dart` |
| Controller | `<feature>_controller.dart` | `login_controller.dart` |
| Binding | `<feature>_binding.dart` | `login_binding.dart` |
| Repository | `<domain>_repository.dart` | `auth_repository.dart` |
| Model | `<entity>_<tier>_model.dart` | `user_full_model.dart` |
| Enum | `<concept>_enum.dart` | `account_status_enum.dart` |
| Pages registry | `<domain>_pages.dart` | `auth_pages.dart` |

### Classes

| Type | Pattern | Example |
|------|---------|---------|
| Page | `PascalCase` + `Page` | `LoginPage` |
| Controller | `PascalCase` + `Controller` | `LoginController` |
| Binding | `PascalCase` + `Binding` | `LoginBinding` |
| Repository | `PascalCase` + `Repository` | `AuthRepository` |
| Model | `PascalCase` + `Model` | `UserFullModel` |
| DS Component | `App` + `PascalCase` | `AppButton`, `AppCard` |
| DS Token | `App` + `PascalCase` | `AppColors`, `AppSpacing` |

### Variables

- `camelCase` for all variables: `isLoading`, `phoneNumber`
- `_camelCase` for private: `_socket`, `_cursor`
- `.obs` suffix for reactive: `final isLoading = false.obs`
- `is/has/can/should` prefix for booleans
- `on` prefix for callbacks: `onSubmit`, `onChanged`

### Imports

```dart
// ✅ ALWAYS absolute
import 'package:vedx_frontend/core/api/api_client.dart';

// ❌ NEVER relative (except same-folder siblings)
import '../../../core/api/api_client.dart';
```

---

## 🎨 Design System Rules (CRITICAL)

### NEVER Use Raw Values

```dart
// ❌ FORBIDDEN
Colors.blue
Color(0xFF1A73E8)
TextStyle(fontSize: 14)
EdgeInsets.all(16)
BorderRadius.circular(8)

// ✅ REQUIRED
AppColors.primary(context)
AppTextStyles.subtitle(context)
AppSpacing.md
AppRadius.md
AppShadows.sm
```

### ALWAYS Use App Components

```dart
// ❌ FORBIDDEN
Scaffold(...)
ElevatedButton(...)
TextField(...)
Text("hello", style: TextStyle(...))

// ✅ REQUIRED
AppScaffold(...)
AppButton(onPressed: ..., label: "Submit")
AppTextField(label: "Name", ...)
AppText.body("hello")
```

### Available Components

`AppButton`, `AppTextField`, `AppCard`, `AppChip`, `AppAvatar`, `AppDropdown`, `AppDatePicker`, `AppTimePicker`, `AppToggle`, `AppCheckbox`, `AppAlert`, `AppSnackBar`, `AppScaffold`, `AppAppBar`, `AppText`, `AppFilePicker`, `AppPopUp`, `AppProgressBar`, `AppCircularProgress`, `AppDivider`

### Available Tokens

- **Colors:** `AppColors.primary(ctx)`, `.surface(ctx)`, `.onPrimary(ctx)`, `.error(ctx)`, `.success(ctx)`, `.textSecondary(ctx)`, `.outline(ctx)`, `.onSurface(ctx)`
- **Spacing:** `AppSpacing.xs`, `.sm`, `.md`, `.lg`, `.xl`, `.iconSizeMd`
- **Typography:** `AppText.body()`, `.title()`, `.headlineSmall()`, `.caption()`, `AppTextStyles.subtitle(ctx)`
- **Radius:** `AppRadius.sm`, `.md`, `.lg`
- **Shadows:** `AppShadows.sm`, `.md`

---

## 🔄 State Management Rules

### Controller Template

```dart
class FeatureController extends GetxController {
  final FeatureRepository _repository;
  FeatureController(this._repository);

  // Reactive state
  final RxBool isLoading = false.obs;
  final RxList<Model> items = <Model>[].obs;

  // Text controllers
  final nameController = TextEditingController();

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

  Future<void> _loadData() async {
    try {
      isLoading.value = true;
      final response = await _repository.fetchData();
      if (!response.success) {
        AppSnackBar.showError(response.message);
        return;
      }
      // process data
    } catch (e) {
      AppSnackBar.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
```

### Binding Template

```dart
class FeatureBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FeatureRepository>(() => FeatureRepository());
    Get.lazyPut<FeatureController>(
      () => FeatureController(Get.find<FeatureRepository>()),
    );
  }
}
```

### Prohibitions

- ❌ `Get.put()` inside `build()` methods
- ❌ `setState()` for business logic
- ❌ Controllers without Bindings
- ❌ Business logic in page widgets
- ❌ `GetBuilder` — use `Obx()` only
- ❌ Direct service calls from pages — always go through controllers

---

## 🌐 API Integration Rules

### API Calls

```dart
// ALL API calls go through ApiClient.instance
final response = await ApiClient.instance.get('/path');
final response = await ApiClient.instance.post('/path', data: payload);
final response = await ApiClient.instance.patch('/path', data: payload);
final response = await ApiClient.instance.delete('/path');
```

### Repository Template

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

  Future<ApiResponse> create(Map<String, dynamic> data) async {
    return _api.post(FeatureEndpoints.create, data: data);
  }
}
```

### Rules

- ✅ Repositories are the ONLY classes that call `ApiClient`
- ✅ Repositories transform `ApiResponse` → typed models
- ✅ Use `PaginatedResponse.fromApi()` for list endpoints
- ❌ Never call `ApiClient` directly from controllers or pages
- ❌ Never parse JSON in controllers — that's the model's job

---

## 📦 Model Rules

### Model Tiers

| Tier | When to Use |
|------|------------|
| `Mini` | Dropdowns, references (id + name + 1-2 fields) |
| `List` | Table/card rows (summary fields) |
| `Public` | Public-facing profiles |
| `Full` | Detail views, edit forms (all fields) |

### Model Template

```dart
class FeatureModel {
  final String id;
  final String name;

  const FeatureModel({required this.id, required this.name});

  factory FeatureModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return FeatureModel(
      id: JsonUtils.getString(map, 'id') ?? '',
      name: JsonUtils.getString(map, 'name') ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
```

### Rules

- ✅ All fields `final`
- ✅ `const` constructor
- ✅ Use `JsonUtils` for ALL JSON parsing
- ✅ Enum fields: `EnumType.fromValue(JsonUtils.getString(map, 'field'))`
- ❌ No business logic in models
- ❌ No mutable fields

---

## 🔀 Routing Rules

### Adding a New Route

1. Add route path in `app_routes.dart` (extend `CrudRoutes` if CRUD)
2. Create `<feature>_pages.dart` with `GetPage` registrations
3. Add to `app_pages.dart` aggregate list
4. Each `GetPage` MUST have a `binding`

### Navigation

```dart
Get.toNamed(AppRoutes.feature.details(id));  // Push
Get.offNamed(AppRoutes.feature.list);         // Replace
Get.offAllNamed(AppRoutes.auth.login);        // Clear stack
Get.back(result: true);                       // Pop with result
```

---

## 🧱 Enum Rules

### Enum Template

```dart
enum FeatureStatus {
  active(value: "ACTIVE", label: "Active", color: AppColors.successLight, icon: Icons.check_circle),
  inactive(value: "INACTIVE", label: "Inactive", color: AppColors.neutral500, icon: Icons.pause_circle);

  final String value;
  final String label;
  final Color color;
  final IconData icon;

  const FeatureStatus({required this.value, required this.label, required this.color, required this.icon});

  static FeatureStatus fromValue(String? v) {
    return FeatureStatus.values.firstWhere((e) => e.value == v, orElse: () => FeatureStatus.active);
  }
}
```

### Placement

- **Global enums** → `core/constants/enums/`
- **Feature-specific enums** → `modules/<path>/data/enums/`

---

## 📋 Generic Pages — USE FIRST

**Before building ANY custom page, check if these templates apply:**

### GenericListPage<T>

Use for: Any paginated list with search, sorting, and filters.

```dart
GenericListPage<MemberModel>(
  title: "Members",
  controller: controller.pagination,
  itemBuilder: (context, item, index) => MemberTile(item: item),
  filters: [StatusFilter(onChanged: controller.onStatusChanged)],
  floatingActionButton: AppButton(onPressed: controller.goToAdd, label: "Add"),
)
```

### GenericFormPage

Use for: Any create/edit form (single-step or multi-step stepper).

```dart
GenericFormPage(
  title: "Create Member",
  sections: [
    FormSection(title: "Personal", fields: [...]),
    FormSection(title: "Academic", fields: [...]),
  ],
  initialValues: existingData?.toJson(),  // null for create mode
  onSubmit: (values) => repository.create(values),
)
```

---

## 🚨 Error Handling Rules

| Layer | Responsibility |
|-------|---------------|
| `ApiClient` | Parse HTTP errors → show `AppSnackBar` → return `ApiResponse.error()` |
| Repository | Return `null` or throw for failures |
| Controller | `try-catch` for UI state (stop loaders in `finally`) |
| `AuthInterceptor` | 401 → force logout, 403 → pass through |

---

## ✅ Do's

- ✅ Use `AppScaffold` for every page
- ✅ Use `const` constructors everywhere possible
- ✅ Dispose `TextEditingController` in `onClose()`
- ✅ Use `Obx(() => ...)` for reactive UI sections
- ✅ Use `PaginationController` for all lists
- ✅ Use `AppSnackBar.showError/showSuccess/showInfo` for toasts
- ✅ Use `MyLogger.info/warn/error` instead of `print`
- ✅ Use absolute imports everywhere
- ✅ Check `GenericListPage` and `GenericFormPage` before building custom pages
- ✅ Add new pages to route registration files
- ✅ Keep page widgets under 300 lines
- ✅ Keep individual widgets under 150 lines

## ❌ Don'ts

- ❌ Don't use raw `Colors.*` or hardcoded color values
- ❌ Don't use raw `TextStyle(fontSize: ...)` — use `AppText.*` or `AppTextStyles.*`
- ❌ Don't use `Scaffold` — use `AppScaffold`
- ❌ Don't use `print()` — use `MyLogger`
- ❌ Don't put API calls in controllers — use repositories
- ❌ Don't put business logic in page widgets
- ❌ Don't use `setState()` for business state
- ❌ Don't create controllers without bindings
- ❌ Don't import from other modules' internal files
- ❌ Don't use relative imports for cross-directory references
- ❌ Don't add dependencies without wrapping them
- ❌ Don't use `Navigator.push` — use `Get.toNamed`
- ❌ Don't mix state management solutions
- ❌ Don't hardcode strings — use localization keys

---

## ⚠️ Common Mistakes to Avoid

1. **Creating a custom list page** when `GenericListPage` would work.
2. **Creating a custom form page** when `GenericFormPage` would work.
3. **Using raw Flutter widgets** instead of `App*` design system components.
4. **Parsing JSON without `JsonUtils`** — leads to null pointer exceptions.
5. **Forgetting to register routes** in both `app_routes.dart` AND `app_pages.dart`.
6. **Missing `onClose()` disposal** — causes memory leaks.
7. **Placing enums in the wrong location** — global enums go in `core/constants/enums/`.
8. **Direct `ApiClient` calls from controllers** — always go through repositories.
9. **Importing from other modules' data layer** — violates module boundaries.
10. **Hardcoding spacing/colors** — always use design tokens.

---

## 🔄 Migration Guidelines

When migrating existing code to standards:

1. **One feature at a time** — never bulk-refactor.
2. **Preserve functionality** — refactor structure, not behavior.
3. **Test before and after** — verify no regressions.
4. **Update imports** — ensure all references are updated.
5. **Update route registrations** — if file paths change.

---

## ✔️ Review Checklist (Before Creating/Modifying Code)

- [ ] Feature structure follows `data/` + `presentation/` pattern
- [ ] Binding created and registered for every controller
- [ ] Routes added to `app_routes.dart` and `app_pages.dart`
- [ ] All API calls go through repository → ApiClient
- [ ] Models use `JsonUtils` for JSON parsing
- [ ] Design tokens used (no raw colors/spacing/fonts)
- [ ] `App*` components used (no raw Scaffold/Button/TextField)
- [ ] `const` constructors used where possible
- [ ] Loading, error, and empty states handled
- [ ] `onClose()` disposes all disposables
- [ ] No `print()` — using `MyLogger`
- [ ] Absolute imports used throughout
- [ ] No cross-module internal imports
- [ ] Generic pages considered before custom implementation

---

*This document is the authoritative operating manual for AI agents. Follow it exactly.*
