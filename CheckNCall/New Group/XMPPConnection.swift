//
//  XMPPConnection.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework
import UserNotifications
import Alamofire
import YapDatabase
import ReachabilitySwift

public class XMPPConnection : XMPPHandlerDelegate{
  
  
  public var xmppStream:XMPPStream!
  public var xmppStreamManagement:XMPPStreamManagement!
  public var xmppReconnect:XMPPReconnect!
  public var userId:String = ""
  public var password:String = ""
  public static let MUCLIGHT_SERVICE = "muclight.localhost"
  public static let SERVICE = "localhost"
  public static let HOST = "chat.checkncall.com"
  public static let PORT = 5222
  internal static let shared:XMPPConnection = XMPPConnection()
  
  
  init(){
  }
  
  func configure(){
    configureStream()
    configureStreamManagement()
    configureReconnect()
    configureHandlers()
  }
  
  public func didConnect(stream: XMPPStream) {
    print("Stream: Connected")
    let auth = XMPPPlainAuthentication(stream: xmppStream, password: self.password)
    try! stream.authenticate(auth)
  }
  
  public func didAuthenticate(stream: XMPPStream) {
    
    if xmppStreamManagement.didResume(withAckedStanzaIds: nil, serverResponse: nil) == true{
      print("Resume")
    }
    else{
      self.xmppStream.send(XMPPPresence())
      if stream.supportsStreamManagement{
        self.xmppStreamManagement.enable(withResumption: true, maxTimeout: 0)
      }
    }
    if MessageArchive.historyProcessingInProgress == false{
      MessageArchive.shared.getMessagesFromArchive(after: nil)
    }
    MessageHandler.shared.sendPendingMessages()
    
    UNUserNotificationCenter.current().getNotificationSettings { (settings) in
      guard settings.authorizationStatus == .authorized else { return }
      DispatchQueue.main.async {
        UIApplication.shared.registerForRemoteNotifications()
      }
    }
    let reachabilityManager:ReachabilityManager = ReachabilityManager.shared
    reachabilityManager.xmpppConnection = self
    reachabilityManager.startMonitoring()
    
    
    let presence:XMPPPresence = XMPPPresence(type: "available")
    xmppStream.send(presence)
  }
  
  
  
  func connect() {
    MessageArchive.autoSyncEnabled = false
    if !self.xmppStream.isDisconnected {
      return
    }
    //set send delivery recipts to true
    let deliveryRecipts = XMPPMessageDeliveryReceipts(dispatchQueue: DispatchQueue.main)
    deliveryRecipts.autoSendMessageDeliveryRequests = true
    deliveryRecipts.autoSendMessageDeliveryReceipts = true
    
    deliveryRecipts.activate(self.xmppStream)
    
    try! self.xmppStream.connect(withTimeout: XMPPStreamTimeoutNone)
  }
  
  
  func internetConnectivityCheck(){
    let reachabilityManager = NetworkReachabilityManager(host: "www.apple.com")
    reachabilityManager?.listener = { status in
      
      switch status {
        
      case .notReachable:
        print("The network is not reachable")
        
      case .unknown :
        print("It is unknown whether the network is reachable")
        self.connect()
        
      case .reachable(.ethernetOrWiFi):
        print("The network is reachable over the WiFi connection")
        self.connect()
        
      case .reachable(.wwan):
        print("The network is reachable over the WWAN connection")
        self.connect()
        
      }
    }
    reachabilityManager?.startListening()
  }
  
  
  func configureStream(){
    self.xmppStream = XMPPStream()
    self.xmppStream.hostName = XMPPConnection.HOST
    self.xmppStream.hostPort = UInt16(XMPPConnection.PORT)
    self.xmppStream.startTLSPolicy = XMPPStreamStartTLSPolicy.allowed
    self.xmppStream.myJID = XMPPJID(string: userId + "@" + XMPPConnection.SERVICE, resource: UIDevice.current.identifierForVendor!.uuidString)
    self.xmppStream.tag = userId
  }
  
  func configureStreamManagement(){
    let documentPath:NSString = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as NSString
    let databaseName:String = "stream.sqlite";
    let database:YapDatabase = YapDatabase(path: documentPath.appendingPathComponent(databaseName))!
    
    let streamManagementStorage: OTRStreamManagementYapStorage = OTRStreamManagementYapStorage(databaseConnection: database.newConnection())
    
    //https://stackoverflow.com/questions/36905762/xmpp-implementation-of-xep-0198-in-objective-c
    // https://stackoverflow.com/questions/45570136/how-to-get-message-delivered-seen-failed-and-unread-message-count-in-xmpp-io/51018129#51018129
    //let streamManagementStorage = XMPPStreamManagementMemoryStorage()
    
    self.xmppStreamManagement = XMPPStreamManagement(storage: streamManagementStorage)
    self.xmppStreamManagement.autoResume = true
    self.xmppStreamManagement.ackResponseDelay = 0.2
    self.xmppStreamManagement.automaticallyRequestAcks(afterStanzaCount: 3, orTimeout: 0.4)
    self.xmppStreamManagement.automaticallySendAcks(afterStanzaCount: 10, orTimeout: 5.0)
    self.xmppStreamManagement.activate(self.xmppStream)
  }
  
  func configureReconnect(){
    self.xmppReconnect = XMPPReconnect()
    self.xmppReconnect.activate(xmppStream)
  }
  
  
  func configureHandlers(){
    let xmppHandler = XMPPHandler.shared
    MucLight.shared.xmppStream = XMPPConnection.shared.xmppStream
    MessageHandler.shared.xmppStream = XMPPConnection.shared.xmppStream
    xmppHandler.addDelegate(delegate: MucLight.shared)
    xmppHandler.addDelegate(delegate: MessageArchive.shared)
    xmppHandler.addDelegate(delegate: MessageHandler.shared)
    xmppHandler.addDelegate(delegate: self)
    self.xmppStreamManagement.addDelegate(xmppHandler, delegateQueue: DispatchQueue.main)
    self.xmppStream.addDelegate(xmppHandler, delegateQueue: DispatchQueue.main)
    self.xmppReconnect.addDelegate(xmppHandler, delegateQueue: DispatchQueue.main)
  }
  
  
}
