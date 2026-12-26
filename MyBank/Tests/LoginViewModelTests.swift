import XCTest
@testable import MyBank

@MainActor
final class LoginViewModelTests: XCTestCase {
    func testLoginWithEmptyEmailShowsError() async {
        let vm = LoginViewModel(authService: MockAuthService(), biometricService: MockBiometricService())
        vm.email = ""
        vm.password = "Password123!"

        let user = await vm.login()

        XCTAssertNil(user)
        XCTAssertNotNil(vm.errorMessage)
    }

    func testLoginWithInvalidEmailShowsError() async {
        let vm = LoginViewModel(authService: MockAuthService(), biometricService: MockBiometricService())
        vm.email = "invalid-email"
        vm.password = "Password123!"

        let user = await vm.login()

        XCTAssertNil(user)
        XCTAssertEqual(vm.errorMessage, ValidationError.invalidEmail.errorDescription)
    }

    func testLoginWithValidCredentialsSucceeds() async {
        let authService = MockAuthService()
        let vm = LoginViewModel(authService: authService, biometricService: MockBiometricService())
        vm.fillDemoCredentials()

        let user = await vm.login()

        XCTAssertNotNil(user)
        XCTAssertNil(vm.errorMessage)
    }

    func testLoginFailureSetsErrorMessage() async {
        let authService = MockAuthService()
        authService.shouldFailLogin = true
        let vm = LoginViewModel(authService: authService, biometricService: MockBiometricService())
        vm.fillDemoCredentials()

        let user = await vm.login()

        XCTAssertNil(user)
        XCTAssertNotNil(vm.errorMessage)
    }
}
