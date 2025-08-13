//
//  ConversationDao.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import RealmSwift

public class ConversationDao{
  
  func updateConversation(message:MessageModel) -> ConversationModel{
    var conversation:ConversationModel!
    let conversationType : ConversationTypes = getConversationType(message: message)
    
    if conversationType == ConversationTypes.meetup{
      conversation = ConversationDao().load(withMeetup: message.meetup_id)
    }
    else{
      conversation = ConversationDao().load(withPeer: getPeerId(message: message))
    }
    
    conversation = ConversationModel()
    conversation.conversation_id = generateUniqueID()
    conversation.peer_id = getPeerId(message: message)
    conversation.to_first_name = getPeerName(message: message)
    conversation.last_message = message.message
    conversation.last_message_time = String(message.create_time)
    conversation.unread_count = 0
    conversation.total_msg_count = 1
    conversation.conversation_type = conversationType.rawValue
    conversation.meetup_id = message.meetup_id
    conversation.meetup_name = message.meetup_name
    conversation.save()
    
    return conversation
  }
  
  func updateConversation(conversation: ConversationModel){
    conversation.save()
  }
  
  func updateConversation(user_id: String!, user_name: String!){
    let conversation:ConversationModel = load(withPeer: user_id)
    let realm:Realm = RealmManager().getRealm()
    realm.beginWrite()
    conversation.to_first_name = user_name
    try! realm.commitWrite()
  }
  
  func updateConversation(meetup_id: String!, meetup_name: String!){
    let conversation:ConversationModel = load(withMeetup: meetup_id)
    let realm:Realm = RealmManager().getRealm()
    realm.beginWrite()
    conversation.meetup_name = meetup_name
    try! realm.commitWrite()
  }
  
  
  func load(withMeetup: String) -> ConversationModel!{
    if let conversations:Results<ConversationModel> = RealmManager().getRealm().objects(ConversationModel.self).filter("meetup_id = '"+withMeetup+"'"){
      return conversations.first
    }
    return nil
  }
  
  func load(withPeer: String) -> ConversationModel!{
    if let conversations:Results<ConversationModel> = RealmManager().getRealm().objects(ConversationModel.self).filter("peer_id = '"+withPeer+"' and conversation_type="+String(ConversationTypes.connect.rawValue)){
      return conversations.first
    }
    return nil
  }
  
  func load(withConversationId: String) -> ConversationModel!{
    if let conversations:Results<ConversationModel> = RealmManager().getRealm().objects(ConversationModel.self).filter("conversation_id = '"+withConversationId+"'"){
      return conversations.first
    }
    return nil
  }
  
  func save(conversation: ConversationModel){
    RealmManager().saveObject(obj: conversation)
  }
  
  func loadConversations() -> [ConversationModel]!{
    var conversationList = [ConversationModel]()
    if var conversations:Results<ConversationModel> = RealmManager().getRealm().objects(ConversationModel.self){
      conversations = conversations.sorted(byKeyPath: "last_message_time", ascending: false)
      for conversation in conversations{
        conversationList.append(conversation)
      }
    }
    return conversationList
  }
  
  func countConverstaions() -> Int{
    return RealmManager().getRealm().objects(ConversationModel.self).count
  }
  
  func unreadCount() -> Int{
    return RealmManager().getRealm().objects(ConversationModel.self).sum(ofProperty: "unread_count")
  }
  
  func copyConversation(conversation: ConversationModel) -> ConversationModel{
    let newConversation: ConversationModel = ConversationModel()
    newConversation.conversation_id = conversation.conversation_id
    newConversation.conversation_type = conversation.conversation_type
    newConversation.peer_id = conversation.peer_id
    newConversation.to_first_name = conversation.to_first_name
    newConversation.last_message = conversation.last_message
    newConversation.last_message_time = conversation.last_message_time
    newConversation.unread_count = conversation.unread_count
    newConversation.total_msg_count = conversation.total_msg_count
    newConversation.conversation_type = conversation.conversation_type
    newConversation.meetup_id = conversation.meetup_id
    return newConversation
  }
  
  func updateUnreadCount(conversation_id: String, count: Int){
    let conversation:ConversationModel = load(withConversationId: conversation_id)
    let realm:Realm = RealmManager().getRealm()
    realm.beginWrite()
    conversation.unread_count = count
    try! realm.commitWrite()
  }
  
  func updateMessage(conversation_id: String, last_message: String, last_message_time: String, order_id: String, message: MessageModel){
    var conversation:ConversationModel = load(withConversationId: conversation_id)
    let realm:Realm = RealmManager().getRealm()
    realm.beginWrite()
    let peerName = getPeerName(message: message)
    if peerName != "" {
      conversation.to_first_name = peerName
    }
    conversation.meetup_name = message.meetup_name
    conversation.last_message = last_message
    conversation.last_message_time = last_message_time
    conversation.unread_count = conversation.unread_count + 1
    conversation.total_msg_count = conversation.total_msg_count + 1
    try! realm.commitWrite()
  }
  
  
  
}
