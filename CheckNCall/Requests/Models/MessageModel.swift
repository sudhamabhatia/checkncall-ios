//
//  MessageModel.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import UIKit
import ObjectMapper
import SwiftyJSON
import RealmSwift
import NoChat

let kMetaData = "meta_data"

enum MessageDeliveryStatus:String {
  case Idle
  case Sending // as soon as you hit the send button
  case Sent  // once the chat server acks
  case Delivered // once the receiving client acks
  case Failure // not so common with xmpp
  case Read // when the receiving client
  case Uploading//used for image and video - will show the same image shown for sending state
}

//the struct is not being saved in realm but that is not known to us right now
//currently using individual keys for meta_data properties to resolve the issue
struct UserMetaData : Mappable{
  init?(map: Map) {
    user_id = ""
    first_name = ""
    last_name = ""
    city = ""
    country = ""
  }
  
  init(userId:String,firstName:String,lastName:String,cityName:String,countryName:String) {
    user_id = userId
    first_name = firstName
    last_name = lastName
    city = cityName
    country = countryName
  }
  
  mutating func mapping(map: Map) {
    
    //        if map.mappingType == .fromJSON && map["meta_data"] != nil{
    user_id <- map[kMetaData]["user_id"]
    first_name <- map[kMetaData]["first_name"]
    last_name <- map[kMetaData]["last_name"]
    city <- map[kMetaData]["city"]
    country <- map[kMetaData]["country"]
    //        }
  }
  
  var user_id : String
  var first_name : String
  var last_name : String
  var city : String
  var country : String
}



class MessageModel: Object, Mappable, NOCChatItem
{
  @objc dynamic var senderId_ : String = ""
  @objc dynamic var senderDisplayName_ : String = ""
  @objc dynamic var isMediaMessage_ : Bool = false
  @objc dynamic var message_id : String = ""
  @objc dynamic var message : String = ""
  @objc dynamic var from : String = ""
  @objc dynamic var to : String = ""
  @objc dynamic var conv_id : String = ""
  @objc dynamic var create_time : Double = 0
  @objc dynamic var message_type : Int = 0
  @objc dynamic var lat : Double = 0.0
  @objc dynamic var long : Double = 0.0
  @objc dynamic var message_status : String = ""
  @objc dynamic var image_path : String = ""
  @objc dynamic var hash_ : UInt = 0
  
  @objc dynamic var image_url : String = ""
  @objc dynamic var video_url : String = ""
  
  //This fields are added for MessageDetails. If user taps on the notification then will call and messageDetail api to get more detail about the message.
  @objc dynamic var to_first_name = ""
  @objc dynamic var to_last_name = ""
  
  //This field is for meetup
  @objc dynamic var meetup_id = ""
  @objc dynamic var meetup_name = ""
  @objc dynamic var meetup_link = ""
  @objc dynamic var metaData_userId = ""
  @objc dynamic var metaData_firstName = ""
  @objc dynamic var metaData_lastName = ""
  @objc dynamic var metaData_city = ""
  @objc dynamic var metaData_country = ""
  var meta_data : UserMetaData?
  
  //This field is for reply
  @objc dynamic var ref_msg_id = ""
  @objc dynamic var ref_msg : MessageModel?
  
  //to keep track of origin of msg, where the msg was created from - notificationExtension or Archive
  @objc dynamic var msg_origin = ""
  @objc dynamic var testCurrTime:Double = 0
  @objc dynamic var testSeverTime:Double = 0
  @objc dynamic var testDelayTime:Double = 0
  
  
  //    dynamic var is_incoming: Bool = false
  
  
  
  convenience required init?(map: Map)
  {
    self.init()
  }
  
  override static func primaryKey() -> String? {
    return "message_id"
  }
  
  override static func ignoredProperties() -> [String] {
    return ["media_", "ref_msg", "hash_"]
  }
  
  
  func mapping(map: Map)
  {
    from <- map["from"]
    to <- map["to"]
    create_time <- (map["create_time"], JSONStringToDoubleTransform())
    message_id <- map["_id"]
    message <- map["m"]
    conv_id <- map["conv_id"]
    lat <- map["lat"]
    long <- map["long"]
    message_type <- map["type"]
    image_path <- map["image_name"]
    senderDisplayName_ <- map["fn"]
    
    image_url <- map["image_url"]
    video_url <- map["video_url"]
    to_first_name <- map["first_name"]
    to_last_name <- map["last_name"]
    
    if map.mappingType == .toJSON && !meetup_id.isEmpty
    {
      meetup_id <- map["mu_id"]
      meetup_name <- map["meetup_name"]
      meetup_link <- map["meetup_link"]
      
      meta_data <- map[kMetaData]
      //meta data properties
      metaData_userId <- map[kMetaData]["user_id"]
      metaData_firstName <- map[kMetaData]["first_name"]
      metaData_lastName <- map[kMetaData]["last_name"]
      metaData_city <- map[kMetaData]["city"]
      metaData_country <- map[kMetaData]["country"]
      
      
    }
    else if map.mappingType == .fromJSON
    {
      meetup_id <- map["mu_id"]
      meetup_name <- map["meetup_name"]
      meetup_link <- map["meetup_link"]
      meta_data <- map[kMetaData]
      //meta data properties
      metaData_userId <- map[kMetaData]["user_id"]
      metaData_firstName <- map[kMetaData]["first_name"]
      metaData_lastName <- map[kMetaData]["last_name"]
      metaData_city <- map[kMetaData]["city"]
      metaData_country <- map[kMetaData]["country"]
    }
    
    
    
    if map.mappingType == .toJSON && !ref_msg_id.isEmpty
    {
      ref_msg_id <- map["o_m_id"] //original message id to which the message is replied
    }
    else if map.mappingType == .fromJSON
    {
      ref_msg_id <- map["o_m_id"]
    }
    
  }
  
  
  
  
  
  func senderId() -> String
  {
    return from
  }
  
  func senderDisplayName() -> String
  {
    return senderDisplayName_
  }
  
  func text() -> String
  {
    return message
  }
  
  func date() -> Date
  {
    return Date(timeIntervalSince1970: create_time / 1000)
  }
  
  func messageHash() -> UInt
  {
    return self.hash_
  }
  
  func isMediaMessage() -> Bool
  {
    return isMediaMessage_
  }
  
  
  func save(){
    RealmManager().saveObject(obj: self)
  }
  
  
  // MARK: - NOCChatItem Functions
  
  
  func uniqueIdentifier() -> String {
    return self.message_id
  }
  
  
  func type() -> String {
    return "\(self.message_type)"
  }
}


class JSONStringToDoubleTransform: TransformType {
  typealias Object = Double
  typealias JSON = String
  func transformFromJSON(_ value: Any?) -> Double? {
    if let strValue = value as? String {
      return Double(strValue)
    }
    return value as? Double ?? nil
  }
  
  func transformToJSON(_ value: Double?) -> String? {
    if let intValue = value {
      let lonValue = CUnsignedLongLong( intValue )
      return "\(lonValue)"
    }
    return nil
  }
  
}
