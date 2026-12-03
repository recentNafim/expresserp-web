import 'package:flutter_test/flutter_test.dart';
import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/web_session_repository.dart';

void main() {
  test('web session matches repository contract without persistence', () async {
    final repository = WebSessionRepository();
    expect(await repository.getLoggedUser(), isNull);
    expect(await repository.getCompany(), isNull);
    await repository.saveCompanyToLocal(
      comModel: CompanyModel(baseUrl: 'https://example.com', comName: 'Test'),
    );
    await repository.saveUserToLocal(
      userInfoModel: UserInfoModel(
        userId: '1', userName: 'Test', mobileNo: '',
        userDesg: '', userDept: '',
      ),
    );
    expect((await repository.getLoggedUser())?.id, 1);
    expect((await repository.getCompany())?.comName, 'Test');
    final fresh = WebSessionRepository();
    expect(await fresh.getLoggedUser(), isNull);
    expect(await fresh.getCompany(), isNull);
    await repository.clearUserFrmLocal();
    expect(await repository.getLoggedUser(), isNull);
    expect(await repository.getCompany(), isNotNull);
    await repository.clearCompanyFrmLocal();
    expect(await repository.getCompany(), isNull);
  });
}
