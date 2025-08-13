//
//  MessageHandlerDelegate.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
@objc protocol MessageHandlerDelegate{
  @objc optional func didXMPPMessageSent(_ response: MessageModel)
  @objc optional func didXMPPMessageNotSent(_ response: MessageModel)
  @objc optional func didMessageReceived(messageModel: MessageModel)
  // Chat states are for active, composing, paused, inactive, gone
  @objc optional func didReceiveChatState(markerType:String, from:String)
  // Chat markers are for Delivered and Displayed
  @objc optional func didReceiveChatMarker(markerType:String, from:String, messageId: String)
}
