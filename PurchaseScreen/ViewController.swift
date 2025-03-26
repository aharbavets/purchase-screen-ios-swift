import UIKit

class ScalableCollectionViewLayout: UICollectionViewFlowLayout {
    private let activeDistance: CGFloat = 200
    private let zoomFactor: CGFloat = 0.2

    override func prepare() {
        super.prepare()
        guard let collectionView = collectionView else { return }

        // Center of the collection view
        let centerX = collectionView.bounds.midX

        // Iterate through all items to apply transforms
        collectionView.visibleCells.forEach { cell in
            let offsetX = abs(cell.center.x - centerX)

            // Calculate scale based on distance from center
            let normalizedOffset = offsetX / activeDistance
            let scale = 1.0 - min(normalizedOffset, 1.0) * zoomFactor

            UIView.animate(withDuration: 0.2) {
                cell.transform = CGAffineTransform(scaleX: scale, y: scale)
            }
        }
    }

    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        // Ensure layout updates as user scrolls
        return true
    }
}


class ViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupView()
    }

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Upgrade Your Subscription"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textAlignment = .left
        return label
    }()
    
    private let listItems: [(icon: UIImage?, text: String)] = [
        (UIImage(systemName: "star"), "Lorem ipsum dolor sit."),
        (UIImage(systemName: "bell.fill"), "Eiusmod tempor incididunt."),
        (UIImage(systemName: "cloud.fill"), "Minim veniam, quis nostrud."),
        (UIImage(systemName: "gearshape"), "Irure dolor in reprehenderit."),
        (UIImage(systemName: "moon.fill"), "Sint occaecat cupidatat non."),
        (UIImage(systemName: "heart.fill"), "Curabitur pretium tincidunt lacus."),
        (UIImage(systemName: "paperplane.fill"), "Vivamus vel nulla eget."),
    ]

    private lazy var listStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 40
        stackView.alignment = .leading
        
        stackView.setContentHuggingPriority(.defaultHigh, for: .vertical)
        stackView.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        
        return stackView
    }()

    private lazy var collectionView: UICollectionView = {
        let layout = ScalableCollectionViewLayout()
        layout.scrollDirection = .horizontal // Key step: Set scroll direction to horizontal
                
        layout.minimumInteritemSpacing = 10 // Space between items
        layout.minimumLineSpacing = 10 // Space between lines (rows/columns)
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16) // Padding
        layout.itemSize = CGSize(width: 150, height: 200)
                

        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.dataSource = self
        cv.delegate = self
        cv.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "ItemCell")
        cv.translatesAutoresizingMaskIntoConstraints = false
        
        cv.setContentHuggingPriority(.defaultLow, for: .vertical)
        cv.setContentCompressionResistancePriority(.defaultLow, for: .vertical)

        return cv
    }()

    private lazy var continueButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Continue", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 25
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(continueButtonTapped), for: .touchUpInside)
        return button
    }()

    private lazy var statsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false

        let usersLabel = UILabel()
        usersLabel.text = "Thousands of users"
        usersLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        usersLabel.textColor = .darkGray

        let ratingLabel = UILabel()
        ratingLabel.text = "High ratings in app stores"
        ratingLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        ratingLabel.textColor = .darkGray

        stackView.addArrangedSubview(usersLabel)
        stackView.addArrangedSubview(ratingLabel)

        return stackView
    }()
    
    private func setupView() {
        collectionView.register(PricingPlanCell.self, forCellWithReuseIdentifier: PricingPlanCell.identifier)

        view.addSubview(titleLabel)
        view.addSubview(listStackView)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        listStackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: 20),
            
            listStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            listStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            listStackView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: 20)
        ])
        
        createUpgradeItems()

        view.backgroundColor = .white

        view.addSubview(collectionView)
        view.addSubview(continueButton)
        view.addSubview(statsStackView)

        let constraints: [NSLayoutConstraint] = [
           // Collection View Constraints
           collectionView.topAnchor.constraint(equalTo: listStackView.bottomAnchor),
           collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
           collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
           collectionView.bottomAnchor.constraint(equalTo: continueButton.topAnchor, constant: -20),

           // Continue Button Constraints
           continueButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
           continueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
           continueButton.bottomAnchor.constraint(equalTo: statsStackView.topAnchor, constant: -20),
           continueButton.heightAnchor.constraint(equalToConstant: 50),

           // Stats Stack View Constraints
           statsStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
           statsStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
           statsStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
           statsStackView.heightAnchor.constraint(equalToConstant: 50),
       ]

        NSLayoutConstraint.activate(constraints)
    }
    
    private func createUpgradeItems() {
        for item in listItems {
            let itemView = createUpgradeItemView(icon: item.icon, text: item.text)
            listStackView.addArrangedSubview(itemView)
        }
    }
    
    private func createUpgradeItemView(icon: UIImage?, text: String) -> UIView {
        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.setContentHuggingPriority(.defaultLow, for: .vertical)
        containerView.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)

        let iconImageView = UIImageView(image: icon)
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.tintColor = .systemBlue
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.setContentHuggingPriority(.defaultHigh, for: .vertical)
        iconImageView.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        
        let textLabel = UILabel()
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        textLabel.text = text
        textLabel.font = UIFont.systemFont(ofSize: 16)
        textLabel.setContentHuggingPriority(.defaultHigh, for: .vertical)
        textLabel.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)

        containerView.addSubview(iconImageView)
        containerView.addSubview(textLabel)
        
        NSLayoutConstraint.activate([
            containerView.heightAnchor.constraint(equalToConstant: 10),
            
            iconImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            textLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            textLabel.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            textLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor)
        ])
        
        return containerView
    }
                
    // MARK: - UICollectionView DataSource
    @objc func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 5 // Example number of items
    }
    
    @objc func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PricingPlanCell.identifier, for: indexPath)
        cell.backgroundColor = .systemBlue.withAlphaComponent(0.2)
        cell.layer.cornerRadius = 10
        return cell
    }
    
    // MARK: - UICollectionViewDelegateFlowLayout
    @objc func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 200, height: 200)
    }
    
    @objc func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    @objc func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
    }
    
    // MARK: - Button Action
    @objc private func continueButtonTapped() {
        // Handle continue button tap
        print("Continue button tapped")
    }
}

