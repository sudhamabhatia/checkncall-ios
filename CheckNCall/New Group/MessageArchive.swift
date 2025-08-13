//
//  MessageArchive.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework

/* Uses XEP - 313 V 0.5 */
public class MessageArchive : XMPPHandlerDelegate{
  
  public static let  BATCH_SIZE:Int = 10
  internal static let shared:MessageArchive = MessageArchive()
  public static let MAM_XMLNS:String = "urn:xmpp:mam:1"
  public static let RSM_XMLNS:String = "http://jabber.org/protocol/rsm"
  public static var historyProcessingInProgress:Bool = false
  public static var lastSyncTime:String = NSDate(timeIntervalSince1970: TimeInterval(0)).xmppDateTimeString
  public static var  lastArchiveId:String = ""
  public static var archivalMessageTime:String = NSDate(timeIntervalSince1970: TimeInterval(DateTime.getTimestampInMillis()) / 1000.0).xmppDateTimeString
  public static var autoSyncEnabled:Bool = false
  private var lastMarker = ""
  
  public init(){
    if UserDefaults.standard.value(forKey: "lastSyncTime") != nil{
      MessageArchive.lastSyncTime = UserDefaults.standard.value(forKey: "lastSyncTime") as! String
    }
    else{
      //            MessageArchive.lastSyncTime =
      NSDate(timeIntervalSince1970: TimeInterval(0)).xmppDateTimeString
    }
    print(MessageArchive.lastSyncTime)
  }
  
  /* Sample IQ
   <iq type='set' id='q29302'>
   <query xmlns='urn:xmpp:mam:1'>
   <x xmlns='jabber:x:data' type='submit'>
   <field var='FORM_TYPE' type='hidden'>
   <value>urn:xmpp:mam:1</value>
   </field>
   <field var='start'>
   <value>2010-08-07T00:00:00Z</value>
   </field>
   </x>
   <set xmlns='http://jabber.org/protocol/rsm'>
   <max>10</max>
   <after>09af3-cc343-b409f</after>
   </set>
   </query>
   </iq>
   */
  
  public func getMessagesFromArchive(after : String!, runningArchive: Bool = false){
    objc_sync_enter(self)
    
    if MessageArchive.historyProcessingInProgress == false || runningArchive == true{
      MessageArchive.historyProcessingInProgress = true
      let queryElement:DDXMLElement = DDXMLElement(name: "query", xmlns: MessageArchive.MAM_XMLNS)
      var formFields:[String:String] = [String:String]()
      
      // NOTE: That as per the documentation the start time stamp to query MAM should
      // be in the ISO format but somehow the results are coming with milliseconds also
      // This needs to be looked into and fixed when possible
      formFields["start"] = MessageArchive.lastSyncTime
      queryElement.addChild(getForm(fields: formFields, formType: MessageArchive.MAM_XMLNS))
      let rsmElement:DDXMLElement = DDXMLElement(name: "set", xmlns: MessageArchive.RSM_XMLNS)
      let maxElement:DDXMLElement = DDXMLElement(name: "max", numberValue: MessageArchive.BATCH_SIZE as NSNumber)
      rsmElement.addChild(maxElement)
      if after != nil{
        let afterElement:DDXMLElement = DDXMLElement(name: "after", stringValue: after)
        rsmElement.addChild(afterElement)
      }
      queryElement.addChild(rsmElement)
      if XMPPConnection.shared.xmppStream != nil && XMPPConnection.shared.xmppStream.isAuthenticated{
        XMPPConnection.shared.xmppStream.send(XMPPIQ(type: "set", child: queryElement))
      }
    }
    objc_sync_exit(self)
    
  }
  
