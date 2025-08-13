//
//  TestXMPPDatabaseImpl.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework
public class TestXMPPDatabaseImpl : DatabaseProtocol{
  
  
  
  public func createConversation(externalId:String, senderId:String, isGroup:Bool){
  }
  
  public func updateConversation(timestamp:String, lastMessage:String, conversationId:String){
    
    
  }
  
  public func createMessage(messageId:String, message:String, senderId:String, messageState:String, type:String, conversationId: String, timestamp:Int64, localTimestamp:Int64, customFields:[String:String]){
    
  }
  
  
  public func createMessage(message:String, senderId:String, messageState:String, type:String, conversationId: String, timestamp:Int64, localTimestamp:Int64, customFields:[String:String]) -> String{
    return customFields["id"]!
  }
  
  public func updateMessage(state:String, messageId:String){
    
  }
  
  public func getConversationId(jabberId:String, messageType: String, threadId: String!) -> String{
    return ""
    
  }
  
  public func doesMessageExist(messageId:String) -> Bool{
    return true
  }
  
  public func getPendingMessages() -> [XMPPMessage]{
    return []
  }
}
