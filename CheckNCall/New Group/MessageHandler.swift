//
//  MessageHandler.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import ObjectMapper
import XMPPFramework

public class MessageHandler : XMPPHandlerDelegate{
  
  internal static let shared:MessageHandler = MessageHandler()
  public static let GROUP_CHAT:String = "groupchat"
  public var xmppStream:XMPPStream!
  public let database:DatabaseProtocol = TestXMPPDatabaseImpl()
  private var messageHandlerDelegates:[MessageHandlerDelegate] = []
  
  func addMessageHandlerDelegate(messageHandlerDelegate : MessageHandlerDelegate){
    messageHandlerDelegates.append(messageHandlerDelegate)
  }
  //remove spacific delegate from messageHandlerDelegates
  
  func removeMessageDelegate(messageHandlerDelegate:MessageHandlerDelegate) {
    if let index = messageHandlerDelegates.index(where: { $0 === messageHandlerDelegate }) {
      messageHandlerDelegates.remove(at: index)
    }
  }
  
  func didReceiveMessage(incomingMsg : MessageModel, serverTimestamp: Double){
    if !MessageDao().messageExist(message_id: incomingMsg.message_id){
      let receivedMessage = incomingMsg
      receivedMessage.create_time = serverTimestamp.roundTo(places:0)
      let conversation: ConversationModel = ConversationDao().updateConversation(message: receivedMessage)
      let newMessage:MessageModel = MessageModel()
      newMessage.message_id = receivedMessage.message_id
      newMessage.conv_id = conversation.conversation_id
      newMessage.from = receivedMessage.from
      newMessage.to = receivedMessage.to
      newMessage.message = receivedMessage.message
      newMessage.create_time = serverTimestamp.roundTo(places:0)
      newMessage.lat = receivedMessage.lat
      newMessage.long = receivedMessage.long
      newMessage.image_url = receivedMessage.image_url
      newMessage.video_url = receivedMessage.video_url
      newMessage.message_status = MessageStatus.received.rawValue
      newMessage.meetup_id = receivedMessage.meetup_id
      newMessage.meetup_name = receivedMessage.meetup_name
      newMessage.senderDisplayName_ = receivedMessage.senderDisplayName_
      newMessage.ref_msg_id = receivedMessage.ref_msg_id
      
      newMessage.message_status = receivedMessage.message_status
      
      if !receivedMessage.meetup_link.isEmpty{
        newMessage.meetup_link = receivedMessage.meetup_link
        //assign meta data properties manually
        newMessage.metaData_userId = (receivedMessage.meta_data?.user_id) ?? receivedMessage.metaData_userId
        newMessage.metaData_firstName = (receivedMessage.meta_data?.first_name) ?? receivedMessage.metaData_firstName
        newMessage.metaData_lastName = (receivedMessage.meta_data?.last_name) ?? receivedMessage.metaData_lastName
        newMessage.metaData_city = (receivedMessage.meta_data?.city) ?? receivedMessage.metaData_city
        newMessage.metaData_country = (receivedMessage.meta_data?.country) ?? receivedMessage.metaData_country
        newMessage.meta_data = receivedMessage.meta_data
      }
      
      if receivedMessage.from != getValueForUserDefault(key: Constants.userMuzIdKey){
        newMessage.message_status = MessageStatus.received.rawValue
      }
      else if receivedMessage.meetup_id.isEmpty{
        //read status for outgoin msg and for 1 to 1 chat
        newMessage.message_status = MessageStatus.read.rawValue
      }
      
      //newMessage.message_type = receivedMessage.message_type
      let isReplyMessage = !receivedMessage.ref_msg_id.isEmpty ? true : false
      newMessage.message_type = getFinalMessageType(msg_type: receivedMessage.message_type, isReplyMsg: isReplyMessage)
      
      
      //not making changes in getFinalMessageType just setting type here
      if !receivedMessage.meetup_link.isEmpty{
        //change message type to meetupStatusNew
        newMessage.message_type = MessageTypes.meetupStatusNew.rawValue
      }
      newMessage.save()
      
      for messageHandlerDelegate in messageHandlerDelegates{
        messageHandlerDelegate.didMessageReceived?(messageModel: newMessage)
      }
      //update last sync time here
      UserDefaults.standard.set(MessageArchive.archivalMessageTime, forKey: "lastSyncTime")
      MessageArchive.lastSyncTime = MessageArchive.archivalMessageTime
    }
  }
  
  
  func didReceiveDDXMLMessage(message: DDXMLElement, serverTimestamp: Double){
    guard let customDataElements:[DDXMLElement] = message.elements(forName: "custom-data")
      else {
        print("could not find the custom data section in the xml")
        return
    }
    
    if customDataElements.count == 0 {
      return
    }
    
    guard let customDataElement:DDXMLElement = customDataElements[0]
      else {
        print("could not find the specific custom data element")
        return
    }
    
    guard let messageModel:[DDXMLElement] = customDataElement.elements(forName: "message-model")
      else {
        print("could not find the message-model element")
        return
    }
    
    if messageModel != nil && !messageModel.isEmpty{
      if let incomingMsg = Mapper<MessageModel>().map(JSONString: messageModel[0].stringValue!){
        incomingMsg.msg_origin = "archive"
        didReceiveMessage(incomingMsg: incomingMsg, serverTimestamp: serverTimestamp)
      }
      
    }
    
  }
  
