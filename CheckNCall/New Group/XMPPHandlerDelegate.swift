//
//  XMPPHandlerDelegate.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework
@objc protocol XMPPHandlerDelegate {
  @objc optional func didAuthenticate(stream:XMPPStream)
  @objc optional func didNotAuthenticate(stream:XMPPStream)
  @objc optional func didReceiveArchiveMessage(mamMessage: DDXMLElement, messageId: String)
  @objc optional func didReceiveMessage(message:XMPPMessage)
  @objc optional func didReceiveAffiliation(affiliationMessage: DDXMLElement, groupId: String)
  @objc optional func didReceivePresence()
  @objc optional func didReceiveMucLightConfiguration(iq: XMPPIQ, groupId: String)
  @objc optional func didReceiveMAMQueryResult(iq: XMPPIQ)
  @objc optional func didConnect(stream: XMPPStream)
  // Chat markers refer to delivery statuses : delivered and displayed
  @objc optional func didReceiveChatMarker(markerType:String, from:String, messageId: String)
  // Chat status can active, composing, paused, inactive or gone
  @objc optional func didReceiveChatState(markerType:String, from:String)
}
