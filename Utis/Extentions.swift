//
//  Extentions.swift
//  Vs_GradItCollege
//
//  Created by Chandhru on 21/09/26.
//

import Foundation
import UIKit
extension String{
    func dateFormater(input:String? = "dd-MM-yyyy",output:String? = " dd MMM yyyy")->String?{
        let formater = DateFormatter()
        formater.dateFormat = input
        formater.locale = Locale(identifier: "en_US_POSIX")
        let date = formater.date(from: self) ?? Date()
        formater.dateFormat = output
        return formater.string(from: date )
    }
}
extension Int {
    func durationFormat() -> String {
        let minutes = self / 60
        let seconds = self % 60
        
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
extension UIColor {
    
    static var priorityColor: UIColor {
        let priority = UserDefaults.standard
            .string(forKey: DefaultsKeys.priority)?
            .lowercased()
        switch priority {
        case "p1":
            return UIColor(named: "Principal") ?? .systemBackground
            
        case "p2", "p3", "p6":
            return UIColor(named: "Teaching Staff") ?? .systemBackground
            
        case "p4":
            return UIColor(named: "studentViewColors") ?? .systemBackground
            
        case "p5":
            return UIColor(named: "FatherColor") ?? .systemBackground
            
        case "p7":
            return UIColor(named: "univercityColorCod") ?? .systemBackground
            
        default:
            return UIColor(named: "Principal") ?? .systemBackground
        }
    }
}
 
extension String {
    
    static var priorityRole: String {
        let priority = UserDefaults.standard
            .string(forKey: DefaultsKeys.priority)?
            .lowercased()
        
        switch priority {
        case "p1":
            return "Principal"
            
        case "p2":
            return "Hod"
            
        case "p3":
            return "Teacher"
            
        case "p4":
            return "Student"
            
        case "p5":
            return "Father"
            
        case "p6":
            return "Non Teaching"
            
        case "p7":
            return "University Head"
        default:
            return ""
        }
    }
}
extension UIViewController {

    func showAlert(_ message: String) {
        let alert = UIAlertController(
            title: "",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(
            UIAlertAction(title: "OK", style: .default)
        )

        present(alert, animated: true)
    }

    func presentFullScreen(_ vc: UIViewController) {
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }
}

final class LogoutManager {

    static let shared = LogoutManager()

    private init() {}

    func showLogoutAlert(from viewController: UIViewController) {

        let alert = UIAlertController(
            title: "Logout",
            message: "Are you sure you want to logout? You'll need to sign in again to access your account",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "YES", style: .destructive) { _ in
            self.callLogoutAPI(from: viewController)
        })

        alert.addAction(UIAlertAction(title: "NO", style: .cancel))

        viewController.present(alert, animated: true)
    }

    private func callLogoutAPI(from viewController: UIViewController) {

        let mobileNum  = UserDefaults.standard.string(
            forKey: DefaultsKeys.mobileNumber
        )
       
        let logout = LogoutModel(
            mobilenumber: mobileNum ?? "",
            secure_id: SecureIDManager.getSecureID(),
            device_type: "iphone"
        )
    
        APiCallManager.shared
            .callApi(
                url: APIEndpoints.LogoutAppNew,
                httpMethod: .post,
                queryParam: nil,
                requestBody: logout
            ) { [weak self] (result:Result<LogoutResponse,Error>) in
                    
                    guard let self = self else { return }
                    
                    switch result {
                    case .success(let success):
                        
                        if success.Status == true {
                            self.clearSession()
                            self.navigateToLogin(from: viewController)
                        }else {
                            AlertHelper
                                .showOKAlert(
                                    on: viewController,
                                    title: "Failed",
                                    message: success.Message
                                )
                        }
                        
                    case .failure(let failure):
                        
                        AlertHelper
                            .showOKAlert(
                                on: viewController,
                                title: "Failed",
                                message: failure.localizedDescription
                            )
                    }
                    
                }
    }

    private func clearSession() {

        UserDefaults.standard.removeObject(
            forKey: DefaultsKeys.mobileNumber
        )
        UserDefaults.standard.removeObject(
            forKey: DefaultsKeys.Password
        )
    }

    private func navigateToLogin(from viewController: UIViewController) {

        let vc = LoginVc(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        viewController.present(vc, animated: true)
    }
}

import Security
 
class KeychainHelper {
    static let shared = KeychainHelper()
    
    func save(key: String, data: Data) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]
        
        SecItemDelete(query as CFDictionary) // Delete existing key if any
        SecItemAdd(query as CFDictionary, nil)
    }
    
    func retrieve(key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess {
            return result as? Data
        }
        return nil
    }
}

class SecureIDManager {
    static let secureIDKey = "com.savyasasy.gradit.secureID"

    static func getSecureID() -> String {
        // 1️⃣ Check if Secure ID already exists in Keychain
        if let savedData = KeychainHelper.shared.retrieve(key: secureIDKey),
           let savedSecureID = String(data: savedData, encoding: .utf8) {
            return savedSecureID
        }

        // 2️⃣ If not, generate a new one
        let newSecureID = UUID().uuidString
        if let data = newSecureID.data(using: .utf8) {
            KeychainHelper.shared.save(key: secureIDKey, data: data)
        }

        return newSecureID
    }
}