  func didReceiveMessage(message:XMPPMessage){
    //        guard let timeStampElements:[DDXMLElement] = message.elements(forName: "server-msg-ts") else {
    //            return
    //        }
    
    var timeStamp : Double?
    //if msg create_time is available then use it else use server-msg-ts
    if let customMessage = message.elements(forName: "custom-data").first{
      if let messageModel = customMessage.elements(forName: "message-model").first{
        if let data = messageModel.stringValue?.data(using: .utf8) {
          do {
            if let dict = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]{
              
              //checking type because create_time is sent as double in iOS version and as String in android version
              if let stamp =  dict["create_time"] as? Double{
                timeStamp = stamp
              }
              else {
                timeStamp = Double(dict["create_time"] as! String)
              }
            }
            
          } catch {
            print(error.localizedDescription)
          }
        }
      }
    }
    else if let serverTimeStamps: DDXMLElement = message.elements(forName: "server-msg-ts").first{
      timeStamp = Double(serverTimeStamps.stringValue!)
    }
    
    guard timeStamp != nil else {
      print("did not find the timestamp element")
      return
    }
    didReceiveDDXMLMessage(message: message, serverTimestamp: timeStamp!)
  }
  
  
  func sendPendingMessages(){
    let pendingXMPPMessages:[MessageModel] = MessageDao().getPendingMessages()
    for message:MessageModel in pendingXMPPMessages{
      if xmppStream.isConnected{
        MessageHandler.shared.sendMessage(messageModel: message, isGroup: !message.meetup_id.isEmpty)
        // NOTE: SUDHAMA
        // this is called when the XMPP connection is authenticated.
        // not sure if this happens on the main thread or the background
        // and also whether any call back is called appropriately to handle the response
        MessageDao().updateStatus(status: MessageStatus.sent.rawValue, messageId: message.message_id)
        
      }
    }
    
  }
  
  func sendMessage(message:String, conversationId:String, customFields:[String:String], peerId:String, messageType:String) -> Bool{
    var toJid:String = peerId + "@" + XMPPConnection.SERVICE
    
    if messageType == MessageHandler.GROUP_CHAT{
      toJid = peerId + "@" + XMPPConnection.MUCLIGHT_SERVICE
    }
    
    let msg = XMPPMessage(type: messageType, to: XMPPJID(string: toJid))
    
    if (messageType != MessageHandler.GROUP_CHAT) {
      msg.addReceiptRequest()
    }
    
    let messageId:String = database.createMessage(message: message, senderId: peerId, messageState: MessageStatus.sending.rawValue, type: messageType, conversationId: conversationId, timestamp: 0, localTimestamp: DateTime.getTimestampInMillis(), customFields: customFields)
    
    
    let customDataElement:DDXMLElement = DDXMLElement.element(withName: "custom-data") as! DDXMLElement
    customDataElement.addAttribute(withName: "xmlns", stringValue: "urn:xmpp:data")
    for customFieldKey in customFields.keys{
      customDataElement.addChild(DDXMLNode.element(withName: customFieldKey, stringValue: customFields[customFieldKey]!) as! DDXMLNode)
    }
    msg.addAttribute(withName: "id", stringValue: messageId)
    msg.addChild(customDataElement)
    msg.addBody(message)
    //msg.addPausedChatState()
    if XMPPConnection.shared.xmppStream != nil  && XMPPConnection.shared.xmppStream.isConnected{
      XMPPConnection.shared.xmppStream.send(msg)
      return true
    }
    
    return false
  }
  
  
  func sendMessage(messageModel : MessageModel, isGroup:Bool){
    let message:String  = messageModel.message
    let conversationId:String = messageModel.conv_id
    var peerId:String = messageModel.to
    var messageType:String = "chat"
    if isGroup == true{
      messageType = "groupchat"
      peerId = messageModel.meetup_id
    }
    var customFields:[String:String] = [:]
    let msg = MessageDao().copyMessageModel(message: messageModel)
    
    //the common method changes the meetupStatus to meetupStatusNew so reset it to meetupStatus when sending to xampp
    if msg.message_type == MessageTypes.meetupStatusNew.rawValue{
      msg.message_type = MessageTypes.meetupStatus.rawValue
    }
    customFields["message-model"] = msg.toJSONString()//MessageDao().copyMessageModel(message: messageModel).toJSONString()
    customFields["title"] = getValueForUserDefault(key: Constants.firstNameKey) + " " + getValueForUserDefault(key: Constants.lastNameKey)
    customFields["id"] = messageModel.message_id
    if sendMessage(message: message, conversationId: conversationId, customFields: customFields, peerId: peerId, messageType: messageType) == true{
      MessageDao().updateStatus(status: MessageStatus.sending.rawValue, messageId: messageModel.message_id)
      for messageHandlerDelegate in messageHandlerDelegates{
        messageHandlerDelegate.didXMPPMessageSent?(messageModel)
      }
    }
    else{
      for messageHandlerDelegate in messageHandlerDelegates{
        messageHandlerDelegate.didXMPPMessageNotSent?(messageModel)
      }
    }
  }
  
  func fetchCustomFields(message:DDXMLElement) -> [String:String]!{
    return [:]
  }
  
  
  /*
   ** Technically these are Chat States and not markers.
   ** Although they are sent similar to marker messages.
   ** The states as per XEP-0085 are
   ** 1. active
   ** 2. composing
   ** 3. paused
   ** 4. inactive
   ** 5. gone
   */
  func sendChatState(isGroup:Bool, peerId:String, markerType:String){
    var messageType:String = "chat"
    var isMarker:Bool = true
    let toJid:String = peerId + "@" + XMPPConnection.SERVICE
    if isGroup == true{
      messageType = "groupchat"
    }
    let msg = XMPPMessage(type: messageType, to: XMPPJID(string: toJid))
    if markerType == "typing"{
      msg.addComposingChatState()
    }
    else if markerType == "paused"{
      msg.addPausedChatState()
    }
    else{
      isMarker = false
    }
    if isMarker == true && XMPPConnection.shared.xmppStream != nil && XMPPConnection.shared.xmppStream.isAuthenticated{
      XMPPConnection.shared.xmppStream.send(msg)
    }
  }
  
  /*
   ** Markers help to indicate the Delivery status of the message
   ** They have only little information about the message such as
   ** Message Id, from, to and some indicator for the Status
   ** The markers cover the following as per XEP-0333
   ** 1. markable
   ** 2. received
   ** 3. displayed
   ** 4. acknowledged
   ** 5. gone
   ** We are using this only for 1 - 1 conversation
   */
  func sendReadChatMarker(peerId:String, messageId: String){
    let toJid:String = peerId + "@" + XMPPConnection.SERVICE
    let msg = XMPPMessage(type: "chat", to: XMPPJID(string: toJid))
    msg.addDisplayedChatMarker(withID: messageId)
    
    if XMPPConnection.shared.xmppStream != nil && XMPPConnection.shared.xmppStream.isAuthenticated{
      XMPPConnection.shared.xmppStream.send(msg)
    }
  }
  
  // Chat states are for active, composing, paused, inactive, gone
  func didReceiveChatState(markerType:String, from:String){
    for messageHandlerDelegate in messageHandlerDelegates{
      messageHandlerDelegate.didReceiveChatState?(markerType:markerType, from:from)
    }
  }
  
  // Chat markers are for Delivered and Displayed
  func didReceiveChatMarker(markerType:String, from:String, messageId: String){
    // TODO: We should update the message status here and then
    // bubble up to whichever chat controller we need to
    // For example, ChatViewController2, if it needs to listen and update
    // the UI. We don't need to then update anywhere else if I am not
    // inside the conversation
    let message = MessageDao().load(message_id: messageId)
    if markerType == "displayed" {
      print("update message Dao but for all older messages")
      MessageDao().updateOutgoingReadStatus(messageId: messageId)
    }
    else if markerType == "received" {
      let messageStatus = MessageStatus.delivered.rawValue
      MessageDao().updateStatus(status: messageStatus,  messageId: messageId)
    }
    
    //        print("ReceivedMarker:\(message?.message_status)")
    // bubble up to the whichever controller needs to do something
    // after the marker has been saved
    for messageHandlerDelegate in messageHandlerDelegates{
      messageHandlerDelegate.didReceiveChatMarker?(markerType:markerType, from:from, messageId: messageId)
    }
  }
}
