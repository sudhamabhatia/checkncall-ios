//
//  AppDelegate.swift
//  CheckNCall
//
//  Created by sudhama on 07/11/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import UIKit
import RealmSwift
//import Contacts //Default IOS Contacts framework
import ChameleonFramework

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

  var window: UIWindow?
  //var contacts: [Contact] = [] // Contact is the class defined specifically for the app

  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplicationLaunchOptionsKey: Any]?) -> Bool {
    // Initialize Realm so that we can use it in other places
    print(Realm.Configuration.defaultConfiguration.fileURL as Any)
    do {
      _ = try Realm()
    } catch {
      print("Error initialising new realm, \(error)")
    }

//    DispatchQueue.global(qos:.userInteractive).async {
//      self.contacts = self.fetchContacts()
//    }
    //fetchContacts()
    
    return true
  }

  func applicationWillResignActive(_ application: UIApplication) {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    // for example, you were filing in a form and you get a call from someone. 
  }

  func applicationDidEnterBackground(_ application: UIApplication) {
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
  }

  func applicationWillEnterForeground(_ application: UIApplication) {
    // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
  }

  func applicationDidBecomeActive(_ application: UIApplication) {
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
  }

  func applicationWillTerminate(_ application: UIApplication) {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
  }
}

