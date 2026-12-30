import 'package:get/get.dart';
import 'package:vedx_frontend/core/api/api_client.dart';
import 'package:vedx_frontend/core/services/permission_service.dart';

import 'package:vedx_frontend/core/files/data/repositories/file_api_repository.dart';
import 'package:vedx_frontend/core/files/data/services/storage_transfer_service.dart';
import 'package:vedx_frontend/core/files/domain/repositories/i_file_api_repository.dart';
import 'package:vedx_frontend/core/files/domain/services/i_file_transfer_service.dart';
import 'package:vedx_frontend/features/downloads/services/download_service.dart';
import 'package:vedx_frontend/core/files/services/upload_service.dart';
import 'package:vedx_frontend/features/auth/data/repositories/auth_repository.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/campus/data/repositories/campus_repository.dart';
import 'package:vedx_frontend/features/campus/domain/repositories/i_campus_repository.dart';
import 'package:vedx_frontend/features/academic_period/data/repositories/academic_period_repository.dart';
import 'package:vedx_frontend/features/academic_period/domain/repositories/i_academic_period_repository.dart';
import 'package:vedx_frontend/features/membership/data/repositories/membership_repository.dart';
import 'package:vedx_frontend/features/membership/domain/repositories/i_membership_repository.dart';
import 'package:vedx_frontend/features/organization/data/repositories/organization_repository.dart';
import 'package:vedx_frontend/features/organization/domain/repositories/i_organization_repository.dart';
import 'package:vedx_frontend/features/permission/data/repositories/permission_repository.dart';
import 'package:vedx_frontend/features/permission/domain/repositories/i_permission_repository.dart';
import 'package:vedx_frontend/features/role/data/repositories/role_repository.dart';
import 'package:vedx_frontend/features/role/domain/repositories/i_role_repository.dart';
import 'package:vedx_frontend/features/user/data/repositories/user_repository.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';

/// Permanent Global Dependency Injection Setup for VEDX.
class InitialBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiClient>(ApiClient.instance, permanent: true);

    Get.put<PermissionService>(PermissionService(), permanent: true);

    Get.put<IAuthRepository>(AuthRepository(), permanent: true);
    Get.put<IUserRepository>(UserRepository(), permanent: true);
    Get.put<IOrganizationRepository>(OrganizationRepository(), permanent: true);
    Get.put<ICampusRepository>(CampusRepository(), permanent: true);
    Get.put<IAcademicPeriodRepository>(
      AcademicPeriodRepository(),
      permanent: true,
    );
    Get.put<IRoleRepository>(RoleRepository(), permanent: true);
    Get.put<IMembershipRepository>(MembershipRepository(), permanent: true);
    Get.put<IPermissionRepository>(PermissionRepository(), permanent: true);
    Get.lazyPut<IFileApiRepository>(
      () => FileApiRepository.instance,
      fenix: true,
    );
    Get.lazyPut<IFileTransferService>(
      () => StorageTransferService.instance,
      fenix: true,
    );
    Get.lazyPut<DownloadService>(
      () => DownloadService(
        Get.find<IFileApiRepository>(),
        Get.find<IFileTransferService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<UploadService>(
      () => UploadService(
        Get.find<IFileApiRepository>(),
        Get.find<IFileTransferService>(),
      ),
      fenix: true,
    );
  }
}
