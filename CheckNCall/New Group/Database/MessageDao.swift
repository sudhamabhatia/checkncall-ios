//
//  MessageDao.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import RealmSwift

public class MessageDao{
  
  func messageExist(message_id : String) -> Bool{
    if let messages:Results<MessageModel> = RealmManager().getRealm().objects(MessageModel.self).filter("message_id = '"+message_id+"'"){
      if messages.first != nil{
        return true
      }
      else{
        return false
      }
    }
    return false
  }
  
  func load(message_id : String) -> MessageModel!{
    if let messages:Results<MessageModel> = RealmManager().getRealm().objects(MessageModel.self).filter("message_id = '"+message_id+"'"){
      if messages != nil{
        return messages.first
      }
    }
    return nil
  }
  
  func getMessages(conversation_id: String) -> [MessageModel]{
    var messageList = [MessageModel]()
    if let messages:Results<MessageModel> = RealmManager().getRealm().objects(MessageModel.self).filter("conv_id = '"+conversation_id+"'"
      ).sorted(byKeyPath: "create_time", ascending: true){
      for message in messages{
        print("convId \(message.message) & \(message.conv_id)")
        //                if !message.meetup_id.isEmpty && message.senderDisplayName_ == "Ekaterina"{
        //                    print("Source is \(message.msg_origin) & \(message.message)")
        //                    print("Test times are : current time = \(message.testCurrTime)\n server time = \(message.testSeverTime)\n delay time = \(message.testDelayTime) \n created time value : \(message.create_time)")
        //                }
        messageList.append(copyMessageModel(message: message))
      }
    }
    return messageList
  }
  
  func getLastUnreadMessage(conversation_id: String) -> MessageModel! {
    let predicate = NSPredicate(format: "conv_id = %@ AND message_status = %@", conversation_id, MessageStatus.received.rawValue)
    //let predicate = NSPredicate(format: "conv_id = %@", conversation_id)
    
    if let lastMessage = RealmManager()
      .getRealm()
      .objects(MessageModel.self)
      .filter(predicate)
      .sorted(byKeyPath: "create_time", ascending: true)
      .last {
      return copyMessageModel(message: lastMessage)
    }
    //this condition can arise if there is no conversation
    // with that person
    return nil
  }
  
  func save(message:MessageModel){
    RealmManager().saveObject(obj: message)
  }
  
  func copyMessageModel(message: MessageModel) -> MessageModel{
    var newMessage:MessageModel = MessageModel()
    newMessage.message_id = message.message_id
    newMessage.message = message.message
    newMessage.conv_id = message.conv_id
    newMessage.from = message.from
    newMessage.to = message.to
    newMessage.create_time = message.create_time
    newMessage.image_url = message.image_url
    newMessage.video_url = message.video_url
    newMessage.message_type = message.message_type
    newMessage.lat = message.lat
    newMessage.long = message.long
    newMessage.ref_msg_id = message.ref_msg_id
    newMessage.message_status = message.message_status
    newMessage.meetup_id = message.meetup_id
    newMessage.meetup_name = message.meetup_name
    newMessage.senderDisplayName_ = message.senderDisplayName_
    newMessage.meetup_link = message.meetup_link
    
    if !message.meetup_link.isEmpty{
      newMessage.meta_data = message.meta_data
      //assign meta data properties manually
      newMessage.metaData_userId = message.metaData_userId
      newMessage.metaData_firstName = message.metaData_firstName
      newMessage.metaData_lastName = message.metaData_lastName
      newMessage.metaData_city = message.metaData_city
      newMessage.metaData_country = message.metaData_country
      //set type to meetupJoinStatusNew
      newMessage.message_type = MessageTypes.meetupStatusNew.rawValue
    }
    
    return newMessage
  }
  
  func updateImageUrl(messageId: String, imageUrl: String, status: String) -> MessageModel{
    let message:MessageModel = MessageDao().load(message_id : messageId)
    let realm:Realm = RealmManager().getRealm()
    realm.beginWrite()
    message.image_url = imageUrl
    message.message_status = MessageStatus.sending.rawValue
    try! realm.commitWrite()
    
    return MessageDao().load(message_id : messageId)
  }
  
