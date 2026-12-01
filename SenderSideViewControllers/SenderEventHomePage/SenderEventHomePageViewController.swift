//
//  SenderEventHomePageViewController.swift
//  GraditSenderEventMenu
//
//  Created by MACBOOKPRO on 02/12/22.
//

import UIKit
import ObjectMapper
import WebKit
import KRProgressHUD

@available(iOS 16.0, *)
class SenderEventHomePageViewController: UIViewController,UITableViewDataSource,UITableViewDelegate,UISearchBarDelegate{
    
    
    @IBOutlet weak var searchbar: UISearchBar!
    @IBOutlet weak var tapBarView: CustomTabBar!
    @IBOutlet weak var eventTopCountView: UIViewX!
    @IBOutlet weak var eventtopcountLabel: UILabel!
    @IBOutlet weak var pastCountLabl: UILabel!
    @IBOutlet weak var pastcountView: UIViewX!
    @IBOutlet weak var upcountLabel: UILabel!
    @IBOutlet weak var UpcountView: UIViewX!
    @IBOutlet weak var smallImg: UIImageView!
    @IBOutlet weak var bigImg: UIImageView!
    @IBOutlet weak var logoutView: UIView!
    @IBOutlet weak var changeRolesView: UIView!
    @IBOutlet weak var changePasswordView: UIView!
    @IBOutlet weak var termsAndConditionView: UIView!
    @IBOutlet weak var helpView: UIView!
    @IBOutlet weak var faqView: UIView!
    @IBOutlet weak var privacyPolicyView: UIView!
    @IBOutlet weak var sideMenuView: UIView!
    @IBOutlet weak var plussView: UIViewX!
    @IBOutlet weak var searchFullView: UIViewX!
    @IBOutlet weak var plusImageView: UIImageView!
    @IBOutlet weak var noDataTextView: UIView!
    @IBOutlet weak var eventSegmentName: UISegmentedControl!
    @IBOutlet weak var noDataLabel: UILabel!
    @IBOutlet weak var EventTableView: UITableView!
    @IBOutlet weak var eventRequestsButton: UIButton!
    @IBOutlet weak var eventRequestsCountLabel: UILabel!
    
    var identifers = "EventTableViewCell"
    var pastRef     : [SenderPastEventsdatadetails] = []
    var upcomming : [SenderPastEventsdatadetails] = []
    var addapiRef : [AddDataDeatils] = []
    var overAllRef    : [overAllDataDetails] = []
    var EventId = "3"
    var memberId : String!
    var priority : String!
    var collegeId : String!
    var departmentId : String!
    var sectionId : String!
    var PreviousAddId : Int = 0
    var mobileNumber : String!
    var password : String!
    var str : [String] = []
    var strName : [String] = []
    var is_read_enabled = ""
    var is_write_enabled = ""
    var approval_required : Bool?
    var isapprove : Bool?
    var isrequest : Bool?
    var backGroundImg : String!
    var SmallImgAdd : String!
    var cloneList : [SenderPastEventsdatadetails] = []
    
