import UIKit

protocol TrackerAttributesCollectionViewControllerDelegateProtocol: AnyObject {
    func didSelectEmoji(_ emoji: String)
    func didSelectColor(_ color: UIColor)
}
