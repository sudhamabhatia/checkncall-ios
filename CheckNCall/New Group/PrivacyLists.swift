//
//  PrivacyLists.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import KissXML
import XMPPFramework

public func modifyUserAuthStatus(user:String, authStatus:String){
  
  if authStatus == "BLOCKED" {
    let block:DDXMLElement = DDXMLElement(name: "block", xmlns: "urn:xmpp:blocking")
    let item:DDXMLElement = DDXMLElement(name: "item")
    item.addAttribute(withName: "jid", stringValue: user + "@" + XMPPConnection.SERVICE)
    block.addChild(item)
    XMPPConnection.shared.xmppStream.send(XMPPIQ(type: "set", child: block))
  }
    
  else{
    let unblock:DDXMLElement = DDXMLElement(name: "unblock", xmlns: "urn:xmpp:blocking")
    let item:DDXMLElement = DDXMLElement(name: "item")
    item.addAttribute(withName: "jid", stringValue: user + "@" + XMPPConnection.SERVICE)
    unblock.addChild(item)
    XMPPConnection.shared.xmppStream.send(XMPPIQ(type: "set", child: unblock))
  }
  
}
