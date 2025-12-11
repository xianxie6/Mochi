//
//  CollectionViewController.swift
//  Mochi
//
//  收藏图鉴界面 - 2.0版本
//

import UIKit

class CollectionViewController: UIViewController {
    
    // MARK: - UI Components
    private let collectionView: UICollectionView
    private let emptyStateLabel = UILabel()
    
    // MARK: - Properties
    private let collectionManager = CollectionManager.shared
    private let adventureManager = AdventureManager.shared
    private var allItems: [AdventureItem] = []
    private var collectedItems: [AdventureItem] = []
    
    // MARK: - Lifecycle
    init() {
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 100, height: 120)
        layout.minimumInteritemSpacing = 16
        layout.minimumLineSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadData()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = Colors.mintGreen
        title = "收藏图鉴"
        
        // 导航栏
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeButtonTapped)
        )
        
        // CollectionView
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(CollectionItemCell.self, forCellWithReuseIdentifier: "CollectionItemCell")
        view.addSubview(collectionView)
        
        // 空状态提示
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.text = "还没有收集到任何物品\n快去冒险吧！"
        emptyStateLabel.font = Fonts.body
        emptyStateLabel.textColor = Colors.neutralGray
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.numberOfLines = 0
        emptyStateLabel.isHidden = true
        view.addSubview(emptyStateLabel)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func loadData() {
        allItems = adventureManager.getAllItems()
        collectedItems = collectionManager.getCollectedItemsDetails()
        
        emptyStateLabel.isHidden = !collectedItems.isEmpty
        collectionView.reloadData()
    }
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
}

// MARK: - UICollectionViewDataSource
extension CollectionViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return allItems.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionItemCell", for: indexPath) as! CollectionItemCell
        let item = allItems[indexPath.item]
        let isCollected = collectionManager.hasItem(item.id)
        cell.configure(with: item, isCollected: isCollected)
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension CollectionViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = allItems[indexPath.item]
        let isCollected = collectionManager.hasItem(item.id)
        
        let alert = UIAlertController(
            title: item.name,
            message: isCollected ? item.description : "尚未收集到此物品",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - CollectionItemCell
class CollectionItemCell: UICollectionViewCell {
    private let emojiLabel = UILabel()
    private let nameLabel = UILabel()
    private let rarityLabel = UILabel()
    private let lockOverlay = UIView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12
        contentView.addSoftShadow()
        
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        emojiLabel.font = .systemFont(ofSize: 48)
        emojiLabel.textAlignment = .center
        contentView.addSubview(emojiLabel)
        
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = Fonts.caption
        nameLabel.textColor = Colors.deepTeal
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 2
        contentView.addSubview(nameLabel)
        
        rarityLabel.translatesAutoresizingMaskIntoConstraints = false
        rarityLabel.font = .systemFont(ofSize: 10)
        rarityLabel.textAlignment = .center
        contentView.addSubview(rarityLabel)
        
        lockOverlay.translatesAutoresizingMaskIntoConstraints = false
        lockOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        lockOverlay.layer.cornerRadius = 12
        lockOverlay.isHidden = true
        contentView.addSubview(lockOverlay)
        
        let lockIcon = UILabel()
        lockIcon.text = "🔒"
        lockIcon.font = .systemFont(ofSize: 32)
        lockIcon.textAlignment = .center
        lockIcon.translatesAutoresizingMaskIntoConstraints = false
        lockOverlay.addSubview(lockIcon)
        
        NSLayoutConstraint.activate([
            emojiLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            emojiLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            nameLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            
            rarityLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            rarityLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            rarityLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            rarityLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -4),
            
            lockOverlay.topAnchor.constraint(equalTo: contentView.topAnchor),
            lockOverlay.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            lockOverlay.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            lockOverlay.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            lockIcon.centerXAnchor.constraint(equalTo: lockOverlay.centerXAnchor),
            lockIcon.centerYAnchor.constraint(equalTo: lockOverlay.centerYAnchor)
        ])
    }
    
    func configure(with item: AdventureItem, isCollected: Bool) {
        emojiLabel.text = item.emoji
        nameLabel.text = item.name
        rarityLabel.text = item.rarity.rawValue
        rarityLabel.textColor = UIColor(hex: item.rarity.color)
        
        lockOverlay.isHidden = isCollected
        contentView.alpha = isCollected ? 1.0 : 0.5
    }
}



