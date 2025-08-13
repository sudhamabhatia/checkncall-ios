//
//  PushNotification.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework

public func registerForApns(deviceToken: Data){
  
  
  if (XMPPConnection.shared.xmppStream != nil && XMPPConnection.shared.xmppStream.isAuthenticated){
    let tokenParts = deviceToken.map { data -> String in
      return String(format: "%02.2hhx", data)
    }
    
    let token = tokenParts.joined()
    let hostJid:XMPPJID = XMPPJID(string:"localhost")!
    
    let jid:XMPPJID = XMPPJID(string:"pubsub.localhost")!
    var options=[String: String]();
    options["token"] = token
    
    
    
    //TODO: To be executed once for user, put this code in right place as 357 lib
    let pubsubElement:DDXMLElement = DDXMLElement.element(withName: "pubsub") as! DDXMLElement
    pubsubElement.addAttribute(withName: "xmlns", stringValue: "http://jabber.org/protocol/pubsub")
    
    let createElement:DDXMLElement = DDXMLElement.element(withName: "create") as! DDXMLElement
    createElement.addAttribute(withName: "node", stringValue: UIDevice.current.identifierForVendor!.uuidString)
    createElement.addAttribute(withName: "type", stringValue: "push")
    
    pubsubElement.addChild(createElement)
    
    XMPPConnection.shared.xmppStream.send(XMPPIQ(type: "set", to: jid, elementID: generateUniqueID(), child: pubsubElement))
    
    
    
    
    //XMPP Framework bug
    
    let enableElement:DDXMLElement = DDXMLElement.element(withName: "enable") as! DDXMLElement
    enableElement.addAttribute(withName: "xmlns", stringValue: "urn:xmpp:push:0")
    enableElement.addAttribute(withName: "jid", stringValue: jid.bare)
    enableElement.addAttribute(withName: "node", stringValue: UIDevice.current.identifierForVendor!.uuidString)
    let dataForm:DDXMLElement = DDXMLElement.element(withName: "x") as! DDXMLElement
    dataForm.addAttribute(withName: "xmlns", stringValue: "jabber:x:data")
    dataForm.addAttribute(withName: "type", stringValue: "submit")
    
    
    let formField:DDXMLElement = DDXMLElement.element(withName: "field") as! DDXMLElement
    formField.addAttribute(withName: "var", stringValue: "FORM_TYPE")
    
    formField.addChild(DDXMLNode.element(withName: "value", stringValue: "http://jabber.org/protocol/pubsub#publish-options") as! DDXMLNode)
    
    let serviceField:DDXMLElement = DDXMLElement.element(withName: "field") as! DDXMLElement
    serviceField.addAttribute(withName: "var", stringValue: "service")
    serviceField.addChild(DDXMLNode.element(withName: "value", stringValue: "apns") as! DDXMLNode)
    
    let silentField:DDXMLElement = DDXMLElement.element(withName: "field") as! DDXMLElement
    silentField.addAttribute(withName: "var", stringValue: "silent")
    silentField.addChild(DDXMLNode.element(withName: "value", stringValue: "true") as! DDXMLNode)
    
    
    let modeField:DDXMLElement = DDXMLElement.element(withName: "field") as! DDXMLElement
    modeField.addAttribute(withName: "var", stringValue: "mode")
    modeField.addChild(DDXMLNode.element(withName: "value", stringValue: "prod") as! DDXMLNode)
    
    let deviceIdField:DDXMLElement = DDXMLElement.element(withName: "field") as! DDXMLElement
    deviceIdField.addAttribute(withName: "var", stringValue: "device_id")
    deviceIdField.addChild(DDXMLNode.element(withName: "value", stringValue: token) as! DDXMLNode)
    
    let apnsTopic:DDXMLElement = DDXMLElement.element(withName: "field") as! DDXMLElement
    apnsTopic.addAttribute(withName: "var", stringValue: "topic")
    apnsTopic.addChild(DDXMLNode.element(withName: "value", stringValue: "com.muzenly.muzenlyiosapp.notificationservice") as! DDXMLNode)
    
    
    
    dataForm.addChild(formField)
    dataForm.addChild(serviceField)
    dataForm.addChild(deviceIdField)
    dataForm.addChild(modeField)
    dataForm.addChild(silentField)
    enableElement.addChild(dataForm)
    
    print(enableElement.xmlString)
    XMPPConnection.shared.xmppStream.send(XMPPIQ(type:"set", elementID: generateUniqueID(), child: enableElement))
    
  }
}
