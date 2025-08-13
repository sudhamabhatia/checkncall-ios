//
//  DatabaseProtocol.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework

public protocol DatabaseProtocol {
  
  func createConversation(externalId:String, senderId:String, isGroup:Bool)
  
  func updateConversation(timestamp:String, lastMessage:String, conversationId:String)
  
  func createMessage(messageId:String, message:String, senderId:String, messageState:String, type:String, conversationId: String, timestamp:Int64, localTimestamp:Int64, customFields:[String:String])
  
  
  func createMessage(message:String, senderId:String, messageState:String, type:String, conversationId: String, timestamp:Int64, localTimestamp:Int64, customFields:[String:String]) -> String
  
  func updateMessage(state:String, messageId:String)
  
  func getConversationId(jabberId:String, messageType: String, threadId: String!) -> String
  
  func doesMessageExist(messageId:String) -> Bool
  
  func getPendingMessages() -> [XMPPMessage]
}