  public func didReceiveArchiveMessage(mamMessage: DDXMLElement, messageId: String){
    objc_sync_enter(self)
    
    let message:DDXMLElement = mamMessage.elements(forName: "forwarded")[0].elements(forName: "message")[0]
    
    let delay:DDXMLElement = mamMessage.elements(forName: "forwarded")[0].elements(forName: "delay")[0]
    
    var timeStamp : String?
    //        if msg create_time is available then use it else use server-msg-ts
    if let customMessage = message.elements(forName: "custom-data").first{
      if let messageModel = customMessage.elements(forName: "message-model").first{
        if let data = messageModel.stringValue?.data(using: .utf8) {
          do {
            if let dict = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]{
              if let stamp =  dict["create_time"] as? String{
                timeStamp = stamp
              }
              else {
                timeStamp = String(dict["create_time"] as! Double)
              }
            }
          } catch {
            print(error.localizedDescription)
          }
        }
      }
    }
    else if let serverTimeStamps: DDXMLElement = message.elements(forName: "server-msg-ts").first{
      timeStamp = serverTimeStamps.stringValue!
    }
    
    
    
    MessageArchive.archivalMessageTime = timeStamp ?? (delay.attribute(forName: "stamp")?.stringValue!)!
    MessageArchive.lastArchiveId = (mamMessage.attribute(forName: "id")?.stringValue)!
    MessageArchive.lastSyncTime = MessageArchive.archivalMessageTime
    
    let messageChild = message.child(at: 0) as! DDXMLElement
    let xmlns:String = messageChild.xmlns()!
    
    if xmlns == MucLight.AFFILIATIONS_XMLNS{
      MucLight.shared.didReceiveAffiliation(affiliationMessage: message, groupId: (delay.attribute(forName: "from")?.stringValue?.replacingOccurrences(of: "@" + XMPPConnection.MUCLIGHT_SERVICE, with: ""))!)
    }
    else{
      var dateString = DateTime.getTimesatampInMillis(xmppDateTime:(delay.attribute(forName: "stamp")?.stringValue)!)
      
      if timeStamp != nil{
        dateString = Double(timeStamp!)!
      }
      
      MessageHandler.shared.didReceiveDDXMLMessage(message: message, serverTimestamp: dateString)
    }
    
    
    objc_sync_exit(self)
    
  }
  
  
  func didReceiveMAMQueryResult(iq: XMPPIQ){
    objc_sync_enter(self)
    let count:Int = Int(iq.elements(forName: "fin")[0].elements(forName: "set")[0].elements(forName: "count")[0].stringValue!)!
    if count > MessageArchive.BATCH_SIZE{
      if !iq.elements(forName: "fin")[0].elements(forName: "set")[0].elements(forName: "last").isEmpty{
        lastMarker = iq.elements(forName: "fin")[0].elements(forName: "set")[0].elements(forName: "last")[0].stringValue!
        print("Result LastMarker " + lastMarker + "ArchiveId " + MessageArchive.lastArchiveId)
        getMessagesFromArchive(after: lastMarker, runningArchive: true)
        
      }
    }
    else{
      lastMarker = ""
      MessageArchive.lastSyncTime = MessageArchive.archivalMessageTime
      UserDefaults.standard.set(MessageArchive.archivalMessageTime, forKey: "lastSyncTime")
      MessageArchive.historyProcessingInProgress = false
      MessageArchive.autoSyncEnabled = true
      //  Code below to be placed in right place after reafactoring of app.
      // Refresh Conversation Details
      
    }
    objc_sync_exit(self)
    
    
  }
  
  func didReceiveMessage(message:XMPPMessage){
    if MessageArchive.autoSyncEnabled == true {
      
      var timeStamp : Double?
      // if msg create_time is available then use it else use server-msg-ts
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
      
      if timeStamp == nil{
        // Marker messages and status messages will not have server-msg-ts
        guard let serverTimeStamps: [DDXMLElement] = message.elements(forName: "server-msg-ts") else {
          return
        }
        
        if serverTimeStamps.count == 0 {
          return
        }
        guard let serverTimeStamp:Int64 = Int64(serverTimeStamps[0].stringValue!)! else {return}
        timeStamp = Double(serverTimeStamp)
      }
      
      let dateTime:NSDate = NSDate(timeIntervalSince1970: TimeInterval(timeStamp!))
      MessageArchive.lastSyncTime = dateTime.xmppDateTimeString
      UserDefaults.standard.set(dateTime.xmppDateTimeString, forKey: "lastSyncTime")
    }
  }
}
