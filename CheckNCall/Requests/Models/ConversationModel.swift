//
//  ConversationModel.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import UIKit
import ObjectMapper
import RealmSwift

class ConversationModel: Object, Mappable
{
  @objc dynamic var conversation_id : String = ""
  @objc dynamic var peer_id : String = ""
  @objc dynamic var to_first_name : String = ""
  @objc dynamic var to_last_name : String = ""
  @objc dynamic var last_message : String = ""
  @objc dynamic var last_message_time : String = ""
  @objc dynamic var unread_count = 0
  @objc dynamic var sender_id : String = ""
  @objc dynamic var is_typing : Bool = false
  @objc dynamic var total_msg_count : Int = 0
  @objc dynamic var meetup_id: String = ""
  @objc dynamic var meetup_name: String = ""
  @objc dynamic var conversation_type : Int = ConversationTypes.connect.rawValue
  var mute_option : ChatMuteOptions = .none
  @objc dynamic var mute_exp_time : String = ""
  
  convenience required init?(map: Map)
  {
    self.init()
  }
  
  override class func primaryKey() -> String {
    return "conversation_id"
  }
  
  override static func ignoredProperties() -> [String] {
    return ["meetup_info","mute_option"]
  }
  
  func mapping(map: Map)
  {
    conversation_id <- map["_id"]
    peer_id <- map["orig_to"]
    to_first_name <- map["first_name"]
    to_last_name <- map["last_name"]
    last_message <- map["last_msg"]
    last_message_time <- map["last_msg_time"]
    sender_id <- map["orig_from"]
    total_msg_count <- map["msg_count"]
    unread_count <- map["unread_count"]
  }
  
  func save(){
    RealmManager().saveObject(obj: self)
  }
  //
  //    func update(){
  //        RealmManager().saveObject(obj: self)
  //
  //    }
}
