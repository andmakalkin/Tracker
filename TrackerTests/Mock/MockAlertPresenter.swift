import UIKit
@testable import Tracker

final class MockAlertPresenter: AlertPresenterProtocol {
    func show(in viewController: UIViewController, model: AlertModel) { }
}
