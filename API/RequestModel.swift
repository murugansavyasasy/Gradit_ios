//
//  RequestModel.swift
//  Vs_GradItCollege
//
//  Created by Lakshmanan on 07/03/26.
//

//MARK: Validate Mobile number
struct loginNewModal : Codable{
    var mobile_number : String?
}

//MARK: Login
struct LoginModal: Codable{
    var mobilenumber : String?
    var Password : String?
    var secure_id: String?
    var device_type: String?
}

//MARK: Logout
struct LogoutModel: Codable {

    var mobilenumber : String
    var secure_id : String
    var device_type : String
}

//MARK: Device Token
struct DeviceTokenModal : Codable  {
    
    var mobileno : String?
    var devicetoken : String?
    var devicetype : String?
    
}

//MARK: Dashboard
struct DashBoardModal : Codable  {
    var collegeid                   : String?
    var userid                      : String?
    var priority                    : String?
}

// Read,Write Status
struct menuApiIdModal: Codable{
    
    var college_id : String?
    var user_id    :  String?
    var priority   : String?
}

//MARK: Student Attendance
struct attendanceAbesentModal : Codable{
    
    var userid : Int?
    var priority : String?
    var appid : Int?
}

//MARK: Student leaveRequest
struct leaveRequestModal : Codable{
    var collegeid : String?
    var staffid : String?
}

//MARK: Get leave type
struct GetLeaveTypeModal : Codable{

    var appid : String?
    var userid : String?
}

//MARK: Manage leave
struct manageLeaveModal : Codable{
  
    var colgid : String?
    var memberid : String?
    var applicationid : String?
    var leavetypeid : String?
    var leavefromdate : String?
    var leavetodate : String?
    var numofdays : String?
    var clgsectionid : String?
    var leavereason : String?
    var processtype : String?
}

//MARK: Reciver events
struct eventsModal : Codable{
    var userid   :  String?
    var appid    : String?
    var priority : String?
    var type     : String?
}

//MARK: read status
struct AppReadStatusModal : Codable{
    
    var userid : String?
    var msgtype : String?
    var detailsid : String?
    var priority : String?
}

//MARK: receiver exam
struct examModal : Codable{
    
    var  userid         : String?
    var  collegeid      : String?
    var  sectionid      : String?
    var  appid          : String?
    var  priority       : String?
    var  type           : String?
}

struct examViewModal : Codable{
    var studentid : String?
    var examheaderid : String?
}

//MARK: Get course details
struct courseModal : Codable{
    
    var user_id    : String?
    var college_id : String?
    var dept_id    : String?
    var sem_id     : String?
    var section_id : String?
}

//MARK: Get category
struct categoryModal : Codable{
    
    var  colgid          : Int?
    var  i_student_id    :  Int?
}

//MARK: Credit
struct creditModal : Codable{
    
    var colgid      : Int?
    var i_course_id : Int?
    var i_category_id : Int?
    var i_student_id : Int?
}

//MARK: Sem Credit

struct semCreditDropDownModal : Codable{
    
    var colgid           : Int?
    var i_course_id       : Int?
}

struct semcreditDetailsModal : Codable{
    
    var  colgid         :    Int?
    var  i_course_id    :   Int?
    var i_semester_id   :  Int?
    var i_student_id    :  Int?
}

//MARK: Exam Details
struct examDetailsModal : Codable{
    
    var  i_course_id        : Int?
    var  colgid             : Int?
    var  i_semester_id      : Int?
    var  i_student_id       : Int?
}

//MARK: Halltickets
struct HallticketModal : Codable{
    
    var i_course_id : Int?
    var colgid : Int?
    var i_semester_id : Int?
    var i_student_id : Int?
}

//MARK: Voice and text history
struct HistorySmsVoiceModal : Codable{
   
    var userid : String?
    var priority : String?
    var appid  : String?
}

//MARK: Event venue list
struct EventVenueListModel: Codable {
    var collegeid : String
    var userid : String
    var departmentid : String
}

//MARK: Event venue availability
struct VenueAvailabilityModel: Codable {
    var collegeid : String
    var venueid : String
    var eventdate : String   // dd-MM-yyyy
    var starttime : String   // hh:mm a
    var endtime : String     // hh:mm a
}


//MARK: Event venue request list
struct VenueRequestListModel: Codable {
    var collegeid : String
    var userid : String
}

//MARK: Get events list
struct senderPastEventModal: Codable {

    var userid: String?
    var appid: String?
    var priority: String?
    var type: String?

}

//MARK: Event venue request update
struct UpdateVenueRequestModel: Codable {
    var collegeid : String
    var userid : String
    var bookingid : String
    var venueid : String
    var title : String
    var description : String
    var eventdate : String   // dd/MM/yyyy
    var starttime : String   // h:mm a
    var endtime : String     // h:mm a
}

//MARK: Event venue request cancel / approve (same body)
struct VenueRequestIdModel: Codable {
    var collegeid : String
    var userid : String
    var bookingid : String
}

//MARK: Event venue request reject
struct RejectVenueRequestModel: Codable {
    var collegeid : String
    var userid : String
    var bookingid : String
    var reason : String
}

//MARK: Delete submitted assignment
struct deleteSubmittedAssignmentModel: Codable {
    var assignmentid: String
    var assignmentdetailsid: String
    var processby: String
}

//MARK: Placement feedback add
struct PlacementFeedbackAddModel: Codable {
    var studentId: Int
    var topic: String
    var message: String
}
