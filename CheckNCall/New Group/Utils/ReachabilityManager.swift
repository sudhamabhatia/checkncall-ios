//
//  ReachabilityManager.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import UIKit
import ReachabilitySwift // 1. Importing the Library

class ReachabilityManager: NSObject {
  static  let shared = ReachabilityManager()  // 2. Shared instance
  
  // 3. Boolean to track network reachability
  var isNetworkAvailable : Bool {
    return reachabilityStatus != .notReachable
  }
  // 4. Tracks current NetworkStatus (notReachable, reachableViaWiFi, reachableViaWWAN)
  var reachabilityStatus: Reachability.NetworkStatus = .notReachable
  // 5. Reachability instance for Network status monitoring
  let reachability = Reachability()!
  
  var xmpppConnection:XMPPConnection!
  
  
  
  @objc func reachabilityChanged(notification: Notification) {
    let reachability = notification.object as! Reachability
    switch reachability.currentReachabilityStatus {
    case .notReachable:
      print("Network became unreachable")
    case .reachableViaWiFi:
      print("Network reachable through WiFi")
      xmpppConnection.connect()
    case .reachableViaWWAN:
      print("Network reachable through Cellular Data")
      xmpppConnection.connect()
    }
  }
  
  
  func startMonitoring() {
    NotificationCenter.default.addObserver(self,
                                           selector: #selector(self.reachabilityChanged),
                                           name: ReachabilityChangedNotification,
                                           object: reachability)
    do{
      try reachability.startNotifier()
    } catch {
      print("Could not start reachability notifier")
    }
  }
}
