/**
 * Tota Art School starter Apps Script backend.
 * Review security before production. Do not store passwords, OTPs, UPI PINs,
 * bank credentials or payment secrets in Google Sheets.
 */
const SHEET_NAMES = ["Admissions","Students","Payments","IDApplications","Products","Orders","Notices","Attendance","Results","Certificates","Staff","Settings"];
function setup(){
  const ss=SpreadsheetApp.getActiveSpreadsheet();
  const headers={
    Admissions:["Timestamp","ApplicationId","StudentName","DOB","Guardian","Phone","Address","Course","Status"],
    Students:["RegistrationNo","StudentName","DOB","Guardian","Phone","Course","Status"],
    Payments:["Timestamp","ReferenceId","Purpose","RecordId","Amount","SubmittedBy","Status","VerifiedBy","VerifiedAt"],
    IDApplications:["Timestamp","ApplicationId","RegistrationNo","StudentName","Course","Status"],
    Products:["ProductId","Name","Category","Description","Price","Stock","Active"],
    Orders:["Timestamp","OrderId","CustomerName","Phone","ItemsJson","Amount","PaymentReference","Status"],
    Notices:["Timestamp","NoticeId","Category","Title","Body","Published"],
    Attendance:["Date","RegistrationNo","StudentName","Status","RecordedBy"],
    Results:["Exam","RegistrationNo","Subject","Marks","Grade","Approved"],
    Certificates:["CertificateNo","RegistrationNo","StudentName","Course","IssueDate","Status"],
    Staff:["StaffId","Name","Role","Phone","Active"],
    Settings:["Key","Value"]
  };
  SHEET_NAMES.forEach(n=>{let sh=ss.getSheetByName(n)||ss.insertSheet(n);if(sh.getLastRow()===0)sh.appendRow(headers[n]);});
  return "Tota Art School sheets are ready.";
}
function doGet(e){
  const action=(e&&e.parameter&&e.parameter.action)||"health";
  if(action==="health")return output({ok:true,service:"Tota Art School API"});
  return output({ok:false,error:"Unsupported GET action"});
}
function doPost(e){
  try{
    const body=JSON.parse(e.postData.contents||"{}");
    if(body.action==="submitAdmission")return output(submitAdmission(body.data||{}));
    if(body.action==="submitPaymentReference")return output(submitPaymentReference(body.data||{}));
    if(body.action==="publicNotices")return output({ok:true,data:getPublishedNotices()});
    if(body.action==="publicProducts")return output({ok:true,data:getPublicProducts()});
    return output({ok:false,error:"Unsupported action"});
  }catch(err){return output({ok:false,error:String(err)});}
}
function submitAdmission(d){
  ["studentName","dob","guardian","phone","address","course"].forEach(k=>{if(!d[k])throw new Error("Missing "+k);});
  const id="TAS-"+Utilities.formatDate(new Date(),Session.getScriptTimeZone(),"yyyyMMdd-HHmmss");
  SpreadsheetApp.getActive().getSheetByName("Admissions").appendRow([new Date(),id,d.studentName,d.dob,d.guardian,d.phone,d.address,d.course,"Payment Pending"]);
  return {ok:true,applicationId:id,status:"Payment Pending"};
}
function submitPaymentReference(d){
  if(!d.referenceId||!d.purpose||!d.recordId)throw new Error("Reference, purpose and record ID are required.");
  SpreadsheetApp.getActive().getSheetByName("Payments").appendRow([new Date(),d.referenceId,d.purpose,d.recordId,d.amount||"",d.submittedBy||"","Pending Verification","",""]);
  return {ok:true,status:"Pending Verification",message:"Staff verification required."};
}
function getPublishedNotices(){
  const sh=SpreadsheetApp.getActive().getSheetByName("Notices");if(sh.getLastRow()<2)return [];
  return sh.getRange(2,1,sh.getLastRow()-1,6).getValues().filter(r=>String(r[5]).toLowerCase()==="true").map(r=>({category:r[2],title:r[3],body:r[4]}));
}
function getPublicProducts(){
  const sh=SpreadsheetApp.getActive().getSheetByName("Products");if(sh.getLastRow()<2)return [];
  return sh.getRange(2,1,sh.getLastRow()-1,7).getValues().filter(r=>String(r[6]).toLowerCase()==="true").map(r=>({id:r[0],name:r[1],category:r[2],description:r[3],price:r[4]}));
}
function output(obj){return ContentService.createTextOutput(JSON.stringify(obj)).setMimeType(ContentService.MimeType.JSON);}
