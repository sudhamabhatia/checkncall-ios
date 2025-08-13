//
//  RequestUtils.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation

func generateUniqueID() -> String
{
  return UUID().uuidString
}


func getFinalMessageType(msg_type : Int, isReplyMsg : Bool) -> Int
{
  if isReplyMsg
  {
    switch(msg_type)
    {
    case MessageTypes.text.rawValue: return MessageTypes.replyWithText.rawValue
      
    case MessageTypes.images.rawValue : return MessageTypes.replyWithImg.rawValue
      
    case MessageTypes.location.rawValue : return MessageTypes.replyWithLocation.rawValue
      
    default : return msg_type
    }
  }
  
  return msg_type
}

func getSubStringFromXMLTag(tag:String,xmlString:String)->String?{
  
  let startTag = "<\(tag)"
  let endTag = "</" + tag + ">" //"<\\\(tag)>"
  
  var resultStr : NSString?
  
  let scanner = Scanner(string: xmlString)
  scanner.scanUpTo(startTag, into: nil)
  scanner.scanLocation = scanner.scanLocation + startTag.count
  
  //gives string btw <tag && </tag>
  scanner.scanUpTo(endTag, into: &resultStr)
  //===========================
  //now get string btw id=\ and \">
  let arr = resultStr!.components(separatedBy: "\"")
  return arr[3]
  //    return resultStr as? String
}
func getChatMessageType(msg_type : Int) -> Int
{
  switch(msg_type)
  {
  case MessageTypes.replyWithText.rawValue : return MessageTypes.text.rawValue
    
  case MessageTypes.replyWithImg.rawValue : return MessageTypes.images.rawValue
    
  case MessageTypes.replyWithLocation.rawValue : return MessageTypes.location.rawValue
    
  default : return msg_type
  }
}

func getConversationType(message : MessageModel) -> ConversationTypes{
  if !message.meetup_id.isEmpty{
    return ConversationTypes.meetup
  }
  else{
    return ConversationTypes.connect
  }
}

func getPeerId(message: MessageModel) -> String{
  let myId:String = getValueForUserDefault(key: Constants.userMuzIdKey)
  
  if message.from == myId{
    return message.to
  }
  else{
    return message.from
  }
}

func getPeerName(message:MessageModel) -> String{
  let myId:String = getValueForUserDefault(key: Constants.userMuzIdKey)
  
  if message.from == myId{
    return ""
  }
  else{
    return message.senderDisplayName_
  }
}
