import UIKit
import RswiftResources

final class SearchTextFieldViewController: UIViewController {
    
    // MARK: - Delegate
    weak var delegate: SearchTextFieldViewControllerDelegateProtocol?
    
    // MARK: - UI Elements
    private lazy var horizontalStackView = UIStackView()
    private lazy var searchTextField = UISearchTextField()
    private lazy var cancelButton = UIButton(type: .system)
    
    // MARK: - State
    private var inputText: String = ""
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        searchTextField.delegate = self
        
        setupView()
    }
    
    // MARK: - UI Setup
    private func setupView() {
        view.backgroundColor = .clear
        
        setupHorizontalStackView()
        setupSearchTextField()
        setupCancelButton()
    }
    
    private func setupHorizontalStackView() {
        horizontalStackView.axis = .horizontal
        horizontalStackView.alignment = .center
        horizontalStackView.distribution = .fill
        horizontalStackView.spacing = 5
        
        view.addSubview(horizontalStackView)
        horizontalStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            horizontalStackView.topAnchor.constraint(
                equalTo: view.topAnchor
            ),
            horizontalStackView.leadingAnchor.constraint(
                equalTo: view.leadingAnchor
            ),
            horizontalStackView.trailingAnchor.constraint(
                equalTo: view.trailingAnchor
            ),
            horizontalStackView.bottomAnchor.constraint(
                equalTo: view.bottomAnchor
            ),
        ])
    }
    
    private func setupSearchTextField() {
        searchTextField.addTarget(
            self,
            action: #selector(searchTextDidChange),
            for: .editingChanged
        )
        
        searchTextField.backgroundColor = .ypSearchBar
        searchTextField.leftView?.tintColor = .ypGray
        
        searchTextField.attributedPlaceholder = NSAttributedString(
            string: R.string.localizable.trackersSearchPlaceholder(),
            attributes: [
                .font: UIFont.systemFont(ofSize: 17, weight: .regular),
                .foregroundColor: UIColor.ypGray
            ]
        )
        
        searchTextField.clearButtonMode = .whileEditing
        searchTextField.keyboardType = .default
        searchTextField.returnKeyType = .search
        
        searchTextField.borderStyle = .none
        searchTextField.layer.cornerRadius = 10
        searchTextField.layer.masksToBounds = true
        
        horizontalStackView.addArrangedSubview(searchTextField)
        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            searchTextField.heightAnchor.constraint(
                equalToConstant: 36
            ),
        ])
    }
    
    private func setupCancelButton() {
        cancelButton.addTarget(
            self,
            action: #selector(cancelButtonDidTap),
            for: .touchUpInside
        )
        
        cancelButton.setTitle(R.string.localizable.globalButtonCancel(), for: .normal)
        cancelButton.setTitleColor(.ypBlue, for: .normal)
        cancelButton.titleLabel?.font = UIFont.systemFont(
            ofSize: 17,
            weight: .regular
        )
        
        cancelButton.isHidden = true
        cancelButton.alpha = 0
        
        cancelButton.setContentHuggingPriority(
            .required,
            for: .horizontal
        )
        cancelButton.setContentCompressionResistancePriority(
            .required,
            for: .horizontal
        )
        
        horizontalStackView.addArrangedSubview(cancelButton)
    }
    
    // MARK: - Actions
    @objc private func searchTextDidChange() {
        updateInputText(searchTextField.text ?? "")
    }

    @objc private func cancelButtonDidTap() {
        searchTextField.text = ""
        searchTextField.resignFirstResponder()
        
        updateInputText("")
        setCancelButtonHidden(true)
    }

    // MARK: - Public Methods
    func hideKeyboard() {
        searchTextField.resignFirstResponder()
        
        let trimmedInputText = inputText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        if trimmedInputText.isEmpty {
            searchTextField.text = ""
            updateInputText("")
            setCancelButtonHidden(true)
        }
    }

    // MARK: - Data Updates
    private func updateInputText(_ text: String) {
        guard inputText != text else {
            return
        }
        
        inputText = text
        delegate?.didChangeInputText(text)
    }
    
    // MARK: - Content State
    private func setCancelButtonHidden(_ isHidden: Bool) {
        guard cancelButton.isHidden != isHidden else {
            return
        }
        
        if isHidden {
            UIView.animate(
                withDuration: 0.25,
                delay: 0,
                options: [.curveEaseInOut]
            ) {
                self.cancelButton.alpha = 0
                self.cancelButton.isHidden = true
                self.view.layoutIfNeeded()
            }
        } else {
            cancelButton.alpha = 0
            cancelButton.isHidden = false
            
            UIView.animate(
                withDuration: 0.25,
                delay: 0,
                options: [.curveEaseInOut]
            ) {
                self.cancelButton.alpha = 1
                self.view.layoutIfNeeded()
            }
        }
    }
}

// MARK: - UISearchTextFieldDelegate
extension SearchTextFieldViewController: UISearchTextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        hideKeyboard()
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        setCancelButtonHidden(false)
    }
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        updateInputText("")
        return true
    }
}
