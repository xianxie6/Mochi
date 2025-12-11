//
//  PetCustomizationViewController.swift
//  Mochi
//
//  宠物外观自定义界面 - 2.0版本
//

import UIKit

class PetCustomizationViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // 预览区域
    private let previewContainerView = UIView()
    private let petPreviewImageView = UIImageView()
    
    // 身体颜色选择
    private let colorSectionTitle = UILabel()
    private let colorStackView = UIStackView()
    
    // 耳朵类型选择
    private let earSectionTitle = UILabel()
    private let earStackView = UIStackView()
    
    // 保存按钮
    private let saveButton = UIButton(type: .system)
    
    // MARK: - Properties
    private let petManager = PetManager.shared
    private var selectedBodyColor: PetBodyColor
    private var selectedEarType: PetEarType
    
    // MARK: - Lifecycle
    init() {
        let pet = PetManager.shared.currentPet
        selectedBodyColor = pet.bodyColor
        selectedEarType = pet.earType
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        updatePreview()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = Colors.mintGreen
        title = "外观定制"
        
        // 导航栏
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeButtonTapped)
        )
        
        // ScrollView
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // 预览区域
        setupPreviewArea()
        
        // 身体颜色选择
        setupColorSelection()
        
        // 耳朵类型选择
        setupEarSelection()
        
        // 保存按钮
        setupSaveButton()
    }
    
    private func setupPreviewArea() {
        previewContainerView.translatesAutoresizingMaskIntoConstraints = false
        previewContainerView.backgroundColor = .white
        previewContainerView.layer.cornerRadius = 20
        previewContainerView.addSoftShadow()
        contentView.addSubview(previewContainerView)
        
        petPreviewImageView.translatesAutoresizingMaskIntoConstraints = false
        petPreviewImageView.contentMode = .scaleAspectFit
        petPreviewImageView.loadGif(name: "cat_idle")
        previewContainerView.addSubview(petPreviewImageView)
    }
    
    private func setupColorSelection() {
        colorSectionTitle.translatesAutoresizingMaskIntoConstraints = false
        colorSectionTitle.text = "身体颜色"
        colorSectionTitle.font = Fonts.title
        colorSectionTitle.textColor = Colors.deepTeal
        contentView.addSubview(colorSectionTitle)
        
        colorStackView.translatesAutoresizingMaskIntoConstraints = false
        colorStackView.axis = .horizontal
        colorStackView.distribution = .fillEqually
        colorStackView.spacing = Layout.spacingMedium
        contentView.addSubview(colorStackView)
        
        // 创建颜色按钮
        let colors: [PetBodyColor] = [.orange, .gray, .white, .black, .brown, .calico]
        for color in colors {
            let button = createColorButton(color: color)
            colorStackView.addArrangedSubview(button)
        }
    }
    
    private func createColorButton(color: PetBodyColor) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = UIColor(hex: color.hexColor)
        button.layer.cornerRadius = 30
        button.layer.borderWidth = selectedBodyColor == color ? 3 : 1
        button.layer.borderColor = selectedBodyColor == color ? Colors.softPurple.cgColor : Colors.lightGray.cgColor
        button.addTarget(self, action: #selector(colorButtonTapped(_:)), for: .touchUpInside)
        button.tag = color.hashValue
        
        // 存储颜色信息
        objc_setAssociatedObject(button, "bodyColor", color, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        
        return button
    }
    
    private func setupEarSelection() {
        earSectionTitle.translatesAutoresizingMaskIntoConstraints = false
        earSectionTitle.text = "耳朵类型"
        earSectionTitle.font = Fonts.title
        earSectionTitle.textColor = Colors.deepTeal
        contentView.addSubview(earSectionTitle)
        
        earStackView.translatesAutoresizingMaskIntoConstraints = false
        earStackView.axis = .horizontal
        earStackView.distribution = .fillEqually
        earStackView.spacing = Layout.spacingMedium
        contentView.addSubview(earStackView)
        
        // 创建耳朵类型按钮
        let earTypes: [PetEarType] = [.normal, .pointy, .round, .floppy]
        for earType in earTypes {
            let button = createEarButton(earType: earType)
            earStackView.addArrangedSubview(button)
        }
    }
    
    private func createEarButton(earType: PetEarType) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(earType.emoji, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 32)
        button.backgroundColor = .white
        button.layer.cornerRadius = 30
        button.layer.borderWidth = selectedEarType == earType ? 3 : 1
        button.layer.borderColor = selectedEarType == earType ? Colors.softPurple.cgColor : Colors.lightGray.cgColor
        button.addTarget(self, action: #selector(earButtonTapped(_:)), for: .touchUpInside)
        button.tag = earType.hashValue
        
        // 存储耳朵类型信息
        objc_setAssociatedObject(button, "earType", earType, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        
        return button
    }
    
    private func setupSaveButton() {
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.setTitle("保存外观", for: .normal)
        saveButton.titleLabel?.font = Fonts.title
        saveButton.backgroundColor = Colors.softPurple
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 16
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        contentView.addSubview(saveButton)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // 预览区域
            previewContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: Layout.spacingLarge),
            previewContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingLarge),
            previewContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingLarge),
            previewContainerView.heightAnchor.constraint(equalToConstant: 250),
            
            petPreviewImageView.centerXAnchor.constraint(equalTo: previewContainerView.centerXAnchor),
            petPreviewImageView.centerYAnchor.constraint(equalTo: previewContainerView.centerYAnchor),
            petPreviewImageView.widthAnchor.constraint(equalToConstant: 200),
            petPreviewImageView.heightAnchor.constraint(equalToConstant: 200),
            
            // 身体颜色
            colorSectionTitle.topAnchor.constraint(equalTo: previewContainerView.bottomAnchor, constant: Layout.spacingXLarge),
            colorSectionTitle.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingLarge),
            
            colorStackView.topAnchor.constraint(equalTo: colorSectionTitle.bottomAnchor, constant: Layout.spacingMedium),
            colorStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingLarge),
            colorStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingLarge),
            colorStackView.heightAnchor.constraint(equalToConstant: 60),
            
            // 耳朵类型
            earSectionTitle.topAnchor.constraint(equalTo: colorStackView.bottomAnchor, constant: Layout.spacingXLarge),
            earSectionTitle.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingLarge),
            
            earStackView.topAnchor.constraint(equalTo: earSectionTitle.bottomAnchor, constant: Layout.spacingMedium),
            earStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingLarge),
            earStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingLarge),
            earStackView.heightAnchor.constraint(equalToConstant: 60),
            
            // 保存按钮
            saveButton.topAnchor.constraint(equalTo: earStackView.bottomAnchor, constant: Layout.spacingXLarge),
            saveButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingLarge),
            saveButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingLarge),
            saveButton.heightAnchor.constraint(equalToConstant: 50),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Layout.spacingLarge)
        ])
    }
    
    // MARK: - Actions
    @objc private func colorButtonTapped(_ sender: UIButton) {
        guard let color = objc_getAssociatedObject(sender, "bodyColor") as? PetBodyColor else { return }
        
        selectedBodyColor = color
        updateColorButtons()
        updatePreview()
    }
    
    @objc private func earButtonTapped(_ sender: UIButton) {
        guard let earType = objc_getAssociatedObject(sender, "earType") as? PetEarType else { return }
        
        selectedEarType = earType
        updateEarButtons()
        updatePreview()
    }
    
    @objc private func saveButtonTapped() {
        let pet = petManager.currentPet
        pet.bodyColor = selectedBodyColor
        pet.earType = selectedEarType
        petManager.savePetState()
        
        HapticManager.shared.playHaptic(.medium)
        
        let alert = UIAlertController(title: "保存成功", message: "外观已更新！", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
            self?.dismiss(animated: true)
        })
        present(alert, animated: true)
    }
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    // MARK: - Update UI
    private func updateColorButtons() {
        for view in colorStackView.arrangedSubviews {
            if let button = view as? UIButton,
               let color = objc_getAssociatedObject(button, "bodyColor") as? PetBodyColor {
                button.layer.borderWidth = selectedBodyColor == color ? 3 : 1
                button.layer.borderColor = selectedBodyColor == color ? Colors.softPurple.cgColor : Colors.lightGray.cgColor
            }
        }
    }
    
    private func updateEarButtons() {
        for view in earStackView.arrangedSubviews {
            if let button = view as? UIButton,
               let earType = objc_getAssociatedObject(button, "earType") as? PetEarType {
                button.layer.borderWidth = selectedEarType == earType ? 3 : 1
                button.layer.borderColor = selectedEarType == earType ? Colors.softPurple.cgColor : Colors.lightGray.cgColor
            }
        }
    }
    
    private func updatePreview() {
        // 更新预览（这里可以根据外观属性调整显示）
        petPreviewImageView.loadGif(name: "cat_idle")
    }
}



