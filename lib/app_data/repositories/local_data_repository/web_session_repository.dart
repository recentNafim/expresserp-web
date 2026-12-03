import '../../models/company_model.dart';
import '../../models/user_info_model.dart';
import 'local_data_repository.dart';

/// In-memory browser session. Reload requires login again.
/// This cache is not a server-side authentication or authorization boundary.
class WebSessionRepository implements LocalDataRepository {
  UserInfoModel? _user;
  CompanyModel? _company;

  @override
  Future<void> saveUserToLocal({required UserInfoModel userInfoModel}) async {
    _user = userInfoModel.copyWith(id: 1);
  }

  @override
  Future<UserInfoModel?> getLoggedUser() async => _user;

  @override
  Future<void> clearUserFrmLocal() async {
    _user = null;
  }

  @override
  Future<void> saveCompanyToLocal({required CompanyModel comModel}) async {
    _company = comModel.copyWith(id: 1);
  }

  @override
  Future<CompanyModel?> getCompany() async => _company;

  @override
  Future<void> clearCompanyFrmLocal() async {
    _company = null;
  }
}