  func updateVideoUrl(messageId: String, videoUrl: String, status: String) -> MessageModel{
    let message:MessageModel = MessageDao().load(message_id : messageId)
    let realm:Realm = RealmManager().getRealm()
    realm.beginWrite()
    message.video_url = videoUrl
    message.message_status = MessageStatus.sending.rawValue
    try! realm.commitWrite()
    
    return MessageDao().load(message_id : messageId)
  }
  
  func updateStatus(status: String, pmt_status: Int, messageId: String){
    let message:MessageModel = MessageDao().load(message_id : messageId)
    let realm:Realm = RealmManager().getRealm()
    realm.beginWrite()
    message.message_status = status
    try! realm.commitWrite()
  }
  
  func updateStatus(status: String,  messageId: String){
    let message:MessageModel! = MessageDao().load(message_id : messageId)
    if message != nil{
      let realm:Realm = RealmManager().getRealm()
      realm.beginWrite()
      message.message_status = status
      try! realm.commitWrite()
    }
  }
  
  /*
   ** The assumption we are making is that if the last incoming
   ** unread message has been read, all older ones should be marked
   ** as read as well.
   ** Hence, with the time stamp of the last unread message, we
   ** mark all older INCOMING messages as read
   **
   */
  func updateReadStatus(lastUnreadMessageTime: Double, conv_id: String) {
    let myId = getValueForUserDefault(key: Constants.userMuzIdKey)
    let predicate = NSPredicate(format: "create_time <= %d AND to = %@ AND  conv_id = %@", lastUnreadMessageTime, myId, conv_id)
    if let readMessages:Results<MessageModel> = RealmManager()
      .getRealm()
      .objects(MessageModel.self)
      .filter(predicate) {
      let realm:Realm = RealmManager().getRealm()
      realm.beginWrite()
      for message in readMessages {
        message.message_status = MessageStatus.read.rawValue
      }
      try! realm.commitWrite()
    }
  }
  
  /*
   ** When I get the "displayed" marker from the other client
   ** for messages I sent, I should update all the outging messages
   ** with "Read" status for messages which have timestamp less than
   ** or equal to the message for which I got the "displayed"
   ** chat marker
   */
  func updateOutgoingReadStatus(messageId: String) {
    let message:MessageModel! = MessageDao().load(message_id : messageId)
    if message != nil{
      let convId = message.conv_id
      let messageTimeUTC = message.create_time
      let myId = getValueForUserDefault(key: Constants.userMuzIdKey)
      //            let predicate = NSPredicate(format: "create_time <= %d AND from = %@ AND  conv_id = %@", messageTimeUTC, myId, convId)
      
      
      if let readMessages:Results<MessageModel> = RealmManager()
        .getRealm()
        .objects(MessageModel.self)
        .filter("create_time <= %d AND from = %@ AND conv_id = %@",messageTimeUTC,myId,convId) {
        let realm:Realm = RealmManager().getRealm()
        realm.beginWrite()
        
        for message in readMessages {
          message.message_status = MessageStatus.read.rawValue
        }
        try! realm.commitWrite()
      }
    }
  }
  
  func getPendingMessages() -> [MessageModel]{
    var messageList = [MessageModel]()
    if let messages:Results<MessageModel> = RealmManager().getRealm().objects(MessageModel.self).filter("message_status = '"+MessageStatus.sending.rawValue+"'"){
      for message in messages{
        messageList.append(copyMessageModel(message: message))
      }
    }
    return messageList
  }
  
  func getUniqueMemberIds(conversation_id: String) -> [String]{
    
    let uniqueMemberIds = Array(Set(RealmManager().getRealm().objects(MessageModel.self).filter("conv_id = '"+conversation_id+"'").value(forKey: "from") as! [String]))
    
    return uniqueMemberIds
  }
  
  //this returns an array of messageId String upto the time stamp i.e. create time
  func getMessegesUptoTimeFor(message:MessageModel) -> [String]? {
    var arrReadMessages : [String]?
    
    let convId = message.conv_id
    let messageTimeUTC = message.create_time
    let myId = getValueForUserDefault(key: Constants.userMuzIdKey)
    let predicate = NSPredicate(format: "create_time <= %d AND from = %@ AND  conv_id = %@", messageTimeUTC, myId, convId)
    if let readMessages:Results<MessageModel> = RealmManager()
      .getRealm()
      .objects(MessageModel.self)
      .filter(predicate) {
      for message in readMessages {
        arrReadMessages?.append(message.message_id)
      }
    }
    return arrReadMessages
  }
}
