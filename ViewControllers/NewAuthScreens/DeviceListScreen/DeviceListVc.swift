//
//  DeviceListVc.swift
//  Vs_GradItCollege
//

import UIKit

/// Shown when the device limit is reached during login. Lists the signed-in devices and lets
/// the user remove one, which signs that device out and completes login on this device.
class DeviceListVc: UIViewController {

    @IBOutlet weak var contentStackView: UIStackView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var subtitleLbl: UILabel!
    @IBOutlet weak var usageCardView: UIView!
    @IBOutlet weak var usageIconImg: UIImageView!
    @IBOutlet weak var usageLbl: UILabel!
    @IBOutlet weak var usageProgressView: UIProgressView!
    @IBOutlet weak var sectionLbl: UILabel!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var tableViewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var footerLbl: UILabel!

    var devices: [DeviceModel] = []
    var mobileNumber: String?
    var password: String?
    var otp: String?
    /// Maximum devices allowed for the account. Defaults to the number of devices returned,
    /// since this screen is only shown once the limit has been reached.
    var deviceLimit: Int?

    private var isRemoving = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        updateUsage()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // The table sits inside a scroll view, so size it to fit all rows.
        let height = tableView.contentSize.height
        if tableViewHeightConstraint.constant != height {
            tableViewHeightConstraint.constant = height
        }
    }

    // MARK: Setup

    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground

        contentStackView.setCustomSpacing(24, after: subtitleLbl)
        contentStackView.setCustomSpacing(32, after: usageCardView)
        contentStackView.setCustomSpacing(8, after: sectionLbl)
        contentStackView.setCustomSpacing(16, after: tableView)

        titleLbl.text = "Your Devices"
        titleLbl.font = .systemFont(ofSize: 28, weight: .bold)
        titleLbl.textColor = .label

        subtitleLbl.text = "Manage the devices signed in to your account."
        subtitleLbl.font = .systemFont(ofSize: 15)
        subtitleLbl.textColor = .secondaryLabel

        usageCardView.backgroundColor = .white
        usageCardView.layer.cornerRadius = 16
        usageCardView.layer.borderWidth = 1
        usageCardView.layer.borderColor = UIColor.systemGray4.cgColor

        usageIconImg.image = UIImage(systemName: "iphone")
        usageIconImg.tintColor = .systemBlue
        usageLbl.font = .systemFont(ofSize: 15, weight: .medium)
        usageLbl.textColor = .label

        usageProgressView.progressTintColor = .systemBlue
        usageProgressView.trackTintColor = .systemGray5
        usageProgressView.layer.cornerRadius = 2
        usageProgressView.clipsToBounds = true

        sectionLbl.text = "SIGNED-IN DEVICES"
        sectionLbl.font = .systemFont(ofSize: 13, weight: .medium)
        sectionLbl.textColor = .secondaryLabel

        footerLbl.text = "If you no longer use a device, remove it to free up a slot. Removing a device signs it out of your account."
        footerLbl.font = .systemFont(ofSize: 13)
        footerLbl.textColor = .secondaryLabel
    }

    private func setupTableView() {
        tableView.register(UINib(nibName: "DeviceListTvCell", bundle: nil), forCellReuseIdentifier: "DeviceListTvCell")
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 94
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.isScrollEnabled = false
    }

    private func updateUsage() {
        let limit = max(deviceLimit ?? devices.count, 1)
        usageLbl.text = "\(devices.count) of \(limit) devices used"
        usageProgressView.setProgress(min(Float(devices.count) / Float(limit), 1), animated: true)
    }

    private func reloadDevices() {
        tableView.reloadData()
        updateUsage()
        view.setNeedsLayout()
    }

    // MARK: Remove Device

    private func confirmRemove(_ device: DeviceModel) {
        guard !isRemoving else { return }

        let alert = UIAlertController(
            title: "Remove \(device.devicename)?",
            message: "This device will be signed out of your account.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Remove", style: .destructive) { [weak self] _ in
            self?.removeDeviceApi(device)
        })
        present(alert, animated: true)
    }

    //MARK: Api Call
    /// Logs in again, asking the server to sign out the selected device session.
    func removeDeviceApi(_ device: DeviceModel) {
//
//        var login = LoginModal()
//        login.mobilenumber = mobileNumber
//        login.Password = password
//        login.secure_id = SecureIDManager.getSecureID()
//        login.device_type = "Iphone"
//
//        isRemoving = true
//        view.isUserInteractionEnabled = false
//
//        APiCallManager.shared.callApi(
//            url: APIEndpoints.LoginFromAppNew,
//            httpMethod: .post,
//            queryParam: nil,
//            requestBody: login
//        ) { [weak self] (result: Result<LoginResponse, Error>) in
//
//            guard let self = self else { return }
//            self.isRemoving = false
//            self.view.isUserInteractionEnabled = true
//
//            switch result {
//
//            case .success(let response):
//
//                let data = response.data?.first
//                if response.Status == 1,
//                   data?.isDeviceLimitReached != true,
//                   data?.isSecondDeviceLogin != true {
//
//                    self.devices.removeAll { $0.id == device.id }
//                    self.reloadDevices()
//                    self.completeLogin(response)
//                } else {
//                    self.showAlert(message: response.Message ?? "Unable to remove the device. Please try again.")
//                }
//
//            case .failure(let error):
//
//                self.showAlert(message: error.localizedDescription)
//            }
//        }
   }

    /// Persists the login response and moves on, matching the flow in `PasswordVC`.
    private func completeLogin(_ response: LoginResponse) {

        let defaults = UserDefaults.standard
        defaults.set(mobileNumber, forKey: DefaultsKeys.mobileNumber)
        defaults.set(password, forKey: DefaultsKeys.Password)

        let loginData = response.data?.first?.login_data ?? []

        if let jsonData = try? JSONEncoder().encode(response),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            PreferencesUtil.saveToPrefs(key: Constant.keyId, value: jsonString)
        }

        do {
            let encoded = try JSONEncoder().encode(loginData)
            defaults.set(encoded, forKey: DefaultsKeys.loginDataList)
        } catch {
            print("Encoding profiles failed:", error)
        }

        if loginData.count == 1, let i = loginData.first {

            defaults.set(i.colglogo, forKey: DefaultsKeys.colglogo)
            defaults.set(i.loginas, forKey: DefaultsKeys.loginAsType)
            defaults.set(i.membername, forKey: DefaultsKeys.memberName)
            defaults.set(i.colgname, forKey: DefaultsKeys.colgName)
            defaults.set(i.colgid, forKey: DefaultsKeys.collegeid)
            defaults.set(i.memberid, forKey: DefaultsKeys.memberid)
            defaults.set(i.priority, forKey: DefaultsKeys.priority)
            defaults.set(i.colgcity, forKey: DefaultsKeys.colgcity)
            defaults.set(i.divid, forKey: DefaultsKeys.divid)
            defaults.set(i.divname, forKey: DefaultsKeys.divname)
            defaults.set(i.courseid, forKey: DefaultsKeys.courseid)
            defaults.set(i.coursename, forKey: DefaultsKeys.coursename)
            defaults.set(i.deptid, forKey: DefaultsKeys.deptid)
            defaults.set(i.deptname, forKey: DefaultsKeys.deptname)
            defaults.set(i.yearid, forKey: DefaultsKeys.yearid)
            defaults.set(i.yearname, forKey: DefaultsKeys.yearname)
            defaults.set(i.sectionid, forKey: DefaultsKeys.sectionid)
            defaults.set(i.sectionname, forKey: DefaultsKeys.sectionname)
            defaults.set(i.semesterid, forKey: DefaultsKeys.semesterid)
            defaults.set(i.semestername, forKey: DefaultsKeys.semestername)
            defaults.set(i.is_parent_target_enabled, forKey: DefaultsKeys.is_parent_target_enabled)
            defaults.set(i.is_allow_to_make_call, forKey: DefaultsKeys.is_allow_to_make_call)

            let vc = NewHomescreenVC(nibName: nil, bundle: nil)
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true, completion: nil)
        } else {
            let vc = PriorityScreenVC(nibName: nil, bundle: nil)
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true, completion: nil)
        }
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: "", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - Device List

extension DeviceListVc: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        devices.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DeviceListTvCell", for: indexPath) as! DeviceListTvCell
        let device = devices[indexPath.row]
        cell.configure(with: device)
        cell.onRemove = { [weak self] in
            self?.confirmRemove(device)
        }
        return cell
    }
}
