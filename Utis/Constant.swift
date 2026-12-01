


//
//  Constant.swift
//  Api Integration
//
//  Created by MACBOOKPRO on 12/09/22.
//

import Foundation


class Constant {
    
 // static var baseUrl : String = "http://192.168.4.41:3013/api/AppDetailsBal/"
    
    static var baseUrl: String {
        guard let url = UserDefaults.standard.string(forKey: DefaultsKeys.baseUrl),
              !url.isEmpty else {
            return "https://www.thegradit.com/mobileapp/api/AppDetailsBal/"
        }
        return url + "api/AppDetailsBal/"
    }
    
    static let Aws_baseUrl : String = "https://api.schoolchimes.com/nodejs/api/MergedApi/"
    static let CountryResponse : String = "Getcountrylist"
    static let VimeoUrl : String = "https://api.vimeo.com/"
    static let keyId : String = "LoginFromApp"
    
 //   static var Resume_baseUrl : String = "http://192.168.4.41:3002/api/"
    
    static var Resume_baseUrl : String {
        guard let url = UserDefaults.standard.string(forKey: DefaultsKeys.PlacementBaseUrl),
              !url.isEmpty else {
            return "https://placement.thegradit.com/v1/api/"
        }
        return url
    }
}

struct DefaultsKeys {
    
    //MARK: Version id should be updated with +1 before Moving to Upate
    
    static let versionID = 45
    ///Whats added in this version : Menu sorting feature added in dashboard,Event module now need event venue request. resume builder have new customozise resume feauture and profile picture also added in resume creation and now resume builder, placement events and placement training are moved to single module and placemnt feed back option added. added delete option for  assignment submission in student side
  
    // static let versionID = 44
    ///Whats added in this version :Timetable module addd for student login, New login flow with otp validation, New auth screen designs, new dashbioard design and ui changes accross the app, Push notification enabled
     
    static let AppVersion = "4.0" // app version in app store. make sure increase before move new build
    static let Password = "Password"
    static let loginDataList = "loginDataList"
    static let country = "country"
    static let mobileNumber = "mobileNumber"
    static let colglogo = "colglogo"
    static let  memberName = "memberName"
    static let  colgName = "colgName"
    static let loginAsType = "loginAsType"
    static let  collegeid  = "collegeid"
    static let  memberid  = "memberid"
    static let  priority  = "priority"
    static let  colgcity  = "colgcity"
    static let  divid     = "divid"
    static let  divname   = "divname"
    static let  courseid  = "courseid"
    static let  coursename = "coursename"
    static let  deptid    = "deptid"
    static let  deptname = "deptname"
    static let  yearid   = "yearid"
    static let  yearname  = "yearname"
    static let  sectionid  = "sectionid"
    static let  sectionname = "sectionname"
    static let  semesterid  = "semesterid"
    static let  semestername = "semestername"
    static let  semesterno = "semesterno"
    static let  is_parent_target_enabled   =  "is_parent_target_enabled"
    static let feepaymentlink = "feepaymentlink"
    static let  vimeoAccessToken = "vimeoAccessToken"
    static let baseUrl = "baseUrl"
    static let PlacementBaseUrl = "PlacementBaseUrl"
    static let   videosizelimit = " videosizelimit"
    static let   DEVICETOKEN = "deviceToken"
    static let   videosizealert = "videosizealert"
    static let   TermsAndCondition = "TermsAndCondition"
    static let   CountryId = "CountryId"
    static let   SelectedCountry = "SelectedCountry"
    static var  resiverId : [String] = []
    static var saveButtonId : String! // important
    static var MenuRefName :[menuApiDataDetails] = []
    static var   Filepath : [FilepathDataDetails] = []
    static let   isversionupdateavailable = "isversionupdateavailable"
    static let   isforceupdaterequired = "isforceupdaterequired"
    static let  is_allow_to_make_call = "is_allow_to_make_call"
    static let   versionalertcontent = "versionalertcontent"
    static let   versionalerttitle = "versionalerttitle"
    static let S3BucketName = "gradit-communication"
    static   let CognitoPoolID = "ap-south-1:a8650d2e-79d6-4668-85db-110e9917583f"
    static var DeviceToken = "DeviceToken"
}








