//
//  XMPPHandler.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework
public class XMPPHandler : NSObject, XMPPStreamDelegate, XMPPReconnectDelegate{
  internal static let shared:XMPPHandler = XMPPHandler()
  private var xmppHandlerDelegates:[XMPPHandlerDelegate] = []
  
  func addDelegate(delegate:XMPPHandlerDelegate){
    self.xmppHandlerDelegates.append(delegate)
  }
  
  public func xmppStreamDidConnect(_ stream: XMPPStream!) {
    for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
      delegate.didConnect?(stream: stream)
    }
  }
  
  
  
  func xmppStreamWillConnect(_stream: XMPPStream!){
    
    
  }
  
  
  
  public func xmppStreamDidAuthenticate(_ stream: XMPPStream!) {
    for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
      delegate.didAuthenticate?(stream: stream)
    }
    
  }
  
  public func xmppStream(_ stream: XMPPStream!, didNotAuthenticate error: DDXMLElement!) {
    for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
      delegate.didNotAuthenticate?(stream: stream)
    }
  }
  
  public func xmppStream(_ sender: XMPPStream!, didReceive message: XMPPMessage!){
    let messageChild = message.child(at: 0) as! DDXMLElement
    let xmlns:String = messageChild.xmlns()!
    if message.type != "error"{
      
      // CHAT MARKERS
      // DELIVERED CHAT MARKER (received by other client)
      if !message.elements(forName: "received").isEmpty == true{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          let msgId = getSubStringFromXMLTag(tag: "received", xmlString: message.xmlString)
          delegate.didReceiveChatMarker?(markerType:"received", from:(message.from?.user)!, messageId: msgId!)//message.elementID!
        }
      }
      else if !message.elements(forName: "displayed").isEmpty == true{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          
          let msgId = getSubStringFromXMLTag(tag: "displayed", xmlString: message.xmlString)
          delegate.didReceiveChatMarker?(markerType:"displayed", from:(message.from?.user)!, messageId: msgId!)//message.elementID!
        }
      }
        // CHAT STATES
      else if !message.elements(forName: "composing").isEmpty == true{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          delegate.didReceiveChatState?(markerType:"typing", from:(message.from?.user)!)
        }
      }
      else if !message.elements(forName: "paused").isEmpty == true{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          delegate.didReceiveChatState?(markerType:"paused", from:(message.from?.user)!)
        }
        if message.elements(forName: "body").isEmpty == false{
          for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
            delegate.didReceiveMessage?(message:message)
          }
        }
      }
      else if xmlns == MessageArchive.MAM_XMLNS{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          delegate.didReceiveArchiveMessage?(mamMessage:messageChild, messageId: message.elementID!)
        }
      }
      else if xmlns == MucLight.AFFILIATIONS_XMLNS{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          delegate.didReceiveAffiliation?(affiliationMessage:message, groupId: (message.from?.user)!)
        }
      }
      else{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          delegate.didReceiveMessage?(message:message)
        }
      }
    }
  }
  
  
  
  public func xmppStream(_ sender: XMPPStream!, didReceive iq: XMPPIQ!) -> Bool {
    if iq.from != nil && iq.from!.user != nil && iq.childElement != nil{
      if iq.childElement?.xmlns() == MucLight.MUCLIGHT_CONFIG_XMLNS{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          delegate.didReceiveMucLightConfiguration?(iq: iq, groupId: (iq.from?.user!)!)
        }
        
      }
      if iq.childElement?.xmlns() == MessageArchive.MAM_XMLNS{
        for delegate:XMPPHandlerDelegate in xmppHandlerDelegates{
          delegate.didReceiveMAMQueryResult?(iq: iq)
        }
      }
    }
    return true
  }
  
  public func xmppReconnect(_ sender: XMPPReconnect!, didDetectAccidentalDisconnect connectionFlags: SCNetworkConnectionFlags) {
    print("Accidental Disconnect")
  }
  
  public func xmppReconnect(_ sender: XMPPReconnect!, shouldAttemptAutoReconnect connectionFlags: SCNetworkConnectionFlags) -> Bool {
    
    return true
  }
  
  
  
}