    override func viewDidAppear(_ animated: Bool) {
        PreviousAddId = PreviousAddId+1
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        PreviousAddId = PreviousAddId+1
        sideMenuView.isHidden = true
        searchbar.delegate = self
        tapBarView.delegate = self
        searchFullView .isHidden = true
        let defaults = UserDefaults.standard
        memberId = defaults.string(forKey: DefaultsKeys.memberid)
        priority = defaults.string(forKey: DefaultsKeys.priority)
        collegeId = defaults.string(forKey: DefaultsKeys.collegeid)
        departmentId = defaults.string(forKey: DefaultsKeys.deptid)
        sectionId = defaults.string(forKey: DefaultsKeys.sectionid)
        mobileNumber = defaults.string(forKey: DefaultsKeys.mobileNumber)
        password = defaults.string(forKey: DefaultsKeys.Password)
        addApi()
        if is_read_enabled == "1"{
            upcoming()
        }
        plussView.isHidden = is_write_enabled != "1"
        view.backgroundColor = .priorityColor
        plussView.isHidden = priority == "p6"
        setupEventRequestsButton()
        overAllRefName()
        let rownib = UINib(nibName: identifers, bundle: nil)
        EventTableView .register(rownib, forCellReuseIdentifier: identifers)
        EventTableView.delegate = self
        EventTableView.dataSource = self
        
        let plusAddViews = UITapGestureRecognizer(target: self, action: #selector(PlusVc))
        plussView.addGestureRecognizer(plusAddViews)
        noDataLabel.isHidden = true
        noDataTextView.isHidden = true
        let changeRolesGesture = UITapGestureRecognizer(target: self, action: #selector(priorityVc))
        changeRolesView.addGestureRecognizer(changeRolesGesture)
        let logoutGesture = UITapGestureRecognizer(target: self, action: #selector(logoutPressed))
        logoutView.addGestureRecognizer(logoutGesture)
        let faqGesture = UITapGestureRecognizer(target: self, action: #selector(faqRedirect))
        faqView.addGestureRecognizer(faqGesture)
        let helpGesture = UITapGestureRecognizer(target: self, action: #selector(helpRedirect))
        helpView.addGestureRecognizer(helpGesture)
        let privacyPolicyGesture = UITapGestureRecognizer(target: self, action: #selector(privacyPolicyRedirect))
        privacyPolicyView.addGestureRecognizer(privacyPolicyGesture)
        let termsAndConditionGesture = UITapGestureRecognizer(target: self, action: #selector(termsAndCondition))
        termsAndConditionView.addGestureRecognizer(termsAndConditionGesture)
        let chagePassword = UITapGestureRecognizer(target: self, action: #selector(changePassowrdVC))
        changePasswordView.addGestureRecognizer(chagePassword)
    }
    
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        let filtered_list : [SenderPastEventsdatadetails] = cloneList
        if !searchText.isEmpty{
            
            upcomming = filtered_list.filter {
                ($0.venue ?? "").lowercased().contains(searchText.lowercased())  || ($0.topic ?? "").lowercased().contains(searchText.lowercased()) ||  ($0.event_date ?? "").lowercased().contains(searchText.lowercased()) || ($0.body ?? "").lowercased().contains(searchText.lowercased())
            }
            
        }else{
            
            upcomming = filtered_list
        }
        EventTableView.reloadData()
    }

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        searchbar.endEditing(true)
    }
    
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchbar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchFullView .isHidden = true
        searchbar.resignFirstResponder()
    }
    
    
    @IBAction func PlusVc() {
        
        for i in addapiRef {
            let vc = NewEventCreationViewController(nibName: nil,bundle: nil)
            vc.smallImageUrl = i.add_image
            vc.backGroundImageUrl = i.background_image
            vc.addWebUrl = i.add_url
            vc.menuId = EventId
            vc.strName = strName
            vc.str = str
            vc.is_read_enabled = is_read_enabled
            vc.is_write_enabled = is_write_enabled
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true)
        }
        
    }
    
    /// Loads `approval_required`, `isapprove` and `isrequest` from the Events menu
    /// (GetParentUserMenuWithReadWriteAccess). Used by screens that open this page without a menu item.
    func applyEventMenuAccess() {
        guard let menu = DefaultsKeys.MenuRefName.first(where: { $0.menu_slug == "events" }) else { return }
        approval_required = menu.approval_required ?? false
        isapprove = menu.isapprove ?? false
        isrequest = menu.isrequest ?? false
    }

    /// "Event Requests" is only available when venue approval is enabled for this menu.
    private func setupEventRequestsButton() {
        let showsRequests = approval_required == true
        eventRequestsButton.isHidden = !showsRequests
        eventRequestsCountLabel.layer.cornerRadius = 10
        eventRequestsCountLabel.clipsToBounds = true
        // Filled in by GetOverallcountByMenuType (venuerequests + approvevenuerequests).
        eventRequestsCountLabel.isHidden = true
    }

    /// Badge on "Event Requests": venuerequests + approvevenuerequests from GetOverallcountByMenuType.
    /// Hidden when the button is hidden or the total is 0.
    private func updateEventRequestsBadge(from counts: overAllDataDetails?) {
        let total = (Int(counts?.venuerequests ?? "") ?? 0) + (Int(counts?.approvevenuerequests ?? "") ?? 0)
        eventRequestsCountLabel.text = total > 99 ? "99+" : "\(total)"
        eventRequestsCountLabel.isHidden = eventRequestsButton.isHidden || total <= 0
    }

    /// Opens the Request List: My Requests (`isrequest`) and/or Approve Venue (`isapprove`).
    @IBAction func myRequestsTapped() {
        let vc = RequestListViewController(nibName: nil, bundle: nil)
        let ad = addapiRef.first
        vc.smallImageUrl = ad?.add_image
        vc.backGroundImageUrl = ad?.background_image
        vc.addWebUrl = ad?.add_url
        vc.isrequest = isrequest
        vc.isapprove = isapprove
        vc.venueRequestsCount = Int(overAllRef.first?.venuerequests ?? "")
        vc.approveVenueRequestsCount = Int(overAllRef.first?.approvevenuerequests ?? "")
        // Requests may have been approved, rejected or cancelled there; refresh the counts and badge.
        vc.onClose = { [weak self] in
            self?.overAllRefName()
        }
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }
    
    @IBAction func segmentAction(_ sender: UISegmentedControl) {
        if is_read_enabled == "1"{
            if eventSegmentName.selectedSegmentIndex == 0{
                upcoming()
            }else if eventSegmentName.selectedSegmentIndex == 1 {
                past()
            }
        }
    }
    
    func past() {
        
        var pastEvent = senderPastEventModal()
        pastEvent.userid     = memberId
        pastEvent.appid      = "2"
        pastEvent.priority   = priority
        pastEvent.type       = "pastevents"
        APiCallManager.shared.callApi(
            url: APIEndpoints.GetEventListByType,
            httpMethod: .post,
            queryParam: nil,
            requestBody: pastEvent
        ) { [weak self] (result: Result<senderPastEventResponce, Error>) in
            
            guard let self = self else { return }
            
            switch result {
                
            case .success(let PastEventResp):
                if PastEventResp.Status == 1{
                    
                    self.pastRef = PastEventResp.data ?? []
                    self.noDataLabel.isHidden = true
                    self.noDataTextView.isHidden = true
                    self.EventTableView.isScrollEnabled = true
                    self.EventTableView.delegate = self
                    self.EventTableView.dataSource = self
                    self.EventTableView.reloadData()
                    
                } else{
                    
                    self.noDataLabel.isHidden = false
                    self.noDataTextView.isHidden = false
                    self.noDataLabel.text = PastEventResp.Message
                    self.EventTableView.delegate = self
                    self.EventTableView.dataSource = self
                    self.EventTableView.reloadData()
                    
                }
                
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    func upcoming() {
        
        var UpcommingEvent = senderPastEventModal()
        UpcommingEvent.userid     =  memberId
        UpcommingEvent.appid      =  "2"
        UpcommingEvent.priority   = priority
        UpcommingEvent.type       =  "upcomingevents"
        APiCallManager.shared.callApi(
            url: APIEndpoints.GetEventListByType,
            httpMethod: .post,
            queryParam: nil,
            requestBody: UpcommingEvent
        ) { [weak self] (result: Result<senderPastEventResponce, Error>) in
            
            guard let self = self else { return }
            
            switch result {
                
            case .success(let upcommingeventResp):
                if upcommingeventResp.Status == 1{
                    
                    self.noDataLabel.isHidden = true
                    self.noDataTextView.isHidden = true
                    self.upcomming = upcommingeventResp.data ?? []
                    self.cloneList = upcommingeventResp.data ?? []
                    self.EventTableView.isScrollEnabled = true
                    self.EventTableView.delegate = self
                    self.EventTableView.dataSource = self
                    self.EventTableView.reloadData()
                }else{
                    
                    self.noDataLabel.isHidden = false
                    self.noDataTextView.isHidden = false
                    self.noDataLabel.text = upcommingeventResp.Message
                    self.EventTableView.delegate = self
                    self.EventTableView.dataSource = self
                    self.EventTableView.reloadData()
                }
                
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if eventSegmentName.selectedSegmentIndex == 0 {
            return upcomming.count
        }else if eventSegmentName.selectedSegmentIndex == 1{
            return pastRef.count
        }
        
        return 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: identifers, for: indexPath) as!
        EventTableViewCell
        
        cell.selectionStyle = .none
        
        let event = eventSegmentName.selectedSegmentIndex == 0 ? upcomming[indexPath.row]: pastRef[indexPath.row]
        cell.readImageView.backgroundColor =  event.isappread == "1" ? .clear : .red.withAlphaComponent(0.3)
        cell.topicCellLabel.text = event.topic?.capitalized
        cell.eventDateCellLabel.text = event.event_date
        cell.timeDateCellLabel.text = event.displaytime
        cell.createrNameCellLabel.text = event.createdbyname
        cell.discreptionlabl.text = event.body
        
        return cell
        
    }
    
    func viewclick(gesture : SenderPastEventsdatadetails,isEdit: Bool){
            let vc = SenderEventDetailsPageViewController(nibName: nil, bundle: nil)
            vc.backGroundImg = backGroundImg
            vc.SmallImgAdd = SmallImgAdd
            vc.addWebUrl = addapiRef.first?.add_url
            vc.str = str
            vc.strName = strName
            vc.is_read_enabled = is_read_enabled
            vc.is_write_enabled = is_write_enabled
            vc.selectedeventDetails = gesture
            vc.is_edit_enabled = isEdit
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: true, completion: nil)
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath){
        if eventSegmentName.selectedSegmentIndex == 0{
            if upcomming[indexPath.row].isappread == "0"{
                apread(gesture : upcomming[indexPath.row].eventdetailsid ?? "")
                upcomming[indexPath.row].isappread = "1"
            }
        }else if eventSegmentName.selectedSegmentIndex == 1 {
            if pastRef[indexPath.row].isappread == "0"{
                apread(gesture : pastRef[indexPath.row].eventdetailsid ?? "")
                pastRef[indexPath.row].isappread = "1"
            }
        }
        let event = eventSegmentName.selectedSegmentIndex == 0 ? upcomming[indexPath.row]: pastRef[indexPath.row]
        viewclick(gesture: event, isEdit: eventSegmentName.selectedSegmentIndex == 0)
        EventTableView.reloadData()
        
    }
    
    
    func apread(gesture : String){
        
        var readApiStatus  = AppReadStatusModal()
        readApiStatus.msgtype = "event"
        readApiStatus.priority = priority
        readApiStatus.userid = memberId
        readApiStatus.detailsid = gesture
        
        APiCallManager.shared.callApi(url: APIEndpoints.Appreadstatus, httpMethod: .post, queryParam: nil, requestBody: readApiStatus) {[weak self]  (result:Result<ReadStausApiResponce, Error>) in
            
            guard let self = self else {return}
            
            switch result {
            case .success(let success):
                EventTableView.reloadData()
            case .failure(let failure):
                print(failure.localizedDescription)
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func addApi(){
        
        var add = AddApiModal()
        let defaults = UserDefaults.standard
        var deviceToken = defaults.string(forKey:DefaultsKeys.DeviceToken )
        add.device_token = deviceToken
        add.member_id = Int(memberId)
        add.mobile_no = mobileNumber
        add.priority = priority
        add.college_id = Int(collegeId)
        add.previous_add_id = PreviousAddId
        
        
        APiCallManager.shared.callApi(url: APIEndpoints.GetAddsForCollege, httpMethod: .post, queryParam: nil, requestBody: add
        ) {[weak self] (result:Result<AddApiResponce,Error>) in
            
            guard let self = self else {return}
            
            switch result {
            case .success(let success):
         
                    addapiRef = success.data ?? []
                    
                    let ad = addapiRef.first
                  
                    bigImg.setAdImage(
                        imageURL: ad?.background_image,
                        adURL: ad?.add_url,
                        from: self
                    )

                    smallImg.setAdImage(
                        imageURL: ad?.add_image,
                        adURL: ad?.add_url,
                        placeholder: UIImage(named: "Default_Ad_small"),
                        from: self
                    )
                
                
            case .failure(let failure):
                print(failure.localizedDescription)
                
                bigImg.setAdImage(
                    imageURL: "",
                    adURL: "",
                    from: self
                )

                smallImg.setAdImage(
                    imageURL:"",
                    adURL: "",
                    placeholder: UIImage(named: "Default_Ad_small"),
                    from: self
                )
            }
        }
    }
    
    func overAllRefName() {
        
        var overall = overAllModal()
        
        overall.userid   =  memberId
        overall.menuid       = "9"
        overall.collegeid    =  collegeId
        overall.departmentid =  departmentId
        overall.sectionid    =   "0"
        overall.appid        = "2"
        overall.priority     = priority
        
        APiCallManager.shared.callApi(url: APIEndpoints.GetOverallcountByMenuType, httpMethod: .post, queryParam: nil, requestBody: overall) { [weak self] (result:Result<overAllResponce,Error>) in
            guard let self = self else{return}
            switch result{
            case .success(let result):
                if result.Status == 1{
                    overAllRef = result.data ?? []
                    
                    for i in overAllRef {
                        upcountLabel.text = i.upcomingevents
                        pastCountLabl.text = i.pastevents
                        let hasUnread = i.unread != "0"
                        let hasRead = i.read != "0"

                        UpcountView.isHidden = !hasUnread
                        pastcountView.isHidden = !hasRead
                        EventTableView.isHidden = !hasUnread && !hasRead
                    }
                    
                    eventtopcountLabel.text = String((Int( upcountLabel.text!) ?? 0) + (Int(pastCountLabl.text!) ?? 0))
                    updateEventRequestsBadge(from: overAllRef.first)
                    EventTableView.delegate = self
                    EventTableView.dataSource = self
                    EventTableView.reloadData()
                    
                }else{
                    UpcountView.isHidden = true
                    pastcountView.isHidden = true
                    EventTableView.isHidden = true
                    
                }
            case .failure(let error):
                print("Error: \(error)")
            }
        }
    }
    
    @IBAction func helpRedirect() {
        let vc = HelpViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true, completion: nil)
    }
    
    
    @IBAction func termsAndCondition() {
        let vc = MenuTermsViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true, completion: nil)
        
    }
    
    @IBAction func logoutPressed() {
        
        LogoutManager.shared.showLogoutAlert(from: self)
        
    }
    
    
    @IBAction func faqRedirect() {
        let vc = FaqViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true, completion: nil)
        
    }
    
    @IBAction func privacyPolicyRedirect() {
        let vc = PrivacyPolicyViewController(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true, completion: nil)
        
    }
    
    @IBAction func refreshVc() {
        if eventSegmentName.selectedSegmentIndex == 0{
            upcoming()
        }else{
            past()
            
        }
    }
    
    
    @IBAction func notificationVc() {
        let vc = NotificationViewController(nibName: nil, bundle: nil)
        vc.str = str
        vc.strName = strName
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: false, completion: nil)
        
    }
    
    @IBAction func menu() {
        sideMenuView.isHidden.toggle()
    }
    
    @IBAction func changePassowrdVC(){
        let vc = ChangePasswordVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true, completion: nil)
    }
    
    @IBAction func priorityVc() {
        let vc = PriorityScreenVC(nibName: nil, bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true,completion: nil)
    }
}
@available(iOS 16.0, *)
extension SenderEventHomePageViewController:CustomTabBarDelegate {
    func didTapSearch() {
        searchFullView.isHidden.toggle()
    }
    
    func didTapSideMenu() {
        sideMenuView.isHidden.toggle()
    }
}

