//
//  MucLight.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework
public class MucLight : XMPPHandlerDelegate{
  internal static let shared:MucLight = MucLight()
  public static let OWNER_AFFILIATION:String = "owner"
  public static let MEMBER_AFFILIATION:String = "member"
  public static let AFFILIATIONS_XMLNS:String = "urn:xmpp:muclight:0#affiliations"
  public static let MUCLIGHT_CONFIG_XMLNS:String = "urn:xmpp:muclight:0#configuration"
  public static let MUCLIGHT_ROOM_CREATE:String = "urn:xmpp:muclight:0#create"
  public var xmppStream:XMPPStream!
  private var mucHandlerDelegates:[MucLightDelegate] = []
  
  func addMucLightDelegate(delegate : MucLightDelegate){
    mucHandlerDelegates.append(delegate)
  }
  
  
  // Muzenly APP API response to be parsed
  func didReceiveMucLightConfiguration(iq: XMPPIQ, groupId: String){
    
  }
  
  
  func didReceiveAffiliation(affiliationMessage: DDXMLElement, groupId: String){
    let affiliation:String = (affiliationMessage.elements(forName: "x")[0].elements(forName: "user")[0].attribute(forName: "affiliation")?.stringValue)!
    let affiliationUser:String = affiliationMessage.elements(forName: "x")[0].elements(forName: "user")[0].stringValue!
    if affiliation == MucLight.OWNER_AFFILIATION{
      if affiliationUser ==  getValueForUserDefault(key: Constants.userMuzIdKey) + "@" + XMPPConnection.SERVICE{
        
        // Do something on room created
      }
    }
    else if affiliation == MucLight.MEMBER_AFFILIATION{
      if affiliationUser != getValueForUserDefault(key: Constants.userMuzIdKey) + "@" + XMPPConnection.SERVICE{
        
        for mucHandlerDelegate in mucHandlerDelegates{
          mucHandlerDelegate.memberApproved!(meetup_id: groupId)
        }
        
        //MessageHandler.shared.database.createConversation(externalId: groupId, senderId: "", isGroup: true)
        
        
        // TO Be replaced by muzenly app api
        //getRoomConfig(roomId: conversationModel.externalId)
      }
      else{
        
        // save message of user joined
      }
    }
    
  }
  
  
  // Instead Muzenly APP API to be called
  func getRoomConfig(roomId:String){
    let query:DDXMLElement = DDXMLElement( name: "query", xmlns: MucLight.MUCLIGHT_CONFIG_XMLNS)
    let version:DDXMLElement = DDXMLElement(name: "version", stringValue: "abcdefg")
    query.addChild(version)
    xmppStream.send(XMPPIQ(type: "get", to: XMPPJID(string: roomId+"@" + XMPPConnection.MUCLIGHT_SERVICE), elementID: "config"+roomId, child: query))
  }
  
  
  /*
   ** Inspired by the invite users method. Basically if I leave a meetup
   ** then I change my affiliation to none
   ** thesample xmpp IQ type stanza looks like the following
   ** <iq to='5a1a6215954092f630595d8c@muclight.localhost' id='0waLD-186' type='set'><query xmlns='urn:xmpp:muclight:0#affiliations'><user affiliation='none'>57ea4051973e8e986383fcf0@localhost/7EDDF4A578C61EBA151239981333560</user></query></iq>
   */
  func leaveMeetup(roomJID:String, userJID:String){
    let query:DDXMLElement = DDXMLElement( name: "query", xmlns: MucLight.AFFILIATIONS_XMLNS)
    
    let userElement:DDXMLElement = DDXMLElement(name: "user", stringValue: userJID + "@" + XMPPConnection.SERVICE)
    userElement.addAttribute(withName: "affiliation", stringValue: "none")
    query.addChild(userElement)
    xmppStream.send(XMPPIQ(type: "set", to: XMPPJID(string: roomJID + "@" + XMPPConnection.MUCLIGHT_SERVICE), elementID: "i:\(NSUUID().uuidString)", child: query))
    
  }
  
  func inviteUsers(roomJID:String, userJIDs:[String]){
    let query:DDXMLElement = DDXMLElement( name: "query", xmlns: MucLight.AFFILIATIONS_XMLNS)
    for user in userJIDs{
      let userElement:DDXMLElement = DDXMLElement(name: "user", stringValue: user + "@" + XMPPConnection.SERVICE)
      if (getValueForUserDefault(key: Constants.userMuzIdKey) != user){
        userElement.addAttribute(withName: "affiliation", stringValue: "member")
        query.addChild(userElement)
      }
    }
    xmppStream.send(XMPPIQ(type: "set", to: XMPPJID(string: roomJID + "@" + XMPPConnection.MUCLIGHT_SERVICE), elementID: "i:\(NSUUID().uuidString)", child: query))
    
  }
  
  /*
   <iq from='crone1@shakespeare.lit/desktop'
   id='create1'
   to='coven@muclight.shakespeare.lit'
   type='set'>
   <query xmlns='urn:xmpp:muclight:0#create'>
   <configuration>
   <roomname>A Dark Cave</roomname>
   </configuration>
   </query>
   </iq>
   
   */
  func createRoom(roomId: String, roomName: String){
    let queryElement:DDXMLElement = DDXMLElement(name: "query", xmlns: MucLight.MUCLIGHT_ROOM_CREATE)
    let configurationElement:DDXMLElement = DDXMLElement(name:"configuration")
    let roomNameElement:DDXMLElement = DDXMLElement(name: "roomname", stringValue: roomName)
    configurationElement.addChild(roomNameElement)
    queryElement.addChild(configurationElement)
    xmppStream.send(XMPPIQ(type: "set", to: XMPPJID(string: roomId+"@" + XMPPConnection.MUCLIGHT_SERVICE), elementID: generateUniqueID(), child: queryElement))
  }
}
